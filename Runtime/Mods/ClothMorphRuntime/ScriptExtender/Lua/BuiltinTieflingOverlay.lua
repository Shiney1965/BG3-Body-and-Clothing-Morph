-- EXPERIMENTAL Tiefling garment refit overlay merge (v1.4 wave 2).
--
-- BodyFamilyEquipRace.RegisterFamilyRefits is all-or-nothing per family: its
-- first unresolved target VisualResource rejects the WHOLE map AND calls
-- Registry.UnregisterBodyFamily, so a single bad garment target would cost the author
-- the three Tiefling bodies (BodyFamilyEquipRace.lua:35-43, 57-61).  This module
-- therefore pre-resolves every EXPERIMENTAL target with Ext.Resource.Get and
-- drops the misses -- one warning each -- before the map is handed to the
-- bridge.  Native rows are copied through untouched and always win a key
-- collision, so the worst case for the overlay is "no visible change".

local M = {}

local MODES = { "vanilla", "sbbf", "bcb" }

local function lc(value) return tostring(value or ""):lower() end

-- BG3SE requires Ext.Require during module startup: the one-argument form reads
-- the global ModuleUUID, which the extender sets only for the duration of a
-- bootstrap and clears immediately afterwards.  A lazy require from inside
-- EnsureRegistered (reached from SessionLoaded / LevelGameplayStarted /
-- SavegameLoaded) would therefore ALWAYS fail, and the pcall would silently
-- turn the whole overlay into a no-op.  Load it here, at file scope, and retain
-- it -- the same hoist-and-retain pattern as TattooPolicy.lua:7-14 and
-- Shared.lua:57-58.  A missing file does not raise; it returns no values, so
-- both shapes are handled.
local OverlayRefits = nil
if Ext ~= nil and type(Ext.Require) == "function" then
    local ok, module = pcall(Ext.Require, "BuiltinTieflingClothing.lua")
    if ok and type(module) == "table" and type(module.Refits) == "table" then
        OverlayRefits = module.Refits
    end
end

local function defaultResolver(target)
    local resolved = false
    pcall(function() resolved = Ext.Resource.Get(target, "Visual") ~= nil end)
    return resolved
end

local function noop() end

-- BuildMergedRefits(baseRefits, overlay, resolver, warn) -> merged, dropped, applied
--
--   baseRefits  the native map (BuiltinTieflingData.Refits); copied, never mutated.
--   overlay     { [mode] = { [source_vr] = private_visual_id } } or nil.
--   resolver    function(targetId) -> truthy when the VisualResource exists.
--               Defaults to Ext.Resource.Get(id, "Visual").
--   warn        function(message); called at most once per distinct problem.
--
--   merged      a fresh plain table safe to hand to RegisterFamilyRefits.
--   dropped     array of { mode, source_vr, target, reason } for every overlay
--               row that did NOT make it in.
--   applied     count of overlay rows that DID make it in.
--
-- A mode whose native map is missing or not a table is passed through exactly
-- as it was, so the bridge's own rejection of a malformed native map is not
-- masked by this merge.
function M.BuildMergedRefits(baseRefits, overlay, resolver, warn)
    resolver = type(resolver) == "function" and resolver or defaultResolver
    warn = type(warn) == "function" and warn or noop

    local merged, dropped, applied = {}, {}, 0
    local warned = {}
    local function warnOnce(key, message)
        if warned[key] == nil then
            warned[key] = true
            warn(message)
        end
    end
    local function drop(mode, source, target, reason)
        dropped[#dropped + 1] = { mode = mode, source_vr = source, target = target, reason = reason }
    end

    if type(baseRefits) ~= "table" then
        warnOnce("base", "experimental overlay skipped: native refit map is not a table")
        return baseRefits, dropped, applied
    end

    -- Carry any key the native map has, including ones outside MODES, so the
    -- merged table is a superset-preserving copy rather than a rewrite.
    for key, value in pairs(baseRefits) do merged[key] = value end

    local overlayOk = type(overlay) == "table"
    if not overlayOk then
        warnOnce("module", "experimental clothing overlay unavailable; native refits only")
    end

    for _, mode in ipairs(MODES) do
        local nativeMap = baseRefits[mode]
        if type(nativeMap) ~= "table" then
            merged[mode] = nativeMap
            if overlayOk then
                warnOnce("mode|" .. mode,
                    "experimental overlay skipped for " .. mode .. ": native map is not a table")
            end
        else
            local map, seen = {}, {}
            for from, to in pairs(nativeMap) do
                map[from] = to
                seen[lc(from)] = true
            end
            merged[mode] = map

            local overlayMap = overlayOk and overlay[mode] or nil
            if overlayOk and type(overlayMap) ~= "table" then
                warnOnce("overlaymode|" .. mode,
                    "experimental overlay has no " .. mode .. " map; native refits only for that mode")
            elseif overlayMap ~= nil then
                for from, to in pairs(overlayMap) do
                    local source, target = tostring(from), tostring(to)
                    if lc(source) == "" or lc(target) == "" then
                        drop(mode, source, target, "blank")
                        warnOnce("blank|" .. mode .. "|" .. source,
                            "experimental refit dropped (" .. mode .. "): blank VR key or target")
                    elseif seen[lc(source)] then
                        drop(mode, source, target, "native-wins")
                        warnOnce("dup|" .. mode .. "|" .. lc(source),
                            "experimental refit ignored (" .. mode .. "): " .. source
                                .. " already has a target for this mode; the existing one wins")
                    elseif resolver(target) then
                        map[source] = target
                        seen[lc(source)] = true
                        applied = applied + 1
                    else
                        drop(mode, source, target, "unresolved")
                        warnOnce("miss|" .. mode .. "|" .. lc(target),
                            "experimental refit dropped (" .. mode .. "): " .. source .. " -> " .. target
                                .. " (VisualResource unresolved; native bodies unaffected)")
                    end
                end
            end
        end
    end

    return merged, dropped, applied
end

-- Convenience wrapper for BuiltinTiefling.lua.  Uses the overlay data captured
-- at module load; absence is not an error.
function M.MergeExperimental(baseRefits, warn)
    return M.BuildMergedRefits(baseRefits, OverlayRefits, nil, warn)
end

-- Test seam only: lets the harness prove that a lazily-required overlay would
-- have been lost.  Production never calls this.
function M.HasOverlayData()
    return OverlayRefits ~= nil
end

return M
