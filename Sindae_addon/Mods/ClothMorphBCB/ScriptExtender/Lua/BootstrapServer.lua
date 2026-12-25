-- ClothMorphBCB / BootstrapServer.lua  (GENERATED — Add-on 1, 154 garments)
-- Registers the full BCB (KEL) refit map into the base Body and Clothing Morph runtime (v4.16+)
-- via RegisterExternalRefits. The runtime validates every minted id before flipping
-- (resolve-before-flip); if this pak's content half is missing, items keep their BCB look.
local VERSION = "ClothMorphBCB v1.0 (154-garment Add-on 1)"
local function Log(m)  Ext.Utils.Print("[ClothMorphBCB] " .. tostring(m)) end
local function Warn(m) Ext.Utils.PrintWarning("[ClothMorphBCB] " .. tostring(m)) end
local Maps = Ext.Require("RefitMaps.lua")
local okMI, MapsImported = pcall(Ext.Require, "RefitMapsImported.lua")
local okMU, MapsUniqueTav = pcall(Ext.Require, "RefitMapsUniqueTav.lua")
local okMO, Outfits = pcall(Ext.Require, "RefitTemplates.lua")
local function CountMap(t) local n=0 for _ in pairs(t or {}) do n=n+1 end return n end
Ext.Events.SessionLoaded:Subscribe(function()
    local runtime = Mods and Mods.ClothMorphRuntime
    if runtime == nil or runtime.RegisterExternalRefits == nil then
        Warn("Body and Clothing Morph runtime v4.16+ not found - refits NOT registered (items keep "
            .. "their original BCB look). Enable ClothMorphRuntime v4.16+ ABOVE this mod.")
        return
    end
    local info = {
        sourceModUuid = "1d24059d-ff23-4a79-8892-57c85d512416",  -- BCBPak (Sindae)
        credit = "BCB clothing meshes by Sindae (BCBPak), used with credit; vanilla/SBBF fits by this project.",
    }
    local ok, err = pcall(function()
        runtime.RegisterExternalRefits("BCBAddon1", Maps.ADDON1_REFIT_BY_VR, info)
    end)
    -- Keep the selected body under these (mostly skimpy/sheer) BCB garments instead of stripping it,
    -- so the deformed garment matches the body. Default KEEP for all (review S4): a sheer never strips.
    if runtime.RegisterExternalRevealing ~= nil then
        pcall(function() runtime.RegisterExternalRevealing({
        "493db0b5-e93a-4b72-96e9-d14d33f45dac",
        "08ec4075-b108-4b57-8be8-6806c5e81a85",
        "0ec9ae06-4a33-4199-aefb-99f470a80026",
        "ba99fd2a-2672-4df6-bb7a-26c81e1fb329",
        "723aad1b-1f9b-43bb-a6ac-7e448333041f",
        "54b80dff-6f78-4df2-86ae-fb9017e20e1a",
        "0f47d24c-a514-4cc1-bb66-c3ecc026ce72",
        "b6176f3e-9096-45b0-bbbd-f6b451ab25e9",
        "97bfbc80-d912-43e3-8cad-9a6986d74f74",
        "2c0747dc-bf04-4bfc-82f1-8635deea67ad",
        "791b6162-8abe-4f6b-86d4-1c8b0db24fba",
        "5c72f825-304e-4ebd-bcc4-a9858837f90a",
        "e597dc9c-2ee9-4b69-9992-7d9b587470b6",
        "b37d4967-0844-4059-99b4-a9b3d5b36fc8",
        "642791df-9648-4778-b96e-65157a72775d",
        "1598dc9e-2ae9-483a-ba49-b9e42069a971",
        "1d029ed1-e939-4f0d-897a-8c0c90c60f8a",
        "9a18dccc-6399-4b33-80a6-5b27f3033ec1",
        "b25940ad-572d-c8b5-db22-c5fb0183f0e6",
        "70d6a5f3-8a5e-4df9-ac13-68a939067156",
        "1ccd5d72-439a-44d3-aa04-ddc469ef58a7",
        "2dab700e-66b2-48b1-8296-d6b88778226f",
        "77766801-b007-4715-852d-651802a76341",
        "df977906-32e2-43e0-bbe7-010e89130623",
        "d1956bac-e791-4307-b4e5-457a4d78fce1",
        "8e698e5c-2790-4f24-9f13-34ac5301fe22",
        "a4b81607-b619-46de-9ce5-dc879365e7ac",
        "10ded9a3-776e-4d4f-8a1f-8ea8a5b6a0dd",
        "9d211226-379d-47c7-aa9e-b434b754502e",
        "be05a5e3-60c5-462d-a400-816af0cf7039",
        "89ab0d47-fbd0-4c69-b38d-3374ba5498bc",
        "610954ae-7bd9-4d6d-8058-c286455f038a",
        "7dc594dc-267c-43f4-a0cd-9c0f4f7cb6c3",
        "b42ff26e-05a9-4fdf-91c9-652eca4bf047",
        "934ccc1c-87e1-41b6-91b1-10c167710fb0",
        "5db168b7-5ece-4a5f-82a1-e4ff2d0ae3b6",
        "7baa91e1-5cb1-48c7-9f30-c9b195b6e024",
        "34d3675f-1b92-4092-8c59-310702c6b2df",
        "804ac718-5eed-428a-a548-6195bd8c2972",
        "868e6099-e2b3-ef31-b539-c07b5ad8ff4f",
        "ea63dcb3-c7fd-4ab2-9eb7-a86ecad956f4",
        "28e73910-a0e4-42a3-936d-7a8f8bf9652e",
        "eb9c1173-075d-4172-970f-db833842cd5f",
        "6c5d076c-4cdb-4240-81e9-677eafbdcd0d",
        "f5314e63-5ee5-4423-bd99-882ee35f9d86",
        "e57bddb0-f1f4-4a7b-81d7-d444e6ed976b",
        "3dec6818-3b81-4154-9ece-a75a6975d09b",
        "4f8629b3-3552-44cf-a7fc-16284535962c",
        "c80c450e-bf7b-415a-a95f-3c178238b86c",
        "4a600e65-6f8f-5c60-abcc-e58ab2b23e83",
        "0b3f7953-c353-46a7-91a7-9746b79d9694",
        "f929b32e-0f3d-4785-b89e-c35a08494155",
        "cc822525-4b46-46d5-893e-e2d4b6583af3",
        "2768082e-4b67-49f9-8b38-eb7cf4267365",
        "6b2d0067-5977-4577-885c-7578b6ac5a58",
        "06ef2ad2-cb1d-42bf-8b6f-bd3f71acc878",
        "fc6beadd-47d1-4d88-bb6f-ced410c3fbfd",
        "c6cb2214-7000-42c1-9e13-e33262ca6ed1",
        "3a61b46d-1200-4f68-b50e-5417f915a9fe",
        "acd0cdde-338a-494d-ad07-3fdb1d5a446d",
        "f54a5f90-0fa1-405c-82d7-d3a2668a400d",
        "9e24219b-ebb9-41f2-a64e-e28ea976cecd",
        "19ddfbfc-1cf7-48ed-84fe-ee309571d04a",
        "fd260a63-ca7a-4ba5-a323-49a1107b561e",
        "5b8ac7b8-5ead-45e3-bf75-bf7eb42aed85",
        "7b7b9d06-ab54-43f4-ae12-58548fadb37b",
        "e8990893-e7a9-41a2-a025-434d7ae232ca",
        "41472e56-3fff-47eb-a7db-6756bc9f1cae",
        "fa76e796-d91c-483f-8c91-9bd27ef8fed9",
        "d816fa88-851a-40ac-aac9-2e4a150504a3",
        "a534e410-86f6-4bf3-accf-0526cb0b29f6",
        "8305932e-3ecb-43a3-99cc-d087063c4037",
        "00cedd6b-b661-4f9b-b8fd-bfecb1f80a49",
        "fcef6c8c-567d-489d-ac92-0bb3de205583",
        "0990aac2-5e87-4079-ab66-1e6c4a57d5d7",
        "d3926cec-edb9-4a71-ac9d-d9e2f76a2bab",
        "0990qqc2-5e87-4079-ab66-1e6c4a57d5d7",
        "f2ed5369-b141-4574-8d99-3980fb59431f",
        "56738ad3-dbf9-4b63-899f-f2cc8ff9f721",
        "8d862b08-9e70-429b-9c57-fc7456b8cba7",
        "ca8721da-a849-4c70-a0d5-327fb470b143",
        "7d1fe50a-f481-4a76-8a18-299c34a47241",
        "5ea017ed-4aea-4e2a-8172-525b0b5f20f9",
        "50e11adc-f991-480a-b4a1-4187a693de11",
        "8c17569a-64e9-4944-93dc-a3377e9fbc99",
        "b648c521-e8b7-4ebe-a0a4-80cbab4e7352",
        "02e18434-de67-47d7-9854-37ead3d49e4c",
        "541b9415-1992-47c8-85e0-4b81a1238aa3",
        "d774735a-1752-4d83-bc2f-17dfe6dc0e37",
        "0e7e2bf3-216c-4686-8cd7-bc13baca2ec4",
        "dc6c6c15-e926-40dc-8b4d-0154cdb57cd6",
        "a6696174-0fa5-4fbb-8c9c-f423f390c953",
        "d4870193-2c2b-4b3f-be24-a8cb90076f67",
        "65d9a3e0-aa30-4e70-8471-d4512553a8d4",
        "a7fd4a01-05cc-43eb-941b-8a6be36296e1",
        "ffa77918-e700-470a-99bf-90c32a5a915b",
        "c3cb7b25-2ce2-40ca-82fb-177313aca3a9",
        "9dd89790-b8c4-49b5-913d-1ba65119e3cc",
        "a8aa7e82-921e-4bfa-9509-9281866fcce7",
        "38dea210-88bc-46b3-953e-c53814892cba",
        "fc99487f-669f-4802-aca9-6726c730615d",
        "697e369b-879f-4564-a720-81a515aa0c58",
        "c9bbbdfb-05cc-4ab0-867c-169065b88fc8",
        "f99ffede-f8d3-4c3a-984a-41a49070e7d0",
        "ab435188-a86d-4a5f-b9e5-604dab041501",
        "f8437c26-ff28-4641-b186-ce7f638b4347",
        "75124e23-301e-403c-a5ba-89b8e8d8ea89",
        "5cbffb44-0cfa-4e54-9b29-e08114405065",
        "68c98f42-069c-4ba8-8d6c-76fcdd5c210b",
        "96b07390-ab7f-4cd9-819a-8f4e3d5c90fa",
        "40cb0f91-aa67-4442-a148-4b1b2ed73007",
        "6a730b89-c406-4511-9629-838628b69317",
        "3087fbfb-c540-494b-94ce-2ab1cdfbbd44",
        "07509bf2-3fcd-4d33-864e-aca4970e475c",
        "a313acf8-9573-4bf8-9f33-473fb6ddb026",
        "2b1a8121-52d9-42d9-8de8-7999fabc5eed",
        "ab909c8f-da2b-4bb0-bfb6-25837505cd9a",
        "e299b696-bc91-4536-8908-d6d492ef2dc0",
        "9396ed3b-74e9-4977-9dfb-412fb7d7bbea",
        "9296ed3b-74e9-4977-9dfb-412fb7d7bbea",
        "133f869a-8b1e-428e-9abd-b32a337fa80f",
        "d53801ab-8e41-43f8-a936-d5eeda50a1f8",
        "5db09e11-e6d0-4a38-a3d7-a39fba030783",
        "b89899b9-e714-457a-a93c-faadab4a2c8e",
        "f3f81275-5f01-4ac5-97d6-8ca4bc9094a4",
        "09dac758-959e-4b04-9bc5-89e0d971bfb0",
        "c907c893-2c17-4e64-94c8-d083a300be14",
        "9f74665a-e3e1-4c08-9c26-d0a6117d9a39",
        "a6c7128e-b104-4f13-9bda-e17638db4a3a",
        "76267ec2-f9ea-4718-b7d0-ab965b56c80e",
        "38bcf9ac-de5b-4506-8645-4b73deb634fd",
        "94e718e9-8992-312f-dc73-082846ac972e",
        "ff23a9db-f8fe-4f2e-ac1c-f495dd825702",
        "7920e353-201f-49fa-b585-a3ef05c2bd04",
        "2d3c6fed-707c-4c21-92b3-e05898bd7ac8",
        "81c7c8bb-32e0-4549-9066-f61c6affc78b",
        "3643e605-51d8-43dd-acf8-2dd450112e96",
        "99054aad-7390-4001-aa5d-f11e2c696e36",
        "85e54a16-2a0c-4e90-a679-6b04c63f3250",
        "0e340e56-7b96-40c2-84c9-2707ebd98a26",
        "dca2628a-3692-41fd-9354-0ef18d99251a",
        "bb79934a-4d0d-4c76-afec-1aaa154f278a",
        "0520b1ad-0658-434c-9868-a7143f35ea8f",
        "1f13ab32-b016-4f31-ac95-2c6f2368ab63",
        "130c2381-05f2-4f02-b4cd-b236aaaadcb3",
        "a4dd0d57-7b2e-49fe-bf04-88c32848b875",
        "1534c973-9b8f-4ce3-92df-2d320710101c",
        "194c7148-6df8-4fbf-a6e0-8332f205e0af",
        "480f2efd-14f6-45e8-af35-0020884f27d2",
        "d6369061-ff6d-4349-84fd-bbbd73c3e0c9",
        "f8053f30-585e-4fa0-ba7e-d17eb6273244",
        "5af92749-b177-4a30-b1b4-a783be35bb82",
        "2dac0afc-beaa-4de1-9338-b2391b9d2d0b",
        "1bc777ea-608c-bac0-76ed-60c052040089",
        }) end)
    else
        Warn("runtime lacks RegisterExternalRevealing (older runtime) - revealing garments may show base body.")
    end
    if ok then
        Log(("%s loaded: registered (vanilla=%d sbbf=%d bcb=%d)"):format(
            VERSION, CountMap(Maps.ADDON1_REFIT_BY_VR.vanilla),
            CountMap(Maps.ADDON1_REFIT_BY_VR.sbbf), CountMap(Maps.ADDON1_REFIT_BY_VR.bcb)))
    else
        Warn("registration failed: " .. tostring(err))
    end
    -- Sindae's Imported Outfits (optional second source). Registered only when that mod is in
    -- the load order; the probe fails closed (an error, an empty or non-table load order, or an
    -- absent mod registers nothing). Its map file is loaded under pcall so it cannot affect BCBAddon1.
    local IMPORTED_UUID = "096665c7-75aa-4747-9548-6ccafba985c8"
    local function ImportedSourcePresent()
        local okLo, loadOrder = pcall(function() return Ext.Mod.GetLoadOrder() end)
        if not okLo or type(loadOrder) ~= "table" then return false, "probe failed (no load order)" end
        local seen, first = 0, nil
        for _, u in ipairs(loadOrder) do
            seen = seen + 1
            if first == nil then first = tostring(u) end
            if tostring(u):lower() == IMPORTED_UUID then return true end
        end
        if seen == 0 then return false, "probe failed (empty load order)" end
        return false, ("absent (%d modules, first %s)"):format(seen, tostring(first))
    end
    if not okMI or type(MapsImported) ~= "table" then
        Warn("SindaeImported1: RefitMapsImported.lua failed to load; nothing registered: " .. tostring(MapsImported))
    else
        local impPresent, impWhy = ImportedSourcePresent()
        if impPresent then
            -- A row is skipped when its source VR now resolves to a different GR2 than the one the refit
            -- was built from (the mod updates without changing its Version64). A source VR that does not
            -- resolve yet is kept: the Runtime retries and drops it itself. The mesh content cannot be checked.
            local mapsUse, changed = {}, 0
            for choice, rows in pairs(MapsImported.IMPORTED_REFIT_BY_VR) do
                local t = {}
                for vid, refit in pairs(rows) do
                    local want = MapsImported.IMPORTED_SOURCE and MapsImported.IMPORTED_SOURCE[vid]
                    local base
                    pcall(function()
                        local res = Ext.Resource.Get(tostring(vid), "Visual")
                        if res ~= nil and res.SourceFile ~= nil then
                            local sf = tostring(res.SourceFile):gsub("\\", "/")
                            base = (sf:match("([^/]+)$") or sf):gsub("%.[Gg][Rr]2$", "")
                        end
                    end)
                    if base ~= nil and want ~= nil and base ~= want then changed = changed + 1 else t[vid] = refit end
                end
                mapsUse[choice] = t
            end
            local okI, retI = pcall(function()
                return runtime.RegisterExternalRefits("SindaeImported1", mapsUse, {
                    sourceModUuid = IMPORTED_UUID,  -- Sindae's Imported Outfits (Sindae)
                    credit = "Imported Outfits meshes by Sindae (Sindae's Imported Outfits), used with credit; vanilla/SBBF/BCB fits by this project.",
                })
            end)
            if okI then
                if runtime.RegisterExternalRevealing ~= nil then
                    pcall(function() runtime.RegisterExternalRevealing(MapsImported.IMPORTED_REVEALING) end)
                end
                Log(("SindaeImported1: Sindae's Imported Outfits present; registered (vanilla=%d sbbf=%d bcb=%d keepBody=%d sourceChanged=%d returned=%s)"):format(
                    CountMap(mapsUse.vanilla), CountMap(mapsUse.sbbf), CountMap(mapsUse.bcb),
                    #MapsImported.IMPORTED_REVEALING, changed, tostring(retI)))
            else
                Warn("SindaeImported1 registration failed (keep-body ids not registered): " .. tostring(retI))
            end
        elseif tostring(impWhy):sub(1, 12) == "probe failed" then
            Warn("SindaeImported1: source-mod " .. tostring(impWhy) .. "; failing closed, nothing registered")
        else
            Log("SindaeImported1: Sindae's Imported Outfits " .. tostring(impWhy) .. "; registered nothing")
        end
    end
    -- BCB Unique Tav Data (optional third source). Registered only when that mod is in the load order; the
    -- probe fails closed. Its rows point at visuals of the base Body and Clothing Morph pak (its Vanilla clone /
    -- SBBF refit of the same Larian garment); no mesh of this add-on is used. Its map file is loaded under
    -- pcall so it cannot affect BCBAddon1 or SindaeImported1.
    local UNIQUETAV_UUID = "28c82588-4ad0-4907-afac-6567817c6b13"
    local function UniqueTavPresent()
        local okLo, loadOrder = pcall(function() return Ext.Mod.GetLoadOrder() end)
        if not okLo or type(loadOrder) ~= "table" then return false, "probe failed (no load order)" end
        local seen, first = 0, nil
        for _, u in ipairs(loadOrder) do
            seen = seen + 1
            if first == nil then first = tostring(u) end
            if tostring(u):lower() == UNIQUETAV_UUID then return true end
        end
        if seen == 0 then return false, "probe failed (empty load order)" end
        return false, ("absent (%d modules, first %s)"):format(seen, tostring(first))
    end
    if not okMU or type(MapsUniqueTav) ~= "table" or type(MapsUniqueTav.UNIQUETAV_REFIT_BY_VR) ~= "table" then
        Warn("BCBUniqueTav1: RefitMapsUniqueTav.lua failed to load; nothing registered: " .. tostring(MapsUniqueTav))
    else
        local utPresent, utWhy = UniqueTavPresent()
        if utPresent then
            -- A row is skipped when its source VR now resolves to a different GR2 than the one it was checked
            -- against (the mod updates without changing its Version64). A source VR that does not resolve yet
            -- is kept: the Runtime validates the target itself (resolve-before-flip).
            local mapsUse, changed = {}, 0
            for choice, rows in pairs(MapsUniqueTav.UNIQUETAV_REFIT_BY_VR) do
                local t = {}
                for vid, refit in pairs(rows) do
                    local want = MapsUniqueTav.UNIQUETAV_SOURCE and MapsUniqueTav.UNIQUETAV_SOURCE[vid]
                    local base
                    pcall(function()
                        local res = Ext.Resource.Get(tostring(vid), "Visual")
                        if res ~= nil and res.SourceFile ~= nil then
                            local sf = tostring(res.SourceFile):gsub("\\", "/")
                            base = (sf:match("([^/]+)$") or sf):gsub("%.[Gg][Rr]2$", "")
                        end
                    end)
                    if base ~= nil and want ~= nil and base ~= want then changed = changed + 1 else t[vid] = refit end
                end
                mapsUse[choice] = t
            end
            local okU, retU = pcall(function()
                return runtime.RegisterExternalRefits("BCBUniqueTav1", mapsUse, {
                    sourceModUuid = UNIQUETAV_UUID,  -- BCB Unique Tav Data (Sindae)
                    credit = "BCB Unique Tav Data by Sindae, used with credit; these rows show the base mod's vanilla/SBBF fits of the same Larian garments.",
                })
            end)
            if okU then
                -- Keep-body only for the listed keys (their target visuals do not hide the Torso slot) and only
                -- when the key's rows were registered.
                local keep = {}
                for _, id in ipairs(MapsUniqueTav.UNIQUETAV_REVEALING or {}) do
                    if (mapsUse.vanilla or {})[id] ~= nil or (mapsUse.sbbf or {})[id] ~= nil then keep[#keep + 1] = id end
                end
                if runtime.RegisterExternalRevealing ~= nil then
                    pcall(function() runtime.RegisterExternalRevealing(keep) end)
                end
                Log(("BCBUniqueTav1: BCB Unique Tav Data present; registered (vanilla=%d sbbf=%d bcb=%d keepBody=%d sourceChanged=%d returned=%s)"):format(
                    CountMap(mapsUse.vanilla), CountMap(mapsUse.sbbf), CountMap(mapsUse.bcb),
                    #keep, changed, tostring(retU)))
            else
                Warn("BCBUniqueTav1 registration failed (keep-body ids not registered): " .. tostring(retU))
            end
        elseif tostring(utWhy):sub(1, 12) == "probe failed" then
            Warn("BCBUniqueTav1: source-mod " .. tostring(utWhy) .. "; failing closed, nothing registered")
        else
            Log("BCBUniqueTav1: BCB Unique Tav Data " .. tostring(utWhy) .. "; registered nothing")
        end
    end
    -- Per-outfit rows (1.4.7) for outfits of BCBPak and BCB Unique Tav Data built on re-cut base-game pieces. Keyed on the
    -- outfit, because the visual ids are shared with other items. All rows go in one call; the rows of a source mod that is
    -- not in the load order are left out, and an unusable load order registers nothing. The runtime itself checks the live
    -- SourceFile of every piece before it uses a row.
    if not okMO or type(Outfits) ~= "table" or type(Outfits.ROWS) ~= "table" or type(Outfits.SOURCES) ~= "table" then
        Warn("BCBOutfits1: RefitTemplates.lua failed to load; nothing registered: " .. tostring(Outfits))
    elseif runtime.RegisterExternalTemplateRefits == nil then
        Log("BCBOutfits1: this Body and Clothing Morph is older than 1.4.7 and has no per-outfit refits; registered nothing")
    else
        local loaded, seen = {}, 0
        pcall(function()
            for _, u in ipairs(Ext.Mod.GetLoadOrder() or {}) do seen = seen + 1; loaded[tostring(u):lower()] = true end
        end)
        local rows, names = {}, {}
        for _, id in ipairs({ "bcbpak", "uniquetav" }) do
            local src = Outfits.SOURCES[id]
            if src ~= nil and loaded[src.uuid] then
                names[#names + 1] = src.name
                for _, r in ipairs(Outfits.ROWS) do
                    if r.source == id then
                        rows[#rows + 1] = { template = r.template, choice = r.choice, sourcePrefix = src.prefix,
                            map = r.map, sources = r.sources, keepBody = r.keepBody, families = r.families }
                    end
                end
            end
        end
        if seen == 0 then
            Warn("BCBOutfits1: load order not readable; failing closed, nothing registered")
        elseif #rows == 0 then
            Log("BCBOutfits1: neither BCBPak nor BCB Unique Tav Data is loaded; registered nothing")
        else
            local okO, retO = pcall(function()
                return runtime.RegisterExternalTemplateRefits("BCBOutfits1", rows, {
                    credit = "Outfits by Sindae (BCBPak, BCB Unique Tav Data), used with credit; vanilla/SBBF fits by this project.",
                })
            end)
            if okO then
                Log(("BCBOutfits1: %s present; %d per-outfit row(s) handed over (returned=%s)"):format(
                    table.concat(names, " + "), #rows, tostring(retO)))
            else
                Warn("BCBOutfits1 registration failed: " .. tostring(retO))
            end
        end
    end
end)
