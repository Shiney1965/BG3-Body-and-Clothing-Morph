# Body and Clothing Morph v1.4.7 — release notes

v1.4.7 changes the main file and the Sindae add-on. **Sindae's re-cut outfits:** outfits that Sindae made by
re-cutting base-game clothes, for example Ribcage Armour and Hide Pants, now keep Sindae's cut: Sindae's own meshes in
BCB mode, and new per-outfit fits on Vanilla and SBBF. **Eve Body and Eve Body Global:** the mod now works beside
them. **The Tiefling tail** is back on SBBF and BCB with **Hide on SBBF/BCB**, and on every shape for a female
Tiefling Tav to whom KAVT gives its Tiefling body. **A body mod turned off for a while** no longer makes a save forget
that mod's body for a character. The SCO add-on is the v1.4.3 file, unchanged. Every change is listed in
`CHANGELOG_v1.4.7.md`; the limits are in `KNOWN_ISSUES_v1.4.7.md`.

## The zips

| Zip | Contents |
|---|---|
| `BodyAndClothingMorph_v1.4.7_Main.zip` | `ClothMorphRuntime.pak` 1.4.7.0 + the documents |
| `BodyAndClothingMorph_v1.4.7_SCO_addon.zip` | `ClothMorphSCO.pak` 1.4.3.0 (unchanged since v1.4.3) + its changelog and requirements note |
| `BodyAndClothingMorph_v1.4.7_Sindae_addon.zip` | `ClothMorphBCB.pak` 1.4.7.0 (new) + its requirements note |
| `BodyAndClothingMorph_v1.4.7_AIO.zip` | all three paks + the documents |

The SHA-256 of each pak is in `PAK_SHA256SUMS.txt`.

## Modules

Module UUIDs, folders and names are unchanged from v1.4.1, so v1.4.7 is an in-place upgrade.

| Pak | Module name | Module UUID | Folder | Version |
|---|---|---|---|---|
| `ClothMorphRuntime.pak` (Main, required) | Body and Clothing Morph | `20aca985-e3e9-41d7-bf8f-10f2a3c413e4` | `ClothMorphRuntime` | **1.4.7.0** |
| `ClothMorphSCO.pak` (optional) | Clothing Morph - SCO Add-on | `0d73fe2f-49ae-528e-9a9b-160e7f124afc` | `ClothMorphSCO` | **1.4.3.0** |
| `ClothMorphBCB.pak` (optional) | Cloth Morph Sindae Add-On | `78f1571f-ffb5-5646-8a5b-63aac7ce2ecd` | `ClothMorphBCB` | **1.4.7.0** |

The main file's `meta.lsx` declares one dependency: Mod Configuration Menu (`755a8a72-407f-4f0d-9a33-274ac0f0b53d`),
version **1.40.1**. The Script Extender is not a `meta.lsx` dependency; the mod's `ScriptExtender/Config.json`
declares `"RequiredVersion": 29`. The Sindae add-on's `meta.lsx` has no dependencies. Without the main file, the add-ons register nothing and write a warning to the Script Extender log instead.

**What your mod manager shows.** Since v1.4.5 the main file's description text names the requirements as "Mod
Configuration Menu 1.40.1 or newer and BG3 Script Extender" (it said "Requires MCM 1.19+" before) and lists
standard-body Tiefling females among the covered bodies. The Sindae add-on shows as **Cloth Morph Sindae Add-On
1.4.7.0**; its new description says that the re-cut outfits need the main file 1.4.7 or newer. The SCO add-on's own
description text asks for the main file by its internal script revision, "runtime v4.10+"; the main file v1.4.7 meets
it.

## Script Extender log lines you can check

These lines help you check your own install. The main file:

- The log banners read `BootstrapServer v4.29` and `BootstrapClient v4.29` (v1.4.5: `v4.26`).
- The line for the built-in Tiefling bodies ends `Runtime 1.4.7.0)` (it ended `Runtime 1.4.5.0` in v1.4.5,
  `Runtime 1.4.4.0` in v1.4.4, `Runtime 1.4.3.0` in v1.4.3, and `Runtime 1.4.1.0` in v1.4.1 and v1.4.2). That line tells you which main file a log
  comes from.
- Each time the mod's scripts start (game start and every save load), one line reports the record file of body
  changes, for example `Base-body ledger file read: 1 record(s) (ClothMorphRuntime_basewrites.json)` or
  `Base-body no ledger file (nothing to undo) (ClothMorphRuntime_basewrites.json)`.
- When a save loads after body changes in the same game session:
  `RestoreAllBaseWrites(SavegameLoaded): restored <n> CV(s), dropped <n>, kept <n>, failed <n>`.
- A body pick for a character with a skin-matched body ends with, for example,
  `(choice=sbbf; elf skin, original 9e43f0e4-d063-d85c-87b4-470d569645db)`; the skin is named `elf`, `shadowheart`
  or `elder`. With **Hide on SBBF/BCB** it reads, for example, `(choice=sbbf; elf skin, body tattoos hidden, original …)`;
  for a Tiefling `tiefling body, body tattoos hidden`, for a Githyanki
  `githyanki body, body tattoos and natural body markings hidden`. A Vanilla pick that uses KAVT's skin notes
  `KAVT skin on the vanilla mesh`. A pick for a female Tiefling Tav whose bodies read KAVT's tattoo sheet notes
  `tiefling body, KAVT's tattoo sheet`.
- When an origin companion's save holds a body-shape value the game does not use, the log notes once per character
  `<character GUID>: body shape <n> in the save is not a value the game uses; ClothMorph uses <0 or 1>, the shape the game gives this origin (body type <n>)`,
  and the `!cm_status` BodyShape line adds `(the save holds <n>; the origin's shape is used)`.
- A Githyanki on a Hide body also gets the warning line
  `Hide on SBBF/BCB: <character> is a Githyanki; her hide body also removes her natural body markings (the game draws them the same way as tattoos)`.
- `!cm_status` prints a `Ledger :` line (what the mod would put back on another save load, or `(no record)`), a
  `Skin :` line
  (`elf skin clones`, `shadowheart skin clones`, `elder skin clones`, `human-skinned bodies (unchanged)`, or, for
  Tieflings and Githyanki, `this race's own bodies (no skin-family clones)`), and, new in v1.4.5, a `Tattoos :` line
  (what the tattoo setting selects on SBBF and BCB) and a `Vanilla :` line (which skin the Vanilla shape gets); for a
  female Tiefling Tav whose bodies read KAVT's tattoo sheet, the `Vanilla :` line, and with Match Vanilla the
  `Tattoos :` line, name `KAVT's tattoo sheet`.
- If an old Tiefling test pak is still active, the built-in Tiefling bodies do not load and the log says:

  ```
  [ClothMorphRuntime:BuiltinTiefling] native tif_f_bt1 registration not applied: legacy-provider-loaded
    (remove ClothMorphTieflingBT1_TEST.pak to use the built-in Tiefling bodies)
  ```

  Remove that pak in the order given in `UPGRADING_TO_v1.4.7.md`.
- The Tiefling underwear refits: `[ClothMorphRuntime:BuiltinTiefling] experimental clothing overlay: 35 applied, 0 dropped`.
- The human-family underwear refits: `RegisterExternalRefits(BuiltinHumanUnderwear): added=28`, or
  `added=42` with BCBPak or Eve Body Global.
- A body change made with a hotkey or a console command that cannot be applied prints
  `body applied: <choice> (not available for this character)` in the console.
- Since v1.4.5, if a step of the mod's save-load handling fails, the Script Extender console shows
  `<event>: load step <step> failed: <error>` (once per step and save load).
- When a remembered original body is not loaded (its body mod is turned off or was removed), the log says, at each
  save load, that it stays in the save and which body is used meanwhile:
  `SetBaseBody: <character> cv=<CharacterVisual>: the recorded original body <body> is not loaded (its body mod is turned off or was removed?); it stays in the save and is used again when that body is loaded; meanwhile …`.
  The `!cm_status` `BaseBody` line then shows `(orig <body> (not loaded; kept; using <body used meanwhile>))`. Revert and `!cm_resetorig` log one
  line when they forget such a body: `… the recorded original body <body>, which is not loaded, is forgotten now; it is recorded again only by a body pick made while its body mod is loaded`.
- **Sindae's re-cut outfits.** When the mod prepares the clothes for a shape, the log counts them, for example
  `BlanketPass(vanilla): 0 outfit(s) keep the source mod's own meshes, 44 outfit(s) use per-outfit refits.`
  If there is more than one such line for a shape, the last one counts. The numbers with the Sindae add-on 1.4.7.0:

  | Sindae's mod | `vanilla` | `sbbf` | `bcb` |
  |---|---|---|---|
  | BCBPak | 45 use refits | 49 use refits | 75 keep their own meshes |
  | BCB Unique Tav Data | 44 use refits | 47 use refits | 1 keeps its own meshes |
  | both, BCBPak below BCB Unique Tav Data | 45 use refits | 49 use refits | 75 keep their own meshes |
  | both, BCB Unique Tav Data below BCBPak | 44 use refits | 48 use refits | 7 keep their own meshes |

  For Tieflings the line starts `BlanketPass(tif_f_bt1/vanilla)` and the numbers on Vanilla and SBBF are 43 and 43 with
  BCBPak, 42 and 42 with BCB Unique Tav Data.
- `… listed outfit(s) left as before: a piece's file is not the source mod's.` in the same place is information, not
  an error: those outfits keep their earlier look. With BCB Unique Tav Data alone it reads `6 listed outfit(s)` in BCB
  mode.
- `!cm_bcbpak` in the server console prints
  `BCBPak present = <true or false>  (base vanilla-VR remap <ENABLED, ENABLED for Eve Body Global or DISABLED>; per-outfit rules for BCBPak's outfits <ON or OFF>; …)`.
- With Eve Body Global:
  `Eve Body Global DETECTED -> base vanilla-VR remap ENABLED; sbbf/bcb and external refits unaffected.`
- With Eve Body: `notice 'evebody_both_on' passed to the MCM notification window` in the client log when the message
  is shown; `SetClothed: <character> wears EquipmentRace <id> of another body mod; left as it is.` when a Revert
  leaves Eve Body's clothes alone; and
  `<character>: EquipmentRace <id> belongs to a body mod that is not in the load order -> <id>.` when a character gets
  the game's clothing setting back.

The Sindae add-on:

- Its log lines say `ClothMorphBCB v1.0`. That is the add-on's internal script revision, not the module version.
- With BCB Unique Tav Data in the load order, a save load logs
  `[ClothMorphBCB] BCBUniqueTav1: BCB Unique Tav Data present; registered (vanilla=21 sbbf=20 bcb=0 keepBody=15 sourceChanged=0 returned=true)`
  and `[ClothMorphRuntime:EquipRace] RegisterExternalRefits(BCBUniqueTav1): added=41 unchanged=0 pending(unresolved)=0 collided(base kept)=0 badChoice=0`.
- For the re-cut outfits it logs
  `[ClothMorphBCB] BCBOutfits1: BCB Unique Tav Data present; 91 per-outfit row(s) handed over (returned=true)` (94
  rows with BCBPak, 185 with both). With a main file older than 1.4.7:
  `BCBOutfits1: this Body and Clothing Morph is older than 1.4.7 and has no per-outfit refits; registered nothing`.

The SCO add-on:

- When it loads, the log shows a line beginning `ClothMorphSCO v1.2 loaded: registered refit maps`.

## Upgrading

Upgrading from v1.4.5, v1.4.4 or v1.4.3: replace `ClothMorphRuntime.pak` and, if you use the Sindae add-on,
`ClothMorphBCB.pak`; keep your SCO add-on. Upgrading from v1.4.2 or v1.4.1:
replace `ClothMorphRuntime.pak`, replace `ClothMorphBCB.pak` if you use the Sindae add-on, and replace
`ClothMorphSCO.pak` unless you already have the SCO add-on v1.4.3. Upgrading from v1.3.0: replace all three paks. Then
start the game again from a full stop. In every case, deactivate and save/export the load order *before* deleting any
pak file. The complete sequence, and what to do before you uninstall or go back to an earlier version, is in
`UPGRADING_TO_v1.4.7.md`.

Repository: https://github.com/Shiney1965/BG3-Body-and-Clothing-Morph
