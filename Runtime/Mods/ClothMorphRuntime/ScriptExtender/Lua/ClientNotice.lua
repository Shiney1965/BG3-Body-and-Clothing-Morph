-- ===========================================================================
-- ClothMorphRuntime / ClientNotice.lua   (v4.26-dev2 = Runtime 1.4.5.0 dev)
-- ---------------------------------------------------------------------------
-- CLIENT side of the notices the server asks for with the net message
-- { cmd = "cm_notice", id = <notice id>, char = <character guid>, scope = "char" | "all", name = <character name> | nil }.
-- Pure logic with injected dependencies (no Ext, no Osi; ASCII only).
--
-- The notice goes to Mod Configuration Menu's notification window when MCM offers
-- one for this mod (Mods.ClothMorphRuntime.NotificationManager), else to this
-- client's console.
-- ===========================================================================

local M = {}

M.NOTICES = {
    gith_hide_markings = {
        title = "Body and Clothing Morph",
        message = "Hide on SBBF/BCB also removes a Githyanki's natural body markings.\n"
            .. "The game draws those markings the same way as tattoos, so they cannot be kept while tattoos are hidden.",
    },
    -- v4.29 (1.4.7): Eve Body (or its Gith sibling) is on for a character this mod has a body on. perCharacter: MCM
    -- stores "shown" per id, so each character gets an id of her own. <name> = data.name, or the text below.
    evebody_both_on = {
        title = "Body and Clothing Morph",
        message = "Eve Body is also switched on for <name>.\nBody and Clothing Morph is in control now.\n"
            .. "To use only one of them, switch the other off for <name>, then save and load the game.",
        perCharacter = true,
    },
}

-- Options for MCM's window. `duration` closes the window by itself, and MCM stores
-- "shown" when it closes; displayOnceOnly then keeps it from coming back on this PC.
-- dontShowAgainButton must stay false: with the button MCM ignores displayOnceOnly.
-- Without `duration` (and without the button) the window could never be closed.
M.OPTIONS = { displayOnceOnly = true, dontShowAgainButton = false, duration = 25 }

local function copy(t)
    local out = {}
    for k, v in pairs(t) do out[k] = v end
    return out
end

-- deps = { getControlTarget = fn() -> guid | nil, normGuid = fn(value) -> guid | nil,
--          getNotificationManager = fn() -> table | nil, log = fn(msg), warn = fn(msg) }
-- Returns "window" | "console" | "filtered" | "unknown".
function M.Handle(data, deps)
    if type(data) ~= "table" or type(deps) ~= "table" then return "unknown" end
    local notice = M.NOTICES[tostring(data.id)]
    if notice == nil then return "unknown" end
    if data.scope ~= "all" then
        -- about one character's body pick: only for the client that controls that character
        -- (fails closed when the controlled character or the notice's character is unknown)
        local mine, a, b = nil, nil, nil
        pcall(function() mine = deps.getControlTarget() end)
        pcall(function() a = deps.normGuid(data.char) end)
        pcall(function() b = deps.normGuid(mine) end)
        if mine == nil or data.char == nil or a == nil or a ~= b then return "filtered" end
    end
    local id = tostring(data.id)
    if notice.perCharacter then id = id .. "_" .. tostring(data.char) end
    local message = notice.message:gsub("<name>", function() return data.name or "one of your characters" end)
    local manager = nil
    pcall(function() manager = deps.getNotificationManager() end)
    if type(manager) == "table" and type(manager.ShowWarning) == "function" then
        -- dot call: MCM's injected functions take (id, title, message, options). MCM changes the
        -- options table it is given, so it gets a copy.
        local ok = pcall(manager.ShowWarning, id, notice.title, message, copy(M.OPTIONS))
        if ok then
            pcall(deps.log, "notice '" .. tostring(data.id) .. "' passed to the MCM notification window")
            return "window"
        end
    end
    local flat = message:gsub("\n", " ")
    pcall(deps.warn, notice.title .. ": " .. flat)
    return "console"
end

return M
