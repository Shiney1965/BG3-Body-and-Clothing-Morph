-- ClothMorphRuntime / HumanUnderwearRegister.lua  (v1.4 unit 4, 2026-09-11)
--
-- Registers the built-in human-family underwear refits (BuiltinHumanUnderwear.lua)
-- through the mature runtime's external-refit API, EquipRace.RegisterExternalRefits:
-- resolve-before-flip, base rows win a collision, unresolved targets are queued and
-- retried at LevelGameplayStarted.  Called from BootstrapServer's SessionLoaded
-- handler right after the BCBPak probe and before the blanket pass.
--
-- Vanilla rows exist only to beat BCBPak's in-place redefinition of the vanilla
-- VisualResources, so they are registered ONLY when BCBPak is present -- the same
-- rule class-1 follows through the BASE_VANILLA gate in EquipRace.lua. (v4.29: or
-- Eve Body Global, which redefines them too: EquipRace.NeedsVanillaCopies.)
--
-- BG3SE requires Ext.Require during module startup (the one-argument form reads the
-- global ModuleUUID, cleared once a bootstrap returns), so the data module is
-- required here at FILE SCOPE and retained -- the same hoist-and-retain pattern as
-- TattooPolicy.lua and BuiltinTieflingOverlay.lua.  A missing file returns no
-- values rather than raising, so both shapes are handled.

local M = {}

local Data = nil
if Ext ~= nil and type(Ext.Require) == "function" then
    local ok, module = pcall(Ext.Require, "BuiltinHumanUnderwear.lua")
    if ok and type(module) == "table" and type(module.Refits) == "table" then
        Data = module
    end
end

function M.HasData()
    return Data ~= nil
end

local function countRows(map)
    local n = 0
    if type(map) == "table" then
        for _ in pairs(map) do n = n + 1 end
    end
    return n
end

-- Register(equipRace) -> "registered" | "no-data" | "no-api", plus the maps table
-- that was handed over (for diagnostics / tests).
function M.Register(equipRace)
    if Data == nil then return "no-data", nil end
    if type(equipRace) ~= "table" or type(equipRace.RegisterExternalRefits) ~= "function" then
        return "no-api", nil
    end
    local maps = { sbbf = Data.Refits.sbbf, bcb = Data.Refits.bcb }
    local needsVanilla = false
    pcall(function() needsVanilla = equipRace.NeedsVanillaCopies() == true end)
    if needsVanilla then maps.vanilla = Data.Refits.vanilla end
    local info = {
        credit = Data.Info and Data.Info.credit or nil,
        unit = Data.Info and Data.Info.unit or nil,
        rows = countRows(maps.vanilla) + countRows(maps.sbbf) + countRows(maps.bcb),
    }
    equipRace.RegisterExternalRefits(Data.SourceName or "BuiltinHumanUnderwear", maps, info)
    return "registered", maps
end

return M
