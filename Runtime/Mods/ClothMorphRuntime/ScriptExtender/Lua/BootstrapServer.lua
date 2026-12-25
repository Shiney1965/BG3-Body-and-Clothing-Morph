-- ===========================================================================
-- ClothMorphRuntime / BootstrapServer.lua
-- ---------------------------------------------------------------------------
-- SERVER context. Osi.* exists here (and ONLY here). Applies / clears / switches
-- the per-character nude-body override and persists the choice in PersistentVars.
--
-- VERIFIED MECHANISM (in-game, 2026-06-24):
--   * APPLY a body  : Osi.AddCustomVisualOverride(char, ccsv)
--       -> APPENDS the CCSV GUID to entity.CharacterCreationAppearance.Visuals
--          and renders it. (ccsv = a CharacterCreationSharedVisual GUID.)
--   * There is NO Osiris remove. RemoveCustomVisualOverride does not exist.
--   * Overrides STACK (each Add appends) and PERSIST in the savegame.
--   * CLEAR / SWITCH / REVERT (the only way): read
--       entity.CharacterCreationAppearance.Visuals, rebuild the array WITHOUT the
--       CCSV(s) we appended, assign it back, then
--       entity:Replicate("CharacterCreationAppearance")  -- syncs + re-renders.
--     Confirmed: assigning a Lua array to .Visuals + Replicate works and the body
--     visibly reverts.
--
-- Because overrides persist in the save, we do NOT re-apply on load (that would
-- stack). We DO strip-before-apply on every change so we never accumulate.
--
-- Gotchas obeyed: console cmds need "!"; no os.*/io.* (use Ext.*); Net via
-- Ext.Net.CreateChannel; all risky calls pcall'd; ASCII only.
--
-- v4.15 (2026-07-24): BASE-BODY MECHANISM ("Outcome C", probe-verified live).
-- Primary nude path is now a re-point of the character's CharacterVisual
-- resource field VisualSet.BodySetVisual to the chosen body VisualResource
-- (see the BASE-BODY section below). The CCSV overlay above remains as the
-- automatic FALLBACK (mechanism flag / no CV / rejected write / unmapped VR)
-- and for legacy saves until migrated.
-- ===========================================================================

local Shared    = Ext.Require("Shared.lua")
local TattooPolicy = Ext.Require("TattooPolicy.lua")
local TattooStateProbe = Ext.Require("TattooStateProbe.lua")
local TattooDiagnostics = Ext.Require("TattooDiagnostics.lua")
local EquipRace = Ext.Require("EquipRace.lua")  -- clothed half (EquipmentRace runtime, 2026-07-01)
local BodyFamilyRegistry = Ext.Require("BodyFamilyRegistry.lua")
local BodyFamilyEquipRace = Ext.Require("BodyFamilyEquipRace.lua")
local BuiltinTiefling = Ext.Require("BuiltinTiefling.lua")
local okHU, HumanUnderwearRegister = pcall(Ext.Require, "HumanUnderwearRegister.lua")
local Targeting = Ext.Require("Targeting.lua")
local SharedTemplateProbe = Ext.Require("SharedTemplateProbe.lua")
local McmGlue   = Ext.Require("MCMIntegration.lua")  -- BG3MCM bridge (hard dependency as of v4.7, 2026-07-11)
local Ledger    = Ext.Require("BaseWriteLedger.lua")  -- v4.24: base-body edit ledger helpers (pure)
local Foreign   = Ext.Require("ForeignBodyMods.lua")  -- v4.29: ids of Eve Body, its Global version and its siblings (pure)
-- v4.25 (1.4.4): elf / Shadowheart / elder-body skin clones (pure data). r2 (diff review SF1): guarded, so a
-- missing or broken SkinClones.lua leaves the rest of this script working with 1.4.3 skin behaviour.
local okSkin, Skin = pcall(Ext.Require, "SkinClones.lua")
if not okSkin or type(Skin) ~= "table" then
    Ext.Utils.PrintWarning("[ClothMorphRuntime:Server] SkinClones.lua could not be loaded (" .. tostring(Skin)
        .. "); the elf / Shadowheart / elder skin bodies are OFF (human-skinned bodies, as in 1.4.3)")
    local none = function() return nil end
    Skin = { FAMILY_BY_GAME_BODY = {}, CLONE_VR = {}, CLONE_CCSV = {}, SHAPE_OF_TARGET_VR = {}, SHAPE_OF_CCSV = {},
             PLAIN_VR = {}, PLAIN_CCSV = {}, GAME_BODY_BY_CV = {},
             FamilyOfBody = none, FamilyOfClone = none, TargetShape = none, CcsvShape = none,
             IsVariantVr = function() return false end, IsVariantCcsv = function() return false end,
             CloneVr = none, CloneCcsv = none, GameBodyOfCv = none, AllCloneVrs = function() return {} end,
             HIDE_CLONE_VR = {}, HIDE_CLONE_CCSV = {}, HIDE_MATERIAL = {}, GAME_MATERIAL = {},
             FamilyOfHideClone = none, HideCloneVr = none, HideCloneCcsv = none, HideMaterial = none,
             GameMaterial = none, AllHideCloneVrs = function() return {} end,
             RACE_HIDE_BY_VR = {}, RACE_HIDE_BY_CCSV = {}, RaceHideOfVr = none, RaceHideOfCcsv = none,
             RaceHideMaterial = none, RaceGameMaterial = none, RaceOfHideVr = none,
             AllRaceHideVrs = function() return {} end,
             RACE_KAVT_BY_VR = {}, RACE_KAVT_BY_CCSV = {}, RACE_KAVT_MATERIAL = {}, RaceKavtOfVr = none,
             RaceKavtOfCcsv = none, RaceKavtMaterial = none, RaceOfKavtVr = none,
             AllRaceKavtVrs = function() return {} end }
end

local MOD = Mods.ClothMorphRuntime
local BG3MCM_UUID = "755a8a72-407f-4f0d-9a33-274ac0f0b53d"

PersistentVars = PersistentVars or {}
local SCHEMA_VERSION = 6  -- v6: one global normalized BodyTattooPolicy enum

local function Log(msg)  Ext.Utils.Print("[ClothMorphRuntime:Server] " .. tostring(msg)) end
local function Warn(msg) Ext.Utils.PrintWarning("[ClothMorphRuntime:Server] " .. tostring(msg)) end

-- 1.4.5 RC3: one log line per character per Lua state when a body shape the game never uses is read as
-- the origin's shape (Shared.EffectiveBodyShape).
local ShapeNoted = {}
pcall(function()
    Shared.OnShapeNormalized = function(g, bt, stored, used)
        if ShapeNoted[g] then return end
        ShapeNoted[g] = true
        Log(("%s: body shape %s in the save is not a value the game uses; ClothMorph uses %s, the shape the "
            .. "game gives this origin (body type %s)"):format(tostring(g), tostring(stored), tostring(used), tostring(bt)))
    end
end)

-- Normalize any Osiris object reference to a bare lowercase GUID. Osiris
-- events (Equipped/Unequipped) pass characters as "Name_guid" strings while
-- our PV.Bodies records are keyed by the bare GUID form - a raw table lookup
-- silently misses and the auto-toggle no-ops (bug found in-game 2026-07-04:
-- equipping vanilla armor over the SBBF nude body clipped instead of
-- reconciling). Bare GUIDs are accepted by both Osi.* and Ext.Entity.Get.
-- NOTE: must be defined BEFORE EnsurePV (which uses it for re-keying).
local function NormGuid(s)
    s = tostring(s or "")
    local g = s:match("(%x%x%x%x%x%x%x%x%-%x%x%x%x%-%x%x%x%x%-%x%x%x%x%-%x%x%x%x%x%x%x%x%x%x%x%x)%s*$")
    return (g or s):lower()
end

-- ---------------------------------------------------------------------------
-- PersistentVars schema (saved into the BG3 savegame by SE):
--   PersistentVars = {
--     Version = <int>,
--     Bodies  = { [characterGuid] = { Choice="vanilla|sbbf|bcb", AppliedCcsv=<guid|nil>,
--                                     DesiredCcsv=<guid|nil>,             -- v3 (nude half)
--                                     ClothedChoice="vanilla|sbbf"|nil,   -- v4 (clothed half; nil = vanilla)
--                                     OrigEquipRace=<guid|nil>,           -- v4 (recorded at first flip)
--                                     OrigBodySetVisual=<guid|nil>,       -- v5 (pristine CV body VR)
--                                     CvGuid=<guid|nil>,                  -- v5 (CV the orig belongs to)
--                                     KavtOrigWarned=<guid|nil>,          -- 1.4.4 r2: L2 warning shown for this orig
--                                     ForeignRace=<guid|nil> } },         -- v4.29: another body mod's race seen at a flip
--   }
-- The override itself ALSO lives in the savegame (CharacterCreationAppearance);
-- PersistentVars just records WHICH CCSV is ours so we know what to strip.
-- ---------------------------------------------------------------------------
local function EnsurePV()
    PersistentVars = PersistentVars or {}
    PersistentVars.Bodies  = PersistentVars.Bodies or {}
    PersistentVars.OptoutTemplates = PersistentVars.OptoutTemplates or {}
    PersistentVars.BodyTattooPolicy = TattooPolicy.Normalize(PersistentVars.BodyTattooPolicy)
    -- v3 migration: existing records gain DesiredCcsv (= AppliedCcsv if present).
    if (PersistentVars.Version or 0) < 3 then
        for _, rec in pairs(PersistentVars.Bodies) do
            if rec.DesiredCcsv == nil and rec.AppliedCcsv ~= nil then
                rec.DesiredCcsv = rec.AppliedCcsv
            end
        end
    end
    -- v4: ClothedChoice/OrigEquipRace default to nil (= vanilla); no rewrite needed.
    if (PersistentVars.Version or 0) < SCHEMA_VERSION then
        PersistentVars.Version = SCHEMA_VERSION
    end
    -- Re-key all records to bare lowercase GUIDs (idempotent; guards against
    -- records created from prefixed "Name_guid" strings).
    local rekeyed = {}
    local changed = false
    for k, rec in pairs(PersistentVars.Bodies) do
        local nk = NormGuid(k)
        if rekeyed[nk] == nil then rekeyed[nk] = rec end
        if nk ~= k then changed = true end
    end
    if changed then PersistentVars.Bodies = rekeyed end
    return PersistentVars
end

local function GetHostChar()
    local ok, char = pcall(function() return Osi.GetHostCharacter() end)
    if ok and char ~= nil and char ~= "" then return NormGuid(char) end
    return nil
end

local function ResolveCommandChar(charArg)
    local char = Targeting.NormGuid(charArg)
    if char == nil then char = GetHostChar() end
    return char
end

local function ResolveNetTarget(data, user)
    local requested = Targeting.NormGuid(data and (data.target or data.char or data.character))
    local host = Targeting.NormGuid(GetHostChar())
    -- v4.8 SP/loopback tolerance (2026-07-13): in single-player, SE's channel
    -- handler can deliver a nil or non-Osiris-format sender id for the LOCAL
    -- client. v4.7's strict validation therefore silently dropped EVERY
    -- client-forwarded command -- including the MCM toggle (regression the author hit).
    -- Requests that target (or default to) the HOST character are accepted
    -- without sender checks; that is inherently safe in single-player.
    if host ~= nil and (requested == nil or requested == host) then
        return host
    end
    -- Party-member tolerance for legacy per-character commands. Global tattoo
    -- policy changes bypass this path and use strict component-backed host
    -- ownership validation below.
    if requested ~= nil and Osi ~= nil then
        local okPM, isPM = pcall(function() return Osi.IsPartyMember(requested, 1) end)
        if okPM and (isPM == 1 or isPM == true) then
            return requested
        end
    end
    if user == nil then
        Warn(("Net channel: denied cmd='%s' target='%s' reason=missing-sender-user"):format(
            tostring(data and data.cmd),
            tostring(data and data.target)))
        return nil
    end
    local char, err, why = Targeting.ResolveTarget(data, user, {
        getHostChar = GetHostChar,
    })
    if char == nil then
        -- Extra diagnostics so a future MP session can calibrate the id formats.
        local reserved, reservedWhy = Targeting.GetReservedUserId(requested, { getEntity = GetEntity })
        Warn(("Net channel: denied cmd='%s' target='%s' reason=%s%s [senderType=%s sender=%s reservedForTarget=%s reservedRead=%s]"):format(
            tostring(data and data.cmd),
            tostring(data and data.target),
            tostring(err),
            why and ("/" .. tostring(why)) or "",
            type(user), tostring(user), tostring(reserved), tostring(reservedWhy)))
    end
    return char
end

-- Ext.Net supplies a peer/network id; Osiris ownership uses a user id whose
-- low word is one. Accept only unambiguous scalar integers and normalize once.
local function NormalizeNetUserId(user)
    local kind = type(user)
    local n = nil
    if kind == "number" then
        n = user
    elseif kind == "string" then
        n = tonumber(user)
    else
        return nil, "invalid-sender-type"
    end
    local integer = n ~= nil and math.tointeger(n) or nil
    if integer == nil or integer < 0 or integer > 0xffffffff then
        return nil, "invalid-sender-value"
    end
    return (integer & 0xffff0000) | 0x0001
end

-- Global tattoo-policy changes use a stricter authority path than ordinary
-- per-character commands. ResolveNetTarget intentionally tolerates host and
-- party targets for legacy single-player commands, so it must not authorize a
-- client-forwarded global setting. The sender must own the authoritative host.
local function AuthorizeTattooPolicyUser(user)
    local host = GetHostChar()
    if host == nil then
        Warn("Tattoo policy network update denied: host character unavailable.")
        return false
    end
    if user == nil then
        Warn("Tattoo policy network update denied: missing sender ownership.")
        return false
    end
    local userId, normalizeWhy = NormalizeNetUserId(user)
    if userId == nil then
        Warn(("Tattoo policy network update denied: malformed sender (%s)."):format(
            tostring(normalizeWhy)))
        return false
    end
    local ok, why = Targeting.CanUserControl(userId, host)
    if not ok then
        Warn(("Tattoo policy network update denied: host ownership check failed (%s)."):format(
            tostring(why)))
        return false
    end
    return true
end

-- BG3-MCM's saved event carries no origin. It is authoritative only when the
-- runtime can prove a sole ClientControl user owns the host, or when the
-- current BG3-MCM explicitly reports host-only mode. All API gaps fail closed.
local function AuthorizeMcmTattooPolicy()
    local host = GetHostChar()
    if host == nil then return false, "host-unavailable" end

    local userIds, distinct = {}, {}
    local unknown = 0
    local okList, list = pcall(function()
        return Ext.Entity.GetAllEntitiesWithComponent("ClientControl")
    end)
    if okList and list ~= nil then
        local okScan = pcall(function()
            for _, entity in pairs(list) do
                local raw = nil
                pcall(function() raw = entity.UserReservedFor.UserID end)
                local kind = type(raw)
                local n = nil
                if kind == "number" then
                    n = raw
                elseif kind == "string" then
                    n = tonumber(raw)
                end
                local userId = n ~= nil and math.tointeger(n) or nil
                if userId == nil or userId < 0 or userId > 0xffffffff then
                    unknown = unknown + 1
                else
                    if distinct[userId] == nil then
                        distinct[userId] = true
                        userIds[#userIds + 1] = userId
                    end
                end
            end
        end)
        if not okScan then unknown = unknown + 1 end
    else
        unknown = unknown + 1
    end

    local soleWhy = nil
    if unknown == 0 and #userIds == 1 then
        local userId = userIds[1]
        local ownsHost, why = Targeting.CanUserControl(userId, host)
        if ownsHost then return true, "sole-host-user" end
        soleWhy = why or "ownership-unknown"
    end

    local okHostOnly, hostOnly = pcall(function()
        if type(MCM) ~= "table" or type(MCM.Get) ~= "function" then
            error("cross-mod MCM.Get unavailable")
        end
        return MCM.Get("host-only_mode", BG3MCM_UUID)
    end)
    if okHostOnly and hostOnly == true then return true, "mcm-host-only" end
    if not okHostOnly then
        Warn("MCM tattoo authority: host-only_mode read unavailable/failed: " .. tostring(hostOnly))
    end

    if unknown > 0 then return false, "unknown-client-control-user" end
    if #userIds == 0 then return false, "zero-client-control-users" end
    if #userIds > 1 then return false, "multiple-client-control-users" end
    return false, "sole-user-not-host:" .. tostring(soleWhy)
end

local function RestoreMcmTattooPolicy()
    local labels = { match = "Match Vanilla", hide = "Hide on SBBF/BCB" }
    local policy = TattooPolicy.Normalize(PersistentVars.BodyTattooPolicy)
    local label = labels[policy]
    local ok, setResult = pcall(function()
        if type(MCM) ~= "table" or type(MCM.Set) ~= "function" then
            error("cross-mod non-emitting MCM.Set unavailable")
        end
        return MCM.Set("body_tattoo_policy", label, ModuleUUID, false)
    end)
    if not ok or setResult ~= true then
        Warn("MCM tattoo policy radio restore unavailable/failed: " .. tostring(setResult))
        return false
    end
    return true
end

local function GetEntity(char)
    local ok, ent = pcall(function() return Ext.Entity.Get(char) end)
    if ok then return ent end
    return nil
end

-- ---------------------------------------------------------------------------
-- Visuals helpers. CharacterCreationAppearance.Visuals is a userdata array of
-- GUID strings; assigning a Lua array of strings + Replicate is the proven
-- write path.
-- ---------------------------------------------------------------------------
local function GetCCA(entity)
    if entity == nil then return nil end
    local cca
    pcall(function() cca = entity.CharacterCreationAppearance end)
    return cca
end

local function ReadVisuals(cca)
    local out = {}
    if cca == nil or cca.Visuals == nil then return out end
    pcall(function()
        for _, g in ipairs(cca.Visuals) do out[#out + 1] = tostring(g) end
    end)
    return out
end

-- Remove the given GUIDs (set, lowercased keys) from the character's Visuals and
-- push the change to the client. Returns the new list, and how many were removed.
local function StripVisuals(char, dropSet)
    local entity = GetEntity(char)
    local cca = GetCCA(entity)
    if cca == nil then
        Warn("StripVisuals: no CharacterCreationAppearance on " .. tostring(char))
        return nil, 0
    end
    local cur = ReadVisuals(cca)
    local keep, removed = {}, 0
    for _, g in ipairs(cur) do
        if dropSet[tostring(g):lower()] then
            removed = removed + 1
        else
            keep[#keep + 1] = g
        end
    end
    if removed > 0 then
        local okW = pcall(function()
            cca.Visuals = keep
            entity:Replicate("CharacterCreationAppearance")
        end)
        if not okW then
            Warn("StripVisuals: write/Replicate failed for " .. tostring(char))
            return nil, 0
        end
    end
    return keep, removed
end

-- Strip whatever CCSV we previously recorded for this character (if any).
local function StripOurOverride(char)
    local pv = EnsurePV()
    local rec = pv.Bodies[char]
    if rec and rec.AppliedCcsv then
        local dropSet = { [tostring(rec.AppliedCcsv):lower()] = true }
        local _, removed = StripVisuals(char, dropSet)
        Log(("StripOurOverride: removed %d entr(y/ies) of %s from %s")
            :format(removed, tostring(rec.AppliedCcsv), tostring(char)))
    end
end

-- ---------------------------------------------------------------------------
-- ApplyCcsv(char, ccsv): strip our previous override, then apply ccsv and record
-- it. This is the low-level switch primitive (raw CCSV GUID).
-- ---------------------------------------------------------------------------
local function ApplyCcsv(char, ccsv, choiceLabel)
    if char == nil or ccsv == nil or ccsv == "" then
        Warn("ApplyCcsv: missing char/ccsv"); return false
    end
    local pv = EnsurePV()
    StripOurOverride(char)  -- clean switch: never stack
    local okApply = pcall(function() Osi.AddCustomVisualOverride(char, ccsv) end)
    if not okApply then
        Warn("ApplyCcsv: AddCustomVisualOverride failed " .. tostring(ccsv))
        return false
    end
    -- Update fields IN PLACE (v4: the record also carries ClothedChoice /
    -- OrigEquipRace for the EquipmentRace half - do not wipe them).
    local rec = pv.Bodies[char] or {}
    rec.Choice, rec.AppliedCcsv, rec.DesiredCcsv = choiceLabel or "custom", ccsv, ccsv
    pv.Bodies[char] = rec
    Log(("ApplyCcsv: %s -> %s (choice=%s)")
        :format(tostring(char), tostring(ccsv), tostring(choiceLabel or "custom")))
    return true
end

-- ===========================================================================
-- v4.15 BASE-BODY MECHANISM ("Outcome C"; probe-verified in-game 2026-07-24).
-- Re-points the character's CharacterVisual resource field
--     VisualSet.BodySetVisual
-- at the chosen body VisualResource, so the BASE body itself becomes the
-- chosen shape (single-body render; garments always sit over the body they
-- were fitted to; revealing-garment bookkeeping becomes unnecessary).
-- Probe facts baked in:
--   * Ext.Resource.Get(cv, "CharacterVisual") is live in both Lua states and
--     they share ONE resource object in single-player -> a server-side write
--     is sufficient locally.
--   * ONE-STEP nested writes only (r.VisualSet.BodySetVisual = g). NEVER
--     assign r.VisualSet itself: the shallow copy wipes Slots and
--     MaterialOverrides (headless character until relaunch).
--   * Writes survive rebuilds AND save reloads within one game process and
--     reset on relaunch -> re-apply once per process (idempotent), restore
--     on cross-save loads (RestoreAllBaseWrites).
--   * v4.24: the SERVER LUA STATE is built again at every save load (SE log
--     2026-11-29 18-48-25 lines 1637/3758/5537/7475), so the record of our
--     writes is kept in a file (BaseWriteLedger.lua, LEDGER below).
--   * World model re-renders after the CCA touch+Replicate rebuild
--     (ForceVisualRebuild; the probe's 'replicate' trigger). Paperdoll is
--     immediate.
-- MECHANISM: "C" = base-body primary with CCSV fallback; "CCSV" = wholesale
-- v4.13 behavior (single-line rollback).
-- ===========================================================================
local MECHANISM = "C"

-- Process-level record of CV edits. Resources reset per game process, so this
-- must NOT live in PersistentVars (it would travel with ONE save).
-- v4.24: LEDGER[cvGuid] = { orig=<vr>, new=<vr we wrote>, char=g, fp=<setup
-- fingerprint>, f=<true: read from the file> }, kept in the Script Extender
-- file Ledger.FILE (%LOCALAPPDATA%\Larian Studios\Baldur's Gate 3\Script
-- Extender\ClothMorphRuntime_basewrites.json) and read back at every script
-- start, because the Lua state (v4.23's local BaseWrites table) is rebuilt at
-- every save load. A record only exists while the live body differs from orig.
local LEDGER = {}
local LedgerDirty, LastSavedText, SaveWarned = false, nil, false
local LedgerStatus = "not loaded"
local SessionFp = nil  -- setup fingerprint, cached once GetLoadOrder() answers

-- Fingerprint of the active load order; nil while GetLoadOrder() returns
-- nothing (P1: early in a session). Retried on every call until it answers.
local function CurrentFp()
    if SessionFp ~= nil then return SessionFp end
    local list
    pcall(function() list = Ext.Mod.GetLoadOrder() end)
    SessionFp = Ledger.Fingerprint(list)
    return SessionFp
end

local function LoadLedger()
    local txt, t
    local okL = pcall(function() txt = Ext.IO.LoadFile(Ledger.FILE) end)
    if not okL or txt == nil or txt == "" then
        LedgerStatus = "no ledger file (nothing to undo)"; return
    end
    local okP = pcall(function() t = Ext.Json.Parse(txt) end)
    if not okP or type(t) ~= "table" or t.schema ~= Ledger.SCHEMA then
        LedgerStatus = "ledger file unreadable or of another schema: ignored, nothing touched"
        Warn(LedgerStatus); LedgerDirty = true; return
    end
    local recs, dropped, over = Ledger.Sanitize(t)
    over = over or 0
    LEDGER = recs
    local n = 0
    for _ in pairs(LEDGER) do n = n + 1 end
    -- r2 (diff review M7): records over the cap are not "malformed"; say what they are.
    LedgerStatus = ("ledger file read: %d record(s)%s%s"):format(n,
        dropped > 0 and (", " .. dropped .. " malformed dropped") or "",
        over > 0 and (", " .. over .. " more over the " .. Ledger.MAX_RECORDS
            .. "-record limit ignored (their edits are not undone)") or "")
    if dropped > 0 or over > 0 then Warn(LedgerStatus); LedgerDirty = true end
end

-- Written after every change (no Tick subscriber); skipped when the text is
-- the same as the last one written. If the file cannot be written, the ledger
-- still works within this Lua state (= the v4.23 behaviour); warned once.
local function SaveLedger()
    if not LedgerDirty then return true end
    for _, r in pairs(LEDGER) do
        if r.fp == nil and r.f ~= true then r.fp = CurrentFp() end
    end
    local text
    local ok, err = pcall(function() text = Ext.Json.Stringify(Ledger.Serialize(LEDGER)) end)
    if ok and text == LastSavedText then LedgerDirty = false; return true end
    if ok then
        ok, err = pcall(function()
            if Ext.IO.SaveFile(Ledger.FILE, text) == false then error("SaveFile returned false") end
        end)
    end
    if ok then
        LedgerDirty, LastSavedText = false, text
        return true
    end
    if not SaveWarned then
        SaveWarned = true
        Warn("could not save the base-body ledger file " .. Ledger.FILE .. " (" .. tostring(err)
            .. "): body edits made now cannot be undone after the next save load; restart the game"
            .. " before loading another save.")
    end
    return false
end

-- The ledger record of `cv`, but only while it may still be acted on (the live
-- body `cur` is still the value we wrote, see Ledger.Decide). A record that is
-- no longer ours is forgotten here, and nothing is touched.
local function UsableLedgerRec(cv, cur)
    local r = LEDGER[cv]
    if r == nil then return nil end
    local action, why = Ledger.Decide(r, cur, CurrentFp())
    if action == "restore" then return r end
    if action == "drop" then
        LEDGER[cv] = nil; LedgerDirty = true
        Log(("Ledger: cv=%s record dropped, nothing touched (%s; live=%s wrote=%s)")
            :format(tostring(cv), tostring(why), tostring(cur), tostring(r.new)))
    end
    return nil
end

-- Record that `cv` now shows `value` (wrote = this call wrote it). No record
-- when the original is unknown or `value` IS the original. A value we did not
-- write ("already" there) is adopted only when a usable record exists or it is
-- one of this mod's own bodies (only this mod puts those on a CharacterVisual).
local function NoteLedger(cv, orig, value, char, bw, wrote)
    if value == orig then
        if LEDGER[cv] ~= nil then LEDGER[cv] = nil; LedgerDirty = true end
    elseif orig == nil then
        -- original unknown: nothing we could ever put back; leave any record as is
    elseif wrote or bw ~= nil or Ledger.IsOwnBodyVr(value) then
        local old = LEDGER[cv]
        if old == nil or old.orig ~= orig or old.new ~= value or old.char ~= char or old.f == true then
            LEDGER[cv] = { orig = orig, new = value, char = char, fp = CurrentFp() }
            LedgerDirty = true
        end
    end
    SaveLedger()
end

LoadLedger()
Log("Base-body " .. LedgerStatus .. " (" .. Ledger.FILE .. ")")

local function GetCharCV(char)
    local cv
    pcall(function()
        local e = GetEntity(char)
        cv = tostring(e.ServerCharacter.Template.CharacterVisualResourceID)
    end)
    if cv == "" or cv == "nil" then cv = nil end
    return cv
end

local function GetCVRes(cv)
    local r
    pcall(function() r = Ext.Resource.Get(cv, "CharacterVisual") end)
    return r
end

local function ReadBaseBody(cv)
    local v
    pcall(function()
        local r = GetCVRes(cv)
        if r ~= nil then v = tostring(r.VisualSet.BodySetVisual) end
    end)
    if v == "" or v == "nil" then v = nil end
    return v
end

-- choice -> target body VisualResource, by unwrapping the SAME CCSV the
-- registry already resolves (CCSV.VisualResource; the CheckBody read path).
-- Returns vr, ccsv, tattooHandled. tattooHandled is true once an in-scope
-- HUM_F tuple reaches pair validation, including terminal fail-open exhaustion.
-- Callers must not resurrect the original CCSV when that status is true.
-- v4.26-dev2: `char` (optional) is the character the body is for. With KAVT loaded, the
-- KAVT rows are used only for a character KAVT gives its body (SkinTattooEnvironment,
-- defined with the skin code below); every other character resolves as without KAVT.
local SkinTattooEnvironment
local function ResolveBodyVr(choice, race, bt, bs, char)
    local ccsv = Shared.ResolveCcsv(choice, race, bt, bs)
    if ccsv == nil then return nil, nil, false end
    local vr
    pcall(function()
        local obj = Ext.StaticData.Get(ccsv, "CharacterCreationSharedVisual")
        if obj ~= nil then vr = tostring(obj.VisualResource) end
    end)
    if vr == "" or vr == "nil" then vr = nil end
    if not TattooPolicy.IsHumF(race, bt, bs) then return vr, ccsv, false end
    local tattooPolicy = TattooPolicy.Normalize(PersistentVars.BodyTattooPolicy)
    local environment = TattooPolicy.DetectEnvironment(function(uuid) return Ext.Mod.GetMod(uuid) end)
    if environment ~= "none" and char ~= nil and SkinTattooEnvironment ~= nil then
        -- a failed check keeps the installed environment (the 1.4.4 selection)
        local okE, eff = pcall(SkinTattooEnvironment, char, environment)
        if okE and eff ~= nil then environment = eff end
    end
    local function resourceExists(guid, kind)
        local found = nil
        if kind == "ccsv" then
            pcall(function() found = Ext.StaticData.Get(guid, "CharacterCreationSharedVisual") end)
        else
            pcall(function() found = Ext.Resource.Get(guid, "Visual") end)
        end
        return found ~= nil
    end
    local variantVr, vrReason = TattooPolicy.Resolve(choice, race, bt, bs, tattooPolicy, environment, resourceExists)
    local variantCcsv, ccsvReason = TattooPolicy.ResolveCcsv(choice, race, bt, bs, tattooPolicy, environment, resourceExists)
    if variantVr == nil or variantCcsv == nil then
        Warn(("ResolveBodyVr: tattoo pair unavailable choice=%s env=%s policy=%s vr=%s ccsv=%s")
            :format(tostring(choice), environment, tattooPolicy, tostring(vrReason), tostring(ccsvReason)))
        return nil, nil, true
    end
    if vrReason ~= "selected-primary:" .. environment .. ":" .. tattooPolicy
       or ccsvReason ~= "selected-primary:" .. environment .. ":" .. tattooPolicy then
        Warn(("ResolveBodyVr: tattoo policy fail-open choice=%s vr=%s ccsv=%s")
            :format(tostring(choice), tostring(vrReason), tostring(ccsvReason)))
    end
    return variantVr, variantCcsv, true
end

-- v4.19 HOTFIX (2026-07-29): minted TRUE-VANILLA HUM_F body.
-- Vanilla mode used to RESTORE the install's original body; on body-replacer
-- installs (Unique Tav / BCB-UT) the original is not vanilla-shaped, so
-- "vanilla" rendered a modded body (field report + visdump 2026-07-29:
-- VR 53715306 -> BCBUniqueTav GR2). Vanilla now FORCES this minted VR, exactly
-- like sbbf/bcb force theirs. Bank: ClothMorphRuntime
-- [PAK]_CM_Vanilla_Female_Body/_merged.lsf; GR2 = Larian's vanilla
-- HUM_F_NKD_Body_A (SHA256 00103976f4...) at .../_Female/Resources_Vanilla/.
-- VR guid = uuid5(NAMESPACE_URL, "clothmorph:vanilla:HUM_F_NKD_Body_A").
local VANILLA_BODY_VR = "3bc12bd9-6c5e-5067-a20f-b17e45647a10"
-- Gate: the bcb CCSV a character resolves to identifies its BODY FAMILY, and
-- each family maps to its own minted TRUE-VANILLA VR (v4.20, the author 2026-07-30:
-- Githyanki added; was HUM_F-only in v4.19). The Ext.Resource.Get check makes
-- a stale/missing pak degrade to the v4.18 restore-original behavior for that
-- family only, instead of writing an unresolvable VR (invisible body).
local HUM_F_BCB_CCSV = "fe01f8f7-814e-5c2e-9829-a0467fd5a6ce"
local GTY_BCB_CCSV   = "3d93f1a0-22bc-5938-951b-fe8b639be26b"
local VANILLA_BODY_BY_BCB_CCSV = {
    -- HUM_F (7 races): ClothMorphRuntime v1.2.0+
    [HUM_F_BCB_CCSV] = VANILLA_BODY_VR,
    -- GTY_F (Githyanki, Lae'zel): ships in this main pak from v1.3
    -- (was the standalone Githyanki add-on, retired in v1.3).
    -- uuid5(NAMESPACE_URL, "clothmorph:gty:vanilla:GTY_F_NKD_Body_A").
    [GTY_BCB_CCSV]   = "a4891ad7-53b0-5448-8d9c-9fabfdb067b6",
}
local function ResolveVanillaBodyVr(entity)
    local vr = nil
    pcall(function()
        local race, bt, bs = Shared.ReadCharStats(entity)
        local ccsv = Shared.ResolveCcsv("bcb", race, bt, bs)
        local target = nil
        if ccsv ~= nil then target = VANILLA_BODY_BY_BCB_CCSV[ccsv] end
        if target == nil then return end
        if Ext.Resource.Get(target, "Visual") == nil then return end
        vr = target
    end)
    return vr
end

-- Full visual rebuild: touch CCA.Visuals + Replicate (probe 'replicate').
local function ForceVisualRebuild(char)
    local ok = pcall(function()
        local e = GetEntity(char)
        local cca = e.CharacterCreationAppearance
        local cur = {}
        for _, g in ipairs(cca.Visuals or {}) do cur[#cur + 1] = tostring(g) end
        cca.Visuals = cur
        e:Replicate("CharacterCreationAppearance")
    end)
    if not ok then Warn("ForceVisualRebuild failed for " .. tostring(char)) end
    return ok
end

-- ===========================================================================
-- v4.25 (1.4.4) ELF-SKIN FIX (build\v1.4.4_2026-12-01\PLAN_1.4.4.md section 2;
-- bug_elf_skin_2026-11-30\FINDINGS.md section 6).
-- Every body this mod writes (SBBF, BCB, Vanilla and the 12 tattoo variants)
-- carries the HUMAN skin material. High Elf / Wood Elf / Drow females (game body
-- 9e43f0e4 ELF_F_NKD_Body_A), Shadowheart (ddfaee83) and the generic elder female
-- body (691326d2 HUM_F_NKD_Elder_Body_A: Jaheira and other elder-body characters;
-- family "elder", its asset ids keep the name JAHEIRA) have their own skin
-- materials, so they turned human-skinned. SkinClones.lua holds a
-- clone of each plain body per skin family; SetBaseBody (the ONE swap point, S1)
-- writes the clone when the character's ORIGINAL body is one of those three game
-- bodies. The original body decides, not the race. Minthara: her companion
-- CharacterVisual 383236f9 (S_GOB_DrowCommander) uses the elf body; her
-- Elves_Female_Drow_Minthara / Vanity / CINE / TEMP visuals use the human body
-- db6e5918.
-- v4.26-dev (elfkin-hide): the tattoo setting now works for these characters.
--   * "Match Vanilla" (and every Vanilla pick): the PLAIN clone, exactly as 1.4.4.
--   * "Hide on SBBF/BCB": the family's HIDE body (SkinClones.HIDE_CLONE_VR): the
--     same mesh with a copy of the family's own game material whose shader tattoo
--     switch (doDrawTattoo) is off. Only the shader's tattoo layer is hidden; art
--     painted into another texture of the skin is not.
--   The setting only reaches this code for bodies TattooPolicy resolved (the
--   supported HUM_F tuple), because only those are swap targets of shape sbbf/bcb.
-- KAVT / other player-body replacers (v4.26-dev2): the recorded original is then the
-- replacer's body, not one of the three.
--   * KAVT's skin is used only for a character KAVT gives its body (SkinReplacedByKavt:
--     the recorded original is a KAVT player body listed for that CharacterVisual), and
--     only while tattoos are shown: "Match Vanilla" on SBBF / BCB (the KAVT rows of
--     TattooPolicy) and the Vanilla shape (TattooPolicy.VANILLA_KAVT: KAVT's skin on
--     the true-vanilla mesh). Every other character resolves as without KAVT.
--   * "Hide on SBBF/BCB" never uses KAVT's skin: the base-game skin hide body, and for
--     a Tav whose CharacterVisual has a skin-family body in game data (the four elf
--     player visuals) that family's hide body. Revert still restores the recorded
--     original.
-- Tiefling and Githyanki (v4.26-dev2): their SBBF / BCB bodies have a hide twin
-- (SkinClones.RACE_HIDE_BY_VR) for "Hide on SBBF/BCB". A Githyanki's natural body
-- markings are drawn by the same shader layer as tattoos, so her hide body shows neither.
-- 1.4.5 RC3: with KAVT installed and KAVT's body loading for her visual, the female Tiefling Vanilla / SBBF / BCB
-- bodies are swapped for their KAVT-atlas twins (SkinClones.RACE_KAVT_BY_VR: the game
-- Tiefling skin reading KAVT's tattoo sheet), except where Hide gives the hide twin. KAVT's
-- tattoo overrides on those visuals then show KAVT's sheet, as on KAVT's own body.
-- ===========================================================================
local SkinNoted = {}   -- one log line per key per Lua state

local function SkinNoteOnce(key, warn, msg)
    if SkinNoted[key] then return end
    SkinNoted[key] = true
    if warn then Warn(msg) else Log(msg) end
end

-- v4.26 (1.4.5, final review B-SF1 / C-m1): does body VisualResource `vr` load? Three answers:
-- true = Ext.Resource.Get returned the resource; false = it answered nil (not loaded, e.g. its body
-- mod was removed); nil = the call raised (unknown: callers keep their old behaviour). BG3SE API.md:
-- Ext.Resource.Get(resourceId, bankType): ResourceResource? (nil when there is no such resource).
local function BodyLoads(vr)
    if vr == nil then return false end
    local ok, r = pcall(function() return Ext.Resource.Get(vr, "Visual") end)
    if not ok then
        SkinNoteOnce("bodyloads-error", true,
            ("could not check whether body %s is loaded (%s); recorded originals are kept as they are")
            :format(tostring(vr), tostring(r)))
        return nil
    end
    return r ~= nil
end

-- v4.27 (1.4.6): the original used in this Lua state for a character whose RECORDED original is not
-- loaded (its body mod is turned off or was removed). The record itself stays in the save
-- (PersistentVars) untouched, so that body is used again once its mod is loaded.
-- EffOrig[char] = { cv = <CharacterVisual>, orig = <body used meanwhile>, stale = <the recorded
-- original that is not loaded> }. Never saved; SetBaseBody takes it once per Lua state, the way
-- 1.4.5 took the record again. An entry is used only while the record still holds `stale` and the
-- character still has `cv` (so it needs no clearing: a record that loads, or that was cleared by
-- Revert / !cm_resetorig, simply does not read it).
local EffOrig = {}

-- The entry of `char`, when it belongs to recorded original `o` and CharacterVisual `cv` (any
-- CharacterVisual when `cv` cannot be read, as for the record itself); else nil.
local function EffEntry(char, cv, o)
    local e = EffOrig[char]
    if e ~= nil and e.stale == o and (cv == nil or e.cv == cv) then return e end
    return nil
end

-- Is recorded original `o` treated as not loaded? Yes for a definite "not loaded" answer, and for
-- an unknown answer (the check raised) when this Lua state already saw that body as not loaded and
-- took an original in its place (diff review M1: a missing body is then never written back). An
-- unknown answer with no such entry keeps the d2 behaviour (the record is used).
local function RecNotLoaded(char, cv, o)
    local loads = BodyLoads(o)
    if loads == false then return true end
    return loads == nil and EffEntry(char, cv, o) ~= nil
end

-- v4.26-dev2: the Githyanki notice. A Githyanki hide body also removes her natural body
-- markings: one warning line per character per Lua state, and one client notice (net
-- message "cm_notice"; the client shows it once per PC). scope "char" = only the client
-- controlling that character (a body pick); scope "all" = every client (the setting was
-- changed, or a save was loaded). `send` is assigned once the net channel exists.
-- v4.29 (1.4.7): pending / sent are keyed by notice id and character ("<id>|<char>").
local SkinNotice = { pending = {}, sent = {}, scope = "all", send = nil }

local function QueueNotice(id, char, name)
    local k = id .. "|" .. char
    if not SkinNotice.sent[k] and SkinNotice.pending[k] == nil then
        SkinNotice.pending[k] = { id = id, char = char, scope = SkinNotice.scope, name = name }
    end
end

local function SkinNoteGithHide(char)
    local c = tostring(char)
    SkinNoteOnce("gith-hide|" .. c, true,
        ("Hide on SBBF/BCB: %s is a Githyanki; her hide body also removes her natural body markings "
        .. "(the game draws them the same way as tattoos)"):format(c))
    QueueNotice("gith_hide_markings", c)
end

local function FlushSkinNotices()
    if SkinNotice.send == nil then return 0 end
    local n = 0
    for k, notice in pairs(SkinNotice.pending) do
        SkinNotice.pending[k] = nil
        SkinNotice.sent[k] = true
        pcall(SkinNotice.send, notice)
        n = n + 1
    end
    return n
end

-- v4.26-dev: the first player-body replacer body (KAVT's player bodies) that is listed for
-- CharacterVisual `cv` and is a loaded VisualResource, or nil.
-- v4.29: Eve Body Global defines two of these bodies itself, so without KAVT a loaded one proves nothing then.
local function SkinReplacerBodyLoaded(cv)
    if EquipRace.HasEveBodyGlobal() then
        local env = "none"
        pcall(function() env = TattooPolicy.DetectEnvironment(function(uuid) return Ext.Mod.GetMod(uuid) end) end)
        if env == "none" then return nil end
    end
    for _, b in ipairs(Ledger.KavtBodiesForCv(cv)) do
        local found = nil
        pcall(function() found = Ext.Resource.Get(b, "Visual") end)
        if found ~= nil then return b end
    end
    return nil
end

-- Skin family of the character's own body: "elf" | "shadowheart" | "elder" |
-- nil (= keep the human-skinned bodies), plus how it was decided (B1):
--   1. a known original that is not one of this mod's bodies decides alone;
--   2. else a CharacterVisual already showing a skin clone keeps that family
--      (this game session wrote it there);
--   3. else, only without KAVT (DetectEnvironment == "none") and only when no
--      player-body replacer body for that CharacterVisual is loaded, the
--      CharacterVisual's game-data body (SkinClones.GAME_BODY_BY_CV).
-- Classification only: it never records an original.
local function SkinFamily(cv, cur, orig)
    local g = Ledger.Guid(orig)
    if g ~= nil and not Ledger.IsOwnBodyVr(g) then
        -- v4.29: Eve Body's elf and Shadowheart bodies count as the game bodies they replace
        local row = Foreign.BodyRow(g)
        return Skin.FamilyOfBody(row and row.gameBody or g), "original " .. g
    end
    local live = Skin.FamilyOfClone(cur)
    if live ~= nil then
        -- v4.26-dev: a HIDE body on a CharacterVisual that a player-body replacer redefines was
        -- written for "Hide on SBBF/BCB" only (SkinReplacedFamily); it does not prove the family,
        -- so Match / Vanilla keep the 1.4.4 bodies for that character.
        if Skin.FamilyOfHideClone(cur) ~= nil then
            local rb = SkinReplacerBodyLoaded(cv)
            if rb ~= nil then
                return nil, "original unknown (hide body on a CharacterVisual that player-body replacer body "
                    .. rb .. " redefines)"
            end
        end
        return live, "live body is the " .. live .. " clone"
    end
    local body = Skin.GameBodyOfCv(cv)
    if body == nil then return nil, "original unknown" end
    local env = "none"
    pcall(function() env = TattooPolicy.DetectEnvironment(function(uuid) return Ext.Mod.GetMod(uuid) end) end)
    if env ~= "none" then return nil, "original unknown (KAVT environment " .. tostring(env) .. ")" end
    local rb = SkinReplacerBodyLoaded(cv)
    if rb ~= nil then return nil, "original unknown (player-body replacer body " .. rb .. " is loaded)" end
    return Skin.FamilyOfBody(body), "game body of cv " .. tostring(cv)
end

-- The original body SetBaseBody would use for `char` right now, read-only (for
-- the CCSV fallback and !cm_status): a usable ledger record's orig, else the
-- recorded original (of this CharacterVisual; any, when the CharacterVisual
-- cannot be read; v4.27: when it is not loaded, the original used meanwhile,
-- EffOrig), else the live body when it is not one of this mod's bodies.
local function PeekOriginal(char, cv, cur)
    local lr = (cv ~= nil) and LEDGER[cv] or nil
    -- v4.26 (1.4.5): an original that is not loaded is skipped here too (SetBaseBody does not use it).
    if lr ~= nil and cur ~= nil and Ledger.Decide(lr, cur, CurrentFp()) == "restore" and BodyLoads(lr.orig) ~= false then
        return lr.orig
    end
    local rec = (EnsurePV().Bodies or {})[char] or {}
    local o = rec.OrigBodySetVisual
    if o ~= nil and (rec.CvGuid == nil or cv == nil or rec.CvGuid == cv) and not Ledger.IsOwnBodyVr(o) then
        if not RecNotLoaded(char, cv, o) then return o end
        -- v4.27 (1.4.6): the recorded original is not loaded (it stays in the save): the original
        -- SetBaseBody uses meanwhile in this Lua state, once it has taken one.
        local eff = EffEntry(char, cv, o)
        if eff ~= nil then return eff.orig end
    end
    if cur ~= nil and not Ledger.IsOwnBodyVr(cur) then return cur end
    return nil
end

-- v4.26-dev: is the tattoo setting "Hide on SBBF/BCB"? (PersistentVars.BodyTattooPolicy,
-- the same value ResolveBodyVr reads.)
local function SkinPolicyHide()
    local hide = false
    pcall(function() hide = TattooPolicy.Normalize(PersistentVars.BodyTattooPolicy) == "hide" end)
    return hide
end

-- v4.26-dev / dev2: is body `vr` usable? It must load and so must its material `mat`: a
-- body whose material is not defined is never written. The material is only required when
-- the server can read material resources at all; that is tested with `controlMat`, a GAME
-- material that is always there, and the answer is logged once per Lua state.
-- Returns the body (or nil plus the reason) and whether materials could be read.
local function SkinUsableBody(vr, controlMat, mat, what)
    local found = nil
    pcall(function() found = Ext.Resource.Get(vr, "Visual") end)
    if found == nil then return nil, what .. " " .. vr .. " is not loaded", nil end
    local control = nil
    if controlMat ~= nil then pcall(function() control = Ext.Resource.Get(controlMat, "Material") end) end
    if control == nil then
        SkinNoteOnce("materials-not-readable", false,
            ("Skin: the server cannot read material resources (game material %s not found); hide bodies are "
            .. "used without checking their material"):format(tostring(controlMat)))
        return vr, nil, false
    end
    SkinNoteOnce("materials-readable", false,
        "Skin: the server can read material resources; a hide body is used only when its material is loaded")
    local m = nil
    if mat ~= nil then pcall(function() m = Ext.Resource.Get(mat, "Material") end) end
    if m == nil then
        return nil, "material " .. tostring(mat) .. " of " .. what .. " " .. vr .. " is not loaded", true
    end
    return vr, nil, true
end

-- v4.26-dev: the hide body of `family` / `shape`, or nil plus the reason it cannot be written.
local function SkinHideBody(family, shape)
    local vr = Skin.HideCloneVr(family, shape)
    if vr == nil then return nil, "there is no hide body for " .. tostring(family) .. " / " .. tostring(shape) end
    return SkinUsableBody(vr, Skin.GameMaterial(family), Skin.HideMaterial(family), "hide body")
end

-- v4.26-dev2: the hide twin of a Tiefling / Githyanki SBBF or BCB body (`rh` = a
-- SkinClones.RACE_HIDE_BY_VR row), or nil plus the reason it cannot be written.
local function SkinRaceHideBody(rh)
    return SkinUsableBody(rh.vr, Skin.RaceGameMaterial(rh.race), Skin.RaceHideMaterial(rh.race), "hide body")
end

-- v4.26-dev2: does KAVT give this character its body? Returns true / false and how it was
-- decided:
--   1. original known: it must be a KAVT player body listed for THIS CharacterVisual;
--   2. original unknown (the live body is one of this mod's bodies, so nothing could be
--      recorded): a KAVT player body listed for this CharacterVisual must be loaded.
-- A KAVT body on a CharacterVisual KAVT does not list (another mod swapped it in) does not
-- count, and neither does a character whose original was recorded without KAVT.
local function SkinReplacedByKavt(cv, cur, orig)
    local bodies = Ledger.KavtBodiesForCv(cv)
    if #bodies == 0 then return false, nil end
    local g = Ledger.Guid(orig)
    if g ~= nil and not Ledger.IsOwnBodyVr(g) then
        for _, b in ipairs(bodies) do
            if b == g then return true, "original " .. g .. " is a player-body replacer body of cv " .. tostring(cv) end
        end
        return false, nil
    end
    if not Ledger.IsOwnBodyVr(cur) then return false, nil end
    local rb = SkinReplacerBodyLoaded(cv)
    if rb == nil then return false, nil end
    return true, "original unknown, player-body replacer body " .. rb .. " is loaded for cv " .. tostring(cv)
end

-- v4.26-dev: a Tav whose CharacterVisual a player-body replacer (KAVT) redefined and whose
-- CharacterVisual has a skin-family body in game data (the elf player visuals). Her recorded
-- original is the replacer's body, so SkinFamily gives nil. For "Hide on SBBF/BCB" she gets
-- the hide body of that family. Returns the family (or nil) and how it was decided.
local function SkinReplacedFamily(cv, cur, orig)
    local fam = Skin.FamilyOfBody(Skin.GameBodyOfCv(cv))
    if fam == nil then return nil, nil end
    local yes, how = SkinReplacedByKavt(cv, cur, orig)
    if not yes then return nil, nil end
    return fam, how
end

-- v4.26-dev2: the tattoo-variant environment for ONE character (forward-declared above
-- ResolveBodyVr): the installed KAVT environment when KAVT gives this character its body,
-- else "none". `installed` may be passed by a caller that already detected it.
SkinTattooEnvironment = function(char, installed)
    local env = installed
    if env == nil then
        env = "none"
        pcall(function() env = TattooPolicy.DetectEnvironment(function(uuid) return Ext.Mod.GetMod(uuid) end) end)
    end
    if env == "none" then return "none", nil end
    local cv = GetCharCV(char)
    if cv == nil then return "none", nil end
    local cur = ReadBaseBody(cv)
    local yes, how = SkinReplacedByKavt(cv, cur, PeekOriginal(char, cv, cur))
    if yes then return env, how end
    return "none", nil
end

-- v4.26-dev2: the Vanilla shape for a character KAVT gives its body: KAVT's skin on the
-- true-vanilla mesh (TattooPolicy.VANILLA_KAVT), so Vanilla shows the same skin as "Match
-- Vanilla" does on SBBF / BCB. Returns the body and a log note, or nil (= keep `target`).
-- kavt_vt / kavt_nvt bodies carry this mod's own materials: the usual rule (SkinUsableBody).
-- The kavt_unknown body carries KAVT's own material, which this pak does not define: it is
-- written only when the server CONFIRMS that material is loaded.
local function SkinVanillaKavtBody(cv, cur, orig, target)
    local env = "none"
    pcall(function() env = TattooPolicy.DetectEnvironment(function(uuid) return Ext.Mod.GetMod(uuid) end) end)
    if env == "none" then return nil, nil end
    local yes, how = SkinReplacedByKavt(cv, cur, orig)
    if not yes then return nil, nil end
    local kvr, why = nil, "no KAVT-skin vanilla body for " .. tostring(env)
    pcall(function()
        kvr, why = TattooPolicy.ResolveVanillaKavt(env, function(guid)
            local found = nil
            pcall(function() found = Ext.Resource.Get(guid, "Visual") end)
            return found ~= nil
        end)
    end)
    if kvr ~= nil then
        local mat = TattooPolicy.VanillaKavtMaterial(env)
        local usable, why2, readable = SkinUsableBody(kvr, "5e46e917-0c94-44ae-a41e-96428aa5ea32", mat,
            "KAVT-skin vanilla body")
        if usable ~= nil and env == "kavt_unknown" and readable ~= true then
            usable = nil
            why2 = "the server cannot read material resources, so KAVT's material " .. tostring(mat)
                .. " cannot be confirmed"
        end
        if usable ~= nil then return usable, "KAVT skin on the vanilla mesh (" .. env .. "), " .. tostring(how) end
        why = why2
    end
    SkinNoteOnce("vanilla-kavt-unusable|" .. tostring(env), true,
        ("SetBaseBody: the KAVT-skin vanilla body for %s cannot be used (%s); writing %s instead")
        :format(tostring(env), tostring(why), tostring(target)))
    return nil, nil
end

-- 1.4.5 RC3: the KAVT-atlas twin of a female Tiefling body (`rk` = a SkinClones.RACE_KAVT_BY_VR
-- row, `plain` = the body it replaces), or nil: silent when the rule below does not hold, one
-- warning when the twin cannot be used. Rule (broader than the human KAVT rows, the author's
-- choice 2026-12-13): KAVT is installed (any environment) and a KAVT player body listed for THIS
-- CharacterVisual loads. The recorded original does not decide it: KAVT's tattoo overrides live in
-- the CharacterVisual definition, so they apply whenever KAVT is installed, also for a Tav whose
-- shape was first set without KAVT. The twin changes only the tattoo sheet, never the skin. The
-- twin, its material and KAVT's tattoo sheet must load (the material and the sheet only where the
-- server can read those resources, as SkinUsableBody).
local function SkinRaceKavtBody(cv, cur, orig, rk, plain, kind)
    kind = kind or "body"
    local env = "none"
    pcall(function() env = TattooPolicy.DetectEnvironment(function(uuid) return Ext.Mod.GetMod(uuid) end) end)
    if env == "none" then return nil, nil end
    local rb = SkinReplacerBodyLoaded(cv)
    if rb == nil then return nil, nil end
    local how = "KAVT installed (" .. tostring(env) .. "), its body " .. rb .. " loads for cv " .. tostring(cv)
    local kvr, why = SkinUsableBody(rk.vr, Skin.RaceGameMaterial(rk.race), Skin.RaceKavtMaterial(rk.race),
        "KAVT-atlas body")
    if kvr ~= nil then
        local control, sheet = nil, nil
        pcall(function() control = Ext.Resource.Get(Skin.GAME_TATTOO_ATLAS, "Texture") end)
        if control == nil then
            SkinNoteOnce("textures-not-readable", false,
                ("Skin: the server cannot read texture resources (game tattoo sheet %s not found); "
                .. "KAVT-atlas bodies are used without checking KAVT's tattoo sheet"):format(tostring(Skin.GAME_TATTOO_ATLAS)))
        else
            local okS = pcall(function() sheet = Ext.Resource.Get(Skin.KAVT_TATTOO_ATLAS, "Texture") end)
            if not okS then
                SkinNoteOnce("kavt-sheet-check-raised", false,
                    ("Skin: KAVT's tattoo sheet %s could not be checked (the lookup raised); KAVT-atlas bodies are "
                    .. "used without that check"):format(tostring(Skin.KAVT_TATTOO_ATLAS)))
            elseif sheet == nil then
                kvr, why = nil, "KAVT's tattoo sheet " .. tostring(Skin.KAVT_TATTOO_ATLAS) .. " is not loaded"
            end
        end
    end
    if kvr ~= nil then return kvr, how end
    SkinNoteOnce("race-kavt-unusable|" .. kind .. "|" .. rk.race .. "|" .. rk.shape, true,
        ("SetBaseBody: the %s %s KAVT-atlas body cannot be used (%s); the plain %s %s is used "
        .. "(game tattoo sheet)"):format(rk.race, rk.shape, tostring(why), kind, tostring(plain)))
    return nil, nil
end

-- v4.26-dev2: a body-family profile whose SBBF / BCB body has no hide twin (a provider other
-- than the built-in Tiefling one): "Hide on SBBF/BCB" cannot change it. One log line.
local function SkinNoteFamilyTwin(familyId, choice, vr)
    local c = tostring(choice or ""):lower()
    if (c ~= "sbbf" and c ~= "bcb") or vr == nil or Skin.RaceHideOfVr(vr) ~= nil then return end
    if not SkinPolicyHide() then return end
    SkinNoteOnce("family-no-twin|" .. tostring(familyId) .. "|" .. c, false,
        ("Hide on SBBF/BCB: body family %s uses %s body %s, which has no hide body in this mod; "
        .. "its body is left as it is"):format(tostring(familyId), c, tostring(vr)))
end

-- v4.26-dev2: the hide-twin row (SkinClones.RACE_HIDE_BY_VR) of this character's SBBF body,
-- or nil when the race / body type has none (for !cm_status).
local function SkinRaceHideFor(race, bt, bs)
    local rh = nil
    pcall(function()
        local vr = nil
        local familyId = BodyFamilyRegistry.ResolveOfficialFamily(race, bt, bs)
        if familyId ~= nil then
            local profile = BodyFamilyRegistry.ResolveProfile(familyId, "sbbf")
            vr = profile and profile.visual or nil
        elseif not TattooPolicy.IsHumF(race, bt, bs) then
            vr = ResolveBodyVr("sbbf", race, bt, bs)
        end
        rh = Skin.RaceHideOfVr(vr)
    end)
    return rh
end

-- The ONE base-body swap point (S1). `target` is the body SetBaseBody is about to
-- write for `choice`. Only the human-skinned bodies in SkinClones.SHAPE_OF_TARGET_VR
-- are swapped; Tiefling, Githyanki and a restore of the original pass unchanged.
-- Returns the body to write and a note for the log (nil = unchanged).
-- v4.26-dev: with the tattoo setting on Hide and an sbbf / bcb target, the family's
-- hide body is written instead of the plain clone; with Match (and for the vanilla
-- shape) the result is what 1.4.4 wrote.
-- v4.26-dev2: a Tiefling / Githyanki SBBF or BCB body is swapped for its hide twin on
-- Hide; the human vanilla body is swapped for the KAVT-skin vanilla body when KAVT gives
-- the character its body.
local function SkinSwapVr(char, cv, cur, orig, choice, target)
    local shape = Skin.TargetShape(target)
    if shape == nil then
        -- v4.26-dev2: a Tiefling / Githyanki SBBF or BCB body: its hide twin for "Hide on SBBF/BCB".
        local rh = Skin.RaceHideOfVr(target)
        if rh ~= nil and tostring(choice or ""):lower() == rh.shape and SkinPolicyHide() then
            local hvr, why = SkinRaceHideBody(rh)
            if hvr ~= nil then
                if rh.race == "githyanki" then
                    SkinNoteGithHide(char)
                    return hvr, "githyanki body, body tattoos and natural body markings hidden"
                end
                return hvr, rh.race .. " body, body tattoos hidden"
            end
            SkinNoteOnce("race-hide-unusable|" .. rh.race .. "|" .. rh.shape, true,
                ("SetBaseBody: the %s %s hide body cannot be used (%s); the body for \"Match Vanilla\" is "
                .. "used (%s, or its KAVT-atlas twin on a KAVT visual)"):format(rh.race, rh.shape,
                tostring(why), tostring(target)))
        end
        -- 1.4.5 RC3: a female Tiefling body on a KAVT visual (KAVT installed, its body loads): its KAVT-atlas twin
        -- (Match on SBBF / BCB, the Vanilla shape, and Hide when the hide twin cannot be used).
        local rk = Skin.RaceKavtOfVr(target)
        if rk ~= nil and tostring(choice or ""):lower() == rk.shape then
            local kvr, khow = SkinRaceKavtBody(cv, cur, orig, rk, target)
            if kvr ~= nil then return kvr, rk.race .. " body, KAVT's tattoo sheet, " .. tostring(khow) end
        end
        return target, nil
    end
    local family, how = SkinFamily(cv, cur, orig)
    local hide = shape ~= "vanilla" and SkinPolicyHide()
    if family == nil then
        -- v4.26-dev: a replaced Tav (KAVT) gets her game-data family's hide body for Hide only.
        if hide and tostring(choice or ""):lower() == shape then
            local rfam, rhow = SkinReplacedFamily(cv, cur, orig)
            if rfam ~= nil then
                local hvr, why = SkinHideBody(rfam, shape)
                if hvr ~= nil then return hvr, rfam .. " skin, body tattoos hidden, " .. tostring(rhow) end
                SkinNoteOnce("hide-unusable|" .. rfam .. "|" .. shape, true,
                    ("SetBaseBody: the %s-skin %s hide body cannot be used (%s); writing %s instead")
                    :format(rfam, shape, tostring(why), tostring(target)))
            end
        end
        -- v4.26-dev2: Vanilla for a character KAVT gives its body: KAVT's skin on the vanilla mesh.
        if shape == "vanilla" and tostring(choice or ""):lower() == "vanilla" then
            local kvr, knote = SkinVanillaKavtBody(cv, cur, orig, target)
            if kvr ~= nil then return kvr, knote end
        end
        return target, nil
    end
    if tostring(choice or ""):lower() ~= shape then
        SkinNoteOnce("choice|" .. tostring(char) .. "|" .. tostring(choice) .. "|" .. shape, true,
            ("SetBaseBody: %s choice=%s but body %s is the %s shape; %s skin not applied (human-skinned body kept)")
            :format(tostring(char), tostring(choice), tostring(target), shape, family))
        return target, nil
    end
    if hide then
        local hvr, why = SkinHideBody(family, shape)
        if hvr ~= nil then return hvr, family .. " skin, body tattoos hidden, " .. how end
        SkinNoteOnce("hide-unusable|" .. family .. "|" .. shape, true,
            ("SetBaseBody: the %s-skin %s hide body cannot be used (%s); the plain %s %s body is used "
            .. "(tattoos as \"Match Vanilla\")"):format(family, shape, tostring(why), family, shape))
    end
    local clone = Skin.CloneVr(family, shape)
    local found = nil
    if clone ~= nil then pcall(function() found = Ext.Resource.Get(clone, "Visual") end) end
    if found == nil then   -- S2: never write a body the engine cannot resolve
        SkinNoteOnce("missing-vr|" .. tostring(clone), true,
            ("SetBaseBody: the %s-skin %s body %s is not loaded (stale or damaged ClothMorphRuntime pak?); "
            .. "writing the human-skinned body %s instead"):format(family, shape, tostring(clone), tostring(target)))
        return target, nil
    end
    if Skin.IsVariantVr(target) then
        SkinNoteOnce("variant|" .. tostring(char) .. "|" .. family, false,
            ("SetBaseBody: %s has the %s skin; the tattoo variant body %s has no %s version, so the plain %s %s "
            .. "body is used (tattoos as \"Match Vanilla\")"):format(tostring(char), family, tostring(target),
            family, family, shape))
    end
    return clone, family .. " skin, " .. how
end

-- The CCSV fallback's swap (S1: ApplyNakedBody and SetDesiredBody). Same rule as
-- SkinSwapVr; the clone CCSV must resolve (StaticData) and its body must load,
-- else the human CCSV is kept (one log line).
-- v4.26-dev: with the tattoo setting on Hide the family's hide CCSV is used (its
-- body and material checked like SkinSwapVr does); a replaced Tav gets it for Hide only.
local function SkinSwapCcsv(char, choice, ccsv)
    local shape = Skin.CcsvShape(ccsv)
    if shape == nil then
        -- v4.26-dev2: a Tiefling / Githyanki SBBF or BCB CCSV: its hide twin for "Hide on SBBF/BCB".
        local rh = Skin.RaceHideOfCcsv(ccsv)
        if rh ~= nil and tostring(choice or ""):lower() == rh.shape and SkinPolicyHide() then
            local hvr, why = SkinRaceHideBody(rh)
            local okH = false
            if hvr ~= nil then
                pcall(function()
                    local obj = Ext.StaticData.Get(rh.ccsv, "CharacterCreationSharedVisual")
                    local vr = obj and tostring(obj.VisualResource) or nil
                    okH = vr ~= nil and vr:lower() == hvr
                end)
                if not okH then why = "hide CCSV " .. tostring(rh.ccsv) .. " is not loaded or does not point at " .. hvr end
            end
            if okH then
                if rh.race == "githyanki" then SkinNoteGithHide(char) end
                Log(("CCSV fallback: %s %s -> %s (%s body, body tattoos hidden)")
                    :format(tostring(char), tostring(ccsv), rh.ccsv, rh.race))
                return rh.ccsv
            end
            SkinNoteOnce("race-hide-ccsv-unusable|" .. rh.race .. "|" .. rh.shape, true,
                ("CCSV fallback: the %s %s hide CCSV cannot be used (%s); the plain CCSV %s is used")
                :format(rh.race, rh.shape, tostring(why), tostring(ccsv)))
        end
        -- 1.4.5 RC3: a female Tiefling CCSV on a KAVT visual: its KAVT-atlas twin
        -- (same rule as SkinSwapVr; the twin CCSV must point at the twin body).
        local rk = Skin.RaceKavtOfCcsv(ccsv)
        if rk ~= nil and tostring(choice or ""):lower() == rk.shape then
            local kcv = GetCharCV(char)
            local kcur = kcv and ReadBaseBody(kcv) or nil
            local kvr = nil
            if kcv ~= nil then kvr = SkinRaceKavtBody(kcv, kcur, PeekOriginal(char, kcv, kcur), rk, ccsv, "CCSV") end
            if kvr ~= nil then
                local okK = false
                pcall(function()
                    local obj = Ext.StaticData.Get(rk.ccsv, "CharacterCreationSharedVisual")
                    local v = obj and tostring(obj.VisualResource) or nil
                    okK = v ~= nil and v:lower() == kvr
                end)
                if okK then
                    Log(("CCSV fallback: %s %s -> %s (%s body, KAVT's tattoo sheet)")
                        :format(tostring(char), tostring(ccsv), rk.ccsv, rk.race))
                    return rk.ccsv
                end
                SkinNoteOnce("race-kavt-ccsv-unusable|" .. rk.race .. "|" .. rk.shape, true,
                    ("CCSV fallback: the %s %s KAVT-atlas CCSV %s is not loaded or does not point at %s; "
                    .. "the plain CCSV %s is used"):format(rk.race, rk.shape, rk.ccsv, kvr, tostring(ccsv)))
            end
        end
        return ccsv
    end
    local cv = GetCharCV(char)
    local cur = cv and ReadBaseBody(cv) or nil
    local orig = PeekOriginal(char, cv, cur)
    local family, how = SkinFamily(cv, cur, orig)
    local hide = SkinPolicyHide()   -- CCSV targets are sbbf / bcb only
    local replaced = false
    if family == nil and hide and tostring(choice or ""):lower() == shape then
        family, how = SkinReplacedFamily(cv, cur, orig)
        replaced = family ~= nil
    end
    if family == nil then return ccsv end
    if tostring(choice or ""):lower() ~= shape then return ccsv end
    if hide then
        local hcc = Skin.HideCloneCcsv(family, shape)
        local hvr, why = SkinHideBody(family, shape)
        local okH = false
        if hcc ~= nil and hvr ~= nil then
            pcall(function()
                local obj = Ext.StaticData.Get(hcc, "CharacterCreationSharedVisual")
                local vr = obj and tostring(obj.VisualResource) or nil
                okH = vr ~= nil and vr:lower() == hvr
            end)
            if not okH then why = "hide CCSV " .. tostring(hcc) .. " is not loaded or does not point at " .. hvr end
        end
        if okH then
            Log(("CCSV fallback: %s %s -> %s (%s skin, body tattoos hidden, %s)")
                :format(tostring(char), tostring(ccsv), hcc, family, tostring(how)))
            return hcc
        end
        SkinNoteOnce("hide-ccsv-unusable|" .. family .. "|" .. shape, true,
            ("CCSV fallback: the %s-skin %s hide CCSV cannot be used (%s)"):format(family, shape, tostring(why)))
        if replaced then return ccsv end   -- a replaced Tav has no plain clone: keep the 1.4.4 CCSV
    end
    local clone = Skin.CloneCcsv(family, shape)
    local okC = false
    if clone ~= nil then
        pcall(function()
            local obj = Ext.StaticData.Get(clone, "CharacterCreationSharedVisual")
            local vr = obj and tostring(obj.VisualResource) or nil
            okC = vr ~= nil and vr:lower() == Skin.CloneVr(family, shape) and Ext.Resource.Get(vr, "Visual") ~= nil
        end)
    end
    if not okC then
        SkinNoteOnce("missing-ccsv|" .. tostring(clone), true,
            ("CCSV fallback: the %s-skin %s CCSV %s is not loaded; using the human-skinned CCSV %s")
            :format(family, shape, tostring(clone), tostring(ccsv)))
        return ccsv
    end
    if Skin.IsVariantCcsv(ccsv) then
        SkinNoteOnce("variant-ccsv|" .. tostring(char) .. "|" .. family, false,
            ("CCSV fallback: %s has the %s skin; the tattoo variant CCSV %s has no %s version, plain %s CCSV used")
            :format(tostring(char), family, tostring(ccsv), family, family))
    end
    Log(("CCSV fallback: %s %s -> %s (%s skin, %s)"):format(tostring(char), tostring(ccsv), clone, family, how))
    return clone
end

-- v4.26 (1.4.5, B-SF1 / C-m1): characters whose recorded original (or whose ledger record's original)
-- was found not loaded in this Lua state and for whom no other original could be taken (this mod's
-- body was showing): a restore needs the fallback below. v4.27 (1.4.6): the record itself is kept.
local StaleOrigSeen = {}

-- v4.27 (1.4.6): Revert and !cm_resetorig clear the record also when it names a body that is not
-- loaded (the user's explicit act). One line, because that body is then only recorded again by a
-- body pick made while its body mod is loaded.
local function NoteStaleCleared(who, char, orig)
    if orig == nil or BodyLoads(orig) ~= false then return end
    Log(("%s: %s: the recorded original body %s, which is not loaded, is forgotten now; it is recorded "
        .. "again only by a body pick made while its body mod is loaded"):format(tostring(who), tostring(char),
        tostring(orig)))
end

-- v4.26 (1.4.5): the body a restore writes when the recorded original is not loaded and the live
-- body is one of this mod's (so the game's own body cannot be read from the CharacterVisual): the
-- body the game gives this character with the mods present now, as far as this mod knows it.
-- Every candidate must load. Returns the body and how it was chosen, or nil.
local function GameFallbackBody(char, cv, cur)
    -- 1. KAVT installed: KAVT's player body for this CharacterVisual (what the visual holds with KAVT).
    local env = "none"
    pcall(function() env = TattooPolicy.DetectEnvironment(function(uuid) return Ext.Mod.GetMod(uuid) end) end)
    if env ~= "none" then
        local rb = SkinReplacerBodyLoaded(cv)
        if rb ~= nil then return rb, "KAVT's body for this CharacterVisual" end
    end
    -- 2. the game-data body of this CharacterVisual (elf / Shadowheart / elder visuals).
    local gb = Skin.GameBodyOfCv(cv)
    if gb ~= nil and BodyLoads(gb) == true then return gb, "game body of this CharacterVisual" end
    -- 3. the skin family of the live clone: that family's game body.
    local fam = Skin.FamilyOfClone(cur)
    if fam ~= nil then
        local bodies = {}
        for body, f in pairs(Skin.FAMILY_BY_GAME_BODY or {}) do if f == fam then bodies[#bodies + 1] = body end end
        table.sort(bodies)
        for _, body in ipairs(bodies) do
            if BodyLoads(body) == true then return body, "game body of the " .. fam .. " skin" end
        end
    end
    -- 4. / 5. this mod's vanilla-shaped body for her race (Tiefling profile, else the human-family /
    -- Githyanki true-vanilla body).
    local entity = GetEntity(char)
    if entity == nil then return nil, nil end
    local vr = nil
    pcall(function()
        local race, bt, bs = Shared.ReadCharStats(entity)
        local familyId = BodyFamilyRegistry.ResolveOfficialFamily(race, bt, bs)
        if familyId ~= nil then
            local profile = BodyFamilyRegistry.ResolveProfile(familyId, "vanilla")
            if profile ~= nil and BodyLoads(profile.visual) == true then vr = profile.visual end
        end
    end)
    if vr ~= nil then return vr, "this mod's vanilla-shaped body for her body family" end
    vr = ResolveVanillaBodyVr(entity)
    if vr ~= nil then return vr, "this mod's vanilla-shaped body for her race" end
    return nil, nil
end

-- v4.29 (1.4.7): is an Eve module (Eve Body, its Gith or its Half-Orc sibling) in the load order?
local function EveModuleActive()
    return EquipRace.ModActive(Foreign.EVE_BODY) or EquipRace.ModActive(Foreign.EVE_GITH)
        or EquipRace.ModActive(Foreign.EVE_HALF_ORC)
end

-- v4.29: `char` has left CharacterVisual `cv`, which still shows our body: put its original back, or Eve Body would
-- show our body in its own clothes when it points her at that copy again. While another recorded character is on the
-- same CharacterVisual the edit stays and its ledger record passes to that character.
local function UndoLeftCv(char, cv)
    local old = LEDGER[cv]
    if old == nil or old.char ~= char then return end
    for other, r in pairs(EnsurePV().Bodies) do
        if other ~= char and r.CvGuid == cv then
            old.char = other; LedgerDirty = true
            SaveLedger()
            return
        end
    end
    old = UsableLedgerRec(cv, ReadBaseBody(cv))
    if old ~= nil and BodyLoads(old.orig) ~= false then
        pcall(function() GetCVRes(cv).VisualSet.BodySetVisual = old.orig end)   -- ONE-STEP nested write ONLY
        if ReadBaseBody(cv) == old.orig then
            LEDGER[cv] = nil; LedgerDirty = true
            Log(("SetBaseBody: %s left it: %s put back on CharacterVisual %s"):format(tostring(char), tostring(old.orig), cv))
        end
    end
    SaveLedger()
end

-- Write the base-body VR into the char's CV (one-step) with readback verify.
-- targetVr == nil restores the recorded original (vanilla choice).
local function SetBaseBody(char, choice, targetVr)
    if MECHANISM ~= "C" then return false, "mechanism-off" end
    local cv = GetCharCV(char)
    if cv == nil then return false, "no-cv" end
    local cur = ReadBaseBody(cv)
    if cur == nil then return false, "cv-unreadable" end
    local pv = EnsurePV()
    local rec = pv.Bodies[char] or {}; pv.Bodies[char] = rec
    -- SF-3 (review 2026-07-24): if the char's CV changed since the original
    -- was recorded (template swap / appearance mod), the stale orig belongs
    -- to ANOTHER CV - drop it and re-record against the current CV.
    local cvChanged = rec.CvGuid ~= nil and rec.CvGuid ~= cv
    if cvChanged then
        Warn(("SetBaseBody: %s CV changed %s -> %s; re-recording original")
            :format(tostring(char), tostring(rec.CvGuid), cv))
        if EveModuleActive() then UndoLeftCv(char, rec.CvGuid) end   -- v4.29
        rec.OrigBodySetVisual, rec.CvGuid = nil, nil
    end
    -- v4.24: the ledger record (file-backed) replaces v4.23's process table.
    local bw = UsableLedgerRec(cv, cur)
    -- v4.24 (auto-repair, logged): a recorded original that is one of this
    -- mod's OWN bodies can only come from an edit that leaked from another
    -- save (v4.23); it is never the character's own body. Forget it.
    if rec.OrigBodySetVisual ~= nil and Ledger.IsOwnBodyVr(rec.OrigBodySetVisual) then
        Warn(("SetBaseBody: %s recorded original %s is this mod's own body (%s), not the character's; "
            .. "record cleared and taken again"):format(tostring(char), tostring(rec.OrigBodySetVisual),
            tostring(Ledger.OWN_BODY_VRS[Ledger.Guid(rec.OrigBodySetVisual)])))
        rec.OrigBodySetVisual, rec.CvGuid = nil, nil
    end
    -- v4.26 (1.4.5, B-SF1 / C-m1): a recorded original that is NOT loaded (its body mod is turned off
    -- or was removed, e.g. KAVT's 53715306 without KAVT) is never written back, and a ledger record
    -- naming such a body is dropped. Only a definite "not loaded" counts; an unknown answer (the
    -- check raised) keeps the d2 behaviour.
    -- v4.27 (1.4.6): the RECORD is not cleared any more (1.4.5 cleared it, so one load and save
    -- without the body mod lost that mod's body for the character). It stays in the save and is only
    -- not used in this Lua state: EffOrig[char] holds the original used meanwhile, taken once per Lua
    -- state the way the record was taken before (the ledger's original, else the live body; never
    -- one of this mod's own bodies, never a body that is not loaded). When the recorded original
    -- loads again it is used as before.
    local staleOrig, recStale, ledgerStale = nil, nil, nil
    if rec.OrigBodySetVisual ~= nil and RecNotLoaded(char, cv, rec.OrigBodySetVisual) then
        staleOrig, recStale = rec.OrigBodySetVisual, rec.OrigBodySetVisual
    end
    if bw ~= nil and BodyLoads(bw.orig) == false then
        ledgerStale = bw.orig
        staleOrig = staleOrig or bw.orig
        LEDGER[cv] = nil; LedgerDirty = true
        bw = nil
        SaveLedger()
    end
    local eff = nil
    if recStale ~= nil then
        eff = EffEntry(char, cv, recStale)
        if eff == nil then
            local cand = (bw and bw.orig) or cur
            if not Ledger.IsOwnBodyVr(cand) and BodyLoads(cand) ~= false then
                eff = { cv = cv, orig = cand, stale = recStale }
                if Ledger.IsForeignKavtBody(cand, cv) then
                    SkinNoteOnce("eff-orig-kavt|" .. tostring(char) .. "|" .. tostring(cand), false,
                        ("SetBaseBody: %s cv=%s: the body used as the original meanwhile (%s) is a KAVT player body "
                        .. "this CharacterVisual does not normally have; another mod (e.g. TFW Runtime's body option) "
                        .. "may have swapped it in"):format(tostring(char), cv, tostring(cand)))
                end
            end
        end
        EffOrig[char] = eff
    end
    if staleOrig ~= nil then
        StaleOrigSeen[char] = true
        if recStale ~= nil then
            local how
            if eff == nil then
                how = "Revert falls back to the body the game gives this character (see the restore line)"
            elseif bw ~= nil and eff.orig == bw.orig then
                how = "the original this game session recorded for this CharacterVisual (" .. tostring(eff.orig) .. ") is used"
            else
                how = "the body the game gives this character now (" .. tostring(eff.orig) .. ") is used"
            end
            if ledgerStale ~= nil then
                how = how .. " (this game session's record for this CharacterVisual named " .. tostring(ledgerStale)
                    .. ", which is not loaded either, and was dropped)"
            end
            -- once per character, record and original in use (a later change of what is used is said too)
            SkinNoteOnce("stale-orig|" .. tostring(char) .. "|" .. tostring(recStale) .. "|" .. tostring(eff and eff.orig or "none"), false,
                ("SetBaseBody: %s cv=%s: the recorded original body %s is not loaded (its body mod is turned off or "
                .. "was removed?); it stays in the save and is used again when that body is loaded; meanwhile %s")
                :format(tostring(char), cv, tostring(recStale), how))
        else
            -- only this game session's ledger record named a body that is not loaded (nothing is kept)
            local how = "the body shown now (" .. tostring(cur) .. ") is taken as the original"
            if rec.OrigBodySetVisual ~= nil then
                how = "the recorded original (" .. tostring(rec.OrigBodySetVisual) .. ") is used"
            elseif Ledger.IsOwnBodyVr(cur) then
                how = "Revert falls back to the body the game gives this character (see the restore line)"
            end
            SkinNoteOnce("stale-ledger|" .. tostring(char) .. "|" .. tostring(ledgerStale), true,
                ("SetBaseBody: %s cv=%s: this game session's record for this CharacterVisual named the original "
                .. "body %s, which is not loaded (its body mod was removed or changed?); that record is dropped and %s")
                :format(tostring(char), cv, tostring(ledgerStale), how))
        end
    end
    if eff ~= nil then StaleOrigSeen[char] = nil end   -- a real original is in use: no fallback needed
    -- Record the pristine original ONCE per save record. Prefer the ledger's
    -- orig (cur may already be a same-process edit from another save); v4.24:
    -- never record one of this mod's own bodies, and warn on a doubtful one.
    if rec.OrigBodySetVisual == nil then
        local cand = (bw and bw.orig) or cur
        if Ledger.IsOwnBodyVr(cand) and StaleOrigSeen[char] then
            -- v4.26 (1.4.5): already warned about (the stale original above); nothing to record.
        elseif Ledger.IsOwnBodyVr(cand) then
            -- v4.25 (review L8): the old text promised a fix after a restart, which is
            -- not true when a CharacterVisual's own definition holds one of these bodies.
            Warn(("SetBaseBody: %s cv=%s shows this mod's body %s and its original is unknown; not recording "
                .. "it as the original (Revert cannot put back a body that was never recorded; usually the "
                .. "character's own body shows again after quitting to desktop, starting the game and loading "
                .. "the save, and the next body pick records it)")
                :format(tostring(char), cv, tostring(cand)))
        else
            if Ledger.IsForeignKavtBody(cand, cv) then
                -- v4.25 (review M1): Revert's clearing lives in the save, so the game
                -- must be saved before quitting, or the old record comes back.
                Warn(("SetBaseBody: %s cv=%s: the body being recorded as original (%s) is a KAVT player body "
                    .. "this CharacterVisual does not normally have; another mod (e.g. TFW Runtime's body option) "
                    .. "may have swapped it. If Revert later shows the wrong body: !cm_revert (or !cm_resetorig), "
                    .. "SAVE the game, quit to desktop, start the game, load that save, then pick the body again.")
                    :format(tostring(char), cv, tostring(cand)))
            end
            rec.OrigBodySetVisual = cand
            rec.CvGuid = cv
            StaleOrigSeen[char] = nil   -- v4.26 (1.4.5): a real original again; no fallback needed
        end
    end
    -- v4.27 (1.4.6): the ledger's original, else the recorded original when it is usable, else the
    -- original used meanwhile (EffOrig) for a recorded original that is not loaded.
    local orig = bw and bw.orig or nil
    if orig == nil then
        if recStale == nil then orig = rec.OrigBodySetVisual else orig = eff and eff.orig or nil end
    end
    if orig == nil and not Ledger.IsOwnBodyVr(cur) then orig = cur end
    local target = targetVr
    -- v4.25 (1.4.4): the ONE skin swap point (elf / Shadowheart / elder-body clones).
    local skinNote = nil
    if target ~= nil then target, skinNote = SkinSwapVr(char, cv, cur, orig, choice, target) end
    if target == nil then target = orig end
    -- v4.26 (1.4.5): a restore whose recorded original was not loaded, with this mod's body showing:
    -- the body the game gives this character (GameFallbackBody), never the missing one.
    if target == nil and targetVr == nil and StaleOrigSeen[char] then
        local fb, how = GameFallbackBody(char, cv, cur)
        if fb ~= nil then
            target = fb
            if not Ledger.IsOwnBodyVr(fb) then orig = fb end   -- the visual's own body: no ledger record kept
            Log(("SetBaseBody: %s cv=%s: the recorded original is not loaded; restore falls back to %s (%s)")
                :format(tostring(char), cv, tostring(fb), tostring(how)))
        end
    end
    if target == nil then
        Warn(("SetBaseBody: %s cv=%s: original body unknown, live body %s left as is")
            :format(tostring(char), cv, tostring(cur)))
        return false, "orig-unknown"
    end
    -- v4.25 (review L3, documented choice): a restore (Revert / restore-original)
    -- puts the recorded original back even when another mod changed the body after
    -- this mod did; say so, because that mod's body is overwritten.
    if targetVr == nil and cur ~= target and not Ledger.IsOwnBodyVr(cur) then
        Warn(("SetBaseBody: %s cv=%s: restoring the original %s over %s, a body this mod did not write "
            .. "(another mod changed it after this mod)"):format(tostring(char), cv, tostring(target), tostring(cur)))
    end
    if cur == target then
        NoteLedger(cv, orig, cur, char, bw, false)
        -- v4.29: Eve Body switched off in play moved her off the CharacterVisual that shows our body: the right body
        -- is set already, but the model on screen is still the old one.
        if targetVr == nil and cvChanged and EveModuleActive() then ForceVisualRebuild(char) end
        return true, "already"
    end
    if bw ~= nil and bw.char ~= nil and bw.char ~= char then
        Warn(("SetBaseBody: CV %s is SHARED (%s vs %s) - last write wins")
            :format(cv, tostring(bw.char), tostring(char)))
    end
    local okW = pcall(function()
        local r = GetCVRes(cv)
        r.VisualSet.BodySetVisual = target   -- ONE-STEP nested write ONLY
    end)
    local after = ReadBaseBody(cv)
    if (not okW) or after ~= target then
        Warn(("SetBaseBody: write REJECTED for %s (cv=%s want=%s got=%s)")
            :format(tostring(char), cv, tostring(target), tostring(after)))
        return false, "write-rejected"
    end
    NoteLedger(cv, orig, target, char, bw, true)
    ForceVisualRebuild(char)
    Log(("SetBaseBody: %s cv=%s %s -> %s (choice=%s%s)")
        :format(tostring(char), cv, tostring(cur), tostring(target), tostring(choice),
        skinNote and ("; " .. skinNote) or ""))
    return true, "written"
end

-- Cross-save hygiene: put every process-level CV edit back to its original.
-- Runs at SavegameLoaded BEFORE the per-save re-apply, so a save that never
-- managed a character cannot inherit another save's body edit.
-- v4.24: works from the file-backed LEDGER (v4.23's Lua table was always empty
-- here after a save load). An edit is put back ONLY while the live body is still
-- the value this mod wrote, and, for records from the file, the setup
-- fingerprint matches and the data guards hold (Ledger.Decide). Otherwise the
-- record is dropped and nothing is touched; "keep" = cannot tell yet.
local function RestoreAllBaseWrites(reason)
    local n, dropped, kept, failed = 0, 0, 0, 0
    local fpNow = CurrentFp()
    local cvs = {}
    for cv in pairs(LEDGER) do cvs[#cvs + 1] = cv end
    table.sort(cvs)
    for _, cv in ipairs(cvs) do
        local bw = LEDGER[cv]
        local live = ReadBaseBody(cv)
        local action, why = Ledger.Decide(bw, live, fpNow)
        -- v4.26 (1.4.5, B-SF1): never put back an original that is not loaded; the live body (this
        -- mod's, Decide requires live == new) is kept and the record dropped.
        if action == "restore" and BodyLoads(bw.orig) == false then
            action, why = "drop", "original not loaded"
            Warn(("RestoreAllBaseWrites(%s): cv=%s: its recorded original %s is not loaded; the live body %s is kept")
                :format(tostring(reason), cv, tostring(bw.orig), tostring(live)))
        end
        if action == "restore" then
            local okW = pcall(function()
                local r = GetCVRes(cv)
                r.VisualSet.BodySetVisual = bw.orig   -- ONE-STEP nested write ONLY
            end)
            if okW and ReadBaseBody(cv) == bw.orig then
                LEDGER[cv] = nil; LedgerDirty = true; n = n + 1
                -- SF-1: re-render the restored character NOW (v4.24: only if that
                -- character exists in the loaded save).
                if bw.char ~= nil and GetEntity(bw.char) ~= nil then
                    pcall(function() ForceVisualRebuild(bw.char) end)
                end
            else
                failed = failed + 1
                Warn(("RestoreAllBaseWrites(%s): could not put %s back on cv=%s; record kept")
                    :format(tostring(reason), tostring(bw.orig), cv))
            end
        elseif action == "keep" then
            kept = kept + 1
        else
            LEDGER[cv] = nil; LedgerDirty = true; dropped = dropped + 1
            Log(("RestoreAllBaseWrites(%s): cv=%s record dropped, nothing touched (%s; live=%s wrote=%s)")
                :format(tostring(reason), cv, tostring(why), tostring(live), tostring(bw and bw.new)))
        end
    end
    SaveLedger()
    if n > 0 or dropped > 0 or kept > 0 or failed > 0 then
        Log(("RestoreAllBaseWrites(%s): restored %d CV(s), dropped %d, kept %d, failed %d")
            :format(tostring(reason), n, dropped, kept, failed))
    end
end

-- Re-apply the loaded save's recorded choices (idempotent; resources reset
-- per process). Also migrates legacy v4.13 records off the CCSV overlay once
-- the base write holds (the overlay CCSV persists in old saves' CCA).
-- v4.29: `only` = a character guid: just that character (FollowCv).
local ReapplyBaseBodies  -- forward decl; body assigned after StripOurOverride exists

-- RevertChar(char): strip our override, record vanilla. No Osiris remove needed.
-- v4.3: also reverts the CLOTHED half (EquipmentRace) so !cm_revert restores the
-- WHOLE character (nude + armor). Was nude-only before; the author expected a full
-- revert. The clothed revert is a no-op-safe pcall (does nothing if the char was
-- never flipped / has no recoverable original).
-- v4.22 (2026-11-25): did this mod ever change the character's EquipmentRace,
-- and is the live ER a BODY-FAMILY minted one? Returns touched, familyMinted.
-- A live family-minted ER is routed to BodyFamilyEquipRace.Restore even when
-- the record no longer carries BodyFamilyId (diff review S1: the family path
-- never records OrigEquipRace, so SetClothed(off) would flag NeedsRecovery).
-- Otherwise touched = an original was recorded or the live ER is one of the
-- plain minted ERs. untouched only when the live ER is READ and is not ours:
-- nothing to restore, and SetClothed(off) would wrongly flag NeedsRecovery
-- (plan review B1). Unreadable -> touched (old path).
local function ClothedHalfTouched(char, rec)
    local cur
    pcall(function() cur = EquipRace.ReadEquipRace(char) end)
    local lcur = (cur ~= nil and cur ~= "") and tostring(cur):lower() or nil
    if lcur ~= nil then
        local okF, isF = pcall(BodyFamilyRegistry.IsMintedEquipmentRace, lcur)
        if okF and isF == true then return true, true end
    end
    if rec.OrigEquipRace ~= nil then return true, false end
    if lcur == nil then return true, false end
    for _, g in pairs(EquipRace.MINTED or {}) do
        if lcur == tostring(g):lower() then return true, false end
    end
    return false, false
end

-- v4.22: returns true plus a detail table { baseOk, baseWhy, clothedOk,
-- clothedPath }. Behaviour is unchanged except that a never-flipped clothed half
-- is left alone instead of being "restored" (which set NeedsRecovery). Existing
-- callers ignore the second value.
local function RevertChar(char)
    if char == nil then return false end
    local pv = EnsurePV()
    local baseOk, baseWhy = true, "mechanism-off"
    if MECHANISM == "C" then
        local neverBaseWritten = ((pv.Bodies[char] or {}).OrigBodySetVisual == nil)
        local okP, r1, r2 = pcall(SetBaseBody, char, "vanilla", nil)
        -- "no-cv": no base write was ever possible (CCSV-overlay character), and
        -- "cv-unreadable" on a character never base-written (diff review M2):
        -- the StripOurOverride below is the whole nude revert, not a failure.
        if okP then
            -- v4.23 (final review F3): "no-cv" only counts as success when the body
            -- was never base-written, like "cv-unreadable"; otherwise nothing was restored.
            baseOk = (r1 == true or ((r2 == "no-cv" or r2 == "cv-unreadable") and neverBaseWritten))
            baseWhy = r2
            -- v4.24: the original is back on the character (or there never was
            -- one), so forget the record; the next body change takes it again
            -- (from the ledger, else from the body shown then). A wrong record
            -- (leaked or swapped body) can no longer be restored forever.
            local r0 = pv.Bodies[char]
            if baseOk and r0 ~= nil then
                NoteStaleCleared("RevertChar", char, r0.OrigBodySetVisual)   -- v4.27 (1.4.6)
                r0.OrigBodySetVisual, r0.CvGuid = nil, nil
            end
        else
            baseOk, baseWhy = false, tostring(r1)
        end
    end
    StripOurOverride(char)
    local rec = pv.Bodies[char] or {}
    rec.Choice, rec.AppliedCcsv, rec.DesiredCcsv = "vanilla", nil, nil
    rec.UnavailableFamilyChoice = nil
    rec.Reverted = true  -- v4.19: revert = mod-off (restore ORIGINAL body), NOT the forced true-vanilla body
    pv.Bodies[char] = rec
    local clothedOk, clothedPath = false, nil
    local touched, familyMinted = ClothedHalfTouched(char, rec)
    if rec.BodyFamilyId ~= nil or familyMinted then
        clothedPath = "family"
        local okP, r = pcall(function() return BodyFamilyEquipRace.Restore(char, rec) end)
        clothedOk = (okP and r == true)
    elseif not touched then
        -- Live ER is not ours: clear stale clothed flags from a corrupted record
        -- so SessionLoaded does not keep running blanket passes (diff review M1).
        clothedPath, clothedOk = "untouched", true
        rec.ClothedChoice, rec.NeedsRecovery = nil, nil
    else
        clothedPath = "equiprace"
        local okP, r = pcall(function() return EquipRace.SetClothed(char, "off", rec) end)  -- clothed half: restore ORIGINAL ER (2026-07-15: "off", not "vanilla" which is now a minted flip)
        clothedOk = (okP and r == true)
    end
    -- v4.29: a race of a body mod that is gone, on a character whose clothes were not ours ("untouched" above)
    local okD, errD = pcall(EquipRace.DropDeadForeignRaces, { [char] = rec })
    if not okD then Warn("RevertChar: DropDeadForeignRaces failed: " .. tostring(errD)) end
    Log(("RevertChar: %s reverted to vanilla body + clothing (base=%s/%s clothed=%s/%s)")
        :format(tostring(char), tostring(baseOk), tostring(baseWhy), tostring(clothedOk), tostring(clothedPath)))
    return true, { baseOk = baseOk, baseWhy = baseWhy, clothedOk = clothedOk, clothedPath = clothedPath }
end

-- ---------------------------------------------------------------------------
-- Clothed/nude auto-toggle.
--   Desired body (when nude) = rec.DesiredCcsv (nil => vanilla). When a torso
--   item is worn we STRIP the nude override (the equipped SBBF-refit outfit
--   carries the SBBF shape + occludes the body); when the torso is bare we
--   (re-)apply the desired CCSV. Proven 2026-06-26: nude override punches
--   through clothing, so the two states must be mutually exclusive.
-- ---------------------------------------------------------------------------
local TORSO_SLOTS = { "Breast", "VanityBody" }

local function SlotOccupied(char, slot)
    local occ = false
    pcall(function()
        local it = Osi.GetEquippedItem(char, slot)
        if it ~= nil and it ~= "" then occ = true end
    end)
    return occ
end

-- Which armour set the engine currently RENDERS: "Normal" (Breast slot) or
-- "Vanity" (camp clothes / VanityBody). Ground truth = entity.ArmorSetState
-- .State (eoc::armor_set::StateComponent; same enum as Osi Get/SetArmourSet,
-- values Normal=0 / Vanity=1). nil component = Normal (component can be absent).
local function CurrentArmourSet(char)
    local set = "Normal"
    pcall(function()
        local e = GetEntity(char)
        local s = e ~= nil and e.ArmorSetState or nil
        if s ~= nil then
            local v = s.State
            if v == "Vanity" or v == 1 then set = "Vanity" end
        end
    end)
    return set
end

-- v4.4 camp-clothes fix (2026-07-07, confirmed via slotcheck): camp clothes
-- equipped-but-HIDDEN (armour set Normal, Breast empty, VanityBody occupied)
-- previously counted as covered, so Reconcile stripped the nude override while
-- the character rendered nude. Only the slot belonging to the ACTIVE armour
-- set can visually cover the torso: Vanity -> VanityBody, Normal -> Breast.
-- (Edge assumed, flagged for in-game check: Vanity set + empty VanityBody is
-- treated as bare.)
local function IsTorsoCovered(char)
    if CurrentArmourSet(char) == "Vanity" then
        return SlotOccupied(char, "VanityBody")
    else
        return SlotOccupied(char, "Breast")
    end
end

-- ---------------------------------------------------------------------------
-- v4.11 (2026-07-20): REVEALING-GARMENT body coupling.
-- The strip-on-cover rule (above) assumes every worn torso item OCCLUDES the
-- body. True for normal armor/robes, but NOT for revealing vanity garments
-- (BCB camp clothes with open chest / high slits, or garments carrying no body
-- of their own): stripping the nude override there leaves the character's BASE
-- (vanilla) body showing through an SBBF/BCB-cut outfit -> the "too big /
-- doesn't match / clipping" mismatch (diagnosed in-game 2026-07-20 via
-- cm_visdump: Rich Dress = SBBF-cut dress over the vanilla base body; Full
-- Metal Dress = its own baked SBBF body PLUS the vanilla base = double-body).
-- Fix: for garments KNOWN to be revealing, KEEP the selected body applied so it
-- matches the outfit. SAFE BY DEFAULT: anything NOT listed here still occludes
-- (strip), so all ordinary armor is unchanged.
-- Keyed by the item's carried template id OR its parent template id OR its
-- Human-Female source VisualResource id (match on ANY marks it revealing).
-- Seeded with the two in-game-VERIFIED pilot torso garments; extend as more
-- BCB vanity garments are confirmed.
-- ---------------------------------------------------------------------------
local REVEALING_TORSO = {
    -- Rich Dress - Short: carried template + Human-F source VR
    ["19bf6831-84ff-42d1-aa18-a97dc3f96a6a"] = true,
    ["81c7c8bb-32e0-4549-9066-f61c6affc78b"] = true,
    ["9396ed3b-74e9-4977-9dfb-412fb7d7bbea"] = true,   -- Mizora DressLong (revealing) 2026-07-20
    ["9296ed3b-74e9-4977-9dfb-412fb7d7bbea"] = true,   -- Mizora Dress (short) revealing
    -- v4.12 (2026-07-20): Full Metal Dress (CorsetSkirtArm, 20bf6831 / 44c0132d)
    -- REMOVED from the revealing set. It bakes its OWN body (see EquipRace
    -- M.BAKED_EXCLUDE), so it is left untouched: it now OCCLUDES here (nude
    -- override stripped under it) and its flip is verbatim (raw Sindae mesh),
    -- i.e. it renders exactly as the original BCB mod. Add future baked-body
    -- garments to M.BAKED_EXCLUDE, NOT here.
}

-- Human-Female source race (same GUID the blanket pass copies from; used to
-- read an item's source visual array). See EquipRace SOURCE_RACE.
local HUMAN_F_RACE = "71180b76-5752-4a97-b71f-911a69197f58"

-- Read an equipped item's template id, parent template id, and its Human-F
-- source VisualResource ids; return true if ANY is tagged REVEALING_TORSO.
-- Fully pcall-guarded and read-only; unknown/absent fields -> false (occludes).
-- v4.28 (1.4.7): `choice` = the clothing choice applied to the character; an outfit whose array a per-template rule decides in
-- that mode, and that does not hide the torso, is revealing too (EquipRace.TemplateKeepsBody, by TEMPLATE id:
-- its visual ids are Larian's and must not mark Larian's own armor).
-- `family` = the body family whose arrays the character wears (nil = none).
local function ItemIsRevealing(itemGuid, choice, family)
    if itemGuid == nil or itemGuid == "" then return false end
    local hit = false
    pcall(function()
        local e = Ext.Entity.Get(itemGuid)
        local t = e ~= nil and e.ServerItem ~= nil and e.ServerItem.Template or nil
        if t == nil then return end
        local tid = tostring(t.Id or ""):lower()
        if REVEALING_TORSO[tid] then hit = true; return end
        local pid = tostring(t.ParentTemplateId or ""):lower()
        if pid ~= "" and REVEALING_TORSO[pid] then hit = true; return end
        if t.Equipment ~= nil and t.Equipment.Visuals ~= nil then
            local arr = t.Equipment.Visuals[HUMAN_F_RACE]
            if arr ~= nil then
                local ids = {}
                for _, v in ipairs(arr) do
                    if REVEALING_TORSO[tostring(v):lower()] then hit = true; return end
                    ids[#ids + 1] = tostring(v)
                end
                if choice ~= nil and EquipRace.TemplateKeepsBody(choice, tid, ids, family) then hit = true; return end
            end
        end
    end)
    return hit
end

-- Does the currently-rendered torso garment OCCLUDE the body (=> strip is
-- correct)? Default TRUE (safe: strip) unless the ACTIVE-set torso item is a
-- known revealing garment. Only consulted when IsTorsoCovered(char) is true.
local function TorsoOccludesBody(char)
    local slot = (CurrentArmourSet(char) == "Vanity") and "VanityBody" or "Breast"
    local it
    pcall(function() it = Osi.GetEquippedItem(char, slot) end)
    if it == nil or it == "" then return true end
    -- v4.28: the item's array follows the CLOTHING choice that is applied (it can differ from the body choice,
    -- !cm_setclothed). During a pick the clothing half comes last and re-equips the item; that reconciles again.
    local choice, family = nil, nil
    pcall(function()
        local rec = EnsurePV().Bodies[char]
        family = rec.BodyFamilyId
        if rec.BodyFamilyId ~= nil then choice = rec.FamilyClothedChoice else choice = rec.ClothedChoice end
    end)
    return not ItemIsRevealing(it, choice, family)
end

-- Idempotent: brings the override in line with desire + torso coverage.
local function Reconcile(char, reason)
    local pv = EnsurePV()
    local rec = pv.Bodies[char]
    if rec == nil then return end
    local desired = rec.DesiredCcsv
    if desired == nil then
        if rec.AppliedCcsv then
            StripOurOverride(char); rec.AppliedCcsv = nil
            Log(("Reconcile(%s): desired vanilla -> stripped"):format(tostring(reason)))
        end
        return
    end
    -- v4.11: hide the body ONLY when the torso is covered by an OCCLUDING
    -- garment. A revealing vanity garment keeps the selected body so it matches
    -- the outfit's cut (see REVEALING_TORSO above). Ordinary armor is unchanged.
    if IsTorsoCovered(char) and TorsoOccludesBody(char) then
        if rec.AppliedCcsv then
            StripOurOverride(char); rec.AppliedCcsv = nil
            Log(("Reconcile(%s): torso covered by occluding armor -> stripped nude body"):format(tostring(reason)))
        end
    else
        if rec.AppliedCcsv ~= desired then
            ApplyCcsv(char, desired, rec.Choice or "custom")
            Log(("Reconcile(%s): torso bare or revealing garment -> applied %s"):format(tostring(reason), tostring(desired)))
        end
    end
end

-- v4.15: body of the forward-declared re-apply walk (needs StripOurOverride).
ReapplyBaseBodies = function(reason, only)
    local pv = EnsurePV()
    local n = 0
    for char, rec in pairs(pv.Bodies or {}) do
        local choice = rec.UnavailableFamilyChoice or rec.Choice
        -- v4.19 HOTFIX: vanilla is now a FORCED body too (true-vanilla VR), so
        -- recorded vanilla picks re-apply on load like sbbf/bcb. rec.Reverted
        -- (set by !cm_revert) means mod-off -> keep restore-original, skip.
        if (only == nil or only == char) and (choice == "sbbf" or choice == "bcb"
           or (choice == "vanilla" and rec.Reverted ~= true)) then
            local entity = GetEntity(char)
            if entity == nil then
                Log(("ReapplyBaseBodies: %s not instantiated yet (choice=%s) - will retry at the other load event")
                    :format(tostring(char), tostring(choice)))
            end
            if entity ~= nil then
                local vr
                local race, bt, bs
                pcall(function() race, bt, bs = Shared.ReadCharStats(entity) end)
                local familyId = BodyFamilyRegistry.ResolveOfficialFamily(race, bt, bs)
                if familyId ~= nil then
                    local profile, why = BodyFamilyRegistry.ResolveProfile(familyId, choice)
                    if profile ~= nil then
                        vr = profile.visual
                        rec.BodyFamilyId = familyId
                        SkinNoteFamilyTwin(familyId, choice, vr)
                        if rec.UnavailableFamilyChoice ~= nil then
                            rec.Choice = choice
                            rec.FamilyClothedChoice = choice
                            rec.UnavailableFamilyChoice = nil
                            rec.Reverted = nil
                            Log(("ReapplyBaseBodies: provider restored for %s; scheduling retained choice=%s")
                                :format(tostring(char), tostring(choice)))
                        end
                    else
                        local recovered = false
                        pcall(function()
                            recovered = BodyFamilyEquipRace.RecoverUnavailable(char, rec, choice, function()
                                if MECHANISM == "C" then
                                    local okBase = SetBaseBody(char, "vanilla", nil)
                                    if not okBase then error("base-body-restore-failed") end
                                end
                                StripOurOverride(char)
                            end)
                        end)
                        Warn(("ReapplyBaseBodies: %s choice=%s body-family profile unavailable (%s); safe recovery=%s")
                            :format(tostring(char), tostring(choice), tostring(why), tostring(recovered)))
                    end
                elseif choice == "vanilla" then
                    -- nil (non-HUM_F race / stale Content) = keep the v4.18
                    -- restore-original behavior for this char; no warn.
                    vr = ResolveVanillaBodyVr(entity)
                else
                    vr = ResolveBodyVr(choice, race, bt, bs, char)
                    if vr == nil then
                        Warn(("ReapplyBaseBodies: %s choice=%s has no resolvable body VR (race=%s) - base body left vanilla")
                            :format(tostring(char), tostring(choice), tostring(race)))
                    end
                end
                if vr ~= nil then
                    local ok = SetBaseBody(char, choice, vr)
                    if ok then
                        n = n + 1
                        if rec.DesiredCcsv ~= nil or rec.AppliedCcsv ~= nil then
                            StripOurOverride(char)
                            rec.DesiredCcsv, rec.AppliedCcsv = nil, nil
                            Log(("ReapplyBaseBodies: migrated %s off the legacy CCSV overlay")
                                :format(tostring(char)))
                        end
                    end
                end
            end
        end
    end
    if n > 0 then Log(("ReapplyBaseBodies(%s): %d character(s)"):format(tostring(reason), n)) end
end

local function ShouldRenderNakedBody(char)
    return not IsTorsoCovered(char) or not TorsoOccludesBody(char)
end

-- Apply only the resolved naked-body half. The full SetDesiredBody path remains
-- responsible for clothing and torso reconciliation. For policy refreshes,
-- use the caller's read-only visibility result to write an immediately visible
-- CCSV fallback or defer it until existing equip/unequip reconciliation next
-- exposes the naked body.
local function ApplyNakedBody(char, choice, rec, vr, ccsv, tattooHandled, bodyShouldRender)
    local okNude = false
    if MECHANISM == "C" and vr ~= nil then
        local okBase, baseResult = SetBaseBody(char, choice, vr)
        if okBase then
            rec.Choice = choice
            if rec.AppliedCcsv ~= nil or rec.DesiredCcsv ~= nil then
                StripOurOverride(char)
                rec.AppliedCcsv, rec.DesiredCcsv = nil, nil
            end
            if baseResult == "written" then return true, "base-written", tattooHandled end
            return true, "base-current", tattooHandled
        end
    end
    if not okNude and ccsv ~= nil and bodyShouldRender ~= nil then
        ccsv = SkinSwapCcsv(char, choice, ccsv)   -- v4.25 (1.4.4): elf / Shadowheart / elder-body CCSV
        rec.Choice = choice
        rec.DesiredCcsv = ccsv
        if not bodyShouldRender then
            return false, "deferred", tattooHandled
        end
        if ApplyCcsv(char, ccsv, choice) then
            return true, "ccsv-written", tattooHandled
        end
        return false, "ccsv-failed", tattooHandled
    end
    return false, tattooHandled and "unavailable" or "not-applied", tattooHandled
end

-- Re-apply the naked body of every recorded SBBF / BCB character after the tattoo setting
-- changed. HUM_F: the TattooPolicy pair. v4.26-dev2: Tiefling (body-family profile) and
-- Githyanki (registry body) too, when their body has a hide twin; only the naked body is
-- re-applied (no clothed-half call). Other races are not touched.
local function ReapplyTattooPolicy(reason)
    local pv = EnsurePV()
    local refreshed, deferred, current = 0, 0, 0
    local function tally(result, char, choice)
        if result == "base-written" or result == "ccsv-written" then
            refreshed = refreshed + 1
        elseif result == "deferred" then
            deferred = deferred + 1
        elseif result == "base-current" then
            current = current + 1
        elseif result == "ccsv-failed" then
            Warn(("ReapplyTattooPolicy: validated tattoo CCSV application failed for %s (choice=%s).")
                :format(tostring(char), tostring(choice)))
        elseif result == "unavailable" then
            Warn(("ReapplyTattooPolicy: validated tattoo pair unavailable for %s (choice=%s).")
                :format(tostring(char), tostring(choice)))
        end
    end
    for char, rec in pairs(pv.Bodies or {}) do
        local choice = rec.Choice
        if choice == "sbbf" or choice == "bcb" then
            local entity = GetEntity(char)
            if entity == nil then
                Log(("ReapplyTattooPolicy: %s unavailable (choice=%s); record retained for load reconciliation.")
                    :format(tostring(char), tostring(choice)))
            else
                local race, bt, bs
                pcall(function() race, bt, bs = Shared.ReadCharStats(entity) end)
                if TattooPolicy.IsHumF(race, bt, bs) then
                    local vr, ccsv, tattooHandled = ResolveBodyVr(choice, race, bt, bs, char)
                    local bodyShouldRender = ShouldRenderNakedBody(char)
                    local _, result = ApplyNakedBody(
                        char, choice, rec, vr, ccsv, tattooHandled, bodyShouldRender)
                    tally(result, char, choice)
                else
                    -- v4.26-dev2: not HUM_F. A body-family character (Tiefling) uses its profile; a
                    -- profile that cannot be resolved is skipped here (recovery belongs to the pick
                    -- and load paths), and so is a record waiting for its provider. Any other race
                    -- uses its registry body (Githyanki). Only a body with a hide twin is re-applied.
                    local vr, ccsv = nil, nil
                    local familyId = BodyFamilyRegistry.ResolveOfficialFamily(race, bt, bs)
                    if familyId ~= nil then
                        if rec.UnavailableFamilyChoice == nil then
                            local profile, why = BodyFamilyRegistry.ResolveProfile(familyId, choice)
                            if profile ~= nil then
                                vr, ccsv = profile.visual, profile.ccsv
                                SkinNoteFamilyTwin(familyId, choice, vr)
                            else
                                SkinNoteOnce("policy-profile|" .. tostring(familyId) .. "|" .. tostring(choice), false,
                                    ("ReapplyTattooPolicy: body-family profile %s / %s is unavailable (%s); the tattoo "
                                    .. "setting is not re-applied for it"):format(tostring(familyId), tostring(choice),
                                    tostring(why)))
                            end
                        end
                    else
                        vr, ccsv = ResolveBodyVr(choice, race, bt, bs, char)
                    end
                    if vr ~= nil and Skin.RaceHideOfVr(vr) ~= nil then
                        local _, result = ApplyNakedBody(
                            char, choice, rec, vr, ccsv, false, ShouldRenderNakedBody(char))
                        tally(result, char, choice)
                    end
                end
            end
        end
    end
    Log(("ReapplyTattooPolicy(%s): refreshed=%d deferred=%d current=%d."):format(
        tostring(reason), refreshed, deferred, current))
    return refreshed, deferred
end

local function SetBodyTattooPolicy(policy, source)
    if policy ~= "match" and policy ~= "hide" then
        Warn(("Body tattoo policy rejected: invalid enum '%s' from %s."):format(
            tostring(policy), tostring(source)))
        return false
    end
    local pv = EnsurePV()
    local old = pv.BodyTattooPolicy
    if old == policy then
        Log(("Body tattoo policy unchanged at '%s' (%s); no reapply."):format(
            tostring(policy), tostring(source)))
        return false
    end
    PersistentVars.BodyTattooPolicy = policy
    Log(("Body tattoo policy: '%s' -> '%s' (%s)."):format(
        tostring(old), tostring(policy), tostring(source)))
    ReapplyTattooPolicy(source)
    pcall(FlushSkinNotices)   -- v4.26-dev2: a Githyanki went onto a hide body
    return true
end

-- SetDesiredBody(char, choice): record the player's pick (what to show when
-- nude) then Reconcile so it only renders if the torso is bare. This is the
-- clothing-aware path used by !cm_setbody.
-- v4: ALSO drives the clothed half (EquipmentRace flip) so one command sets
-- the whole character. The two halves stay mutually exclusive via Reconcile
-- (nude CCSV only when torso bare; ER only affects worn gear).
local function SetDesiredBodyInner(char, choice)
    local pv = EnsurePV()
    pv.Bodies[char] = pv.Bodies[char] or { Choice = "vanilla" }
    local rec = pv.Bodies[char]
    local entity = GetEntity(char)
    local race, bt, bs
    pcall(function() race, bt, bs = Shared.ReadCharStats(entity) end)
    local familyId = BodyFamilyRegistry.ResolveOfficialFamily(race, bt, bs)
    if familyId ~= nil then
        local profile, why = BodyFamilyRegistry.ResolveProfile(familyId, choice)
        if profile == nil then
            local currentEquipRace = BodyFamilyEquipRace.ReadEquipRace(char)
            local managed = rec.BodyFamilyId ~= nil
                or BodyFamilyRegistry.IsMintedEquipmentRace(currentEquipRace)
            local recovered = false
            if managed then
                pcall(function()
                    recovered = BodyFamilyEquipRace.RecoverUnavailable(char, rec, choice, function()
                        if MECHANISM == "C" then
                            local okBase = SetBaseBody(char, "vanilla", nil)
                            if not okBase then error("base-body-restore-failed") end
                        end
                        StripOurOverride(char)
                    end)
                end)
            else
                rec.UnavailableFamilyChoice = choice
            end
            Warn(("SetDesiredBody: ordinary Tiefling BT1 profile unavailable for %s (%s); managed=%s recovery=%s")
                :format(tostring(choice), tostring(why), tostring(managed), tostring(recovered)))
            return false
        end
        rec.UnavailableFamilyChoice = nil
        rec.Reverted = nil
        rec.BodyFamilyId = familyId
        SkinNoteFamilyTwin(familyId, choice, profile.visual)
        local okNude = ApplyNakedBody(char, choice, rec, profile.visual, profile.ccsv, false,
            ShouldRenderNakedBody(char))
        local okClothed = false
        pcall(function() okClothed = BodyFamilyEquipRace.SetClothed(char, choice, rec) == true end)
        if okClothed and not okNude then rec.Choice = choice end
        return okNude or okClothed
    end
    if choice == "vanilla" then
        pv.Bodies[char].Choice = "vanilla"
        pv.Bodies[char].DesiredCcsv = nil
        pv.Bodies[char].Reverted = nil  -- v4.19: an explicit pick, not a revert
        -- v4.19 HOTFIX: FORCE the true vanilla body (minted VR) instead of the
        -- v4.15 restore-original, which on body-replacer installs is not
        -- vanilla-shaped. Unmapped race / unresolvable bank / failed write all
        -- fall back to the v4.18 restore-original (no-op if never written).
        if MECHANISM == "C" then
            local forced = false
            local ventity = GetEntity(char)
            if ventity ~= nil then
                local vvr = ResolveVanillaBodyVr(ventity)
                if vvr ~= nil then
                    local okBase = SetBaseBody(char, "vanilla", vvr)
                    forced = (okBase == true)
                end
            end
            if not forced then
                pcall(function() SetBaseBody(char, "vanilla", nil) end)
            end
        end
        Reconcile(char, "setbody-vanilla")
        pcall(function() EquipRace.SetClothed(char, "vanilla", pv.Bodies[char]) end)
        return true
    end
    -- The two halves are INDEPENDENT: a missing nude CCSV mapping must not
    -- block the clothed flip (bug found in-game 2026-07-04: Shadowheart's
    -- unmapped race key aborted before SetClothed ever ran).
    local okNude, okClothed = false, false
    local vr, ccsv, tattooHandled = ResolveBodyVr(choice, race, bt, bs, char)
    local mapKey
    if ccsv == nil and not tattooHandled then ccsv, mapKey = Shared.ResolveCcsv(choice, race, bt, bs) end
    -- v4.15 PRIMARY: re-point the base body (Outcome C). On success the CCSV
    -- overlay is retired for this character (single-body render).
    okNude = ApplyNakedBody(char, choice, rec, vr, ccsv, tattooHandled, nil)
    -- FALLBACK (mechanism off / no CV / write rejected / unmapped): the proven
    -- v4.13 CCSV overlay path, unchanged.
    if not okNude then
        if ccsv == nil then
            if tattooHandled then
                Warn(("SetDesiredBody: validated tattoo pair unavailable; nude half skipped "
                    .. "(choice=%s race=%s bt=%s bs=%s); attempting clothed half."):format(
                    tostring(choice), tostring(race), tostring(bt), tostring(bs)))
            else
                Warn(("SetDesiredBody: no CCSV mapped for key '%s' (race=%s bt=%s bs=%s) - "
                    .. "nude half SKIPPED; attempting clothed half."):format(
                    tostring(mapKey), tostring(race), tostring(bt), tostring(bs)))
            end
        else
            ccsv = SkinSwapCcsv(char, choice, ccsv)   -- v4.25 (1.4.4): elf / Shadowheart / elder-body CCSV
            rec.Choice = choice
            rec.DesiredCcsv = ccsv
            Reconcile(char, "setbody")
            okNude = true
        end
    end
    -- Clothed half: flip EquipmentRace if this choice has minted clothed assets
    -- (sbbf only in v1).
    if EquipRace.MINTED[choice] ~= nil then
        local okC
        pcall(function() okC = EquipRace.SetClothed(char, choice, rec) end)
        okClothed = (okC == true)
    else
        Log(("SetDesiredBody: '%s' has no clothed (EquipmentRace) assets yet; nude half only."):format(tostring(choice)))
    end
    if okClothed and not okNude then rec.Choice = choice end  -- record intent
    return okNude or okClothed
end

-- ===========================================================================
-- v4.29 (1.4.7) EVE BODY (Nexus mod "EveBody", its Gith and its Half-Orc sibling). Eve Body has a toggle per character; it changes
-- her EquipmentRace and points her template at a copy of her CharacterVisual. With this mod in control of the
-- character it cannot place its race (it only replaces game races), but it still puts the CharacterVisual back to the
-- game's at level start and when she joins the party, so our body has to follow. (The siblings of 2026-12-19 / 20 do
-- not move it; Eve Body 8's script is written for all three.) Everything below does nothing without an Eve module.
-- ===========================================================================
-- Is this mod in control of the character: a body picked, not reverted, and one of our EquipmentRaces on?
-- (Same test as ReapplyBaseBodies: a Revert sets Choice to vanilla; an SBBF / BCB pick after it leaves rec.Reverted true.)
local function IsOurs(char, rec)
    if rec == nil or not Shared.IsValidBodyChoice(rec.Choice) then return false end
    if rec.Choice == "vanilla" and rec.Reverted == true then return false end
    local cur = tostring(EquipRace.ReadEquipRace(char)):lower()
    if BodyFamilyRegistry.IsMintedEquipmentRace(cur) then return true end
    for _, g in pairs(EquipRace.MINTED) do if cur == g then return true end end
    return false
end

-- Queue the "both are on" notice for a character we control. sawRace = the pick found that mod's race on her.
local function NoteBothOn(char, sawRace)
    if not IsOurs(char, EnsurePV().Bodies[char]) then return end
    local on = sawRace
    for _, id in ipairs(Foreign.STATUSES) do
        pcall(function() on = on or Osi.HasActiveStatus(char, id) == 1 end)
    end
    if not on then return end
    local name
    pcall(function() name = Osi.ResolveTranslatedString(Osi.GetDisplayName(char)) end)
    if name == "" then name = nil end
    QueueNotice("evebody_both_on", char, name)
end

-- Put our body on the CharacterVisual a character has now, when that is no longer the one it was written to.
-- only = a character guid, or nil for every recorded character.
local function FollowCv(reason, only)
    for char, rec in pairs(EnsurePV().Bodies) do
        if (only == nil or only == char) and rec.CvGuid ~= nil and IsOurs(char, rec) then
            local cv = GetCharCV(char)
            if cv ~= nil and cv ~= rec.CvGuid then ReapplyBaseBodies(reason, char) end
        end
    end
end

-- v4.26-dev2: the pick itself is SetDesiredBodyInner. This wrapper marks the client notices
-- the pick queues (a Githyanki hide body) as meant for the picked character's client, and
-- sends them when the pick is done.
local function SetDesiredBody(char, choice)
    SkinNotice.scope = "char"
    local eve = EveModuleActive()   -- v4.29
    local sawRace = eve and Foreign.RaceRow(EquipRace.ReadEquipRace(char)) ~= nil
    local ok, result = pcall(SetDesiredBodyInner, char, choice)
    if eve then
        local okN, errN = pcall(NoteBothOn, char, sawRace)
        if not okN then SkinNoteOnce("bothon|" .. tostring(errN), true, "SetDesiredBody: NoteBothOn failed: " .. tostring(errN)) end
    end
    SkinNotice.scope = "all"
    pcall(FlushSkinNotices)
    if not ok then error(result, 0) end
    return result
end

-- ---------------------------------------------------------------------------
-- ApplyBody(char, choice): map choice (sbbf|bcb|vanilla) -> CCSV via Shared and
-- apply it. "vanilla"/unmapped -> revert. Needs CCSV_MAP populated (and, for our
-- own bodies, the ClothMorphRuntime VisualBank pak loaded so the CCSV resolves).
-- ---------------------------------------------------------------------------
local function ApplyBody(char, choice)
    -- DEBUG-only nude-CCSV helper (exposed as MOD.ApplyBody); NOT wired to any
    -- command/MCM/net path. Its "vanilla"=full-revert semantic is intentional here
    -- and is DISTINCT from the mainline body pick (SetDesiredBody -> minted-vanilla
    -- flip that overrides BCB, 2026-07-15). Do not re-wire user paths to this.
    if char == nil then Warn("ApplyBody: no character"); return false end
    if choice == "vanilla" then return RevertChar(char) end

    local entity = GetEntity(char)
    local race, bt, bs
    pcall(function() race, bt, bs = Shared.ReadCharStats(entity) end)
    local ccsv, mapKey = Shared.ResolveCcsv(choice, race, bt, bs)
    if ccsv == nil then
        Warn(("ApplyBody: no CCSV mapped for key '%s' (race=%s bt=%s bs=%s). "
            .. "Populate CCSV_MAP / load ClothMorphRuntime."):format(
            tostring(mapKey), tostring(race), tostring(bt), tostring(bs)))
        return false
    end
    return ApplyCcsv(char, ccsv, choice)
end

-- ===========================================================================
-- STATUS / DIAGNOSTICS
-- ===========================================================================
local function DumpStatus(char)
    local pv = EnsurePV()
    if char == nil then Log("Status: no host character."); return end
    local entity = GetEntity(char)
    local race, bt, bs, storedBs
    pcall(function() race, bt, bs, storedBs = Shared.ReadCharStats(entity) end)
    local rec = pv.Bodies[char] or {}
    local cca = GetCCA(entity)
    local vis = ReadVisuals(cca)
    Log("---- cm_status ----")
    Log("  Character : " .. tostring(char))
    Log("  Race      : " .. tostring(race))
    Log("  BodyType  : " .. tostring(bt) .. "  BodyShape: " .. tostring(bs)
        .. (storedBs ~= nil and ("  (the save holds " .. tostring(storedBs) .. "; the origin's shape is used)") or ""))
    Log("  Choice    : " .. tostring(rec.Choice or "vanilla"))
    Log("  OurCcsv   : " .. tostring(rec.AppliedCcsv or "(none)"))
    Log("  Desired   : " .. tostring(rec.DesiredCcsv or "(vanilla)"))
    Log("  Clothed   : " .. tostring(rec.ClothedChoice or "vanilla"))
    -- v4.23: test aid (final review A-m7): show the revert / recovery flags.
    Log("  Reverted  : " .. tostring(rec.Reverted == true) .. "  NeedsRecovery: " .. tostring(rec.NeedsRecovery == true))
    if MECHANISM == "C" then
        local cv = GetCharCV(char)
        Log("  BaseCV    : " .. tostring(cv or "(none)"))
        if cv ~= nil then
            -- v4.27 (1.4.6): a recorded original that is not loaded is kept in the save; show that and
            -- the original used meanwhile. (Not for a record of another CharacterVisual: the next body
            -- change takes that one again.)
            local origNote = ""
            if rec.OrigBodySetVisual ~= nil and (rec.CvGuid == nil or rec.CvGuid == cv)
                and RecNotLoaded(char, cv, rec.OrigBodySetVisual) then
                local using = PeekOriginal(char, cv, ReadBaseBody(cv))
                origNote = " (not loaded; kept; using "
                    .. tostring(using or "none, Revert falls back to the body the game gives this character") .. ")"
            end
            Log("  BaseBody  : " .. tostring(ReadBaseBody(cv) or "?")
                .. "  (orig " .. tostring(rec.OrigBodySetVisual or "unrecorded") .. origNote .. ")")
            -- v4.24: this CV's ledger record (what Restore would put back on a save load).
            local lr = LEDGER[cv]
            Log("  Ledger    : " .. (lr and ("wrote " .. tostring(lr.new) .. " over " .. tostring(lr.orig)
                .. (lr.f and " (from file)" or "")) or "(no record)") .. "  [" .. LedgerStatus .. "]")
            -- v4.25 (1.4.4): which skin the body picks use for this character.
            local live = ReadBaseBody(cv)
            local fam, how = SkinFamily(cv, live, PeekOriginal(char, cv, live))
            -- v4.26-dev2: a Tiefling, a Githyanki or another non-HUM_F body is not a human-skinned body
            local skinText = fam and (fam .. " skin clones") or "human-skinned bodies (unchanged)"
            if fam == nil and not TattooPolicy.IsHumF(race, bt, bs) then
                skinText = "this race's own bodies (no skin-family clones)"
            end
            Log("  Skin      : " .. skinText .. "  [" .. tostring(how) .. "]")
            -- v4.26-dev / dev2: what the tattoo setting selects for this character on SBBF / BCB,
            -- and which skin the Vanilla shape gets.
            local hidePol = SkinPolicyHide()
            local orig0 = PeekOriginal(char, cv, live)
            local rfam = nil
            if fam == nil then rfam = SkinReplacedFamily(cv, live, orig0) end
            local envInstalled = "none"
            pcall(function()
                envInstalled = TattooPolicy.DetectEnvironment(function(uuid) return Ext.Mod.GetMod(uuid) end)
            end)
            local kavtChar = false
            if envInstalled ~= "none" then kavtChar = SkinReplacedByKavt(cv, live, orig0) == true end
            local kavtVanilla = "KAVT's body skin on the vanilla mesh (" .. envInstalled .. ", body "
                .. tostring(TattooPolicy.VANILLA_KAVT and TattooPolicy.VANILLA_KAVT[envInstalled]) .. ")"
            local rh = SkinRaceHideFor(race, bt, bs)
            local sel, van
            if fam ~= nil then
                sel = hidePol and (fam .. " hide body (own skin, tattoo layer off)") or ("plain " .. fam .. " clone")
                van = fam .. " vanilla clone (own skin)"
            elseif rfam ~= nil then
                sel = hidePol and (rfam .. " hide body (game " .. rfam .. " skin, tattoo layer off); Match Vanilla "
                    .. "and the Vanilla shape use KAVT's body skin")
                    or ("KAVT-skin tattoo bodies (" .. envInstalled .. "); Hide would give the " .. rfam .. " hide body")
                van = kavtVanilla
            elseif rh ~= nil then
                local label = rh.race == "githyanki" and "Githyanki" or "Tiefling"
                if hidePol then
                    sel = label .. " hide body (base-game skin, tattoo layer off"
                        .. (rh.race == "githyanki" and "; her natural body markings are hidden too)" or ")")
                else
                    sel = "plain " .. label .. " body (base-game skin)"
                end
                van = label .. " vanilla body (base-game skin; the tattoo setting does not change it)"
                -- 1.4.5 RC3: a Tiefling on a KAVT visual (KAVT installed, its body loads) reads KAVT's
                -- tattoo sheet (not under Hide); the same rule as SkinRaceKavtBody.
                if rh.race == "tiefling" and envInstalled ~= "none" and SkinReplacerBodyLoaded(cv) ~= nil then
                    if not hidePol then sel = "plain Tiefling body (base-game skin) with KAVT's tattoo sheet" end
                    van = "Tiefling vanilla body (base-game skin, KAVT's tattoo sheet; the tattoo setting does "
                        .. "not change it)"
                end
            elseif not TattooPolicy.IsHumF(race, bt, bs) then
                sel = "no change (this race or body type has no tattoo bodies in this mod)"
                van = "no change by the tattoo setting"
            elseif kavtChar then
                sel = hidePol and "base-game skin hide body (tattoo layer off; KAVT's body skin is not used)"
                    or ("KAVT-skin tattoo bodies (" .. envInstalled .. ")")
                van = kavtVanilla
            else
                sel = hidePol and "base-game skin hide body (tattoo layer off)" or "base-game skin tattoo bodies"
                if envInstalled ~= "none" then
                    sel = sel .. "; KAVT (" .. envInstalled .. ") does not give this character its body"
                end
                van = "base-game skin vanilla body"
            end
            Log("  Tattoos   : policy " .. (hidePol and "hide" or "match") .. " on SBBF/BCB -> " .. sel)
            Log("  Vanilla   : " .. van)
        end
    end
    Log("  Visuals (" .. tostring(#vis) .. "):")
    for i, g in ipairs(vis) do Log("    " .. i .. "  " .. tostring(g)) end
    Log("-------------------")
end

-- CCSV chain check (StaticData CCSV -> Ext.Resource Visual mesh).
local function CheckBody(char, ccsvArg)
    if char == nil then Log("cm_checkbody: no host character."); return end
    local pv = EnsurePV()
    local rec = pv.Bodies[char] or {}
    local ccsv = ccsvArg or rec.AppliedCcsv or "c0ffeeb0-d100-4b0d-9e57-5bbf00000001"
    Log("---- cm_checkbody ----  CCSV: " .. tostring(ccsv))
    local obj
    pcall(function() obj = Ext.StaticData.Get(ccsv, "CharacterCreationSharedVisual") end)
    if obj == nil then
        Warn("  CCSV did NOT resolve (StaticData). Engine has no such shared-visual.")
    else
        local vr
        pcall(function() vr = obj.VisualResource end)
        Log("  CCSV ok; wrapped VisualResource: " .. tostring(vr))
        if vr and tostring(vr) ~= "" then
            local mesh
            pcall(function() mesh = Ext.Resource.Get(tostring(vr), "Visual") end)
            if mesh == nil then
                Warn("  Visual mesh NOT registered -> body will not render. "
                    .. "(Need the VisualBank that defines this resource.)")
            else
                local sf
                pcall(function() sf = mesh.SourceFile end)
                Log("  Visual mesh ok; SourceFile: " .. tostring(sf))
            end
        end
    end
    Log("----------------------")
end

-- Find which component holds a GUID (discovery; see Shared.FindOverride).
local function FindOverride(char, search)
    local e = GetEntity(char)
    Log(("---- cm_findoverride char=%s search=%s ----"):format(tostring(char), tostring(search)))
    Shared.FindOverride(e, search, function(m) Log(m) end)
    Log("----------------------------------------")
end

-- ===========================================================================
-- CONSOLE COMMANDS (invoke with leading "!", e.g. !cm_status). Mirrored in
-- BootstrapClient.lua so they work from either console context.
-- ===========================================================================
local function Cmd_SetBody(_cmd, choice, charArg)
    choice = choice and tostring(choice):lower() or nil
    if not Shared.IsValidBodyChoice(choice) then
        Warn("!cm_setbody usage: !cm_setbody <vanilla|sbbf|bcb> [charGuid]"); return
    end
    local char = ResolveCommandChar(charArg); if not char then Warn("no character target"); return end
    local ok = SetDesiredBody(char, choice)
    DumpStatus(char)
    return ok
end

-- Server->client "applied" feedback (v4.13). Forward-declared here; ASSIGNED
-- after the net Channel is created (it needs Channel:Broadcast). Called by the
-- hotkey/net paths to sync the MCM radio on the controlling client.
local NotifyApplied

-- !cm_cyclebody [charGuid]  -- cycle vanilla->sbbf->bcb on the target (v4.13).
-- Lean path (no verbose DumpStatus, review m1); the client prints one cm_applied
-- line. Reads the current choice from the PV record (rec.Choice).
local function Cmd_CycleBody(_cmd, charArg)
    local char = ResolveCommandChar(charArg); if not char then Warn("no character target"); return end
    local pv = EnsurePV()
    local cur = (pv.Bodies[char] or {}).Choice or "vanilla"
    local nxt = Shared.NextBodyChoice(cur)
    Log(("CycleBody: %s '%s' -> '%s'"):format(tostring(char), tostring(cur), tostring(nxt)))
    local ok = SetDesiredBody(char, nxt)
    if NotifyApplied then NotifyApplied(char, nxt, ok ~= false) end
end

-- !cm_applyccsv <ccsvGuid>  -- apply ANY CCSV by GUID (testing w/ vanilla CCSVs)
local function Cmd_ApplyCcsv(_cmd, ccsv, charArg)
    if not ccsv or ccsv == "" then Warn("!cm_applyccsv <ccsvGuid>"); return end
    local char = ResolveCommandChar(charArg); if not char then Warn("no character target"); return end
    ApplyCcsv(char, tostring(ccsv), "custom"); DumpStatus(char)
end

-- !cm_revert  -- strip our override, back to original body
local function Cmd_Revert(_cmd, charArg)
    local char = ResolveCommandChar(charArg); if not char then Warn("no character target"); return end
    local _, d = RevertChar(char)
    -- v4.22: sync the MCM radio to Vanilla (rec.Choice is "vanilla" now); v4.23:
    -- NotifyApplied marks "vanilla" in the radio dedupe so the radio echo cannot
    -- undo the revert. No button feedback on the console path.
    if NotifyApplied then NotifyApplied(char, "reverted", d ~= nil and d.baseOk and d.clothedOk) end
    DumpStatus(char)
end

-- v4.22: the MCM Revert button's server side, answered through the channel's
-- request handler (reply = { ok, level, note }). Guards first (plan review B1):
-- a character the mod has no record for is left untouched, and an already
-- reverted one is not re-reverted (that would re-equip every item).
local function McmRevert(data, user)
    local char = ResolveNetTarget(data, user)
    if char == nil then
        return { ok = false, level = "warning", note = "Could not resolve your character (see the SE log)." }
    end
    local pv = EnsurePV()
    local rec = pv.Bodies[char]
    if rec == nil then
        Log(("McmRevert: %s has no record - nothing to revert."):format(tostring(char)))
        return { ok = false, level = "info", note = "This mod has not changed this character; nothing to revert." }
    end
    -- diff review S2: !cm_setclothed leaves Reverted=true with a minted
    -- ClothedChoice, and a pending UnavailableFamilyChoice is re-applied on load;
    -- neither counts as already reverted.
    if rec.Reverted == true and (rec.Choice or "vanilla") == "vanilla" and rec.DesiredCcsv == nil
        and rec.AppliedCcsv == nil and rec.BodyFamilyId == nil and rec.NeedsRecovery ~= true
        and (rec.ClothedChoice == nil or rec.ClothedChoice == "off")
        and rec.UnavailableFamilyChoice == nil and rec.FamilyClothedChoice == nil then
        Log(("McmRevert: %s is already reverted."):format(tostring(char)))
        if NotifyApplied then NotifyApplied(char, "reverted", true) end
        return { ok = true, level = "info", note = "Already reverted to the original body." }
    end
    local _, d = RevertChar(char)
    d = d or {}
    local ok = (d.baseOk == true and d.clothedOk == true)
    if NotifyApplied then NotifyApplied(char, "reverted", ok) end
    pcall(function() DumpStatus(char) end)
    if ok then
        return { ok = true, level = "success", note = "Reverted to the original body." }
    end
    if d.baseOk ~= true then
        return { ok = false, level = "warning",
                 note = "Reverted, but the body could not be restored (" .. tostring(d.baseWhy) .. "). See the SE log." }
    end
    return { ok = false, level = "warning",
             note = "Body reverted, but the clothing could not be restored. See the SE log." }
end

-- v4.24: !cm_resetorig [charGuid|selected] -- forget the recorded original body
-- of a character (no body change). The next body change records it again: from
-- the ledger if this game session already changed that CharacterVisual, else
-- from the body shown then. For a WRONG record (e.g. another save's leaked body
-- or another mod's swapped body): run this (or !cm_revert), SAVE the game, quit
-- to desktop, start the game, load that save, then pick the body again.
-- v4.25 (review M1): the clearing lives in the save's PersistentVars, so without
-- the save it is lost; and within the same game session the ledger hands the
-- same original back at the next body change (logged below).
-- Never creates a record for a character the mod does not manage.
local function Cmd_ResetOrig(_cmd, charArg)
    if charArg ~= nil and tostring(charArg):lower() == "selected" then charArg = nil end
    local char = ResolveCommandChar(charArg); if not char then Warn("no character target"); return end
    local pv = EnsurePV()
    local rec = pv.Bodies[char]
    local cv = GetCharCV(char)
    local live = cv and ReadBaseBody(cv) or nil
    if rec == nil or (rec.OrigBodySetVisual == nil and rec.CvGuid == nil) then
        Log(("ResetOrig: %s has no recorded original body; nothing to clear (live body %s)")
            :format(tostring(char), tostring(live)))
    else
        local lr = (cv and live) and UsableLedgerRec(cv, live) or nil
        Log(("ResetOrig: %s recorded original %s (cv %s) cleared; live body %s; the next body change "
            .. "records it again from %s"):format(tostring(char), tostring(rec.OrigBodySetVisual),
            tostring(rec.CvGuid), tostring(live),
            lr and ("this session's ledger (" .. tostring(lr.orig) .. ")") or "the body shown then"))
        -- v4.25 (review M1): the ledger would hand the SAME (possibly wrong) original back.
        if lr ~= nil and rec.OrigBodySetVisual ~= nil and Ledger.Guid(lr.orig) == Ledger.Guid(rec.OrigBodySetVisual) then
            Log(("ResetOrig: %s: in this game session the next body change takes the same original %s "
                .. "again from the ledger. If that original is wrong, take it from the character's own body "
                .. "instead: save the game, quit to desktop, start the game, load that save, then pick the body again.")
                :format(tostring(char), tostring(lr.orig)))
        end
        NoteStaleCleared("ResetOrig", char, rec.OrigBodySetVisual)   -- v4.27 (1.4.6)
        rec.OrigBodySetVisual, rec.CvGuid = nil, nil
        SaveLedger()
    end
    DumpStatus(char)
end

local function Cmd_Status(_cmd, charArg)    DumpStatus(ResolveCommandChar(charArg)) end
local function Cmd_CheckBody(_cmd, a, charArg) CheckBody(ResolveCommandChar(charArg), a) end
local function Cmd_FindOverride(_cmd, a, b)
    local char, search
    if b ~= nil and b ~= "" then char, search = a, b else char, search = GetHostChar(), a end
    if not char or char == "" then Warn("!cm_findoverride [charGuid] <searchGuid>"); return end
    FindOverride(char, search)
end

-- !cm_slotcheck  -- diagnostic: print which item occupies each equipment slot,
-- so we can confirm the torso slot string the toggle keys on ("Breast").
local function Cmd_SlotCheck(_cmd, charArg)
    local char = ResolveCommandChar(charArg); if not char then Warn("no character target"); return end
    Log("---- cm_slotcheck ----  char: " .. tostring(char))
    for _, slot in ipairs({ "Breast", "VanityBody", "Cloak", "Helmet",
                            "Gloves", "Boots", "Underwear", "Amulet" }) do
        local it
        pcall(function() it = Osi.GetEquippedItem(char, slot) end)
        Log(("  %-12s = %s"):format(slot, tostring(it)))
    end
    Log(("  ArmourSet      = %s"):format(CurrentArmourSet(char)))
    Log(("  IsTorsoCovered = %s"):format(tostring(IsTorsoCovered(char))))
    Log("----------------------")
end

-- !cm_reconcile  -- manually re-run the clothed/nude toggle for the host.
local function Cmd_Reconcile(_cmd, charArg)
    local char = ResolveCommandChar(charArg); if not char then Warn("no character target"); return end
    Reconcile(char, "manual"); DumpStatus(char)
end

-- ---------------------------------------------------------------------------
-- EquipmentRace clothed-half commands (v4). !cm_setclothed flips ONLY the
-- clothed half (testing granularity); production path is !cm_setbody.
-- ---------------------------------------------------------------------------
local function Cmd_SetClothed(_cmd, choice, charArg)
    choice = choice and tostring(choice):lower() or nil
    if choice ~= "vanilla" and EquipRace.MINTED[choice] == nil then
        Warn("!cm_setclothed usage: !cm_setclothed <vanilla|sbbf> [charGuid]"); return
    end
    local char = ResolveCommandChar(charArg); if not char then Warn("no character target"); return end
    local pv = EnsurePV()
    -- v4.19: default record carries Reverted=true so a clothed-only pick never
    -- makes the char eligible for the forced true-vanilla BODY at load.
    pv.Bodies[char] = pv.Bodies[char] or { Choice = "vanilla", Reverted = true }
    EquipRace.SetClothed(char, choice, pv.Bodies[char])
    EquipRace.DumpStatus(char, pv.Bodies[char])
end

-- !cm_erpass [force]  -- run the blanket shared-mesh injection pass manually.
local function Cmd_ErPass(_cmd, forceArg)
    EquipRace.RunBlanketPass("sbbf", forceArg == "force")
end

-- !cm_erstatus  -- clothed-half diagnostics for the host.
local function Cmd_ErStatus(_cmd, charArg)
    local char = ResolveCommandChar(charArg); if not char then Warn("no character target"); return end
    local pv = EnsurePV()
    EquipRace.DumpStatus(char, pv.Bodies[char])
end

-- !cm_refresh  -- unequip/re-equip the host's visual slots (force re-render).
local function Cmd_Refresh(_cmd, charArg)
    local char = ResolveCommandChar(charArg); if not char then Warn("no character target"); return end
    EquipRace.RefreshEquipment(char)
end

-- !cm_seterace <equipmentRaceGuid>  -- MANUAL RECOVERY. Write an EquipmentRace
-- onto the selected character, record it as the original, mark clothed=vanilla,
-- and refresh. Use to un-stick a character whose original ER was lost, or to
-- verify a candidate original before trusting it. (Tav: ad21d837-...; SH: 76217761-...)
local function Cmd_SetERace(_cmd, guid, charArg)
    if not guid or guid == "" then Warn("!cm_seterace <equipmentRaceGuid> [charGuid]"); return end
    local char = ResolveCommandChar(charArg); if not char then Warn("no character target"); return end
    local pv = EnsurePV()
    -- v4.19: default record carries Reverted=true (recovery command, not a body pick).
    pv.Bodies[char] = pv.Bodies[char] or { Choice = "vanilla", Reverted = true }
    EquipRace.ForceSetEquipRace(char, tostring(guid), pv.Bodies[char])
    EquipRace.DumpStatus(char, pv.Bodies[char])
end

-- !cm_optout [off]  -- exclude the host's equipped torso item from vanilla-VR
-- remapping (hybrid modded outfits keep their authored look on flipped bodies).
-- "!cm_optout" turns it ON for the equipped torso item; "!cm_optout off" undoes.
local function Cmd_Optout(_cmd, arg, charArg)
    local on = (arg ~= "off")
    local char = ResolveCommandChar(charArg); if not char then Warn("no character target"); return end
    local item
    for _, slot in ipairs(TORSO_SLOTS) do
        pcall(function()
            local it = Osi.GetEquippedItem(char, slot)
            if item == nil and it ~= nil and it ~= "" then item = it end
        end)
    end
    if item == nil then
        Warn("!cm_optout: nothing equipped in a torso slot - equip the item first, then run !cm_optout")
        return
    end
    local id = EquipRace.SetOptout(item, on)
    if id ~= nil then
        local pv = EnsurePV()
        pv.OptoutTemplates[id:lower()] = (on and true) or nil
        Log(("cm_optout: item %s template %s optout=%s (persisted)"):format(tostring(item), id, tostring(on)))
        EquipRace.RefreshEquipment(char)
    end
end

local function ExpectedEquipRace(char, choice)
    choice = choice and tostring(choice):lower() or nil
    if choice == nil or choice == "" then return nil end
    if EquipRace.MINTED[choice] ~= nil then return EquipRace.MINTED[choice] end
    if choice == "off" then  -- 2026-07-15: "off" = restore-original expectation; "vanilla" is now minted (handled above)
        local rec = EnsurePV().Bodies[char] or {}
        return rec.OrigEquipRace
    end
    return Targeting.NormGuid(choice) or choice
end

local function RunSharedProbe(charA, expectedA, charB, expectedB)
    charA, charB = Targeting.NormGuid(charA), Targeting.NormGuid(charB)
    if charA == nil or charB == nil then
        Warn("!cm_sharedprobe <charA> <expectedA> <charB> <expectedB>")
        return
    end
    local snapA = SharedTemplateProbe.ReadSnapshot(charA, { getEntity = GetEntity })
    local snapB = SharedTemplateProbe.ReadSnapshot(charB, { getEntity = GetEntity })
    local report = SharedTemplateProbe.CompareSnapshots({
        a = snapA,
        b = snapB,
        expectedA = ExpectedEquipRace(charA, expectedA),
        expectedB = ExpectedEquipRace(charB, expectedB),
    })
    Log("---- cm_sharedprobe ----")
    Log("  expectedA : " .. tostring(report.expectedA or expectedA))
    Log("  expectedB : " .. tostring(report.expectedB or expectedB))
    Log("  " .. SharedTemplateProbe.FormatReport(report))
    if report.sameTemplate and report.equipmentRaceLeak then
        Warn("cm_sharedprobe: FAIL - shared-template characters collapsed to the same EquipmentRace state.")
    elseif report.sameTemplate then
        Log("cm_sharedprobe: PASS - shared-template characters kept distinct EquipmentRace states.")
    else
        Warn("cm_sharedprobe: characters do not report the same template; this is not the shared-template isolation case.")
    end
    Log("------------------------")
end

-- !cm_sharedprobe <charA> <expectedA> <charB> <expectedB>
-- expected values can be vanilla, sbbf, bcb, or an EquipmentRace GUID.
local function Cmd_SharedProbe(_cmd, charA, expectedA, charB, expectedB)
    if not charA or not expectedA or not charB or not expectedB then
        Warn("!cm_sharedprobe <charA> <expectedA> <charB> <expectedB>")
        return
    end
    RunSharedProbe(charA, expectedA, charB, expectedB)
end

-- !cm_sharedapply <charA> <choiceA> <charB> <choiceB>
-- Applies two choices, then runs the shared-template isolation report.
local function Cmd_SharedApply(_cmd, charA, choiceA, charB, choiceB)
    charA, charB = Targeting.NormGuid(charA), Targeting.NormGuid(charB)
    choiceA = choiceA and tostring(choiceA):lower() or nil
    choiceB = choiceB and tostring(choiceB):lower() or nil
    if charA == nil or charB == nil or not Shared.IsValidBodyChoice(choiceA) or not Shared.IsValidBodyChoice(choiceB) then
        Warn("!cm_sharedapply <charA> <vanilla|sbbf|bcb> <charB> <vanilla|sbbf|bcb>")
        return
    end
    SetDesiredBody(charA, choiceA)
    SetDesiredBody(charB, choiceB)
    RunSharedProbe(charA, choiceA, charB, choiceB)
end

-- !cm_bcbpak          -> report detected state
-- !cm_bcbpak on|off   -> force the gate and re-run the passes it can change (v4.28: off also turns off the
--                        per-outfit rules for BCBPak's own outfits)
-- !cm_bcbpak auto     -> clear the override and re-probe the load order
-- NOTE: SERVER console only (no client mirror / net-channel arm yet). The
-- canonical Session-2 test is still "disable BCBPak in BG3MM and restart" --
-- this command is a convenience for spot-checks, NOT a substitute for it.
local function Cmd_BcbPak(_, arg)
    local a = arg and tostring(arg):lower() or nil
    if     a == "on"  or a == "1" or a == "true"  then EquipRace.SetBCBPakPresent(true)
    elseif a == "off" or a == "0" or a == "false" then EquipRace.SetBCBPakPresent(false)
    elseif a == "auto" or a == "nil"              then EquipRace.SetBCBPakPresent(nil)
    end
    local present = EquipRace.HasBCBPak()
    Log(("BCBPak present = %s  (base vanilla-VR remap %s; per-outfit rules for BCBPak's outfits %s; other sbbf/bcb + external refits always on)")
        :format(tostring(present), present and "ENABLED" or (EquipRace.HasEveBodyGlobal() and "ENABLED for Eve Body Global" or "DISABLED"), EquipRace.OutfitRulesOn() and "ON" or "OFF"))
end

Ext.RegisterConsoleCommand("cm_bcbpak",       Cmd_BcbPak)
Ext.RegisterConsoleCommand("cm_optout",       Cmd_Optout)
Ext.RegisterConsoleCommand("cm_setbody",      Cmd_SetBody)
Ext.RegisterConsoleCommand("cm_cyclebody",    Cmd_CycleBody)
Ext.RegisterConsoleCommand("cm_applyccsv",    Cmd_ApplyCcsv)
Ext.RegisterConsoleCommand("cm_revert",       Cmd_Revert)
Ext.RegisterConsoleCommand("cm_resetorig",    Cmd_ResetOrig)  -- v4.24
Ext.RegisterConsoleCommand("cm_status",       Cmd_Status)
Ext.RegisterConsoleCommand("cm_checkbody",    Cmd_CheckBody)
Ext.RegisterConsoleCommand("cm_findoverride", Cmd_FindOverride)
Ext.RegisterConsoleCommand("cm_slotcheck",    Cmd_SlotCheck)
Ext.RegisterConsoleCommand("cm_reconcile",    Cmd_Reconcile)
Ext.RegisterConsoleCommand("cm_setclothed",   Cmd_SetClothed)
Ext.RegisterConsoleCommand("cm_erpass",       Cmd_ErPass)
Ext.RegisterConsoleCommand("cm_erstatus",     Cmd_ErStatus)
Ext.RegisterConsoleCommand("cm_refresh",      Cmd_Refresh)
Ext.RegisterConsoleCommand("cm_seterace",     Cmd_SetERace)
Ext.RegisterConsoleCommand("cm_sharedprobe",  Cmd_SharedProbe)
Ext.RegisterConsoleCommand("cm_sharedapply",  Cmd_SharedApply)

local function MakeTattooProbeDeps(char)
    -- v4.26-dev2: the body selection uses KAVT's rows only for a character KAVT gives its
    -- body. The dump gets that per-character environment and the Vanilla rows that go with it.
    local selEnv = nil
    if char ~= nil then pcall(function() selEnv = SkinTattooEnvironment(char, nil) end) end
    local vanillaRows = {
        {
            key = "vanilla|forced|match", bodyChoice = "vanilla",
            environment = "forced", policy = "match",
            vr = "3bc12bd9-6c5e-5067-a20f-b17e45647a10", ccsv = nil,
        },
    }
    if selEnv ~= nil and selEnv ~= "none" then
        pcall(function()
            for _, row in ipairs(TattooPolicy.DescribeVanillaKavt()) do
                if row.environment == selEnv then vanillaRows[#vanillaRows + 1] = row end
            end
        end)
    end
    return {
        getEntity = GetEntity,
        getStaticData = function(guid, kind) return Ext.StaticData.Get(guid, kind) end,
        getAllStaticData = function(kind) return Ext.StaticData.GetAll(kind) end,
        getResource = function(guid, kind) return Ext.Resource.Get(guid, kind) end,
        getLoadedMod = function(uuid) return Ext.Mod.GetMod(uuid) end,
        readCharStats = Shared.ReadCharStats,
        getBodyChoice = function(c)
            local bodies = type(PersistentVars) == "table" and PersistentVars.Bodies or nil
            local rec = type(bodies) == "table" and bodies[c] or nil
            return type(rec) == "table" and rec.Choice or nil
        end,
        getPolicy = function()
            return type(PersistentVars) == "table" and PersistentVars.BodyTattooPolicy or nil
        end,
        detectEnvironment = function()
            return TattooPolicy.DetectEnvironment(function(uuid) return Ext.Mod.GetMod(uuid) end)
        end,
        getSelectionEnvironment = function() return selEnv end,
        getVariantRows = TattooPolicy.DescribeVariants,
        vanillaRows = vanillaRows,
    }
end

TattooDiagnostics.Register({
    register = function(name, handler) Ext.RegisterConsoleCommand(name, handler) end,
    resolveCharacter = ResolveCommandChar,
    log = Log,
    warn = Warn,
    policy = TattooPolicy,
    probe = TattooStateProbe,
    makeProbeDeps = MakeTattooProbeDeps,
})

-- ===========================================================================
-- NET CHANNEL -- client-context console commands forward intent to the server.
-- ===========================================================================
-- The client sends one-way messages via Channel:SendToServer, so the server must
-- register a MESSAGE handler with :SetHandler (NOT :SetRequestHandler, which only
-- catches RequestToServer). Using SetRequestHandler was the "no message handler
-- was registered" bug that made client-console (C >>) commands silently no-op.
local Channel = Ext.Net.CreateChannel(MOD.ModuleUUID or "ClothMorphRuntime", "ClothMorphRuntime_Cmd")
local function NetMessageArgs(a, b, c)
    if type(a) == "table" and a.cmd ~= nil then return a, b end
    if type(b) == "table" and b.cmd ~= nil then return b, c end
    return a, b
end

local function DispatchNetCmd(a, b, c)
    local data, user = NetMessageArgs(a, b, c)
    data = data or {}
    local cmd = data.cmd
    if cmd == "mcm_set_tattoo_policy" then
        if not AuthorizeTattooPolicyUser(user) then return end
        if data.arg ~= "match" and data.arg ~= "hide" then
            Warn(("Tattoo policy network update denied: invalid enum '%s'."):format(
                tostring(data.arg)))
            return
        end
        SetBodyTattooPolicy(data.arg, "network")
        return
    end
    local char = nil
    if cmd ~= "erpass" then
        char = ResolveNetTarget(data, user)
        if char == nil then return end
    end
    if     cmd == "setbody"   then
        local ok = Cmd_SetBody("cm_setbody", data.arg, char)
        if NotifyApplied then NotifyApplied(char, data.arg, ok == true) end
    elseif cmd == "cyclebody" then Cmd_CycleBody("cm_cyclebody", char)
    elseif cmd == "mcm_setbody" then  -- MCM change forwarded from the client leg (deduped vs the server-side event); never NotifyApplied here (review m1: echo loop)
        McmGlue.NetApply({ Log = Log, Warn = Warn, IsValid = Shared.IsValidBodyChoice,
                           SetDesiredBody = SetDesiredBody }, data.arg, char)
    elseif cmd == "applyccsv" then Cmd_ApplyCcsv("cm_applyccsv", data.arg, char)
    elseif cmd == "revert"    then Cmd_Revert("cm_revert", char)
    elseif cmd == "resetorig" then Cmd_ResetOrig("cm_resetorig", char)  -- v4.24
    elseif cmd == "status"    then Cmd_Status("cm_status", char)
    elseif cmd == "checkbody" then Cmd_CheckBody("cm_checkbody", data.arg, char)
    elseif cmd == "slotcheck" then Cmd_SlotCheck("cm_slotcheck", char)
    elseif cmd == "reconcile" then Cmd_Reconcile("cm_reconcile", char)
    elseif cmd == "setclothed" then Cmd_SetClothed("cm_setclothed", data.arg, char)
    elseif cmd == "erpass"    then Cmd_ErPass("cm_erpass", data.arg)
    elseif cmd == "erstatus"  then Cmd_ErStatus("cm_erstatus", char)
    elseif cmd == "refresh"   then Cmd_Refresh("cm_refresh", char)
    elseif cmd == "seterace"  then Cmd_SetERace("cm_seterace", data.arg, char)
    elseif cmd == "optout"    then Cmd_Optout("cm_optout", data.arg, char)
    else Warn("Net channel: unknown cmd '" .. tostring(cmd) .. "'") end
end
Channel:SetHandler(DispatchNetCmd)
-- Also accept request-style calls, in case a future client uses RequestToServer.
-- v4.22: "mcm_revert" (the MCM Revert button) is answered with its real result.
pcall(function()
    Channel:SetRequestHandler(function(a, b, c)
        local data, user = NetMessageArgs(a, b, c)
        if type(data) == "table" and data.cmd == "mcm_revert" then
            local okR, res = pcall(McmRevert, data, user)
            if okR and type(res) == "table" then return res end
            Warn("mcm_revert failed: " .. tostring(res))
            return { ok = false, level = "error", note = "Internal error (see the SE log)." }
        end
        DispatchNetCmd(a, b, c); return { ok = true }
    end)
end)

-- Assign the forward-declared NotifyApplied now that Channel exists (v4.13).
-- Broadcast (not SendToUser): the SP loopback makes per-user sends unreliable
-- here, so we broadcast and let the CLIENT filter to its own controlled char
-- (review M1). pcall-guarded: if Broadcast is unavailable the body switch still
-- works, only the MCM radio sync/console feedback is skipped.
NotifyApplied = function(char, choice, ok)
    -- Arm the B1 dedupe belt: mark this value applied so that IF an MCM radio
    -- echo (mcm_setbody) still reaches NetApply, it dedupes instead of
    -- double-applying. (MCM.Set(...,false) on the client does NOT stop the echo on
    -- the author's MCM; the client also drops its own echo since v4.23.)
    if choice == "reverted" then
        -- v4.23: a revert records Choice "vanilla" and the client moves the radio
        -- to Vanilla, and on the author's MCM that MCM.Set(...,false) STILL echoes
        -- back as an mcm_setbody "vanilla" (SE log 2026-11-25). Mark "vanilla" as
        -- just applied so that echo dedupes; v4.22 cleared the dedupe here, and the
        -- echo then re-applied the forced Vanilla body and undid the revert (final
        -- review F1). An immediate SBBF/BCB pick still applies (different value).
        pcall(function() McmGlue.NoteApplied("vanilla") end)
    elseif ok == true then
        pcall(function() McmGlue.NoteApplied(choice) end)
    end
    pcall(function()
        Channel:Broadcast({ cmd = "cm_applied", char = tostring(char),
                            choice = tostring(choice), ok = ok ~= false })
    end)
end

-- v4.26-dev2: the client notice sender (see SkinNotice). Broadcast like cm_applied; the
-- client decides from `scope` and `char` whether it shows the notice.
SkinNotice.send = function(notice)
    Channel:Broadcast({ cmd = "cm_notice", id = notice.id, char = notice.char, scope = notice.scope, name = notice.name })
end

-- Expose for debugging.
MOD.ApplyBody = ApplyBody
MOD.ApplyCcsv = ApplyCcsv
MOD.RevertChar = RevertChar
MOD.DumpStatus = DumpStatus
MOD.StripOurOverride = StripOurOverride
MOD.Reconcile = Reconcile
MOD.SetDesiredBody = SetDesiredBody
MOD.SetBaseBody = SetBaseBody
MOD.ReapplyBaseBodies = function(r) ReapplyBaseBodies(r or "manual") end
MOD.RestoreAllBaseWrites = RestoreAllBaseWrites

-- ===========================================================================
-- EQUIP / UNEQUIP AUTO-TOGGLE
--   Only chars we track (have a record in PV.Bodies) are managed. On any
--   torso equip change we Reconcile: covered -> strip nude override, bare ->
--   re-apply the desired CCSV. The Equip/Unequip event itself re-renders the
--   character, which avoids the strip-while-clothed stale-render problem seen
--   with a bare !cm_revert. Arg order is handled defensively (either may be the
--   character). Osi only exists server-side, so this lives here.
-- ===========================================================================
local function OnEquipChange(a, b, ev)
    local pv = EnsurePV()
    -- Normalize BOTH args before lookup: Osiris passes "Name_guid" forms here,
    -- while PV.Bodies is keyed by bare lowercase GUIDs (see NormGuid).
    local na, nb = NormGuid(a), NormGuid(b)
    local char, item = nil, nil
    if pv.Bodies[na] then char, item = na, b elseif pv.Bodies[nb] then char, item = nb, a end
    if char == nil then return end
    pcall(function() Reconcile(char, ev) end)
    -- Clothed half: a flipped char equipping an item whose template lacks our
    -- minted key (modded item / child template) would render INVISIBLE (P3).
    -- Late-inject + re-equip that item.
    if ev == "Equipped" and item ~= nil then
        if pv.Bodies[char].BodyFamilyId ~= nil then
            pcall(function() BodyFamilyEquipRace.OnEquipped(item, char, pv.Bodies[char]) end)
        else
            pcall(function() EquipRace.OnEquipped(item, char, pv.Bodies[char]) end)
        end
    end
end

pcall(function()
    Ext.Osiris.RegisterListener("Equipped", 2, "after",
        function(item, char) OnEquipChange(item, char, "Equipped") end)
    Ext.Osiris.RegisterListener("Unequipped", 2, "after",
        function(item, char) OnEquipChange(item, char, "Unequipped") end)
    Log("Equip/Unequip auto-toggle listeners registered.")
end)

-- v4.4: re-reconcile when the armour set flips (camp arrival/departure). All
-- vanilla set changes route through the story PROC_SetArmourSet(_Char, _Set);
-- user-defined PROCs ARE capturable by BG3SE (built-in SetArmourSet is NOT,
-- per API.md). Defensive pcall: if the PROC name ever changes, the Equipped/
-- Unequipped listeners still cover most transitions.
pcall(function()
    Ext.Osiris.RegisterListener("PROC_SetArmourSet", 2, "after",
        function(char, _set)
            local pv = EnsurePV()
            local n = NormGuid(char)
            if pv.Bodies[n] ~= nil then
                pcall(function() Reconcile(n, "armourset") end)
            end
        end)
    Log("PROC_SetArmourSet reconcile listener registered.")
end)

-- ===========================================================================
-- LIFECYCLE
--   Overrides PERSIST in the save, so we do NOT re-apply on load (that would
--   stack). We only normalize PersistentVars here.
-- ===========================================================================
-- v4.26 (1.4.5, final review A-S3): run one load step; a step that raises is logged with the SE
-- warning print, once per step and error text per load (the server Lua state is rebuilt at every save
-- load; a different error of the same step, e.g. at a later level change, is logged too). Nothing
-- is printed when a step succeeds. Order, arguments and results of the steps are as before.
local LoadStepFailed = {}
local function LoadStep(event, step, fn)
    local ok, err = pcall(fn)
    local key = tostring(step) .. "|" .. tostring(err)
    if not ok and not LoadStepFailed[key] then
        LoadStepFailed[key] = true
        Warn(("%s: load step %s failed: %s"):format(tostring(event), tostring(step), tostring(err)))
    end
    return ok
end

Ext.Events.SessionLoaded:Subscribe(function()
    LoadStep("SessionLoaded", "BuiltinTiefling.EnsureRegistered", function() BuiltinTiefling.EnsureRegistered() end)
    -- v1.3: one-shot check for the retired standalone Githyanki add-on.
    LoadStep("SessionLoaded", "EquipRace.HasLegacyGithyankiPak", function() EquipRace.HasLegacyGithyankiPak() end)
    EnsurePV()
    -- BCBPak presence probe (2026-07-26, the author's rule). Resolved ONCE here inside
    -- the existing handler -- no new subscription, no per-tick cost. Must run
    -- BEFORE RunBlanketPass below, which consults it for the `vanilla` choice.
    -- Gates ONLY the BASE vanilla-VR remap: sbbf/bcb are base Content, and
    -- externally merged vanilla entries (ClothMorphSCO's, which defend against
    -- BCBScantily) are deliberately exempt. Rationale: EquipRace.lua header.
    LoadStep("SessionLoaded", "EquipRace.HasBCBPak", function() EquipRace.HasBCBPak() end)
    LoadStep("SessionLoaded", "EquipRace.HasEveBodyGlobal", function() EquipRace.HasEveBodyGlobal() end)   -- v4.29: same copies
    -- v4.29: Eve Body puts her CharacterVisual back when a character joins the party; follow it on the next tick.
    LoadStep("SessionLoaded", "FollowCv listener", function()
        if not EveModuleActive() then return end
        local E = "CharacterJoinedParty"
        Ext.Osiris.RegisterListener(E, 1, "after", function(char)
            Ext.OnNextTick(function() LoadStep(E, "FollowCv", function() FollowCv(E, NormGuid(char)) end) end)
        end)
    end)
    -- v1.4 unit 4: built-in human-family underwear refits (SBBF/BCB always; vanilla clones only with BCBPak).
    LoadStep("SessionLoaded", "HumanUnderwearRegister", function()
        if okHU and type(HumanUnderwearRegister) == "table" then
            local r = HumanUnderwearRegister.Register(EquipRace)
            if r ~= "registered" then Warn("HumanUnderwearRegister: " .. tostring(r)) end
        end
    end)
    -- Seed the remap opt-out set from the save (persisted by !cm_optout).
    local nOpt = 0
    for tid, v in pairs(PersistentVars.OptoutTemplates or {}) do
        if v then EquipRace.OPTOUT[tostring(tid):lower()] = true; nOpt = nOpt + 1 end
    end
    if nOpt > 0 then Log(("SessionLoaded: seeded %d remap opt-out template(s)."):format(nOpt)) end
    local n, nClothed = 0, 0
    local choices = {}
    for _, rec in pairs(PersistentVars.Bodies or {}) do
        n = n + 1
        if rec.ClothedChoice ~= nil and EquipRace.MINTED[rec.ClothedChoice] ~= nil then  -- 2026-07-15: gate on MINTED (incl. vanilla), not ~="vanilla"
            nClothed = nClothed + 1
            choices[rec.ClothedChoice] = true
        end
        -- C2 companion (2026-07-06): a character flagged NeedsRecovery (or with a
        -- recorded orig) may still carry a persisted minted ER even though its
        -- ClothedChoice reads vanilla - keep the pass alive so gear stays visible.
        if rec.NeedsRecovery and rec.ClothedChoice ~= nil and EquipRace.MINTED[rec.ClothedChoice] ~= nil then  -- 2026-07-15: gate on MINTED
            choices[rec.ClothedChoice] = true
        elseif rec.NeedsRecovery then
            choices["sbbf"] = true  -- unknown choice: sbbf pass is the safe default
        end
    end
    Log(("SessionLoaded: schema v%d, %d recorded choice(s) (%d clothed). Nude overrides "
        .. "persist in the save; not re-applying those."):format(PersistentVars.Version or 0, n, nClothed))
    -- v4.24: report (do not change here) recorded originals that are this mod's
    -- own bodies; SetBaseBody clears and re-takes them at the next body change.
    for char, rec in pairs(PersistentVars.Bodies or {}) do
        -- v4.29: an original recorded from another body mod's race (before 1.4.7) becomes the game race behind it.
        for _, field in ipairs({ "OrigEquipRace", "FamilyOrigEquipRace" }) do
            if Foreign.RaceRow(rec[field]) ~= nil then
                Log(("SessionLoaded: %s recorded original EquipmentRace %s belongs to another body mod -> %s"):format(
                    tostring(char), tostring(rec[field]), Foreign.BaseRace(rec[field])))
                rec[field] = Foreign.BaseRace(rec[field])
            end
        end
        if rec.OrigBodySetVisual ~= nil and Ledger.IsOwnBodyVr(rec.OrigBodySetVisual) then
            Warn(("SessionLoaded: %s has this mod's own body %s recorded as its original (leaked from another "
                .. "save before v4.24); it is replaced at the next body change"):format(tostring(char),
                tostring(rec.OrigBodySetVisual)))
        elseif rec.OrigBodySetVisual ~= nil and Ledger.IsForeignKavtBody(rec.OrigBodySetVisual, rec.CvGuid)
            and rec.KavtOrigWarned ~= rec.OrigBodySetVisual
            and BodyLoads(rec.OrigBodySetVisual) ~= false then   -- v4.26: a body that is not loaded is reported by SetBaseBody (v4.27: kept in the save)
            -- v4.25 (review L2): records made before v4.24 got no warning for this.
            -- r2 (diff review M9): once per recorded value, not at every load. The Lua state is
            -- rebuilt at every save load, so the "already warned" mark lives in the record
            -- (PersistentVars, travels with the save); a new original warns again.
            rec.KavtOrigWarned = rec.OrigBodySetVisual
            Warn(("SessionLoaded: %s has %s recorded as its original, a KAVT player body its CharacterVisual %s "
                .. "does not normally have (another mod may have swapped it). If Revert shows the wrong body: "
                .. "!cm_revert (or !cm_resetorig), SAVE the game, quit to desktop, start the game, load that save, "
                .. "then pick the body again."):format(tostring(char), tostring(rec.OrigBodySetVisual),
                tostring(rec.CvGuid)))
        end
    end
    -- Clothed half: template writes are NOT save-persistent -> run the blanket
    -- injection pass now for EVERY distinct persisted choice (C1 fix 2026-07-06:
    -- was hardcoded "sbbf", which left bcb-flipped characters invisible on reload).
    for choice in pairs(choices) do
        LoadStep("SessionLoaded", "EquipRace.RunBlanketPass(" .. tostring(choice) .. ")",
            function() EquipRace.RunBlanketPass(choice, false) end)
    end
    -- v4.26 (1.4.5, final review A-S2): the body-family (Tiefling) pass here too, as the human pass above, so
    -- the load re-apply finds the templates ready and does not unequip / re-equip worn items for nothing.
    LoadStep("SessionLoaded", "BodyFamilyEquipRace.PreloadPasses",
        function() BodyFamilyEquipRace.PreloadPasses(PersistentVars.Bodies) end)
end)

-- Re-apply clothed flips once characters exist / after a save is loaded.
-- (EquipRace.ReapplyAll is idempotent: it skips chars already on the minted GUID.)
local MCM_DEPS = { Log = Log, Warn = Warn, IsValid = Shared.IsValidBodyChoice,
                   ResolveMcmTarget = function() return nil end,
                   SetDesiredBody = SetDesiredBody,
                   AuthorizeTattooPolicy = AuthorizeMcmTattooPolicy,
                   RestoreTattooPolicy = RestoreMcmTattooPolicy,
                   SetBodyTattooPolicy = SetBodyTattooPolicy }
pcall(function()
    Ext.Osiris.RegisterListener("LevelGameplayStarted", 2, "after", function(_level, _isEditor)
        local E = "LevelGameplayStarted"
        LoadStep(E, "BuiltinTiefling.EnsureRegistered", function() BuiltinTiefling.EnsureRegistered() end)
        local pv = EnsurePV()
        -- v4.15 SF-2: restore-then-reapply here too - a NEW GAME in the same
        -- process fires LevelGameplayStarted without SavegameLoaded, and must
        -- not inherit another save's CV edits (origin CVs are shared pak
        -- resources). Idempotent churn on act transitions is acceptable.
        LoadStep(E, "RestoreAllBaseWrites", function() RestoreAllBaseWrites("LevelGameplayStarted") end)
        LoadStep(E, "ReapplyBaseBodies", function() ReapplyBaseBodies("LevelGameplayStarted") end)
        LoadStep(E, "FlushSkinNotices", function() FlushSkinNotices() end)   -- v4.26-dev2: client notices queued by the load re-apply
        -- v4.10: flush any queued external (add-on) refit entries BEFORE reapply.
        LoadStep(E, "EquipRace.RetryPendingExternalRefits", function() EquipRace.RetryPendingExternalRefits() end)
        LoadStep(E, "EquipRace.RetryPendingTemplateRefits", function() EquipRace.RetryPendingTemplateRefits(true) end)   -- v4.28
        -- v4.13 F1: verify the ClothMorphRuntime VisualBank is actually present.
        -- If absent, base-map refits would resolve to nothing (invisible gear);
        -- CheckContentPresence flips a safe pass-through flag + forces a re-pass
        -- so gear renders vanilla-shaped (visible) instead, and warns loudly.
        LoadStep(E, "EquipRace.CheckContentPresence", function() EquipRace.CheckContentPresence() end)
        -- v4.13 provenance: warn if a registered add-on's source mod is absent or
        -- has drifted since its refits were generated (log-only; never blocks).
        LoadStep(E, "EquipRace.CheckExternalSources", function() EquipRace.CheckExternalSources() end)
        LoadStep(E, "EquipRace.DropDeadForeignRaces", function() EquipRace.DropDeadForeignRaces(pv.Bodies) end)   -- v4.29
        LoadStep(E, "EquipRace.ReapplyAll", function() EquipRace.ReapplyAll(pv.Bodies, "LevelGameplayStarted") end)
        LoadStep(E, "BodyFamilyEquipRace.ReapplyAll", function() BodyFamilyEquipRace.ReapplyAll(pv.Bodies, "LevelGameplayStarted") end)
        -- v4.29: tell the player about characters with both mods on (our races are on only now), and follow the
        -- CharacterVisual on the next tick: Eve Body's own handler of this event has run then in either load order.
        LoadStep(E, "Eve Body", function()
            if not EveModuleActive() then return end
            Ext.OnNextTick(function() LoadStep(E, "FollowCv", function() FollowCv(E) end) end)
            for char in pairs(pv.Bodies) do NoteBothOn(char, false) end
            FlushSkinNotices()
        end)
        -- v4.23: the MCM "Re-apply on save load" checkbox was removed; it never
        -- had a server-side character target, so it never did anything (final review F5).
    end)
    Ext.Osiris.RegisterListener("SavegameLoaded", 0, "after", function()
        local E = "SavegameLoaded"
        LoadStep(E, "BuiltinTiefling.EnsureRegistered", function() BuiltinTiefling.EnsureRegistered() end)
        local pv = EnsurePV()
        -- v4.15: cross-save hygiene THEN re-apply this save's choices.
        LoadStep(E, "RestoreAllBaseWrites", function() RestoreAllBaseWrites("SavegameLoaded") end)
        LoadStep(E, "ReapplyBaseBodies", function() ReapplyBaseBodies("SavegameLoaded") end)
        -- v4.10: flush queued external (add-on) refit entries here too (S1).
        LoadStep(E, "EquipRace.RetryPendingExternalRefits", function() EquipRace.RetryPendingExternalRefits() end)
        LoadStep(E, "EquipRace.RetryPendingTemplateRefits", function() EquipRace.RetryPendingTemplateRefits(false) end)   -- v4.28
        LoadStep(E, "EquipRace.DropDeadForeignRaces", function() EquipRace.DropDeadForeignRaces(pv.Bodies) end)   -- v4.29
        LoadStep(E, "EquipRace.ReapplyAll", function() EquipRace.ReapplyAll(pv.Bodies, "SavegameLoaded") end)
        LoadStep(E, "BodyFamilyEquipRace.ReapplyAll", function() BodyFamilyEquipRace.ReapplyAll(pv.Bodies, "SavegameLoaded") end)
    end)
    Log("Clothed-half re-apply listeners registered (LevelGameplayStarted/SavegameLoaded).")
end)

-- MCM bridge: live body_choice changes from the MCM UI (hard dependency as of
-- v4.7; guards still degrade to a logged no-op if MCM is missing/failed).
McmGlue.InstallServer(MCM_DEPS)

-- v4.10: external refit registration hook for optional content paks (first
-- consumer: ClothMorphSCO). Exposed as a ModTable global so an add-on's SE
-- module can call Mods.ClothMorphRuntime.RegisterExternalRefits(name, maps).
RegisterExternalRefits = function(sourceName, maps, info)
    return EquipRace.RegisterExternalRefits(sourceName, maps, info)
end

-- v4.28 (1.4.7): per-outfit rows, keyed on (template, body mode) instead of the visual id alone, for outfits built
-- on Larian visual ids their mod redefines in place. Row format and rules: EquipRace.lua.
RegisterExternalTemplateRefits = function(sourceName, rows, info)
    return EquipRace.RegisterExternalTemplateRefits(sourceName, rows, info)
end

-- Test-only body-family provider hooks. The registry accepts only the exact
-- ordinary female Tiefling BT1 definition; missing resources fail closed.
MOD.BodyFamilyApiVersion = 1
RegisterBodyFamily = function(sourceName, spec)
    return BodyFamilyRegistry.RegisterBodyFamily(sourceName, spec)
end
RegisterFamilyRefits = function(sourceName, familyId, maps, info)
    return BodyFamilyEquipRace.RegisterFamilyRefits(sourceName, familyId, maps, info)
end
MOD.RegisterBodyFamily = RegisterBodyFamily
MOD.RegisterFamilyRefits = RegisterFamilyRefits
ReapplyBodyFamilies = function(reason)
    local pv = EnsurePV()
    reason = tostring(reason or "provider-register")
    ReapplyBaseBodies(reason)
    return BodyFamilyEquipRace.ReapplyAll(pv.Bodies, reason)
end
MOD.ReapplyBodyFamilies = ReapplyBodyFamilies

-- 2026-07-22: external revealing-garment registration. An add-on whose garments
-- are revealing (open chest / sheer / high-cut, so the body shows through) calls
-- Mods.ClothMorphRuntime.RegisterExternalRevealing({ ids }) to KEEP the selected
-- body under them instead of stripping it (otherwise a body-cut garment sits over
-- the vanilla base body -> mismatch). ids may be a carried template id, parent
-- template id, OR a Human-F source VisualResource id -- the same keys
-- ItemIsRevealing() matches on. Additive; safe to call at SessionLoaded.
RegisterExternalRevealing = function(ids)
    if type(ids) ~= "table" then
        Warn("RegisterExternalRevealing: ids is not a table"); return false
    end
    local n = 0
    for _, id in ipairs(ids) do
        local k = tostring(id):lower()
        if k ~= "" and REVEALING_TORSO[k] == nil then REVEALING_TORSO[k] = true; n = n + 1 end
    end
    Log(("RegisterExternalRevealing: added %d revealing id(s)."):format(n))
    return n > 0
end

Log("BootstrapServer v4.29 loaded (Runtime 1.4.7.0; v4.29: works beside Eve Body and Eve Body Global; v4.28: outfits of BCBPak / BCB Unique Tav Data that are built on re-cut base-game pieces keep their own meshes in BCB mode + per-outfit refits from add-ons; v4.27: a character's recorded original body stays in the save while its body mod is turned off and is used again when that mod is back; v4.26: Hide on SBBF/BCB shows the base-game skin with the tattoo layer off on every supported body incl. the elf / Shadowheart / elder-body skins, Tiefling and Githyanki + KAVT's body skin only for a character KAVT gives its body [Match Vanilla and the Vanilla shape] + Revert falls back to a loaded body when the recorded original is missing + Tiefling clothing re-equipped at a load only when needed + failed load steps logged; v4.25: elf / Shadowheart / elder-body skin kept on every body pick + v4.24 review fixes; v4.24: base-body edit ledger file + Revert/!cm_resetorig clear the recorded original; v4.23: revert echo fix; v4.22: MCM Revert button; BASE-BODY mechanism [Outcome C] primary + CCSV fallback + conditional-strip + baked-body exclusion + MCM hotkeys + external-source provenance + content-presence guard + BCBPak presence gate + class-1 vanilla clones [74; Moonshadow fix: 84195a60/54bc906f/238f0743 reverted to passthrough] + Moonshadow SBBF opt-out removed -> Body/Pants remap to SBBF clones + v4.19 HOTFIX: vanilla mode FORCES the true-vanilla body [minted VR 3bc12bd9] instead of restore-original + v4.20: Githyanki true-vanilla body too [a4891ad7] + v1.3: ONE main pak -- Githyanki bodies and all base-game clothing merged in, ClothMorphContent and the Githyanki add-on retired, class-1 SBBF pass [32 VRs / 18 meshes]). Commands: !cm_setbody <vanilla|sbbf|bcb> | !cm_cyclebody |"
    .. "!cm_setclothed <vanilla|sbbf> | !cm_seterace <guid> | !cm_erpass [force] | !cm_erstatus | !cm_refresh | "
    .. "!cm_applyccsv <ccsvGuid> | !cm_revert | !cm_resetorig [charGuid|selected] | !cm_status | !cm_checkbody | !cm_findoverride | !cm_tattootest | "
    .. "!cm_tattoodump [character-guid] (server only). Hotkeys: bind in MCM (unbound by default).")



