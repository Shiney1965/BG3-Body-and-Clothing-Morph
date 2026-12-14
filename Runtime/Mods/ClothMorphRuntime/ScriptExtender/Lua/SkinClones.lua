-- ===========================================================================
-- ClothMorphRuntime / SkinClones.lua   (v4.26-dev2 elfkin-hide = Runtime 1.4.5.0 dev, 2026-12-11)
-- ---------------------------------------------------------------------------
-- Pure data + helpers for the skin-family bodies (no Osi, no Ext; ASCII only).
-- GENERATED from the asset id records, TattooPolicy.lua VARIANTS and the game-data
-- CharacterVisual scans. Do not hand-edit.
--
-- WHY: the game gives High Elf / Wood Elf / Drow female player characters the body
-- ELF_F_NKD_Body_A (same mesh as the human one, elf skin material), and Shadowheart
-- and the generic elder female body (Jaheira and other elder-body characters) their
-- own skin materials. The mod's SBBF / BCB / Vanilla bodies (and
-- the tattoo variants) all carry the HUMAN skin material, so every body pick gave
-- these characters human skin. Family "elder" = 691326d2 HUM_F_NKD_Elder_Body_A;
-- its asset ids keep their _JAHEIRA names. 1.4.4 ships a clone of each plain body per skin
-- family (same meshes, that family's game material) and SetBaseBody writes the
-- clone when the character's ORIGINAL body is one of the three game bodies below.
-- The original body, not the race, decides it. Minthara: her companion CharacterVisual
-- 383236f9 (S_GOB_DrowCommander) uses the elf body; her Elves_Female_Drow_Minthara /
-- Vanity / CINE / TEMP visuals use the human body db6e5918.
-- v4.26-dev: for the tattoo setting "Hide on SBBF/BCB" each family also has a hide
-- body per shape: the same mesh, with a copy of the family's game material whose
-- shader tattoo switch (doDrawTattoo) is off.
-- v4.26-dev2: the Tiefling and Githyanki SBBF / BCB bodies get a hide twin the same way
-- (RACE_HIDE_BY_VR): the same mesh, with a copy of the race's game body material whose
-- tattoo switch is off. They are not skin-family clones: the race decides, through the
-- plain body the body pick resolves to. The Vanilla bodies of both races have no twin.
-- v4.26 (1.4.5 RC3): the female Tiefling Vanilla / SBBF / BCB bodies also get a KAVT-atlas
-- twin (RACE_KAVT_BY_VR) with KAVT installed and its body loading for the visual. Hand-added (RC3 patch script).
-- ===========================================================================

local M = {}

-- Game body VisualResource -> skin family (the clones mirror these bodies' materials).
M.FAMILY_BY_GAME_BODY = {
    ["9e43f0e4-d063-d85c-87b4-470d569645db"] = "elf",
    ["ddfaee83-10c4-92bb-dbbc-30c92c506d54"] = "shadowheart",
    ["691326d2-1506-970a-2ca4-ebc84b64c877"] = "elder",
}

-- family -> shape -> clone body VisualResource (ids.json; all 9 live in this pak).
M.CLONE_VR = {
    elf = { sbbf = "74680e69-2ac1-5f08-baef-9430a553a711", bcb = "ed51e1df-c589-5950-aa20-c44e549005bc", vanilla = "045ef500-afcb-5b7c-a3e8-6309336e5bfd" },
    shadowheart = { sbbf = "707d5748-b06f-577e-bd03-fc87ec5aeeba", bcb = "5572490e-a8fd-5cca-8305-5776a6bbe6e4", vanilla = "d58fd523-27ab-5165-a665-ffa845a483d4" },
    elder = { sbbf = "22f58fda-7c0c-5717-a86f-d476988ba118", bcb = "35d92407-a0f3-586e-804f-de9535737758", vanilla = "692d4fc5-e71b-5a31-8218-ea3719bb8bd8" },
}

-- family -> shape -> clone CCSV (CCSV fallback path only; no Vanilla CCSV exists).
M.CLONE_CCSV = {
    elf = { sbbf = "02a89792-7b68-5dd2-9c9c-b783282d005d", bcb = "74dc7552-9ab5-5bea-bb4b-0300a59234c2" },
    shadowheart = { sbbf = "a0d0b0d5-b0d6-5605-98b1-81e816cdd873", bcb = "e126c85d-b222-59fc-b204-78bfe2b79f76" },
    elder = { sbbf = "93163460-e4e0-597e-9a12-f743e0257073", bcb = "ebc8e0bc-962d-5224-9aaa-181bc5382762" },
}

-- v4.26-dev: family -> shape -> hide body VisualResource (tattoo setting "Hide on SBBF/BCB").
-- No Vanilla entry: the tattoo setting does not apply to the Vanilla choice.
M.HIDE_CLONE_VR = {
    elf = { sbbf = "f094f5fa-e654-5d93-9df6-7705d2b1d901", bcb = "327e8034-2ce0-5c60-8745-e6226b1a2f7b" },
    shadowheart = { sbbf = "1e1f1ad7-da2b-5394-bc36-1da5078ed9e2", bcb = "ed48e3e5-8d74-5141-9545-ce479af2d5df" },
    elder = { sbbf = "39e88704-e2bf-5387-950d-dbd808bff3af", bcb = "60941151-4b3c-53d7-87b6-5fef41af8c55" },
}

-- family -> shape -> hide CCSV (CCSV fallback path only).
M.HIDE_CLONE_CCSV = {
    elf = { sbbf = "8e633eee-30f7-5030-b00a-8e85f83fadc2", bcb = "8fe4be9c-0af1-5032-b57e-75f7d65a8372" },
    shadowheart = { sbbf = "a4d72348-b0b7-528c-96c2-74385400544e", bcb = "f35ce034-6eea-548a-8bfc-c7c34bfee52e" },
    elder = { sbbf = "6f7fba98-6a09-504b-829c-f5f5fcbfc42b", bcb = "fc4ed5e1-f7c1-5357-9944-37aca8915cf2" },
}

-- family -> the material of its hide bodies (this pak) and the game material it copies
-- (the plain clones' material; always present, so it tells whether materials can be read).
M.HIDE_MATERIAL = {
    elf = "52caae7e-ecc7-5df7-874e-aa0b704eefd7",
    shadowheart = "148e3c6a-766d-5958-b6d8-ad6fb181f3c5",
    elder = "01e9aecd-9754-5b9f-a41e-a9d1e6f21a99",
}
M.GAME_MATERIAL = {
    elf = "80567441-dafe-b6c6-4873-aa67bff518bc",
    shadowheart = "07dc85eb-6215-8151-9a21-b611b1d5407a",
    elder = "e7260f5d-9e1d-b339-bb9b-ba58afbf9e44",
}

-- The human-skinned body VisualResources the swap applies to, by shape: the 14
-- TattooPolicy VARIANTS VRs (plain + 12 tattoo variants) and the minted vanilla body.
M.SHAPE_OF_TARGET_VR = {
    ["051703e5-669c-57f3-859f-ab06101e415b"] = "bcb",
    ["07abdc8d-38a9-567e-ad49-06ef524410e4"] = "sbbf",
    ["3bc12bd9-6c5e-5067-a20f-b17e45647a10"] = "vanilla",
    ["43cbec32-9f3a-5309-8616-b26c143da176"] = "bcb",
    ["5d74e497-f089-51e6-9275-ee0d9232a144"] = "bcb",
    ["672a9c38-ba20-4872-a072-ba7f23f58f06"] = "sbbf",
    ["70ff0599-08f3-5f69-9a52-fdd6b6e949a1"] = "sbbf",
    ["74131131-2167-5e3c-a9d1-e6f18cab4ee5"] = "bcb",
    ["a1bf2bef-d41b-5953-8a0a-6285a41b62e4"] = "sbbf",
    ["c708499a-3482-5299-8231-ee4eba09f5d9"] = "bcb",
    ["caea64ea-6079-5bf5-a84d-feb2f7535e94"] = "bcb",
    ["d4f7c24b-2db1-5a7b-9efa-90e192116377"] = "sbbf",
    ["e34429bf-b0d5-5a3b-af8e-3d4e38bf004c"] = "bcb",
    ["ecc64f43-99dc-5706-ba04-1158391257e0"] = "sbbf",
    ["f5ea4731-c402-5548-ac5b-2b79f11c6b17"] = "sbbf",
}
M.PLAIN_VR = {
    sbbf = "672a9c38-ba20-4872-a072-ba7f23f58f06",
    bcb = "74131131-2167-5e3c-a9d1-e6f18cab4ee5",
    vanilla = "3bc12bd9-6c5e-5067-a20f-b17e45647a10",
}

-- The human-skinned CCSVs (TattooPolicy VARIANTS CCSVs; BodyRegistry's HUM_F CCSVs are the plain ones).
M.SHAPE_OF_CCSV = {
    ["3b4fc8f9-8ce2-583f-8835-4117935e2b49"] = "bcb",
    ["543d0b1a-72f9-5458-8b55-abe3161ebbf4"] = "bcb",
    ["5b351a42-516b-520a-8493-2e3be97f926f"] = "bcb",
    ["61bcdb4f-b05c-52a3-ab21-64ef788331b5"] = "bcb",
    ["63a631a5-6765-5ef9-befb-85e5a8e8e87d"] = "sbbf",
    ["70971573-07de-5071-8a86-1f65b71a71e7"] = "sbbf",
    ["866d7b74-ab5c-5690-8bc6-314c86bc3750"] = "bcb",
    ["8fad947b-075c-53df-b887-e786bb4b2f3f"] = "bcb",
    ["9a07df63-f3a7-516f-b209-d2e26c35ef14"] = "sbbf",
    ["a22009cd-b9e9-55b1-8295-f89a0ede1bf6"] = "sbbf",
    ["d51dd1ab-2f74-5389-8c06-98c7e7f98854"] = "sbbf",
    ["d711f7ca-30b6-5b9b-9e9f-537ab9af8cd7"] = "sbbf",
    ["e3643939-b718-50b4-be1f-849ca54c2f68"] = "sbbf",
    ["fe01f8f7-814e-5c2e-9829-a0467fd5a6ce"] = "bcb",
}
M.PLAIN_CCSV = {
    sbbf = "a22009cd-b9e9-55b1-8295-f89a0ede1bf6",
    bcb = "fe01f8f7-814e-5c2e-9829-a0467fd5a6ce",
}

-- CharacterVisual -> its game body, for the case where the original body is not
-- known (B1: after a save load the CharacterVisual can already hold one of this mod's
-- bodies). The caller uses it only without KAVT (DetectEnvironment == "none") and
-- only when no player-body replacer body for that CharacterVisual is loaded.
M.GAME_BODY_BY_CV = {
    ["d67bd924-3c1f-c33a-5298-feca5bbdc284"] = "9e43f0e4-d063-d85c-87b4-470d569645db", -- Elves_Female_High_Player_f08563b3-748d-4783-837b-b8620bc60b2
    ["69c6d55e-2faa-16a0-f0bd-7e3dce4529cf"] = "9e43f0e4-d063-d85c-87b4-470d569645db", -- Elves_Female_Wood_Player_50e44ccc-28a0-44eb-998e-f085f7fe8f7
    ["187188d8-929a-d800-d5c3-33453a8cc25a"] = "9e43f0e4-d063-d85c-87b4-470d569645db", -- Elves_Female_Drow_Lolth_Player_e285d7b5-6b09-4857-89aa-a91e9
    ["27b58c9a-5efa-e736-d81e-98d124a6bb8a"] = "9e43f0e4-d063-d85c-87b4-470d569645db", -- Elves_Female_Drow_Seldarine_Player_7a727073-1f49-4396-b899-b
    ["763f7f7d-0e5b-de5a-309c-8f024c714ed6"] = "9e43f0e4-d063-d85c-87b4-470d569645db", -- BASE_Elves_Female_4c3d8aa0-2e31-4dce-a792-84fc07fa63d8
    ["91fcb6a4-bf5f-2a3c-f538-8924593a644c"] = "9e43f0e4-d063-d85c-87b4-470d569645db", -- Elves_Female_High_Daisy_04cfb697-0c5e-4f41-9a7a-1d024e507d7e
    ["6339f73a-ae40-1e38-502c-48b8a4cc6974"] = "9e43f0e4-d063-d85c-87b4-470d569645db", -- Elves_Female_Drow_Seldarine_Daisy_8724eab0-d832-4bac-94dd-42
    ["9831e545-19be-aa88-f280-787d224baf1a"] = "9e43f0e4-d063-d85c-87b4-470d569645db", -- Elves_Female_Drow_Lolth_Daisy_2dec18d7-fa8a-4dd7-bb4f-31de9a
    ["21eace8f-11c4-bf29-9c81-d85d30766e81"] = "9e43f0e4-d063-d85c-87b4-470d569645db", -- Elves_Female_Wood_Daisy_647239a0-71aa-42f2-81e8-ea21b2b47662
    ["9ab62da4-a028-c237-b5b9-ca897f62b771"] = "ddfaee83-10c4-92bb-dbbc-30c92c506d54", -- ORIGIN_Shadowheart_2ac51f22-e357-4639-b81d-022d462c8c6a
    ["0f6f29d0-e0c7-1a9f-e658-4a3f48f62d63"] = "ddfaee83-10c4-92bb-dbbc-30c92c506d54", -- S_Player_ShadowHeart_3ed74f06-3c60-42dc-83f6-f034cb47c679
    ["508d18b3-3988-4f5e-58ef-b668ae53e704"] = "ddfaee83-10c4-92bb-dbbc-30c92c506d54", -- S_Player_ShadowHeart_3ed74f06-3c60-42dc-83f6-f034cb47c679
    ["f9dad0cb-4b58-c911-7eea-7d4c9871b04e"] = "ddfaee83-10c4-92bb-dbbc-30c92c506d54", -- ORIGIN_Shadowheart_Wrath_21a2b2f6-5bf9-4d7d-bff5-a5c0dbc115d
    ["5b3f87f9-2a3e-00ca-d173-0b608f870995"] = "ddfaee83-10c4-92bb-dbbc-30c92c506d54", -- ORIGIN_INTRO_Shadowheart_5e6916c7-d085-439e-8cdb-64c935685e9
    ["966e8a68-24a0-fd94-8323-74f7b091df7c"] = "691326d2-1506-970a-2ca4-ebc84b64c877", -- S_Player_Jaheira_91b6b200-7d00-4d62-8dc9-99e8339dfa1a
}

local function guid(v)
    if type(v) ~= "string" then return nil end
    local s = v:lower()
    if s:match("^%x%x%x%x%x%x%x%x%-%x%x%x%x%-%x%x%x%x%-%x%x%x%x%-%x%x%x%x%x%x%x%x%x%x%x%x$") then return s end
    return nil
end

-- family of a game body (nil = not one of the three; keep the human-skinned bodies).
function M.FamilyOfBody(body) local g = guid(body); return g and M.FAMILY_BY_GAME_BODY[g] or nil end

-- family of one of the 6 hide bodies (nil for every other body).
function M.FamilyOfHideClone(vr)
    local g = guid(vr)
    if g == nil then return nil end
    for fam, t in pairs(M.HIDE_CLONE_VR) do
        for _, v in pairs(t) do if v == g then return fam end end
    end
    return nil
end

-- family of one of the 15 clone VRs, plain or hide (a CharacterVisual showing it got that skin before).
function M.FamilyOfClone(vr)
    local g = guid(vr)
    if g == nil then return nil end
    for fam, t in pairs(M.CLONE_VR) do
        for _, v in pairs(t) do if v == g then return fam end end
    end
    return M.FamilyOfHideClone(g)
end

function M.TargetShape(vr) local g = guid(vr); return g and M.SHAPE_OF_TARGET_VR[g] or nil end
function M.CcsvShape(ccsv) local g = guid(ccsv); return g and M.SHAPE_OF_CCSV[g] or nil end
-- true for a tattoo variant (Hide / KAVT row), false for the plain body of its shape.
function M.IsVariantVr(vr) local s = M.TargetShape(vr); return s ~= nil and M.PLAIN_VR[s] ~= guid(vr) end
function M.IsVariantCcsv(cc) local s = M.CcsvShape(cc); return s ~= nil and M.PLAIN_CCSV[s] ~= guid(cc) end
function M.CloneVr(family, shape) local t = M.CLONE_VR[family or ""]; return t and t[shape or ""] or nil end
function M.CloneCcsv(family, shape) local t = M.CLONE_CCSV[family or ""]; return t and t[shape or ""] or nil end
function M.GameBodyOfCv(cv) local g = guid(cv); return g and M.GAME_BODY_BY_CV[g] or nil end
function M.HideCloneVr(family, shape) local t = M.HIDE_CLONE_VR[family or ""]; return t and t[shape or ""] or nil end
function M.HideCloneCcsv(family, shape) local t = M.HIDE_CLONE_CCSV[family or ""]; return t and t[shape or ""] or nil end
function M.HideMaterial(family) return M.HIDE_MATERIAL[family or ""] end
function M.GameMaterial(family) return M.GAME_MATERIAL[family or ""] end

-- v4.26-dev2: plain Tiefling / Githyanki SBBF and BCB body -> its hide twin for the tattoo
-- setting "Hide on SBBF/BCB" (body VisualResource and CCSV), and the same keyed by the plain
-- CCSV. Each row: race, shape, vr (hide body), ccsv (hide CCSV).
M.RACE_HIDE_BY_VR = {
    ["5d461afd-e772-5c13-b24c-5fa85115c8ea"] = { race = "tiefling", shape = "sbbf", vr = "8f001f14-ad9b-5e5f-ba6f-67b941c4158b", ccsv = "a49207d3-3c79-56fb-b33b-36a0aa74c6c1" }, -- CM_TEST_TIF_F_SBBF_Body_A -> CM_TIF_F_SBBF_Body_A_HIDE
    ["4ed7c45a-9d8c-562d-a4f7-4887cc202884"] = { race = "tiefling", shape = "bcb", vr = "b96fafd3-535a-512d-a962-381ed929f2a5", ccsv = "cf6f7fa5-c0c1-5d09-b3a4-09af5f1cee44" }, -- CM_TEST_TIF_F_BCB_Body_A -> CM_TIF_F_BCB_Body_A_HIDE
    ["bf739430-ee34-5a48-bcb0-de8874127da7"] = { race = "githyanki", shape = "sbbf", vr = "3d62c9ae-b74d-5291-b9e9-3cc27531215b", ccsv = "52c56a6b-d19e-5bc7-b8dc-d3aba22ae61a" }, -- SBBF_GTY_F_NKD_Body_A -> SBBF_GTY_F_NKD_Body_A_HIDE
    ["e621fca4-ed53-5d64-b282-e0a36c3a2b9b"] = { race = "githyanki", shape = "bcb", vr = "91931fda-1283-55c7-8b6c-8d0eff7e0ac1", ccsv = "9a8dfc03-753d-522b-8941-860df32ac41c" }, -- BCB_GTY_F_NKD_Body_A -> BCB_GTY_F_NKD_Body_A_HIDE
}
M.RACE_HIDE_BY_CCSV = {
    ["d141c78a-9370-5890-9129-e6ff3c810b9c"] = { race = "tiefling", shape = "sbbf", vr = "8f001f14-ad9b-5e5f-ba6f-67b941c4158b", ccsv = "a49207d3-3c79-56fb-b33b-36a0aa74c6c1" },
    ["6d45810d-93e6-5852-bbf3-c3d29ce98b35"] = { race = "tiefling", shape = "bcb", vr = "b96fafd3-535a-512d-a962-381ed929f2a5", ccsv = "cf6f7fa5-c0c1-5d09-b3a4-09af5f1cee44" },
    ["a8819ee1-8c30-5d9c-87e5-d6c1d1589b96"] = { race = "githyanki", shape = "sbbf", vr = "3d62c9ae-b74d-5291-b9e9-3cc27531215b", ccsv = "52c56a6b-d19e-5bc7-b8dc-d3aba22ae61a" },
    ["3d93f1a0-22bc-5938-951b-fe8b639be26b"] = { race = "githyanki", shape = "bcb", vr = "91931fda-1283-55c7-8b6c-8d0eff7e0ac1", ccsv = "9a8dfc03-753d-522b-8941-860df32ac41c" },
}
-- race -> the material of its hide twins (this pak) and the game material it copies
-- (the plain bodies' material; always present, so it tells whether materials can be read).
M.RACE_HIDE_MATERIAL = {
    tiefling = "4245545d-5478-55e2-960c-33c5404042a0",
    githyanki = "da8332ad-5cf7-5f08-b004-d653a35dbe34",
}
M.RACE_GAME_MATERIAL = {
    tiefling = "b3b205a0-3570-c06c-65a9-df9b95afc435",
    githyanki = "1c7022af-5d72-61b2-e49e-766148eb14c6",
}

function M.RaceHideOfVr(vr) local g = guid(vr); return g and M.RACE_HIDE_BY_VR[g] or nil end
function M.RaceHideOfCcsv(cc) local g = guid(cc); return g and M.RACE_HIDE_BY_CCSV[g] or nil end
function M.RaceHideMaterial(race) return M.RACE_HIDE_MATERIAL[race or ""] end
function M.RaceGameMaterial(race) return M.RACE_GAME_MATERIAL[race or ""] end

-- race of one of the 4 hide twins (nil for every other body).
function M.RaceOfHideVr(vr)
    local g = guid(vr)
    if g == nil then return nil end
    for _, row in pairs(M.RACE_HIDE_BY_VR) do if row.vr == g then return row.race end end
    return nil
end

-- The 4 hide twins as a list.
function M.AllRaceHideVrs()
    local out = {}
    for _, row in pairs(M.RACE_HIDE_BY_VR) do out[#out + 1] = row.vr end
    table.sort(out)
    return out
end

-- v4.26 (1.4.5 RC3): the KAVT-atlas twins of this mod's female Tiefling bodies (Vanilla,
-- SBBF, BCB). KAVT gives the female Tiefling player visuals tattoo overrides (index 0,
-- intensity 1 1 1 0) that apply to whatever body the visual shows; the game Tiefling
-- material draws the GAME tattoo sheet, whose tile 0 holds a design. A twin is the same mesh
-- with a copy of the game Tiefling material whose tattoo sheet is KAVT's (as KAVT's own
-- Tiefling body material). Written only with KAVT installed and its body loading for her visual. Each row (keyed
-- by the plain body, and by the plain CCSV): race, shape, vr (twin body), ccsv (twin CCSV).
M.KAVT_TATTOO_ATLAS = "6cb6efac-f234-40f5-b8dc-0ccf62783ed4"
M.GAME_TATTOO_ATLAS = "2efafff3-b871-35c5-49bf-4f11b5205043"
M.RACE_KAVT_BY_VR = {
    ["cc679c01-d6d4-5b09-aae2-fc0ba9df4e14"] = { race = "tiefling", shape = "vanilla", vr = "c4515b19-502d-5a07-9786-21da74637337", ccsv = "6f367a8f-ccb7-51f4-8917-bfd0669d86cc" }, -- CM_TEST_TIF_F_Vanilla_Body_A -> CM_TIF_F_Vanilla_Body_A_KAVTATLAS
    ["5d461afd-e772-5c13-b24c-5fa85115c8ea"] = { race = "tiefling", shape = "sbbf", vr = "eb7f8bf8-8fe8-5694-bc1b-4679a68a7f72", ccsv = "7a6bdcdc-dfa5-57a7-bb7c-86f6968d6f48" }, -- CM_TEST_TIF_F_SBBF_Body_A -> CM_TIF_F_SBBF_Body_A_KAVTATLAS
    ["4ed7c45a-9d8c-562d-a4f7-4887cc202884"] = { race = "tiefling", shape = "bcb", vr = "ee801594-45cf-5b94-98b7-91fb02218317", ccsv = "00052a8b-1738-59a1-bb05-e60323356877" }, -- CM_TEST_TIF_F_BCB_Body_A -> CM_TIF_F_BCB_Body_A_KAVTATLAS
}
M.RACE_KAVT_BY_CCSV = {
    ["67400897-8332-5267-abfa-da05294b2d80"] = { race = "tiefling", shape = "vanilla", vr = "c4515b19-502d-5a07-9786-21da74637337", ccsv = "6f367a8f-ccb7-51f4-8917-bfd0669d86cc" },
    ["d141c78a-9370-5890-9129-e6ff3c810b9c"] = { race = "tiefling", shape = "sbbf", vr = "eb7f8bf8-8fe8-5694-bc1b-4679a68a7f72", ccsv = "7a6bdcdc-dfa5-57a7-bb7c-86f6968d6f48" },
    ["6d45810d-93e6-5852-bbf3-c3d29ce98b35"] = { race = "tiefling", shape = "bcb", vr = "ee801594-45cf-5b94-98b7-91fb02218317", ccsv = "00052a8b-1738-59a1-bb05-e60323356877" },
}
M.RACE_KAVT_MATERIAL = {
    tiefling = "1c83faa1-ebf6-5afc-936a-c2161858d86a",
}

function M.RaceKavtOfVr(vr) local g = guid(vr); return g and M.RACE_KAVT_BY_VR[g] or nil end
function M.RaceKavtOfCcsv(cc) local g = guid(cc); return g and M.RACE_KAVT_BY_CCSV[g] or nil end
function M.RaceKavtMaterial(race) return M.RACE_KAVT_MATERIAL[race or ""] end

-- race of one of the 3 KAVT-atlas twins (nil for every other body).
function M.RaceOfKavtVr(vr)
    local g = guid(vr)
    if g == nil then return nil end
    for _, row in pairs(M.RACE_KAVT_BY_VR) do if row.vr == g then return row.race end end
    return nil
end

-- The 3 KAVT-atlas twins as a list.
function M.AllRaceKavtVrs()
    local out = {}
    for _, row in pairs(M.RACE_KAVT_BY_VR) do out[#out + 1] = row.vr end
    table.sort(out)
    return out
end

-- The 6 hide bodies as a list.
function M.AllHideCloneVrs()
    local out = {}
    for _, t in pairs(M.HIDE_CLONE_VR) do for _, v in pairs(t) do out[#out + 1] = v end end
    table.sort(out)
    return out
end

-- Every clone VR, plain and hide, as a list (OWN_BODY_VRS cross-check, diagnostics).
function M.AllCloneVrs()
    local out = {}
    for _, t in pairs(M.CLONE_VR) do for _, v in pairs(t) do out[#out + 1] = v end end
    for _, t in pairs(M.HIDE_CLONE_VR) do for _, v in pairs(t) do out[#out + 1] = v end end
    table.sort(out)
    return out
end

return M
