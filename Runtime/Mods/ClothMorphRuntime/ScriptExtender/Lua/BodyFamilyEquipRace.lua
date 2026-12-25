-- ClothMorphRuntime test-only EquipmentRace bridge for registered body families.
-- Template injection is completed before a character is flipped.  Templates
-- without a family-specific array copy the exact source array; registered VR
-- replacements are applied only when the source VR is an exact map key.

local Registry = Ext.Require("BodyFamilyRegistry.lua")
local EquipRace = Ext.Require("EquipRace.lua")
local Shared = Ext.Require("Shared.lua")   -- 1.4.5 RC3: one body-shape rule (Shared.ReadCharStats)
local M = {}

local function Log(msg)
    Ext.Utils.Print("[ClothMorphRuntime:BodyFamilyEquipRace] " .. tostring(msg))
end
local function Warn(msg)
    Ext.Utils.PrintWarning("[ClothMorphRuntime:BodyFamilyEquipRace] " .. tostring(msg))
end
local function lc(v) return tostring(v or ""):lower() end

local VISUAL_SLOTS = { "Breast", "VanityBody", "Cloak", "Helmet", "Gloves", "Boots", "Underwear" }
local registrations = {}
local passDone = {}
local passRevision = {}

local function owner(familyId)
    return registrations[tostring(familyId or "")]
end

function M.RegisterFamilyRefits(sourceName, familyId, maps, info)
    sourceName = tostring(sourceName or "")
    familyId = tostring(familyId or "")
    local provider = Registry.GetProvider(familyId)
    if provider == nil or provider.sourceName ~= sourceName then
        Warn("RegisterFamilyRefits: body family must be registered by the same provider first")
        return false
    end
    local function reject(message)
        Warn(message)
        registrations[familyId] = nil
        passDone[familyId] = nil
        passRevision[familyId] = nil
        Registry.UnregisterBodyFamily(sourceName, familyId)
        return false
    end
    if type(maps) ~= "table" then
        return reject("RegisterFamilyRefits: maps missing")
    end
    local normalized = {}
    for _, choice in ipairs({ "vanilla", "sbbf", "bcb" }) do
        normalized[choice] = {}
        if type(maps[choice]) ~= "table" then
            return reject("RegisterFamilyRefits: missing " .. choice .. " map")
        end
        for from, to in pairs(maps[choice]) do
            if lc(from) == "" or lc(to) == "" then
                return reject("RegisterFamilyRefits: blank VR key")
            end
            local target = tostring(to)
            local resolved = false
            pcall(function() resolved = Ext.Resource.Get(target, "Visual") ~= nil end)
            if not resolved then
                return reject("RegisterFamilyRefits: unresolved target VR " .. target)
            end
            normalized[choice][lc(from)] = target
        end
    end
    registrations[familyId] = {
        sourceName = sourceName,
        maps = normalized,
        info = info or {},
    }
    passDone[familyId] = nil
    passRevision[familyId] = nil
    Log("registered exact refit maps for " .. familyId .. " from " .. sourceName)
    return true
end

local function getTemplate(char)
    local template
    pcall(function()
        local entity = Ext.Entity.Get(char)
        if entity ~= nil and entity.ServerCharacter ~= nil then
            template = entity.ServerCharacter.Template
        end
    end)
    return template
end

function M.ReadEquipRace(char)
    local template = getTemplate(char)
    if template == nil then return nil end
    local value
    pcall(function() value = tostring(template.EquipmentRace) end)
    return value
end

local function effectiveVisuals(equipment, sourceRace, fallbackRace)
    local function readArray(race)
        if lc(race) == "" then return nil end
        local array
        pcall(function() array = equipment.Visuals[lc(race)] end)
        if array == nil then return nil end
        local out = {}
        local ok = pcall(function()
            for _, visual in ipairs(array) do out[#out + 1] = tostring(visual) end
        end)
        -- An empty explicit Tiefling array is deliberately absent so the
        -- Human Female fallback can supply the source without concatenation.
        if not ok or #out == 0 then return nil end
        return out
    end
    return readArray(sourceRace) or readArray(fallbackRace)
end

-- v4.28 (1.4.7): templateId = the item's root template; the indices a per-template rule decided
-- (EquipRace.BuildMappedArray) are not replaced by this provider's map.
-- familyId: a per-template row that does not name this family is ignored (its mesh was not measured on this body).
local function buildArray(registration, choice, source, templateId, familyId)
    local mature, matureChanged, decided = EquipRace.BuildMappedArray(choice, source, templateId, familyId)
    local map = registration.maps[choice]
    local out, providerChanged = {}, false
    for index, original in ipairs(source) do
        local replacement = map[lc(original)]
        if replacement ~= nil and not (decided ~= nil and decided[index]) then
            out[index] = replacement
            providerChanged = true
        else
            out[index] = mature[index]
        end
    end
    return out, (matureChanged or providerChanged)
end

-- checkStale (v4.28, the blanket pass only): see EquipRace.IsListedOutfit.
local function injectTemplate(familyId, choice, template, overwrite, checkStale)
    local registration = owner(familyId)
    local definition = Registry.GetOfficialDefinition()
    if registration == nil or definition.id ~= familyId or template == nil then return "skipped" end
    local equipment
    pcall(function() equipment = template.Equipment end)
    if equipment == nil or equipment.Visuals == nil then return "skipped" end
    local minted = definition.minted[choice]
    if minted == nil then return "skipped" end
    local existing
    pcall(function() existing = equipment.Visuals[minted] end)
    local keepExisting = existing ~= nil and not overwrite
    if keepExisting and not (checkStale and EquipRace.IsListedOutfit(template, choice, familyId)) then return "present" end
    local source = effectiveVisuals(equipment, definition.sourceEquipRace, definition.fallbackEquipRace)
    if source == nil then return keepExisting and "present" or "skipped" end
    local templateId = nil
    pcall(function() templateId = tostring(template.Id) end)
    local array, changed = buildArray(registration, choice, source, templateId, familyId)
    if keepExisting then return EquipRace.SameArray(existing, array) and "present" or "stale" end
    local ok = pcall(function() equipment.Visuals[minted] = array end)
    if not ok then return "skipped" end
    return changed and "refit" or "injected"
end

function M.RunBlanketPass(familyId, choice, force)
    familyId, choice = tostring(familyId or ""), tostring(choice or "")
    local revision = EquipRace.GetMappingRevision()
    local stale = passDone[familyId] ~= nil and passDone[familyId][choice]
        and passRevision[familyId] ~= nil and passRevision[familyId][choice] ~= revision
    if passDone[familyId] ~= nil and passDone[familyId][choice] and not force and not stale then
        return true, false
    end
    local profile = Registry.ResolveProfile(familyId, choice)
    if profile == nil or owner(familyId) == nil then
        Warn("RunBlanketPass: provider/profile unavailable for " .. familyId .. "/" .. choice)
        return false
    end
    local all
    local ok = pcall(function() all = Ext.Template.GetAllRootTemplates() end)
    if not ok or all == nil then return false end
    local total, refit, copied, skipped = 0, 0, 0, 0
    EquipRace.TakeDecisionLines("")   -- v4.28: count this pass only
    local rebuild = force or stale
    for _, template in pairs(all) do
        local isItem = false
        pcall(function() isItem = template.TemplateType == "item" end)
        if isItem then
            total = total + 1
            local result = injectTemplate(familyId, choice, template, rebuild, not rebuild)
            if result == "stale" then
                Log(("BlanketPass(%s/%s): arrays from before this load differ from the present rules; rebuilding all.")
                    :format(familyId, choice))
                return M.RunBlanketPass(familyId, choice, true)
            end
            if result == "refit" then refit = refit + 1
            elseif result == "injected" then copied = copied + 1
            elseif result == "skipped" then skipped = skipped + 1 end
        end
    end
    passDone[familyId] = passDone[familyId] or {}
    passRevision[familyId] = passRevision[familyId] or {}
    passDone[familyId][choice] = true
    passRevision[familyId][choice] = EquipRace.GetMappingRevision()
    Log(("BlanketPass(%s/%s): total=%d refit=%d copied=%d skipped=%d")
        :format(familyId, choice, total, refit, copied, skipped))
    for _, line in ipairs(EquipRace.TakeDecisionLines("BlanketPass(" .. familyId .. "/" .. choice .. ")")) do Log(line) end   -- v4.28
    return true, true
end

local function injectEquipped(familyId, choice, itemGuid)
    local template
    pcall(function()
        local entity = Ext.Entity.Get(itemGuid)
        if entity ~= nil and entity.ServerItem ~= nil then template = entity.ServerItem.Template end
    end)
    return injectTemplate(familyId, choice, template, false)
end

local function sweepEquipped(familyId, choice, char)
    for _, slot in ipairs(VISUAL_SLOTS) do
        local item
        pcall(function() item = Osi.GetEquippedItem(char, slot) end)
        if item ~= nil and item ~= "" then injectEquipped(familyId, choice, item) end
    end
end

-- v4.26 (1.4.5, final review A-S2): what the worn items show for EquipmentRace key `minted`: one
-- text per visual slot item (its id and its template's array under that key; "-" when the template
-- has no such array; "?" when the item's template cannot be read). Equal texts before and after the
-- pass and the sweep, and no "?", = no worn item's visuals changed.
local function wornArrays(char, minted)
    local out = {}
    for _, slot in ipairs(VISUAL_SLOTS) do
        local item
        pcall(function() item = Osi.GetEquippedItem(char, slot) end)
        if item ~= nil and item ~= "" then
            local text = "?"
            pcall(function()
                local template = Ext.Entity.Get(item).ServerItem.Template
                if template == nil then return end
                text = "-"
                local equipment = template.Equipment
                local visuals = equipment and equipment.Visuals or nil
                local array = visuals and visuals[minted] or nil
                if array ~= nil then
                    local parts = {}
                    for _, visual in ipairs(array) do parts[#parts + 1] = tostring(visual) end
                    text = "=" .. table.concat(parts, ",")
                end
            end)
            out[#out + 1] = slot .. ":" .. tostring(item) .. text
        end
    end
    return table.concat(out, ";")
end

function M.RefreshEquipment(char)
    local items = {}
    for _, slot in ipairs(VISUAL_SLOTS) do
        pcall(function()
            local item = Osi.GetEquippedItem(char, slot)
            if item ~= nil and item ~= "" then items[#items + 1] = item end
        end)
    end
    for _, item in ipairs(items) do pcall(function() Osi.Unequip(char, item) end) end
    local function equipAgain()
        for _, item in ipairs(items) do pcall(function() Osi.Equip(char, item) end) end
    end
    if #items > 0 then
        local timerOk = pcall(function() Ext.Timer.WaitFor(250, equipAgain) end)
        if not timerOk then equipAgain() end
    end
end

local function readFamily(char)
    local race, bodyType, bodyShape
    pcall(function()
        local entity = Ext.Entity.Get(char)
        local stats = entity and entity.CharacterCreationStats or nil
        if stats ~= nil then
            -- 1.4.5 RC3: through Shared.ReadCharStats (same body-shape rule everywhere).
            local r, bt, bs = Shared.ReadCharStats(entity)
            race = tostring(r)
            bodyType = tostring(bt)
            bodyShape = tostring(bs)
        end
    end)
    return Registry.ResolveOfficialFamily(race, bodyType, bodyShape)
end

-- SetClothed writes only after the exact family tuple, provider profile, refit
-- registration, and blanket pass all succeed.
-- v4.26 (1.4.5, final review A-S2): opts.loadReapply (the load re-apply) skips the unequip /
-- re-equip when nothing changed: the live EquipmentRace already is this choice's and no worn item's
-- array under it changed (or appeared) through the blanket pass and the sweep of this call. Then it
-- returns true, "current". Any other case refreshes, as before.
function M.SetClothed(char, choice, record, opts)
    if char == nil or record == nil then return false end
    local familyId = readFamily(char)
    if familyId == nil or owner(familyId) == nil then return false end
    local profile = Registry.ResolveProfile(familyId, choice)
    if profile == nil then return false end
    local template = getTemplate(char)
    if template == nil then return false end
    local current = M.ReadEquipRace(char)
    local game = EquipRace.NoteForeignRace(current, record)   -- v4.29: another body mod's race -> the game race behind it
    if record.FamilyOrigEquipRace == nil and not Registry.IsMintedEquipmentRace(current) then
        record.FamilyOrigEquipRace = game
    end
    if record.FamilyOrigEquipRace == nil then
        record.FamilyOrigEquipRace = Registry.SafeSourceEquipmentRace()
        Warn("SetClothed: recovered missing original to canonical ordinary Tiefling EquipmentRace")
    end
    local loadReapply = type(opts) == "table" and opts.loadReapply == true
    local minted = Registry.GetOfficialDefinition().minted[choice]
    -- the load re-apply hands in the snapshot taken before ANY character's pass (shared templates)
    local before = loadReapply and (opts.before or wornArrays(char, minted)) or nil
    if not M.RunBlanketPass(familyId, choice, false) then return false end
    sweepEquipped(familyId, choice, char)
    local ok = pcall(function() template.EquipmentRace = profile.equipmentRace end)
    if not ok then return false end
    record.BodyFamilyId = familyId
    record.FamilyClothedChoice = choice
    if loadReapply and lc(current) == lc(profile.equipmentRace) then
        local after = wornArrays(char, minted)
        if before == after and not after:find("?", 1, true) then return true, "current" end
    end
    M.RefreshEquipment(char)
    return true
end

function M.Restore(char, record)
    if char == nil or record == nil then return false end
    local template = getTemplate(char)
    if template == nil then return false end
    local target = record.FamilyOrigEquipRace or Registry.SafeSourceEquipmentRace()
    target = EquipRace.RestoreTarget(char, M.ReadEquipRace(char), record, target)   -- v4.29; nil = not our clothes, write nothing
    local ok = target == nil or pcall(function() template.EquipmentRace = target end)
    if not ok then return false end
    record.FamilyClothedChoice = nil
    record.BodyFamilyId = nil
    if target ~= nil then M.RefreshEquipment(char) end
    return true
end

function M.RecoverUnavailable(char, record, requestedChoice, restoreBody)
    if char == nil or record == nil then return false end
    local preferred = tostring(requestedChoice or record.Choice or record.FamilyClothedChoice or "")
    if preferred == "" then preferred = nil end
    local bodyOk = true
    if type(restoreBody) == "function" then
        bodyOk = pcall(restoreBody)
    end
    local clothedOk = M.Restore(char, record)
    record.Choice = "vanilla"
    record.AppliedCcsv = nil
    record.DesiredCcsv = nil
    record.Reverted = true
    record.UnavailableFamilyChoice = preferred
    if not bodyOk then Warn("RecoverUnavailable: base-body cleanup callback failed") end
    return bodyOk and clothedOk
end

function M.ReapplyAll(bodies, reason)
    local count, current = 0, 0
    -- v4.26 (1.4.5): every character's worn arrays BEFORE the first pass / sweep of this call, so a
    -- template shared or rebuilt by an earlier character's call still counts as a change for the next.
    local befores = {}
    for char, record in pairs(bodies or {}) do
        if record.BodyFamilyId ~= nil and record.FamilyClothedChoice ~= nil then
            pcall(function()
                befores[char] = wornArrays(char, Registry.GetOfficialDefinition().minted[record.FamilyClothedChoice])
            end)
        end
    end
    for char, record in pairs(bodies or {}) do
        if record.BodyFamilyId ~= nil and record.FamilyClothedChoice ~= nil then
            local ok, how = M.SetClothed(char, record.FamilyClothedChoice, record,
                { loadReapply = true, before = befores[char] })
            if ok then
                count = count + 1
                if how == "current" then current = current + 1 end
            end
        end
    end
    if count > 0 then
        Log("ReapplyAll(" .. tostring(reason) .. "): " .. tostring(count) .. " (" .. tostring(current)
            .. " already on their EquipmentRace with unchanged worn visuals, not re-equipped)")
    end
    return count
end

-- v4.26 (1.4.5, final review A-S2): build the blanket pass of every (family, choice) the save's
-- records use, at SessionLoaded (as the human pass is), so the load re-apply finds it built. Only
-- for a family whose refits are registered and whose profile resolves; silent otherwise (the pass is
-- then built at the load re-apply, as before). Returns the number of passes run.
function M.PreloadPasses(bodies)
    local seen, n = {}, 0
    for _, record in pairs(bodies or {}) do
        local familyId, choice = record.BodyFamilyId, record.FamilyClothedChoice
        if familyId ~= nil and choice ~= nil then
            local key = tostring(familyId) .. "|" .. tostring(choice)
            if not seen[key] then
                seen[key] = true
                if owner(familyId) ~= nil and Registry.ResolveProfile(familyId, choice) ~= nil then
                    if M.RunBlanketPass(familyId, choice, false) then n = n + 1 end
                end
            end
        end
    end
    return n
end

function M.OnEquipped(item, char, record)
    if record == nil or record.BodyFamilyId == nil or record.FamilyClothedChoice == nil then return end
    local ok, rebuilt = M.RunBlanketPass(record.BodyFamilyId, record.FamilyClothedChoice, false)
    local result = injectEquipped(record.BodyFamilyId, record.FamilyClothedChoice, item)
    if ok and rebuilt then
        M.RefreshEquipment(char)
    elseif result == "refit" or result == "injected" then
        pcall(function() Osi.Unequip(char, item) end)
        local function equipAgain() pcall(function() Osi.Equip(char, item) end) end
        local timerOk = pcall(function() Ext.Timer.WaitFor(250, equipAgain) end)
        if not timerOk then equipAgain() end
    end
end

return M



