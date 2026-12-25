-- Native ordinary-female Tiefling BT1 registration on existing lifecycle hooks.

local Data = Ext.Require("BuiltinTieflingData.lua")
local Registry = Ext.Require("BodyFamilyRegistry.lua")
local Bridge = Ext.Require("BodyFamilyEquipRace.lua")
-- EXPERIMENTAL (v1.4 wave 2): optional garment refit overlay.  A missing or
-- broken module leaves native registration byte-for-byte as it behaves today.
local overlayOk, Overlay = pcall(Ext.Require, "BuiltinTieflingOverlay.lua")
local M = {}
local complete = false
local lastRefusal = nil

local function lc(value) return tostring(value or ""):lower() end

local function Log(msg)
    pcall(function() Ext.Utils.Print("[ClothMorphRuntime:BuiltinTiefling] " .. tostring(msg)) end)
end

local function Warn(msg)
    pcall(function() Ext.Utils.PrintWarning("[ClothMorphRuntime:BuiltinTiefling] " .. tostring(msg)) end)
end

-- Refusals are retried at the next lifecycle event; log each distinct reason once
-- so a persistent failure is visible in the SE log without spamming every event.
local function refuse(reason, hint)
    if lastRefusal ~= reason then
        lastRefusal = reason
        Warn("native tif_f_bt1 registration not applied: " .. tostring(reason)
            .. (hint and (" (" .. hint .. ")") or ""))
    end
    return false, reason
end

local function loadOrderState()
    local order
    local ok = pcall(function() order = Ext.Mod.GetLoadOrder() end)
    if not ok or type(order) ~= "table" then return nil, false end
    local seen = 0
    local legacy = lc(Data.LegacyModuleUuid)
    for _, uuid in ipairs(order) do
        seen = seen + 1
        if lc(uuid) == legacy then return true, true end
    end
    return false, seen > 0
end

local function resourcesPresent()
    for _, profile in pairs(Data.BodyFamily.profiles) do
        local visual, ccsv
        pcall(function() visual = Ext.Resource.Get(profile.visual, "Visual") end)
        pcall(function()
            ccsv = Ext.StaticData.Get(profile.ccsv, "CharacterCreationSharedVisual")
        end)
        if visual == nil or ccsv == nil then return false end
    end
    return true
end

function M.EnsureRegistered()
    if complete then return true, "already-registered" end

    local legacyLoaded, readable = loadOrderState()
    if not readable then return refuse("load-order-unavailable") end
    if legacyLoaded then
        return refuse("legacy-provider-loaded",
            "remove ClothMorphTieflingBT1_TEST.pak to use the built-in Tiefling bodies")
    end

    local existing = Registry.GetProvider(Data.BodyFamily.familyId)
    if existing ~= nil and existing.sourceName ~= Data.SourceName then
        return refuse("family-owned-by:" .. tostring(existing.sourceName))
    end
    if not resourcesPresent() then return refuse("resource-absent") end

    local bodyOk, bodyResult = pcall(
        Registry.RegisterBodyFamily, Data.SourceName, Data.BodyFamily)
    if not bodyOk or bodyResult ~= true then
        return refuse("body-registration-failed")
    end

    -- Overlay targets are pre-resolved and misses dropped inside
    -- BuildMergedRefits; RegisterFamilyRefits rejects the whole map and
    -- unregisters the bodies on its first unresolved target.  The summary
    -- line is the positive signal: 0 applied means the overlay did nothing.
    local refits = Data.Refits
    if overlayOk and type(Overlay) == "table" then
        local mergeOk, merged, dropped, applied = pcall(Overlay.MergeExperimental, Data.Refits, Warn)
        if mergeOk and type(merged) == "table" then
            refits = merged
            Log(("experimental clothing overlay: %d applied, %d dropped")
                :format(applied or 0, dropped and #dropped or 0))
        end
    end

    local refitOk, refitResult = pcall(
        Bridge.RegisterFamilyRefits,
        Data.SourceName,
        Data.BodyFamily.familyId,
        refits,
        Data.RefitInfo)
    if not refitOk or refitResult ~= true then
        pcall(Registry.UnregisterBodyFamily, Data.SourceName, Data.BodyFamily.familyId)
        return refuse("refit-registration-failed")
    end

    complete = true
    lastRefusal = nil
    Log("native tif_f_bt1 registered by " .. tostring(Data.SourceName)
        .. " (built-in Tiefling BT1 Vanilla/SBBF/BCB bodies, no BCBPak dependency; Runtime 1.4.7.0)")
    return true, "registered"
end

return M
