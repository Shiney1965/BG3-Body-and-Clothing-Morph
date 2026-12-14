-- ClothMorphBCB / RefitMapsUniqueTav.lua  (GENERATED, 41 routes over 21 VisualResources; Part A r2 + launch r1, 2026-11-29)
-- BCB Unique Tav Data (module BCBUniqueTav by Sindae, UUID 28c82588-4ad0-4907-afac-6567817c6b13).
-- Keys = that mod's own ids for its BCB-fit copies of Larian garments. Values = ids in the base Body and
-- Clothing Morph pak: its Vanilla clone / SBBF refit of the same Larian garment. No mesh and no bank node is
-- added by these rows. Only keys that passed the two-way design gate are listed (Sindae's copy keeps >= 95 % of
-- Larian's surface, area ratio >= 0.9, same mask slots), so the garment's design is the same in every body mode.
-- bcb is empty on purpose: BCB mode keeps the mod's own BCB fit.
-- launch r1 (2026-11-29): the SBBF row of ac4da103-... (strap bra of Strap Bra and Capris) is WITHDRAWN after it failed in game in SBBF mode;
-- SBBF mode shows the source mod's own mesh for that piece again (as before these routes). Its Vanilla row and keep-body entry stay.
local M = {}
M.UNIQUETAV_REFIT_BY_VR = {
    vanilla = {
        ["ac4da103-c285-43d7-b487-19132540701b"] = "05324107-57e2-579b-b247-e6988f3e0e76",  -- HUM_F_ARM_BarbarianMagical_B_Chest [main Vanilla clone of Larian 0aed3d1c]
        ["48ba1660-773d-4e74-acfc-102ffd574675"] = "ca3d61f5-e2cd-566e-8aff-ff253585ffec",  -- HUM_F_ARM_Bard_BodyBot [main Vanilla clone of Larian 34fbe3a5]
        ["914b7ae7-8ad2-4ab2-9003-0062d1364336"] = "39d8f533-121d-57ce-842a-00de75d403ac",  -- HUM_F_ARM_Bhaal_Rags_Body [main Vanilla clone of Larian f8c9f76d]
        ["97ad4364-734a-44a4-8987-eaadf32fc1c4"] = "eefc15d3-2b33-5692-9028-d47600564b5c",  -- HUM_F_ARM_Devils_Blacksmith_Body [main Vanilla clone of Larian 7a3000df]
        ["17fdb19e-0f54-4b8c-b3ec-a35f5e131d6e"] = "9128a39d-3e9e-585b-9752-286bd2f45815",  -- HUM_F_ARM_Devils_Blacksmith_Pants [main Vanilla clone of Larian ae3551af]
        ["57c7c0f2-dfc2-46ed-9e35-872c2eba815c"] = "39f49f1d-8747-52b6-93c0-08142ef28462",  -- HUM_F_ARM_Elven_Umberlee_Chainshirt_Body [main Vanilla clone of Larian ab162662]
        ["54c07bcd-34dd-42a6-b386-ca63c299288b"] = "d2b96277-a6f4-551f-a711-b9cf70b20b19",  -- HUM_F_ARM_Gortash_Body_Jacket [main Vanilla clone of Larian 7ed2928d]
        ["ad3236ec-c2ab-49f7-866b-3d4e1581ca87"] = "7b3cd848-33c9-5474-88ca-b0aea902e8de",  -- HUM_F_ARM_Jaheira_Pants [main Vanilla clone of Larian 2dccb52f]
        ["7500e2e5-bd87-4c49-a903-dc910ee43471"] = "c714916d-ace5-5b87-91c2-2ae0f589bc9d",  -- HUM_F_ARM_Jaheira_Skirt [main Vanilla clone of Larian d0336146]
        ["78194ec6-941a-4312-aeb9-b3352d5cc3ce"] = "1bb13990-9e15-5a3a-a414-631651014a96",  -- HUM_F_ARM_Monk_A_Pants [main Vanilla clone of Larian 48a70a5d]
        ["06eca048-d3a3-4ba1-a6bf-c2ff2e229309"] = "0d32a20c-fafa-5a0d-b62c-c09ddb805119",  -- HUM_F_ARM_PlateMail_A_0_Skirt [main Vanilla clone of Larian 9b33ece1]
        ["01688ed7-9d47-4d44-8923-c901806ad362"] = "0c7a4d50-75e8-51a2-9825-a11d3ce67c0a",  -- HUM_F_ARM_PlateMail_A_1_Body [main Vanilla clone of Larian b457d115]
        ["1c8c62d7-763a-4e55-a861-d76fe62be6ef"] = "c1b9763a-8fbf-50e5-8dec-bd8069fc7657",  -- HUM_F_ARM_Robe_Shar_Body_B [main Vanilla clone of Larian cd5de58b]
        ["94b3647c-d303-4e1a-be3c-34954a46b571"] = "583ff967-dfb4-5ad0-bf4d-1d4237375221",  -- HUM_F_ARM_Robe_Umberlee_A_Shoulderpads_A [main Vanilla clone of Larian 71eff4ac]
        ["252df711-845f-40e5-8619-dce9783d6da6"] = "a17d5a34-eb88-55d3-88ac-800f82fc8bff",  -- HUM_F_CLT_Camp_Citizen_Shirt_B [main Vanilla clone of Larian 4c6a422a]
        ["300707a9-202d-4b43-b74d-6875a5654d6f"] = "4d3e5657-613a-51bc-aa1c-12c0d517f8af",  -- HUM_F_CLT_Camp_Halsin_Body [main Vanilla clone of Larian 435d32fc]
        ["b5d9e061-4d02-4c3c-bd64-a654a4a59b96"] = "c835c5bf-b2e9-5161-a151-262aa08245ee",  -- HUM_F_CLT_Camp_Minsc_Body [main Vanilla clone of Larian 611146cb]
        ["ef091ada-6bdc-4b2b-9d02-9e3b2a0a777e"] = "0a042ae0-2b79-5ad0-8ce6-2c5b3fb024a3",  -- HUM_F_CLT_Camp_Shar_Body [main Vanilla clone of Larian 99e0150f]
        ["97f77217-0c39-4288-85a6-d566e380691c"] = "833946ab-5201-52bd-b1c9-657fafa3e1f4",  -- HUM_F_CLT_Doublet_Rich_C_Skirt_A_1 [main Vanilla clone of Larian 458f51b4]
        ["ebe7c864-5461-4581-b8f2-01b6fbe722eb"] = "5300c16a-ea43-582d-bd38-136125018c88",  -- HUM_F_CLT_Refugees_Corset_A [main Vanilla clone of Larian 9bb0a1f0]
        ["6cc07219-fcf5-4c33-a05e-754fc252f8f1"] = "dce8938b-74cb-5581-b8f5-a4627d831c19",  -- HUM_F_CLT_Refugees_Corset_B [main Vanilla clone of Larian 410a4505]
    },
    sbbf = {
        ["48ba1660-773d-4e74-acfc-102ffd574675"] = "9026c6f4-c373-582e-998c-158484ce66b4",  -- HUM_F_ARM_Bard_BodyBot [main SBBF refit of Larian 34fbe3a5]
        ["914b7ae7-8ad2-4ab2-9003-0062d1364336"] = "7d5ae585-ce1c-5c22-80e6-8ccd2916bddf",  -- HUM_F_ARM_Bhaal_Rags_Body [main SBBF refit of Larian f8c9f76d]
        ["97ad4364-734a-44a4-8987-eaadf32fc1c4"] = "d74ce824-cafe-565a-9c44-fb5175204f5e",  -- HUM_F_ARM_Devils_Blacksmith_Body [main SBBF refit of Larian 7a3000df]
        ["17fdb19e-0f54-4b8c-b3ec-a35f5e131d6e"] = "a1634550-65ae-5af8-837c-0b28264e9932",  -- HUM_F_ARM_Devils_Blacksmith_Pants [main SBBF refit of Larian ae3551af]
        ["57c7c0f2-dfc2-46ed-9e35-872c2eba815c"] = "8cc3efaf-24c1-5041-a890-2076e0888fa8",  -- HUM_F_ARM_Elven_Umberlee_Chainshirt_Body [main SBBF refit of Larian ab162662]
        ["54c07bcd-34dd-42a6-b386-ca63c299288b"] = "73d65a4f-a511-5472-b086-312965510306",  -- HUM_F_ARM_Gortash_Body_Jacket [main SBBF refit of Larian 7ed2928d]
        ["ad3236ec-c2ab-49f7-866b-3d4e1581ca87"] = "397b9340-9596-5a90-ad30-a582b457cc9e",  -- HUM_F_ARM_Jaheira_Pants [main SBBF refit of Larian 2dccb52f]
        ["7500e2e5-bd87-4c49-a903-dc910ee43471"] = "91fa7348-d691-57b7-97da-9ca12b5839db",  -- HUM_F_ARM_Jaheira_Skirt [main SBBF refit of Larian d0336146]
        ["78194ec6-941a-4312-aeb9-b3352d5cc3ce"] = "f8fcbd79-5f54-5edc-8266-1548fac3d010",  -- HUM_F_ARM_Monk_A_Pants [main SBBF refit of Larian 48a70a5d]
        ["06eca048-d3a3-4ba1-a6bf-c2ff2e229309"] = "6feb4827-c5ad-56de-9a7c-0814c7f8f15f",  -- HUM_F_ARM_PlateMail_A_0_Skirt [main SBBF refit of Larian 9b33ece1]
        ["01688ed7-9d47-4d44-8923-c901806ad362"] = "d817c686-857a-5dde-bb39-ef25baa91202",  -- HUM_F_ARM_PlateMail_A_1_Body [main SBBF refit of Larian b457d115]
        ["1c8c62d7-763a-4e55-a861-d76fe62be6ef"] = "4d524681-5d00-5e65-b813-18bb92da4b51",  -- HUM_F_ARM_Robe_Shar_Body_B [main SBBF refit of Larian cd5de58b]
        ["94b3647c-d303-4e1a-be3c-34954a46b571"] = "583ff967-dfb4-5ad0-bf4d-1d4237375221",  -- HUM_F_ARM_Robe_Umberlee_A_Shoulderpads_A [main Vanilla clone (the main pak has no SBBF refit) of Larian 71eff4ac]
        ["252df711-845f-40e5-8619-dce9783d6da6"] = "b9d0176c-2992-52f0-bc4f-558d5a72ae2b",  -- HUM_F_CLT_Camp_Citizen_Shirt_B [main SBBF refit of Larian 4c6a422a]
        ["300707a9-202d-4b43-b74d-6875a5654d6f"] = "e1c773aa-8137-5c7e-89e7-caf084bce7cf",  -- HUM_F_CLT_Camp_Halsin_Body [main SBBF refit of Larian 435d32fc]
        ["b5d9e061-4d02-4c3c-bd64-a654a4a59b96"] = "adf7391d-cf92-57b7-8bb5-9a28630dcb3e",  -- HUM_F_CLT_Camp_Minsc_Body [main SBBF refit of Larian 611146cb]
        ["ef091ada-6bdc-4b2b-9d02-9e3b2a0a777e"] = "f37b4e3a-a787-56b1-aeaf-4729cc41729e",  -- HUM_F_CLT_Camp_Shar_Body [main SBBF refit of Larian 99e0150f]
        ["97f77217-0c39-4288-85a6-d566e380691c"] = "c51157e2-f6b0-5a95-bb2b-28189c824bf3",  -- HUM_F_CLT_Doublet_Rich_C_Skirt_A_1 [main SBBF refit of Larian 458f51b4]
        ["ebe7c864-5461-4581-b8f2-01b6fbe722eb"] = "00e4d8bf-33d9-5629-8658-c3e6881fc552",  -- HUM_F_CLT_Refugees_Corset_A [main SBBF refit of Larian 9bb0a1f0]
        ["6cc07219-fcf5-4c33-a05e-754fc252f8f1"] = "43f03741-b87c-5e03-9788-0904aaf20bda",  -- HUM_F_CLT_Refugees_Corset_B [main SBBF refit of Larian 410a4505]
    },
    bcb = {},
}
-- GR2 basename (no extension) each key's VR had when these rows were checked; a row whose source VR now
-- resolves to another GR2 is skipped at registration (BootstrapServer.lua).
M.UNIQUETAV_SOURCE = {
    ["01688ed7-9d47-4d44-8923-c901806ad362"] = "HUM_F_ARM_PlateMail_A_1_Body",
    ["06eca048-d3a3-4ba1-a6bf-c2ff2e229309"] = "HUM_F_ARM_PlateMail_A_0_Skirt",
    ["17fdb19e-0f54-4b8c-b3ec-a35f5e131d6e"] = "HUM_F_ARM_Devils_Blacksmith_Pants",
    ["1c8c62d7-763a-4e55-a861-d76fe62be6ef"] = "HUM_F_ARM_Robe_Shar_Body_B",
    ["252df711-845f-40e5-8619-dce9783d6da6"] = "HUM_F_CLT_Camp_Citizen_B",
    ["300707a9-202d-4b43-b74d-6875a5654d6f"] = "HUM_F_CLT_Camp_Halsin_Body",
    ["48ba1660-773d-4e74-acfc-102ffd574675"] = "HUM_F_ARM_Bard_BodyBot",
    ["54c07bcd-34dd-42a6-b386-ca63c299288b"] = "HUM_F_ARM_Gortash_Body_Jacket",
    ["57c7c0f2-dfc2-46ed-9e35-872c2eba815c"] = "HUM_F_ARM_Elven_Umberlee_Chainshirt_Body",
    ["6cc07219-fcf5-4c33-a05e-754fc252f8f1"] = "HUM_F_CLT_Refugees_Corset_B",
    ["7500e2e5-bd87-4c49-a903-dc910ee43471"] = "HUM_F_ARM_Jaheira_Skirt",
    ["78194ec6-941a-4312-aeb9-b3352d5cc3ce"] = "HUM_F_ARM_Monk_A_Pants",
    ["914b7ae7-8ad2-4ab2-9003-0062d1364336"] = "HUM_F_ARM_Bhaal_Rags_Body",
    ["94b3647c-d303-4e1a-be3c-34954a46b571"] = "HUM_F_ARM_Robe_Umberlee_A_Shoulderpads_A",
    ["97ad4364-734a-44a4-8987-eaadf32fc1c4"] = "HUM_F_ARM_Devils_Blacksmith_Body",
    ["97f77217-0c39-4288-85a6-d566e380691c"] = "HUM_F_CLT_Doublet_Rich_C_Skirt_A",
    ["ac4da103-c285-43d7-b487-19132540701b"] = "HUM_F_ARM_BarbarianMagical_B_Chest",
    ["ad3236ec-c2ab-49f7-866b-3d4e1581ca87"] = "HUM_F_ARM_Jaheira_Pants",
    ["b5d9e061-4d02-4c3c-bd64-a654a4a59b96"] = "HUM_F_CLT_Camp_Minsc_Body",
    ["ebe7c864-5461-4581-b8f2-01b6fbe722eb"] = "HUM_F_CLT_Refugees_Corset_A",
    ["ef091ada-6bdc-4b2b-9d02-9e3b2a0a777e"] = "HUM_F_CLT_Camp_Shar_Body",
}
-- Keep-body (revealing) ids: only keys whose target visuals do not hide the Torso slot and that no item pairs with an unrouted Torso-hiding piece (15 of 21).
M.UNIQUETAV_REVEALING = {
    "ac4da103-c285-43d7-b487-19132540701b",  -- HUM_F_ARM_BarbarianMagical_B_Chest
    "97ad4364-734a-44a4-8987-eaadf32fc1c4",  -- HUM_F_ARM_Devils_Blacksmith_Body
    "17fdb19e-0f54-4b8c-b3ec-a35f5e131d6e",  -- HUM_F_ARM_Devils_Blacksmith_Pants
    "54c07bcd-34dd-42a6-b386-ca63c299288b",  -- HUM_F_ARM_Gortash_Body_Jacket
    "ad3236ec-c2ab-49f7-866b-3d4e1581ca87",  -- HUM_F_ARM_Jaheira_Pants
    "7500e2e5-bd87-4c49-a903-dc910ee43471",  -- HUM_F_ARM_Jaheira_Skirt
    "78194ec6-941a-4312-aeb9-b3352d5cc3ce",  -- HUM_F_ARM_Monk_A_Pants
    "06eca048-d3a3-4ba1-a6bf-c2ff2e229309",  -- HUM_F_ARM_PlateMail_A_0_Skirt
    "1c8c62d7-763a-4e55-a861-d76fe62be6ef",  -- HUM_F_ARM_Robe_Shar_Body_B
    "94b3647c-d303-4e1a-be3c-34954a46b571",  -- HUM_F_ARM_Robe_Umberlee_A_Shoulderpads_A
    "252df711-845f-40e5-8619-dce9783d6da6",  -- HUM_F_CLT_Camp_Citizen_Shirt_B
    "300707a9-202d-4b43-b74d-6875a5654d6f",  -- HUM_F_CLT_Camp_Halsin_Body
    "b5d9e061-4d02-4c3c-bd64-a654a4a59b96",  -- HUM_F_CLT_Camp_Minsc_Body
    "ef091ada-6bdc-4b2b-9d02-9e3b2a0a777e",  -- HUM_F_CLT_Camp_Shar_Body
    "97f77217-0c39-4288-85a6-d566e380691c",  -- HUM_F_CLT_Doublet_Rich_C_Skirt_A_1
}
return M
