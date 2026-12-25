-- ===========================================================================
-- ClothMorphRuntime / ForeignBodyMods.lua   (v4.29 = Runtime 1.4.7.0, 2026-12-24)
-- ---------------------------------------------------------------------------
-- Ids of other body mods this mod has to recognise. Data and pure helpers only
-- (no Ext, no Osi; ASCII only). Ids matched to Eve Body 8, Eve Body Global 1 and
-- the Gith / Half-Orc sibling mods.
--
-- WHY: Eve Body gives a character its own EquipmentRace (a child of the game race)
-- and a copy of her CharacterVisual with its body. Such a race must never be kept
-- as the character's original: without that mod it is not registered and her
-- clothes would be invisible.
-- ===========================================================================

local M = {}

M.EVE_BODY        = "e3a1c7d2-5b4f-4c8e-9f61-2d7a0b9e4c15"
M.EVE_BODY_GLOBAL = "05730a59-80da-40a9-867f-e767836d93e5"
M.EVE_GITH        = "0e22e58d-ef07-4d0f-bfb1-985e1608be58"
M.EVE_HALF_ORC    = "e9c77b67-f647-4649-90ea-698c240cad1e"

-- Their EquipmentRace -> the game race it stands for, and the mod it belongs to.
M.RACE = {
    ["5a7e0b1c-7a11-4e5f-9c2d-0b7e5a1f0001"] = { base = "71180b76-5752-4a97-b71f-911a69197f58", module = M.EVE_BODY },      -- human
    ["5a7e0b1c-7a11-4e5f-9c2d-0b7e5a1f0002"] = { base = "47c0315c-7dc6-4862-b39b-8bf3a10f8b54", module = M.EVE_BODY },      -- human strong
    ["5a7e0b1c-7a11-4e5f-9c2d-0b7e5a1f0003"] = { base = "cf421f4e-107b-4ae6-86aa-090419c624a5", module = M.EVE_BODY },      -- Tiefling
    ["5a7e0b1c-7a11-4e5f-9c2d-0b7e5a1f0004"] = { base = "a5789cd3-ecd6-411b-a53a-368b659bc04a", module = M.EVE_BODY },      -- Tiefling strong
    ["5a7e0b1c-7a11-4e5f-9c2d-0b7e5a1f0005"] = { base = "6326d417-315c-4605-964e-d0fad73d719b", module = M.EVE_BODY },      -- Karlach
    ["5a7e0b1c-7a11-4e5f-9c2d-0b7e5a1f0006"] = { base = "71180b76-5752-4a97-b71f-911a69197f58", module = M.EVE_BODY },      -- human, Athletic
    ["5a7e0b1c-7a11-4e5f-9c2d-0b7e5a1f0007"] = { base = "cf421f4e-107b-4ae6-86aa-090419c624a5", module = M.EVE_BODY },      -- Tiefling, Athletic
    ["5a7e0b1c-7a11-4e5f-9c2d-0b7e5a1f0008"] = { base = "ad21d837-2db5-4e46-8393-7d875dd71287", module = M.EVE_BODY },      -- elf
    ["5a7e0b1c-7a11-4e5f-9c2d-0b7e5a1f0009"] = { base = "541473b3-0bf3-4e68-b1ab-d85894d96d3e", module = M.EVE_BODY },      -- half-elf
    ["5a7e0b1c-7a11-4e5f-9c2d-0b7e5a1f000a"] = { base = "ad21d837-2db5-4e46-8393-7d875dd71287", module = M.EVE_BODY },      -- elf, Athletic
    ["5a7e0b1c-7a11-4e5f-9c2d-0b7e5a1f000b"] = { base = "541473b3-0bf3-4e68-b1ab-d85894d96d3e", module = M.EVE_BODY },      -- half-elf, Athletic
    ["6c3e4bcb-bd0e-4616-8db5-3b6965bd91c1"] = { base = "06aaae02-bb9e-4fa3-ac00-b08e13a5b0fa", module = M.EVE_GITH },      -- Githyanki
    ["517c69ce-95f8-4790-a5e1-846c7d08f684"] = { base = "eb81b1de-985e-4e3a-8573-5717dc1fa15c", module = M.EVE_HALF_ORC },  -- Half-Orc
}

-- Their body VisualResource -> its mod; gameBody (only where this mod has a skin family for it, SkinClones.lua) =
-- the game body it replaces. For classification only, never to be recorded as an original.
M.BODY = {
    ["1beb7590-47c6-5d4c-9888-419e28619968"] = { module = M.EVE_BODY },  -- Unique Tav
    ["29acd5df-fa1f-5813-a51a-68e102412734"] = { module = M.EVE_BODY },  -- human
    ["8328d800-baae-5f90-b44e-84c09e1ac4fd"] = { module = M.EVE_BODY, gameBody = "ddfaee83-10c4-92bb-dbbc-30c92c506d54" },  -- Shadowheart
    ["a5fdddaa-98a9-56c5-ab9d-ef7638c52141"] = { module = M.EVE_BODY, gameBody = "9e43f0e4-d063-d85c-87b4-470d569645db" },  -- elf
    ["61639850-6877-597e-b1fc-a5ac87b144ae"] = { module = M.EVE_BODY },  -- Tiefling
    ["583ad89e-14c1-5d33-859e-a81ef37c7392"] = { module = M.EVE_BODY },  -- Unique Tav Tiefling
    ["f30ce9c3-6d32-5c19-b50d-e488ae277e67"] = { module = M.EVE_BODY },  -- Athletic: Unique Tav
    ["58f073a1-26ad-5ac7-a437-66fc617065b7"] = { module = M.EVE_BODY },  -- Athletic: human
    ["31756aee-7d34-5c0f-b0a2-b325b0f2f76e"] = { module = M.EVE_BODY, gameBody = "ddfaee83-10c4-92bb-dbbc-30c92c506d54" },  -- Athletic: Shadowheart
    ["92cd209a-cf40-505c-90b3-20860f1e6126"] = { module = M.EVE_BODY, gameBody = "9e43f0e4-d063-d85c-87b4-470d569645db" },  -- Athletic: elf
    ["b1746acd-83f8-552d-a1cb-488198c3bb40"] = { module = M.EVE_BODY },  -- Athletic: Tiefling
    ["3d86d354-1766-5403-af1f-8982e45b1312"] = { module = M.EVE_BODY },  -- Athletic: Unique Tav Tiefling
    ["60a70b09-9736-5a3f-a5a7-075ba8dc69b1"] = { module = M.EVE_BODY },  -- strong: Unique Tav
    ["4cce2cf6-e6e1-5ff8-852c-194cadb3996d"] = { module = M.EVE_BODY },  -- strong: human
    ["ef4dfb7f-e2ec-550c-b3ec-cf698078a9fa"] = { module = M.EVE_BODY },  -- strong: elf
    ["cdc80556-36d3-5100-8fee-2cffb61f54b0"] = { module = M.EVE_BODY },  -- strong: Tiefling
    ["c652dd4b-9c32-5a07-a50f-4763f9049c9e"] = { module = M.EVE_BODY },  -- strong: Unique Tav Tiefling
    ["38de2be3-cdaf-5d18-9a3c-07147411a998"] = { module = M.EVE_GITH },
    ["111717ee-7137-5df1-b4dc-921a998b7e16"] = { module = M.EVE_GITH },
    ["0136daa2-0e60-53b8-8e77-cc615e81b40b"] = { module = M.EVE_HALF_ORC },
    ["f052feff-f4fc-5876-b5b2-3ea98301e70f"] = { module = M.EVE_HALF_ORC },
}

-- The hidden statuses Eve Body keeps on a character while one of its two toggles is on.
M.STATUSES = { "EVEBODY_SHAPE", "EVEBODY_ATHLETIC" }

function M.RaceRow(race) return M.RACE[tostring(race):lower()] end
function M.BodyRow(body) return M.BODY[tostring(body):lower()] end

-- The game race behind one of their races; any other value comes back unchanged.
function M.BaseRace(race) local r = M.RaceRow(race); return r and r.base or race end

return M
