-- MCMIntegration.lua -- optional BG3MCM (Mod Configuration Menu, Nexus 9162)
-- bridge for ClothMorphRuntime. v4.6, 2026-07-11. v4.22 (2026-11-25): Revert button.
-- v4.23 (2026-11-25): revert echo fix (client self-set marker; server notes
-- "vanilla" on revert) and the dead "Re-apply on save load" setting removed.
--
-- MCM is a HARD dependency as of v4.7 (the author's decision 2026-07-11: SE-console
-- users always have MCM): declared in meta.lsx Dependencies; the blueprint no
-- longer sets "Optional". The McmPresent() guards below are kept as defensive
-- coding so a missing/failed MCM still degrades to a logged no-op instead of
-- a bootstrap error.
--
-- Wiring (see BootstrapServer.lua / BootstrapClient.lua):
--   * CLIENT: InstallClient{} subscribes to Ext.ModEvents.BG3MCM
--     ["MCM_Setting_Saved"] and FORWARDS body_choice only. Tattoo events are
--     origin-free broadcasts and are ignored in client context.
--   * SERVER: InstallServer{} also subscribes defensively. Per-character body
--     choices still require a resolved target; a global tattoo event must pass
--     the injected host-authority guard before it reaches the shared setter.
--
-- MCM API facts used here (wiki.bg3.community "Mod Configuration Menu"):
--   MCM.Get("settingId") reads a value; Ext.ModEvents.BG3MCM["MCM_Setting_Saved"]
--   fires with payload { modUUID, settingId, value }; filter on ModuleUUID.

local M = {}

local SETTING_BODY  = "body_choice"
local SETTING_TATTOO = "body_tattoo_policy"
local DEDUPE_MS     = 1500

local last = { value = nil, t = 0 }

local function Now()
    local ok, t = pcall(Ext.Utils.MonotonicTime)
    return ok and t or 0
end

-- MCM stores the radio label ("Vanilla"/"SBBF"/"BCB"); runtime wants lowercase.
local function ToChoice(v)
    if v == nil then return nil end
    return tostring(v):lower()
end

local function ToTattooPolicy(v)
    if v == "Match Vanilla" then return "match" end
    if v == "Hide on SBBF/BCB" then return "hide" end
    return nil
end

local function McmPresent()
    local ok, present = pcall(function()
        return Ext.ModEvents ~= nil and Ext.ModEvents.BG3MCM ~= nil
    end)
    return ok and present == true
end

-- deps: { Log, Warn, IsValid(choice)->bool, ApplyBody(choice, payload), ApplyTattooPolicy? }
local function Subscribe(deps, tag)
    local ok, err = pcall(function()
        Ext.ModEvents.BG3MCM["MCM_Setting_Saved"]:Subscribe(function(payload)
            if not payload or payload.modUUID ~= ModuleUUID then return end
            if payload.settingId == SETTING_BODY then
                local choice = ToChoice(payload.value)
                if not deps.IsValid(choice) then
                    deps.Warn(("MCM[%s]: ignoring invalid body_choice '%s'"):format(tag, tostring(payload.value)))
                    return
                end
                deps.ApplyBody(choice, payload)
                return
            end
            if payload.settingId == SETTING_TATTOO then
                -- Client contexts deliberately omit this callback. BG3-MCM's
                -- public saved payload has no originating user, so forwarding
                -- here could launder a guest change through the host client.
                if deps.ApplyTattooPolicy == nil then return end
                local policy = ToTattooPolicy(payload.value)
                if policy == nil then
                    deps.Warn(("MCM[%s]: ignoring invalid body_tattoo_policy '%s'"):format(
                        tag, tostring(payload.value)))
                    return
                end
                deps.ApplyTattooPolicy(policy, payload)
            end
        end)
    end)
    if ok then
        deps.Log(("MCM[%s]: integration active (listening for %s and %s)."):format(
            tag, SETTING_BODY, SETTING_TATTOO))
    else
        deps.Warn(("MCM[%s]: subscribe failed: %s"):format(tag, tostring(err)))
    end
end

-- SERVER ---------------------------------------------------------------
-- deps: { Log, Warn, IsValid, ResolveMcmTarget?, SetDesiredBody,
--         AuthorizeTattooPolicy, RestoreTattooPolicy, SetBodyTattooPolicy }
function M.InstallServer(deps)
    if not McmPresent() then
        deps.Log("MCM not detected; MCM integration idle (mod fully usable via !cm_setbody).")
        return
    end
    Subscribe({
        Log = deps.Log, Warn = deps.Warn, IsValid = deps.IsValid,
        ApplyBody = function(choice, payload)   -- payload IS passed by Subscribe (2nd arg); was read as a nil global before (v4.13 fix m3/F6)
            local char = nil
            if deps.ResolveMcmTarget ~= nil then
                char = deps.ResolveMcmTarget(payload)
            end
            if not char then
                deps.Warn("MCM(server): setting event has no validated character target; waiting for client-forwarded event.")
                return
            end
            local t = Now()
            if last.value == choice and (t - last.t) < DEDUPE_MS then return end
            deps.Log(("MCM(server): body_choice -> '%s' (%s)"):format(choice, tostring(char)))
            deps.SetDesiredBody(char, choice)
            last.value, last.t = choice, t
        end,
        ApplyTattooPolicy = function(policy)
            local okAuth, authorized, why = pcall(deps.AuthorizeTattooPolicy)
            if not okAuth or authorized ~= true then
                deps.Warn(("MCM(server): rejected body_tattoo_policy (%s)"):format(
                    okAuth and tostring(why) or ("authority-error:" .. tostring(authorized))))
                local okRestore, restoreErr = pcall(deps.RestoreTattooPolicy)
                if not okRestore then
                    deps.Warn("MCM(server): tattoo policy radio restore failed: " .. tostring(restoreErr))
                end
                return
            end
            deps.SetBodyTattooPolicy(policy, "mcm-server")
        end,
    }, "S")
end

-- Server-side net-path apply with the SAME dedupe. This is the multiplayer-safe
-- MCM path: DispatchNetCmd validates data.target against the sending user before
-- this function mutates the character.
-- Returns true if applied, false if deduped/invalid.
function M.NetApply(deps, choice, target)
    choice = ToChoice(choice)
    if not deps.IsValid(choice) then return false end
    local char = target
    if char == nil and deps.ResolveMcmTarget ~= nil then
        char = deps.ResolveMcmTarget()
    end
    if not char then deps.Warn("MCM(net): no validated character target."); return false end
    local t = Now()
    if last.value == choice and (t - last.t) < DEDUPE_MS then return false end
    deps.Log(("MCM(net): body_choice -> '%s' (%s)"):format(choice, tostring(char)))
    deps.SetDesiredBody(char, choice)
    last.value, last.t = choice, t
    return true
end

-- CLIENT ---------------------------------------------------------------
-- deps: { Log, Warn, IsValid, Forward(cmd, arg) }
function M.InstallClient(deps)
    if not McmPresent() then
        deps.Log("MCM not detected; MCM integration idle.")
        return
    end
    Subscribe({
        Log = deps.Log, Warn = deps.Warn, IsValid = deps.IsValid,
        ApplyBody = function(choice)
            -- v4.23: drop the echo of the client's own radio sync (final review F1).
            if M.IsOwnEcho(choice) then
                deps.Log(("MCM[C]: ignored the echo of our own radio sync ('%s')."):format(tostring(choice)))
                return
            end
            deps.Forward("mcm_setbody", choice)
        end,
    }, "C")
end

-- v4.23: the "Re-apply on save load" setting and its load-time handler were
-- removed (final review F5): the server never had a character target for it,
-- so it never did anything.

-- HOTKEYS (v4.13) --------------------------------------------------------
-- Dedupe (review B1): the apply paths that a hotkey drives (server
-- Cmd_CycleBody / net setbody) bypass NetApply, and the client's radio sync
-- MCM.Set(..., shouldEmitEvent=false) DOES still echo back as an mcm_setbody on
-- the author's MCM (SE log 2026-11-25). The server marks the value it just
-- applied so that echo dedupes in NetApply; on a revert it marks "vanilla"
-- (v4.23, final review F1). The client also drops its own echo (NoteSelfSet).
function M.NoteApplied(choice)
    choice = ToChoice(choice)
    if choice == nil then return end
    last.value, last.t = choice, Now()
end

-- v4.23 (client): the values the client itself just wrote to the radio. Each
-- MCM_Setting_Saved that MCM.Set raises for one of them is dropped once, within
-- SELF_SET_MS, instead of being forwarded to the server as a new pick. A LIST,
-- not one slot (diff review S1): after a hotkey switch followed at once by a
-- revert, both echoes are pending and each must be absorbed, or the older one
-- would re-apply its shape and undo the revert.
local SELF_SET_MS = 2000
local selfSets = {}   -- array of { value = <lowercase choice>, t = <ms> }

local function PruneSelfSets(t)
    for i = #selfSets, 1, -1 do
        if (t - selfSets[i].t) >= SELF_SET_MS then table.remove(selfSets, i) end
    end
end

function M.NoteSelfSet(label)
    local t = Now()
    PruneSelfSets(t)
    selfSets[#selfSets + 1] = { value = ToChoice(label), t = t }
end

-- Drop the most recent marker (MCM.Set failed, so its echo will not come).
function M.ClearSelfSet()
    if #selfSets > 0 then table.remove(selfSets) end
end

function M.IsOwnEcho(choice)
    PruneSelfSets(Now())
    for i = 1, #selfSets do
        if selfSets[i].value == choice then
            table.remove(selfSets, i)
            return true
        end
    end
    return false
end

-- REVERT BUTTON (v4.22, client) --------------------------------------------
-- MCM event button "revert_original" (MCM_blueprint.json). The callback runs on
-- the client. It fails closed when no controlled character resolves (review S2:
-- the host fallback would revert the wrong character), sends a request that the
-- server answers with the real result (review S3/S5), and shows that result as
-- button feedback. RegisterCallback can return false without raising (review
-- S7), so success = pcall ok AND result ~= false; callers retry until true.
-- deps: { Log, Warn, ClientTarget()->guid|nil, Request(cmd, target, done(reply)) }
local REVERT_BUTTON = "revert_original"
local revertRegistered = false

local function RevertFeedback(message, kind)
    pcall(function()
        MCM.EventButton.ShowFeedback({ buttonId = REVERT_BUTTON, message = tostring(message or ""),
            feedbackType = kind or "info", modUUID = ModuleUUID })
    end)
end

function M.InstallRevertButton(deps)
    if revertRegistered then return true end
    if not McmPresent() then return false end
    if type(MCM) ~= "table" or type(MCM.EventButton) ~= "table"
        or type(MCM.EventButton.RegisterCallback) ~= "function" then
        deps.Warn("Revert button: MCM.EventButton.RegisterCallback missing; button stays disabled.")
        return false
    end
    local ok, res = pcall(function()
        return MCM.EventButton.RegisterCallback({ buttonId = REVERT_BUTTON, modUUID = ModuleUUID,
            callback = function()
                local target = deps.ClientTarget()
                if target == nil then
                    RevertFeedback("Load a save and select your character first.", "warning")
                    return
                end
                RevertFeedback("Reverting...", "info")
                deps.Request("mcm_revert", target, function(reply)
                    if type(reply) ~= "table" then
                        reply = { ok = false, level = "error", note = "No reply from the server." }
                    end
                    RevertFeedback(reply.note, reply.level or (reply.ok and "success" or "warning"))
                end)
            end })
    end)
    revertRegistered = (ok and res ~= false)
    if revertRegistered then
        deps.Log("Revert button callback registered.")
    else
        deps.Warn("Revert button registration failed (" .. tostring(res) .. "); will retry when MCM opens.")
    end
    return revertRegistered
end

-- CLIENT keybinding registration. MCM >= 1.19 required for MCM.Keybinding;
-- an older/absent MCM degrades to a logged no-op (same pattern as McmPresent()).
-- Call this from Ext.Events.SessionLoaded (client) so the MCM global is present
-- (review M2: top-level registration can race MCM's own API injection).
-- deps: { Log, Warn, Forward(cmd, arg) }  -- Forward = BootstrapClient ForwardForTarget
local KEY_TO_CMD = {
    key_cycle_body  = { cmd = "cyclebody", arg = nil },
    key_set_vanilla = { cmd = "setbody",   arg = "vanilla" },
    key_set_sbbf    = { cmd = "setbody",   arg = "sbbf" },
    key_set_bcb     = { cmd = "setbody",   arg = "bcb" },
}
function M.InstallKeybindings(deps)
    if not McmPresent() then deps.Log("MCM not detected; hotkeys idle."); return end
    local ok, err = pcall(function()
        if type(MCM) ~= "table" or type(MCM.Keybinding) ~= "table"
            or type(MCM.Keybinding.SetCallback) ~= "function" then
            error("MCM.Keybinding.SetCallback missing (MCM < 1.19?)")
        end
        local n = 0
        for id, spec in pairs(KEY_TO_CMD) do
            MCM.Keybinding.SetCallback(id, function(_e)
                -- target is resolved by ForwardForTarget (controlled character)
                deps.Forward(spec.cmd, spec.arg)
            end)
            n = n + 1
        end
        deps.Log(("Hotkey callbacks registered (%d)."):format(n))
    end)
    if not ok then deps.Warn("Hotkey registration failed: " .. tostring(err)) end
end

return M
