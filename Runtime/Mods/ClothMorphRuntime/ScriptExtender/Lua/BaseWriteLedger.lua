-- ===========================================================================
-- ClothMorphRuntime / BaseWriteLedger.lua   (v4.24, 2026-12-01; v4.25 = 1.4.4: +9 skin clones;
--                                             v4.26-dev: +6 skin-family hide bodies;
--                                             v4.26-dev2: +3 KAVT-skin vanilla bodies, +4 Tiefling /
--                                             Githyanki hide twins, 2 more KAVT Tiefling visuals;
--                                             1.4.5 RC3: +3 Tiefling KAVT-atlas twins)
-- ---------------------------------------------------------------------------
-- Pure helpers for the base-body edit ledger (BootstrapServer.lua keeps the
-- ledger itself). No Osi, no Ext at load time; all ASCII.
--
-- WHY A FILE: the base-body mechanism writes
--   Ext.Resource.Get(cv, "CharacterVisual").VisualSet.BodySetVisual
-- Those writes live in game memory for the whole game process, but BG3SE builds
-- the server Lua state again at EVERY save load (SE log 2026-11-29 18-48-25:
-- BootstrapServer.lua loaded at lines 1637, 3758, 5537, 7475). A Lua table
-- therefore forgot every edit before the next save's restore ran, and edits
-- leaked into other saves. The ledger is kept in a Script Extender file
-- (ClothMorphRuntime_basewrites.json) and read back at every script start.
--
-- WHEN A RECORD MAY BE UNDONE (Decide): the live body must still be the value
-- this mod wrote. A record read from the file must also
--   * carry the same setup fingerprint (hash + size of Ext.Mod.GetLoadOrder()),
--   * have written one of this mod's OWN body VisualResources (OWN_BODY_VRS),
--   * not name one of those as the original.
-- ClothMorphRuntime defines no CharacterVisual resources (checked in its pak,
-- build\basewrites_ledger_v424_2026-12-01\work\own_body_vrs.out.txt), so after a
-- game restart a CharacterVisual's own definition cannot hold one of these VRs
-- unless some other mod points a definition at a ClothMorph GUID. After a
-- restart a stale record therefore finds the definition's own body (not ours)
-- and is dropped without touching anything. Anything else: drop, touch nothing.
-- ===========================================================================

local M = {}

M.FILE = "ClothMorphRuntime_basewrites.json"
M.SCHEMA = 1
M.MAX_RECORDS = 512

local GUID = "^%x%x%x%x%x%x%x%x%-%x%x%x%x%-%x%x%x%x%-%x%x%x%x%-%x%x%x%x%x%x%x%x%x%x%x%x$"

-- Lower-case GUID string, or nil when the value is not a bare GUID.
function M.Guid(v)
    if type(v) ~= "string" then return nil end
    local s = v:lower()
    if s:match(GUID) then return s end
    return nil
end

-- Every body VisualResource the base-body code can write (TattooPolicy VARIANTS,
-- BodyRegistry CCSVs -> VisualResource, the minted true-vanilla bodies, the
-- built-in Tiefling profiles). All 21 are DEFINED in this pak's own VisualBanks
-- (work\own_body_vrs.out.txt); v4.25 adds the 9 skin clones (30 in all, also in
-- this pak's banks); v4.26-dev adds the 6 skin-family hide bodies (36 in all, same
-- pak); v4.26-dev2 adds the 3 KAVT-skin vanilla bodies and the 4 Tiefling / Githyanki
-- hide twins (43 in all, same pak); 1.4.5 RC3 adds the 3 Tiefling KAVT-atlas twins (46 in
-- all, same pak). Seeing one of them on a CharacterVisual means
-- this mod put it there; one of them is never a character's own body.
M.OWN_BODY_VRS = {
    ["051703e5-669c-57f3-859f-ab06101e415b"] = "bcb|kavt_vt|hide",
    ["07abdc8d-38a9-567e-ad49-06ef524410e4"] = "sbbf|none|hide",
    ["3bc12bd9-6c5e-5067-a20f-b17e45647a10"] = "vanilla HUM_F (minted)",
    ["43cbec32-9f3a-5309-8616-b26c143da176"] = "bcb|kavt_nvt|hide",
    ["4ed7c45a-9d8c-562d-a4f7-4887cc202884"] = "bcb Tiefling BT1",
    ["5d461afd-e772-5c13-b24c-5fa85115c8ea"] = "sbbf Tiefling BT1",
    ["5d74e497-f089-51e6-9275-ee0d9232a144"] = "bcb|none|hide",
    ["672a9c38-ba20-4872-a072-ba7f23f58f06"] = "sbbf HUM_F",
    ["70ff0599-08f3-5f69-9a52-fdd6b6e949a1"] = "sbbf|kavt_vt|hide",
    ["74131131-2167-5e3c-a9d1-e6f18cab4ee5"] = "bcb HUM_F",
    ["a1bf2bef-d41b-5953-8a0a-6285a41b62e4"] = "sbbf|kavt_nvt|match",
    ["a4891ad7-53b0-5448-8d9c-9fabfdb067b6"] = "vanilla GTY_F (minted)",
    ["bf739430-ee34-5a48-bcb0-de8874127da7"] = "sbbf GTY_F",
    ["c708499a-3482-5299-8231-ee4eba09f5d9"] = "bcb|kavt_nvt|match",
    ["caea64ea-6079-5bf5-a84d-feb2f7535e94"] = "bcb|kavt_unknown",
    ["cc679c01-d6d4-5b09-aae2-fc0ba9df4e14"] = "vanilla Tiefling BT1 (minted)",
    ["d4f7c24b-2db1-5a7b-9efa-90e192116377"] = "sbbf|kavt_vt|match",
    ["e34429bf-b0d5-5a3b-af8e-3d4e38bf004c"] = "bcb|kavt_vt|match",
    ["e621fca4-ed53-5d64-b282-e0a36c3a2b9b"] = "bcb GTY_F",
    ["ecc64f43-99dc-5706-ba04-1158391257e0"] = "sbbf|kavt_nvt|hide",
    ["f5ea4731-c402-5548-ac5b-2b79f11c6b17"] = "sbbf|kavt_unknown",
    -- v4.25 (1.4.4 elf-skin fix, plan review B2): the 9 skin-family clones of the
    -- plain SBBF / BCB / Vanilla bodies (build\v1.4.4_2026-12-01\elf_assets\ids.md;
    -- SkinClones.lua CLONE_VR). Same pak, same rule: never a character's own body.
    ["74680e69-2ac1-5f08-baef-9430a553a711"] = "sbbf HUM_F elf skin",
    ["707d5748-b06f-577e-bd03-fc87ec5aeeba"] = "sbbf HUM_F Shadowheart skin",
    ["22f58fda-7c0c-5717-a86f-d476988ba118"] = "sbbf HUM_F elder-body skin (Jaheira etc.)",
    ["ed51e1df-c589-5950-aa20-c44e549005bc"] = "bcb HUM_F elf skin",
    ["5572490e-a8fd-5cca-8305-5776a6bbe6e4"] = "bcb HUM_F Shadowheart skin",
    ["35d92407-a0f3-586e-804f-de9535737758"] = "bcb HUM_F elder-body skin (Jaheira etc.)",
    ["045ef500-afcb-5b7c-a3e8-6309336e5bfd"] = "vanilla HUM_F elf skin (minted)",
    ["d58fd523-27ab-5165-a665-ffa845a483d4"] = "vanilla HUM_F Shadowheart skin (minted)",
    ["692d4fc5-e71b-5a31-8218-ea3719bb8bd8"] = "vanilla HUM_F elder-body skin (Jaheira etc.) (minted)",
    -- v4.26-dev (elfkin-hide): the 6 hide bodies for "Hide on SBBF/BCB" (SkinClones.lua
    -- HIDE_CLONE_VR). Same pak, same rule: never a character's own body.
    ["f094f5fa-e654-5d93-9df6-7705d2b1d901"] = "sbbf HUM_F elf skin, hide body",
    ["327e8034-2ce0-5c60-8745-e6226b1a2f7b"] = "bcb HUM_F elf skin, hide body",
    ["1e1f1ad7-da2b-5394-bc36-1da5078ed9e2"] = "sbbf HUM_F Shadowheart skin, hide body",
    ["ed48e3e5-8d74-5141-9545-ce479af2d5df"] = "bcb HUM_F Shadowheart skin, hide body",
    ["39e88704-e2bf-5387-950d-dbd808bff3af"] = "sbbf HUM_F elder-body skin (Jaheira etc.), hide body",
    ["60941151-4b3c-53d7-87b6-5fef41af8c55"] = "bcb HUM_F elder-body skin (Jaheira etc.), hide body",
    -- v4.26-dev2: the Vanilla shape with KAVT's skin, one body per KAVT environment
    -- (TattooPolicy.lua VANILLA_KAVT). Same pak, same rule: never a character's own body.
    ["acb3b231-7143-5228-97b3-c42f8d58798b"] = "vanilla HUM_F, KAVT skin (kavt_vt)",
    ["2a00dde2-5f3e-573a-867c-8ec41b6f9e03"] = "vanilla HUM_F, KAVT skin (kavt_nvt)",
    ["4cf9a16a-c4fd-58ee-ad34-7ae745539559"] = "vanilla HUM_F, KAVT skin (kavt_unknown)",
    -- v4.26-dev2: the Tiefling / Githyanki hide twins for "Hide on SBBF/BCB"
    -- (SkinClones.lua RACE_HIDE_BY_VR). Same pak, same rule.
    ["8f001f14-ad9b-5e5f-ba6f-67b941c4158b"] = "sbbf Tiefling BT1, hide body",
    ["b96fafd3-535a-512d-a962-381ed929f2a5"] = "bcb Tiefling BT1, hide body",
    ["3d62c9ae-b74d-5291-b9e9-3cc27531215b"] = "sbbf GTY_F, hide body",
    ["91931fda-1283-55c7-8b6c-8d0eff7e0ac1"] = "bcb GTY_F, hide body",
    -- 1.4.5 RC3: the female Tiefling KAVT-atlas twins (SkinClones.lua RACE_KAVT_BY_VR). Same pak,
    -- same rule.
    ["c4515b19-502d-5a07-9786-21da74637337"] = "vanilla Tiefling BT1, KAVT-atlas twin",
    ["eb7f8bf8-8fe8-5694-bc1b-4679a68a7f72"] = "sbbf Tiefling BT1, KAVT-atlas twin",
    ["ee801594-45cf-5b94-98b7-91fb02218317"] = "bcb Tiefling BT1, KAVT-atlas twin",
}

function M.IsOwnBodyVr(v)
    local g = M.Guid(v)
    return g ~= nil and M.OWN_BODY_VRS[g] ~= nil
end

-- KAVT player bodies: { [body VisualResource] = "the player CharacterVisuals KAVT
-- itself gives that body" }. 62 CharacterVisuals / 18 bodies, from TFW Builder's
-- TFWRuntimeData.lua generated 2026-12-01 00:50:02 from this PC's KAVT definers
-- (work\kavt_player_bodies.json). On those player CharacterVisuals the KAVT
-- body IS the own body (SE log 2026-11-29 18-48-25 line 2000: player CV 65508880
-- with 53715306). On any OTHER CharacterVisual a KAVT player body was most
-- likely swapped in at run time (e.g. TFW Runtime's body option), so it is a
-- doubtful "original". Used for a log warning, and (v4.26-dev / dev2) to tell which
-- characters KAVT gives its body. v4.26-dev2: the two Asmodeus Tiefling player visuals
-- (0a902841, b2a2a57a) added to KAVT's female Tiefling body row.
M.KAVT_PLAYER_BODIES = {
    ["001232d5-2155-44b9-a238-ad4e01f9e87d"] = "015bd884-82d1-cc15-2a0f-0cb8524028f4 0ccfb296-7f21-9281-08e0-1d75992072bb 0f54ca06-abfa-2b82-5982-58edae2f68e2 40b6c0b8-693d-3726-6819-acbc8481f208 a4453c57-324b-60de-7e9a-ba17e5c31ba3 f0c009b2-7868-784e-f2fc-dde5ac934aba f2f3f92a-d471-bee8-064e-0614e238b0d0",
    ["04883d8a-bbfa-46ff-8984-b257c871bec3"] = "0a902841-1c5b-7acc-9620-91b284a65436 4d42fb67-449d-1c13-8661-09610d477183 b2a2a57a-7690-681f-ad5c-61aa4c9754db d74056a1-922b-2e5b-54b9-e67de157d433",
    ["094a1939-5636-4b2f-918d-c03493026971"] = "40b40a77-9484-9cb2-f49a-1ae083815cf3",
    ["12ae5f3b-d96f-4cb0-8025-39b16052259f"] = "0a9d0823-9a79-7a0b-9d37-c0ae1976051f 52a2168f-d199-69bb-ca2f-cbdf6e3a2c04 9f573c86-3162-1d53-884b-05d8a00511ab a7739671-73cb-1005-8694-2ae556825885 c457d519-ddf4-a023-667a-38d2565511e3 dbe45e58-e009-91ae-91f1-e5311cbef090 dd25a73b-cdf6-7c41-e098-35828550112f e34dae3b-3dc7-3499-a68b-27288dbffd85",
    ["2023cd85-b8b0-4bec-b630-5e46ab74bb23"] = "2acd2062-1c34-6890-0494-72c1df17973f 8d6c967f-b24b-fce2-a54a-d9bbf0b79da9 c6d50cc6-0120-90cb-b776-4cda0d2bc7d3",
    ["242d5818-bb9f-475b-9cb4-cb7000be93ba"] = "2a1aaf1e-683f-9af2-c8d1-2354634bbc45 4d66cbb8-05d8-807a-622c-55fbdf0719a9 7556599d-28e9-14df-15a5-3e3c9d01bea4",
    ["2d7c7069-122e-40c5-9a9d-209d7fde310c"] = "6bcf04be-942d-2980-2e59-089a5a6ba36e",
    ["53715306-dab4-4921-82e8-0c1a84171f79"] = "187188d8-929a-d800-d5c3-33453a8cc25a 1c36f857-0a5e-a0e2-66d9-9c5b24daf824 27b58c9a-5efa-e736-d81e-98d124a6bb8a 65508880-7afc-74cf-97eb-8d85c80b79b4 69c6d55e-2faa-16a0-f0bd-7e3dce4529cf d67bd924-3c1f-c33a-5298-feca5bbdc284 d6b3078b-e4f1-ecfc-4801-b1a6da80e1be eb625697-be9f-2820-6e2e-39d0d4a30a45",
    ["53ec04bc-c99f-4348-b2b7-685dc0bd24c5"] = "00313806-830f-9427-8b09-f1505de92a50 6bec6b31-b86b-2c6b-68e1-fea2a943fec5 eabe1080-a24e-5aed-1a26-7594172bfefd",
    ["664de2fe-bf05-40a2-b1ad-56492680dc1a"] = "355b3b3c-cdae-8805-04dd-d6299920876f",
    ["6790f60d-6124-4e26-885e-e3b44dcd467e"] = "127ae5d8-a7bd-0498-1d71-4e479d247922 96b61e9f-9901-4406-fa22-f29631339bb9 a178a41d-05c3-3bc8-4879-15d2effe3300",
    ["7c13b43c-0bbb-4c66-b9ad-a76dbc1bf4e8"] = "8bbe62dd-9fe5-f6e4-4700-884354f6a346 b873fc5f-67fb-72ca-ec6c-38f225d03477 fcff3667-ddc0-1b32-2b7f-1acedfa0cf50",
    ["b86e1014-a3c2-4a1e-8972-6b9b48faab22"] = "1357ce70-9407-2f0d-8aa8-b22c206b8950 3a01c388-506f-3b91-721a-9c5692db3357 3cea72b5-bbc3-a9d8-3bb9-edb85ef9738c 5064dd4e-d4ec-e30a-c784-a98596d7070f 639f5904-682b-2413-fbfc-191af52808b6 9f6ddfe1-e89d-c5e5-e54d-c1e2a755324c eb370ddf-f7a4-4349-116e-f489556bab1d fa98fc6b-a18d-7dd1-b9ed-709039e41e73",
    ["d7ed21b9-eb22-42f6-bab4-6e5af7c0f676"] = "252f9e78-9f65-a2e3-1236-84d1b8387306 aee6c3ff-dad0-0fc2-57a1-3b0d5e4b95c2",
    ["e7059bb9-1a9f-49a8-ae3d-10b3e0312d44"] = "8e776d9d-344a-3265-50a3-6bd2bd6de5f8 a05d6235-48f4-93be-d113-38c550815176",
    ["f3fca6ef-18fe-43c1-b90d-2bf616e665c0"] = "788c94fb-c9a1-fbc7-7fd4-03d8a031e66e",
    ["fb3af81e-0311-4366-9fa4-26361e585be8"] = "351d13d4-a4de-0dd0-24df-3a194285c7e6 ea87e65b-5d45-26c0-c5bf-54a974913b91 ee113dde-55da-ce62-5d4e-a98ccf9606cd",
    ["fb7b17b9-5caf-4147-87c7-5029c2913e75"] = "538eb02f-9e1b-4740-7e4f-024573ce2de7",
}

-- True when `body` is a KAVT player body and `cv` is NOT one of the player
-- CharacterVisuals KAVT gives that body (then the body is a doubtful original).
function M.IsForeignKavtBody(body, cv)
    local b, c = M.Guid(body), M.Guid(cv)
    if b == nil then return false end
    local own = M.KAVT_PLAYER_BODIES[b]
    if own == nil then return false end
    return c == nil or own:find(c, 1, true) == nil
end

-- v4.25: the KAVT player bodies that KAVT gives to CharacterVisual `cv` (a list,
-- usually empty). Used by the elf-skin fallback: when one of these bodies is a
-- loaded VisualResource, a player-body replacer may have re-pointed that
-- CharacterVisual, so its game-data body cannot be assumed.
function M.KavtBodiesForCv(cv)
    local c, out = M.Guid(cv), {}
    if c == nil then return out end
    for body, cvs in pairs(M.KAVT_PLAYER_BODIES) do
        if cvs:find(c, 1, true) ~= nil then out[#out + 1] = body end
    end
    table.sort(out)
    return out
end

-- Setup fingerprint "<djb2 hash>:<count>" of the active load order (as the TFW
-- Runtime ledger does), or nil when the list is empty or unusable.
-- Ext.Mod.GetLoadOrder() can return nothing early in a session (EquipRace.lua
-- HasBCBPak notes), so an empty list means "fingerprint unavailable", never a
-- valid fingerprint of an empty setup. djb2 with plain arithmetic (no bitwise
-- operators) so it does not depend on the Lua version.
function M.Fingerprint(list)
    if type(list) ~= "table" then return nil end
    local h, n = 5381, 0
    for _, x in ipairs(list) do
        local s = tostring(x):lower() .. ";"
        for i = 1, #s do h = (h * 33 + s:byte(i)) % 4294967296 end
        n = n + 1
    end
    if n == 0 then return nil end
    return string.format("%08x:%d", math.floor(h), n)
end

local function validFp(v)
    return type(v) == "string" and v:match("^%x%x%x%x%x%x%x%x:%d+$") ~= nil
end

-- Records read from the file. Keeps only well-formed ones, so a damaged file
-- can never make the mod write: { cv, orig, new, char?, fp? } with GUIDs and
-- orig ~= new; a CharacterVisual listed twice keeps its first record. Returns
-- records keyed by CharacterVisual (each marked f = true: from the file), the
-- number of malformed records dropped and (r2, diff review M7) the number of
-- well-formed records ignored because they are over the MAX_RECORDS cap.
function M.Sanitize(t)
    local out, n, dropped, over = {}, 0, 0, 0
    if type(t) ~= "table" or t.schema ~= M.SCHEMA or type(t.records) ~= "table" then
        return out, 0, 0
    end
    for _, r in ipairs(t.records) do
        local cv = type(r) == "table" and M.Guid(r.cv) or nil
        local orig = cv and M.Guid(r.orig) or nil
        local new = cv and M.Guid(r.new) or nil
        if cv == nil or orig == nil or new == nil or orig == new or out[cv] ~= nil then
            dropped = dropped + 1
        elseif n >= M.MAX_RECORDS then
            over = over + 1
        else
            out[cv] = { orig = orig, new = new, char = M.Guid(r.char),
                        fp = validFp(r.fp) and r.fp or nil, f = true }
            n = n + 1
        end
    end
    return out, dropped, over
end

-- Plain table for Ext.Json: records sorted by CharacterVisual so the text only
-- changes when the content does.
function M.Serialize(ledger)
    local list = {}
    for cv, r in pairs(ledger or {}) do
        list[#list + 1] = { cv = cv, orig = r.orig, new = r.new, char = r.char, fp = r.fp }
    end
    table.sort(list, function(a, b) return a.cv < b.cv end)
    return { schema = M.SCHEMA, records = list }
end

-- What to do with one record, given the live BodySetVisual of its
-- CharacterVisual and the current fingerprint (nil = unavailable).
-- Returns "restore" (the live body is still ours: putting rec.orig back is
-- allowed), "keep" (cannot tell yet: touch nothing, keep the record) or "drop"
-- (not ours any more, or not provably ours: touch nothing, forget the record),
-- plus a reason. Records made in this Lua state (f ~= true) are trusted like
-- the old process table; records from the file (f == true) need the setup
-- fingerprint and the data guards as well.
function M.Decide(rec, live, fpNow)
    if type(rec) ~= "table" or M.Guid(rec.orig) == nil or M.Guid(rec.new) == nil then
        return "drop", "malformed"
    end
    if M.Guid(live) == nil then return "drop", "cv-unreadable" end
    if M.Guid(live) ~= M.Guid(rec.new) then return "drop", "live-changed" end
    if M.IsOwnBodyVr(rec.orig) then return "drop", "orig-is-own-body" end
    if rec.f == true then
        if fpNow == nil then return "keep", "fingerprint-unavailable" end
        if rec.fp ~= fpNow then return "drop", "other-setup" end
        if not M.IsOwnBodyVr(rec.new) then return "drop", "not-own-body" end
    end
    return "restore", "ours"
end

return M
