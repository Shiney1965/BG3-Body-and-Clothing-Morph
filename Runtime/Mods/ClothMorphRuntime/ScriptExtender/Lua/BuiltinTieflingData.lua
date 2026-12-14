-- Immutable native ordinary-female Tiefling BT1 registration data.

local function freeze(value, seen)
    if type(value) ~= "table" then return value end
    seen = seen or {}
    if seen[value] ~= nil then return seen[value] end
    local backing, proxy = {}, {}
    seen[value] = proxy
    for key, child in pairs(value) do backing[key] = freeze(child, seen) end
    return setmetatable(proxy, {
        __index = backing,
        __newindex = function() error("BuiltinTieflingData is immutable", 2) end,
        __pairs = function() return next, backing, nil end,
        __len = function() return #backing end,
        __metatable = false,
    })
end

return freeze({
    SourceName = "ClothMorphRuntimeBuiltInTiefling",
    LegacyModuleUuid = "b57bab2c-5679-5445-8fee-ca8c282990a5",
    BodyFamily = {
        moduleUuid = "20aca985-e3e9-41d7-bf8f-10f2a3c413e4",
        familyId = "tif_f_bt1",
        sourceEquipRace = "cf421f4e-107b-4ae6-86aa-090419c624a5",
        bodyType = 1,
        bodyShape = 0,
        profiles = {
            vanilla = {
                ccsv = "67400897-8332-5267-abfa-da05294b2d80",
                visual = "cc679c01-d6d4-5b09-aae2-fc0ba9df4e14",
                equipmentRace = "0f09bfaa-52b2-5ad5-a489-545cdd1a6ce7",
            },
            sbbf = {
                ccsv = "d141c78a-9370-5890-9129-e6ff3c810b9c",
                visual = "5d461afd-e772-5c13-b24c-5fa85115c8ea",
                equipmentRace = "c4ab884e-1184-5bd7-b67e-ee3a28a883fd",
            },
            bcb = {
                ccsv = "6d45810d-93e6-5852-bbf3-c3d29ce98b35",
                visual = "4ed7c45a-9d8c-562d-a4f7-4887cc202884",
                equipmentRace = "e1371ee6-3c97-544b-b644-e3033021d187",
            },
        },
    },
    Refits = {
        vanilla = {
            ["956e11cc-41da-9e43-036b-c59a70c1b945"] = "6cc531d9-a288-50ba-a891-c1917e7d818a",
            ["f29af014-91cb-f1a8-3b6f-d59de4ae8e91"] = "7dfb06bf-e196-575d-b96c-0b39a92a57e8",
        },
        sbbf = {
            ["956e11cc-41da-9e43-036b-c59a70c1b945"] = "d40c4b38-6ccb-52ef-a86b-73da0951f27a",
            ["f29af014-91cb-f1a8-3b6f-d59de4ae8e91"] = "c2e59b63-4efd-5645-8bf1-113488f9fec2",
        },
        bcb = {
            ["956e11cc-41da-9e43-036b-c59a70c1b945"] = "88774d3f-4436-51e9-8f9f-c64cb3a45cd9",
            ["f29af014-91cb-f1a8-3b6f-d59de4ae8e91"] = "c86d4c8d-0dfa-5c12-bc8c-9d4fdef816e2",
        },
    },
    RefitInfo = {
        proofItem = "90a79e46-e327-41f4-a349-8e4dd70b1892",
        proofTemplate = "ARM_Leather_1",
        routing = "exact-source-vr-replacement-only",
        ownership = "existing-main-targets",
    },
})
