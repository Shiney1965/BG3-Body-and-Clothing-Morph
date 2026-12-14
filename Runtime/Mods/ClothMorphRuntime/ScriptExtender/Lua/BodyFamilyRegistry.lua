-- ClothMorphRuntime test-only body-family registry.
--
-- This module is deliberately narrower than the existing HUM_F registry.  It
-- recognizes exactly the ordinary feminine Tiefling tuple approved for the
-- pilot and rejects every other tuple.  Providers must register the canonical
-- identities below; a typo or scope expansion fails closed before a body or
-- EquipmentRace write can occur.

local M = {}

local function Log(msg)
    Ext.Utils.Print("[ClothMorphRuntime:BodyFamilyRegistry] " .. tostring(msg))
end
local function Warn(msg)
    Ext.Utils.PrintWarning("[ClothMorphRuntime:BodyFamilyRegistry] " .. tostring(msg))
end
local function lc(v) return tostring(v or ""):lower() end

local OFFICIAL = {
    id = "tif_f_bt1",
    parentRace = "b6dccbed-30f3-424b-a181-c4540cf38197",
    aliases = {
        ["b6dccbed-30f3-424b-a181-c4540cf38197"] = true,
        ["3f30547c-248c-4781-b0e3-6ef2ab99426b"] = true,
        ["b03bdf0f-876d-4567-a0a3-28627319c919"] = true,
        ["88d0d219-9dcb-462b-aab6-ccf31eeee2e3"] = true,
    },
    bodyType = "1",
    bodyShape = "0",
    sourceEquipRace = "cf421f4e-107b-4ae6-86aa-090419c624a5",
    fallbackEquipRace = "71180b76-5752-4a97-b71f-911a69197f58",
    minted = {
        vanilla = "0f09bfaa-52b2-5ad5-a489-545cdd1a6ce7",
        sbbf = "c4ab884e-1184-5bd7-b67e-ee3a28a883fd",
        bcb = "e1371ee6-3c97-544b-b644-e3033021d187",
    },
}

local providers = {}

local function moduleLoaded(uuid)
    local wanted = lc(uuid)
    if wanted == "" then return true end
    local found, seen = false, 0
    local ok = pcall(function()
        for _, loaded in ipairs(Ext.Mod.GetLoadOrder() or {}) do
            seen = seen + 1
            if lc(loaded) == wanted then found = true; break end
        end
    end)
    -- An unusable load-order response is not evidence that the dependency is
    -- present.  The profile therefore remains unavailable (fail closed).
    return ok and seen > 0 and found
end

function M.ResolveOfficialFamily(race, bodyType, bodyShape)
    if tostring(bodyType) ~= OFFICIAL.bodyType then return nil end
    if tostring(bodyShape) ~= OFFICIAL.bodyShape then return nil end
    if not OFFICIAL.aliases[lc(race)] then return nil end
    return OFFICIAL.id
end

function M.GetOfficialDefinition()
    return OFFICIAL
end

local function validProfile(choice, profile)
    if type(profile) ~= "table" then return false, "profile-not-table" end
    if lc(profile.ccsv) == "" or lc(profile.visual) == "" then
        return false, "missing-ccsv-or-visual"
    end
    if lc(profile.equipmentRace) ~= lc(OFFICIAL.minted[choice]) then
        return false, "wrong-equipment-race"
    end
    return true
end

-- RegisterBodyFamily is intentionally idempotent for one provider module.  A
-- second provider cannot silently replace a live family registration.
function M.RegisterBodyFamily(sourceName, spec)
    sourceName = tostring(sourceName or "")
    if sourceName == "" or type(spec) ~= "table" then
        Warn("RegisterBodyFamily: missing source/spec")
        return false
    end
    if tostring(spec.familyId) ~= OFFICIAL.id then
        Warn("RegisterBodyFamily: unapproved family id " .. tostring(spec.familyId))
        return false
    end
    if lc(spec.sourceEquipRace) ~= lc(OFFICIAL.sourceEquipRace) then
        Warn("RegisterBodyFamily: source EquipmentRace mismatch")
        return false
    end
    if tostring(spec.bodyType) ~= OFFICIAL.bodyType
       or tostring(spec.bodyShape) ~= OFFICIAL.bodyShape then
        Warn("RegisterBodyFamily: body tuple mismatch")
        return false
    end
    if type(spec.profiles) ~= "table" then
        Warn("RegisterBodyFamily: profiles missing")
        return false
    end
    for _, choice in ipairs({ "vanilla", "sbbf", "bcb" }) do
        local ok, why = validProfile(choice, spec.profiles[choice])
        if not ok then
            Warn("RegisterBodyFamily: " .. choice .. " rejected: " .. tostring(why))
            return false
        end
    end
    local existing = providers[OFFICIAL.id]
    if existing ~= nil and existing.sourceName ~= sourceName then
        Warn("RegisterBodyFamily: family already owned by " .. tostring(existing.sourceName))
        return false
    end
    providers[OFFICIAL.id] = {
        sourceName = sourceName,
        moduleUuid = lc(spec.moduleUuid),
        profiles = spec.profiles,
    }
    Log("registered " .. OFFICIAL.id .. " from " .. sourceName)
    return true
end

function M.GetProvider(familyId)
    return providers[tostring(familyId or "")]
end

function M.UnregisterBodyFamily(sourceName, familyId)
    familyId = tostring(familyId or "")
    local existing = providers[familyId]
    if existing == nil then return true end
    if existing.sourceName ~= tostring(sourceName or "") then
        Warn("UnregisterBodyFamily: provider owner mismatch")
        return false
    end
    providers[familyId] = nil
    Warn("unregistered incomplete provider " .. familyId .. " from " .. tostring(sourceName))
    return true
end

function M.ResolveProfile(familyId, choice)
    local provider = M.GetProvider(familyId)
    if provider == nil then return nil, "provider-not-registered" end
    local profile = provider.profiles[tostring(choice or "")]
    if profile == nil then return nil, "choice-not-registered" end
    if profile.requiredModUuid ~= nil and not moduleLoaded(profile.requiredModUuid) then
        return nil, "required-mod-absent"
    end
    local visualExists, ccsvExists = false, false
    pcall(function() visualExists = Ext.Resource.Get(profile.visual, "Visual") ~= nil end)
    pcall(function()
        ccsvExists = Ext.StaticData.Get(profile.ccsv, "CharacterCreationSharedVisual") ~= nil
    end)
    if not visualExists or not ccsvExists then return nil, "resource-absent" end
    return profile, "ok"
end

function M.IsMintedEquipmentRace(value)
    value = lc(value)
    for _, guid in pairs(OFFICIAL.minted) do
        if value == lc(guid) then return true end
    end
    return false
end

function M.SafeSourceEquipmentRace()
    return OFFICIAL.sourceEquipRace
end

return M


