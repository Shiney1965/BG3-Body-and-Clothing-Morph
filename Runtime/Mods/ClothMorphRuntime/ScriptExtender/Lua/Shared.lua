-- ===========================================================================
-- ClothMorphRuntime / Shared.lua
-- ---------------------------------------------------------------------------
-- Shared data + helpers used by BootstrapServer.lua and BootstrapClient.lua.
-- Loaded in BOTH the server and client Lua states via Ext.Require, so it must
-- NOT call Osi.* at load time (Osi only exists server-side). All ASCII.
-- No os.* / io.* (sandbox disables them; use Ext.* instead).
-- ===========================================================================

local M = {}

-- ---------------------------------------------------------------------------
-- Body choices the player can pick. "vanilla" means "remove any override and
-- use the game's default body" so it has NO CCSV entry.
-- ---------------------------------------------------------------------------
M.BODY_CHOICES = {
    vanilla = "vanilla", -- remove override -> stock body
    sbbf    = "sbbf",    -- Soft Body / Better Bodies Female (FredKarrera)
    bcb     = "bcb",     -- BCB add-on body (Sindae)
}

-- True if the given string is a valid body-choice keyword.
function M.IsValidBodyChoice(choice)
    return choice ~= nil and M.BODY_CHOICES[choice] ~= nil
end

-- ---------------------------------------------------------------------------
-- Cycle order for the "cycle body" hotkey (v4.13). Vanilla -> SBBF -> BCB ->
-- Vanilla. NextBodyChoice returns the next choice after `cur`; any unknown/nil
-- value (e.g. a "custom" CCSV applied via !cm_applyccsv) lands on the first
-- entry ("vanilla"), which is intuitive and documented.
-- ---------------------------------------------------------------------------
M.CYCLE_ORDER = { "vanilla", "sbbf", "bcb" }

function M.NextBodyChoice(cur)
    local c = tostring(cur or "vanilla"):lower()
    for i, name in ipairs(M.CYCLE_ORDER) do
        if name == c then
            return M.CYCLE_ORDER[(i % #M.CYCLE_ORDER) + 1]
        end
    end
    return M.CYCLE_ORDER[1]
end

-- ---------------------------------------------------------------------------
-- Body coverage registry.
--
-- The CCSV lookup is generated from tools/body_registry_manifest.json into
-- BodyRegistry.lua. That keeps runtime coverage data out of this shared helper
-- and gives the content generator one canonical place to add future race/body
-- combinations.
--
-- KEY FORMAT: "<bodychoice>__<race>_<bodytype><shape>"
-- VALUE: CharacterCreationSharedVisual GUID, never a raw VisualResource GUID.
-- ---------------------------------------------------------------------------
local BodyRegistry
if Ext ~= nil and Ext.Require ~= nil then
    BodyRegistry = Ext.Require("BodyRegistry.lua")
else
    BodyRegistry = require("BodyRegistry")
end

M.CCSV_MAP = BodyRegistry.MAP
M.CCSV_COVERAGE = BodyRegistry.COVERAGE

-- ---------------------------------------------------------------------------
-- M.BodyKey(race, bodyType, bodyShape) -> canonical "<race>_<bt><shape>" suffix
-- Both the generator and runtime must call this so keys never drift.
-- ---------------------------------------------------------------------------
function M.BodyKey(race, bodyType, bodyShape)
    return BodyRegistry.BodyKey(race, bodyType, bodyShape)
end

-- Full map key: "<bodychoice>__<bodykey>"
function M.MapKey(bodyChoice, race, bodyType, bodyShape)
    return BodyRegistry.MapKey(bodyChoice, race, bodyType, bodyShape)
end

-- ---------------------------------------------------------------------------
-- M.ResolveCcsv(bodyChoice, race, bodyType, bodyShape)
--   -> ccsvGuid, mapKey   (ccsvGuid is nil for "vanilla" or unmapped combos)
-- Pure: does not touch Osi or the entity; safe in either context.
-- ---------------------------------------------------------------------------
function M.ResolveCcsv(bodyChoice, race, bodyType, bodyShape)
    return BodyRegistry.ResolveCcsv(bodyChoice, race, bodyType, bodyShape)
end

-- ---------------------------------------------------------------------------
-- 1.4.5 RC3: the game's own body type / body shape of the origin companions (the
-- game's Origins.lsx, Gustav + GustavDev; key = the origin's character GUID). The game
-- uses only shapes 0 and 1 for characters (2 is the unset value of its placeholder
-- "Generic" origin). A save can still hold another value (2 was seen on Shadowheart,
-- Lae'zel and Astarion in one save, with their normal bodies rendering). For such a
-- value, on an origin companion whose stored body type equals the origin's, ClothMorph
-- uses the origin's shape. Every other character keeps the stored value.
-- ---------------------------------------------------------------------------
M.ORIGIN_BODY = {
    ["c7c13742-bacd-460a-8f65-f864fe41f255"] = { 0, 0 }, -- Astarion
    ["58a69333-40bf-8358-1d17-fff240d7fb12"] = { 1, 0 }, -- Laezel
    ["ad9af97d-75da-406a-ae13-7071c563f604"] = { 0, 0 }, -- Gale
    ["3ed74f06-3c60-42dc-83f6-f034cb47c679"] = { 1, 0 }, -- Shadowheart
    ["c774d764-4a17-48dc-b470-32ace9ce447d"] = { 0, 0 }, -- Wyll
    ["2c76687d-93a2-477b-8b18-8a14b549304c"] = { 1, 1 }, -- Karlach
    ["91b6b200-7d00-4d62-8dc9-99e8339dfa1a"] = { 1, 0 }, -- Jaheira
    ["25721313-0c15-4935-8176-9f134385451b"] = { 1, 0 }, -- Minthara
    ["0de603c5-42e2-4811-9dad-f652de080eba"] = { 0, 0 }, -- Minsc
    ["7628bc0e-52b8-42a7-856a-13a6fd413323"] = { 0, 1 }, -- Halsin
    ["4a405fba-3000-4c63-97e5-a8001ebb883c"] = { 1, 0 }, -- Alfira
}
M.OnShapeNormalized = nil   -- optional hook (guid, bodyType, storedShape, usedShape), set by the server

local function EntityGuid(entity)
    local g = nil
    pcall(function()
        local u = entity.Uuid
        g = u and (u.EntityUuid or u.EntityUUID) or nil
    end)
    return g and tostring(g):lower() or nil
end

-- M.EffectiveBodyShape(entity, bodyType, bodyShape) -> shape to use, stored shape (only when replaced)
function M.EffectiveBodyShape(entity, bodyType, bodyShape)
    local s = tonumber(bodyShape)
    if s == nil or s == 0 or s == 1 then return bodyShape, nil end
    local g = EntityGuid(entity)
    local row = g and M.ORIGIN_BODY[g] or nil
    if row == nil or tonumber(bodyType) ~= row[1] then return bodyShape, nil end
    local used = row[2]
    if type(bodyShape) == "string" then used = tostring(used) end
    if M.OnShapeNormalized ~= nil then pcall(M.OnShapeNormalized, g, bodyType, bodyShape, used) end
    return used, bodyShape
end

-- ---------------------------------------------------------------------------
-- M.ReadCharStats(entity) -> race, bodyType, bodyShape  (component values or nils)
-- (BodyType / BodyShape are numbers from the component; callers tostring them.)
-- 1.4.5 RC3: bodyShape goes through M.EffectiveBodyShape; a 4th value is the
-- stored shape when it was replaced (nil otherwise).
-- Reads the entity's CharacterCreationStats component defensively. SAFE in
-- either context (it only reads ECS components, not Osi). Callers still wrap
-- this in pcall as a second belt.
-- ---------------------------------------------------------------------------
function M.ReadCharStats(entity)
    if entity == nil then return nil, nil, nil end
    local ccs = entity.CharacterCreationStats
    if ccs == nil then return nil, nil, nil end
    -- Field names per BG3SE's CharacterCreationStats component.
    local race      = ccs.Race
    local bodyType  = ccs.BodyType
    local bodyShape, storedShape = M.EffectiveBodyShape(entity, bodyType, ccs.BodyShape)
    return race, bodyType, bodyShape, storedShape
end

-- ---------------------------------------------------------------------------
-- M.FindOverride(entity, searchGuid, sayFn) -> hits, allNames
--   DISCOVERY tool. Lists every component on `entity` and flags any whose
--   serialized contents contain `searchGuid`. We need this because BG3 Osiris
--   has NO RemoveCustomVisualOverride (verified: AddCustomVisualOverride is the
--   only CustomVisual call). To switch/clear a body override we must edit the
--   component that stores it -- and the SE docs do not name that component, so
--   we locate it empirically: apply an override, then run this with the applied
--   CCSV GUID to see which component now contains it.
--   Read-only and pcall-guarded; safe in either context. Visual override data
--   is often client-side, so run this in BOTH `server` and `client` consoles.
-- ---------------------------------------------------------------------------
function M.FindOverride(entity, searchGuid, sayFn)
    local say = sayFn or print
    local hits = {}
    if entity == nil then say("FindOverride: nil entity"); return hits, nil end
    local names
    local okN = pcall(function() names = entity:GetAllComponentNames() end)
    if not okN or names == nil then
        say("FindOverride: GetAllComponentNames failed")
        return hits, nil
    end
    local needle = tostring(searchGuid or ""):lower()
    for _, n in ipairs(names) do
        local comp
        pcall(function() comp = entity[n] end)
        if comp ~= nil and needle ~= "" then
            local s
            local okS = pcall(function() s = Ext.Json.Stringify(comp, { Beautify = false }) end)
            if okS and s ~= nil and tostring(s):lower():find(needle, 1, true) then
                hits[#hits + 1] = n
                say("  MATCH component: " .. tostring(n))
            end
        end
    end
    say(("FindOverride: scanned %d components, %d match(es) for %s")
        :format(#names, #hits, needle))
    return hits, names
end

return M
