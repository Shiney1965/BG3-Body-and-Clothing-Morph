# Upgrading to Body and Clothing Morph v1.4.7

v1.4.7 is an **in-place upgrade**. The module UUIDs are unchanged, so your per-character body choices and MCM
settings survive. There is no save-game migration step you need to do.

**What v1.4.7 releases.** The main file `ClothMorphRuntime.pak` 1.4.7.0 and the Sindae add-on `ClothMorphBCB.pak`
1.4.7.0 are new. **If you use the Sindae add-on, replace both files.** The SCO add-on (`ClothMorphSCO.pak`) is the
v1.4.3 file, unchanged, and stays at 1.4.3.0. This release makes **Sindae's re-cut outfits keep Sindae's cut**, makes
the mod **work beside Eve Body and Eve Body Global**, brings **the Tiefling tail** back on the Hide bodies and on the
bodies for a Tiefling Tav whose body comes from KAVT, and keeps **a remembered original body** in the save while its
body mod is turned off; see `CHANGELOG_v1.4.7.md`.

v1.4.5 brought **Hide on SBBF/BCB for every supported race** (on a Githyanki it also removes her natural body
markings), **KAVT's skin only for the Tavs KAVT gives its body**, also on the Vanilla shape, and, **with KAVT, body
tattoos read from KAVT's own tattoo sheet** (female Tiefling Tavs included). v1.4.4 brought own skin for elf,
Shadowheart and elder-body characters, no carry-over of body changes into another save, and SBBF garment fixes.

- **From v1.4.5:** see *From v1.4.5* — replace the main file, and the Sindae add-on if you use it.
- **From v1.4.4 or v1.4.3:** see *From v1.4.4 or v1.4.3* — replace the same files.
- **From v1.4.2 or v1.4.1:** see *From v1.4.2 or v1.4.1*.
- **From v1.3.0:** all three paks changed since — see *From v1.3.0*.
- **Removing the mod, or going back to an earlier version:** see *Uninstalling*, *Going back to v1.4.5* and *Going
  back to v1.4.4 or v1.4.3* — revert first (when going back to v1.4.5, only for characters
  who also use Eve Body).

---

## ⚠ If you were given any private TEST pak — remove it, and THE ORDER MATTERS

This is the one step that can cost you real work if you get it wrong, so it comes first.

**Do it in this order:**

> 1. In BG3 Mod Manager, **deactivate** the module.
> 2. **Save / export the load order.** Do not skip this.
> 3. **Only now** delete the `.pak` from your `Mods` folder.

**Why the order matters.** If you delete a pak while its module is still listed in your saved load
order, the game finds a load-order entry pointing at a file that no longer exists and responds by
**discarding your entire mod list** — silently, with no message. Rebuilding a large load order by hand
is hours of work.

**The pak this matters most for** is **`ClothMorphTieflingBT1_TEST.pak`** (module
`b57bab2c-5679-5445-8fee-ca8c282990a5`). Leaving it **active** silently blocks the built-in Tiefling
bodies, because it registers the same Tiefling body family and takes precedence. The Script Extender
log says so plainly:

```
[ClothMorphRuntime:BuiltinTiefling] native tif_f_bt1 registration not applied: legacy-provider-loaded
  (remove ClothMorphTieflingBT1_TEST.pak to use the built-in Tiefling bodies)
```

**The other private test builds that were circulated**, all of which should be removed the same way:

- `ClothMorphRuntime_1.3.2_Unit4_HumanUnderwear_TEST.pak`
- `ClothMorphUnderwearBCBPak_TEST.pak`
- `ClothMorph_SCO_BCB_TargetedDiagnostics_LoaderFix_20260821_TEST.pak`
- `ClothMorph_SCO_SoulVestAlt_CompatibilityAlias_20260822_TEST.pak`
- `ClothMorphSindaeImportedOutfits_Recluse_Wave2_v2_20260830_TEST.pak` (and any earlier Recluse Wave 2 test build)

**Never run a second `ClothMorphRuntime*.pak` beside the release.** A circulated test Runtime carries
the same module UUID (`20aca985-e3e9-41d7-bf8f-10f2a3c413e4`) as the release Runtime, and two modules
with one UUID is not a supported state.

**Almost nobody has any of these files.** If you have only ever installed this mod from its published
downloads, skip straight to the next section.

---

## Where each pak comes from

| Pak | Version | Zip of this release |
|---|---|---|
| `ClothMorphRuntime.pak` (Main, required) | **1.4.7.0** | `BodyAndClothingMorph_v1.4.7_Main.zip` or `BodyAndClothingMorph_v1.4.7_AIO.zip` |
| `ClothMorphSCO.pak` (SCO add-on, optional) | **1.4.3.0** (unchanged since v1.4.3) | `BodyAndClothingMorph_v1.4.7_SCO_addon.zip` or the AIO |
| `ClothMorphBCB.pak` (Sindae add-on, optional) | **1.4.7.0** (new) | `BodyAndClothingMorph_v1.4.7_Sindae_addon.zip` or the AIO |

The SCO add-on pak in the v1.4.7 zips is the same file as in the v1.4.3, v1.4.4 and v1.4.5 zips; only the requirement
text beside it changed. This mod's repository is https://github.com/Shiney1965/BG3-Body-and-Clothing-Morph.

**Mixing versions:**

- **The Sindae add-on 1.4.3.0 with this main file** works, but Sindae's re-cut outfits then get no new fits on Vanilla
  and SBBF.
- **The Sindae add-on 1.4.7.0 with an older main file** (v1.4.2 to v1.4.5) works as the 1.4.3.0 add-on did; the re-cut
  outfits get no new fits.
- **The SCO add-on v1.4.3 works with this main file.** Nothing its routes use was removed from the main file.
  When the SCO add-on loads, the Script Extender log shows a line beginning
  `ClothMorphSCO v1.2 loaded: registered refit maps`.
- **The SCO add-on of the v1.4.2 release (1.4.1.0).** Replace it with the SCO add-on v1.4.3.
- None of the add-ons' `meta.lsx` files pins a main-file version.

---

## From v1.4.5

1. **Close the game fully.**
2. Replace **`ClothMorphRuntime.pak`** in your `Mods` folder with the one from the Main or AIO zip. The file name
   and UUID are unchanged, so overwrite the old file rather than ending up with two copies in `Mods`.
3. If you use the Sindae add-on, replace **`ClothMorphBCB.pak`** the same way (Sindae add-on or AIO zip). Keep
   `ClothMorphSCO.pak`: the v1.4.3 file is the file of this release.
4. Verify the paks against the SHA-256 values in `PAK_SHA256SUMS.txt` if you want to be certain.
5. In BG3 Mod Manager, **Refresh**, then **export the load order** once. The main module should read **1.4.7.0**
   and the Sindae add-on **1.4.7.0**.
6. **Start the game again from a full stop.** The tail mapping of the Tiefling bodies is module data, which the game
   reads when it starts.

**What happens when you load a save:**

- With BCBPak or BCB Unique Tav Data, Sindae's re-cut outfits show the new look on characters who have a shape set.
  `KNOWN_ISSUES_v1.4.7.md` lists the outfits. Nothing needs to be picked again.
- With Eve Body Global, characters on the Vanilla shape wear this mod's copies of the game's own clothes.
- If an older version recorded Eve Body's clothing setting as a character's original, it is corrected.
- A female Tiefling on SBBF or BCB with **Hide on SBBF/BCB**, and a female Tiefling Tav to whom KAVT gives its
  Tiefling body, on every shape, show the game's own female Tiefling tail again. Nothing needs to be picked again.
- If the body mod that gave a character her original body (for example KAVT) is turned off, the remembered original
  stays in the save and is used again when the body mod is back on. Meanwhile the mod uses the body the game gives
  the character now, and the Script Extender log says so at each save load. Revert or `!cm_resetorig` while the body mod is off still
  forgets it.
- **A save that was already loaded and saved with v1.4.5 while that body mod was turned off** is not changed: it
  holds the game's body as the character's original. To get the body mod's body back, see *A body mod removed from a
  playthrough* in `KNOWN_ISSUES_v1.4.7.md`.
- v1.4.7 stores one new value in your saves, and only for a character it met with Eve Body (or a sibling of it)
  switched on. The record file `ClothMorphRuntime_basewrites.json` is used as before.

---

## From v1.4.4 or v1.4.3

1. **Close the game fully.**
2. Replace **`ClothMorphRuntime.pak`** in your `Mods` folder with the one from the Main or AIO zip. The file name
   and UUID are unchanged, so overwrite the old file rather than ending up with two copies in `Mods`.
3. If you use the Sindae add-on, replace **`ClothMorphBCB.pak`** the same way (Sindae add-on or AIO zip). Keep
   `ClothMorphSCO.pak`: the v1.4.3 file is the file of this release.
4. Verify the paks against the SHA-256 values in `PAK_SHA256SUMS.txt` if you want to be certain.
5. In BG3 Mod Manager, **Refresh**, then **export the load order** once. The main module should read **1.4.7.0**
   and the Sindae add-on **1.4.7.0**.
6. **Start the game again from a full stop.** The Hide bodies, the KAVT-skin Vanilla bodies and the KAVT-sheet
   Tiefling bodies of v1.4.5 and the Tiefling tail mapping are module data, which the game reads when it starts.

**What happens when you load a save:**

- Characters that already have a shape set get the bodies new in v1.4.5 when the save loads. Nothing needs to be picked
  again. With **Hide on SBBF/BCB**, characters on the elf body, Shadowheart, characters on the elder body, Tieflings
  and Githyanki now get Hide bodies, and other characters on the human body with KAVT get the base-game skin instead
  of KAVT's. With KAVT, a human, half-elf, elf or drow Tav to whom KAVT gives its body gets KAVT's skin on the Vanilla
  shape, and characters KAVT does not touch get the base-game skin bodies on Match Vanilla.
- **With KAVT, body tattoos change look:** the bodies of a Tav to whom KAVT gives its body (Match Vanilla and the
  Vanilla shape), and of a female Tiefling Tav to whom KAVT gives its Tiefling body, now read KAVT's own tattoo sheet.
  A Tav with no body tattoo no longer shows a large full-body pattern; KAVT, KAZSTRA and TFW tattoos show the same designs
  as on KAVT's body; a pick from a tattoo mod made for the game's tattoo sheet (for example Rogue Tattoo) now shows KAVT's art at
  that slot. See *Body tattoos with KAVT: KAVT's tattoo sheet* in `KNOWN_ISSUES_v1.4.7.md`.
- **An origin companion whose save holds a body-shape value the game does not use** (for example 2) is read with the
  shape the game gives that origin, so a supported companion's body picks work.
- **With KAVT, a human or half-elf Tav whose shape was first set while KAVT was not installed** no longer counts as one KAVT gives its
  body: on Match Vanilla she now gets the base-game skin bodies (with the game's tattoo sheet) instead of KAVT's
  tattoo-variant bodies, so with KAVT installed she can show a large full-body pattern on this mod's bodies. **Hide on
  SBBF/BCB** removes it on SBBF and BCB; to fix it on every shape, see *KAVT's skin: which characters get it* in
  `KNOWN_ISSUES_v1.4.7.md`.
- **Githyanki on Hide:** their natural body markings are hidden too, and a one-time notice says so (in Mod
  Configuration Menu's notification window; if that cannot be shown, in the Script Extender console at each load). Switch the
  setting to **Match Vanilla** to keep the markings.
- The changes listed under *From v1.4.5* apply too.
- v1.4.5 stores no new kind of data in your saves; for v1.4.7 see *From v1.4.5*. The record file
  `ClothMorphRuntime_basewrites.json` of v1.4.4 is used as before.

**Coming from v1.4.3, also:**

- Characters on the elf body, Shadowheart and characters on the elder body that already have a shape set switch to
  their own skin when the save loads (new in v1.4.4).
- From the first body change on, the mod keeps its record file `ClothMorphRuntime_basewrites.json` in
  `%LOCALAPPDATA%\Larian Studios\Baldur's Gate 3\Script Extender\`. You do not need to do anything with it.
- **If a save picked up a body carried over from another save under v1.4.3,** the Script Extender log warns at each
  load that the character has one of this mod's bodies recorded as its original. Quit to desktop, start the game and
  load that save; if the character's shape is not set (for example after Revert), pick the shape once. Then **save
  the game**. The mod then remembers the character's own body, and the warning stops.

---

## From v1.4.2 or v1.4.1

1. **Close the game fully.**
2. Replace **`ClothMorphRuntime.pak`** in your `Mods` folder with the one from the Main or AIO zip. The file name
   and UUID are unchanged, so overwrite the old file rather than ending up with two copies in `Mods`.
3. If you use the Sindae add-on, replace **`ClothMorphBCB.pak`** the same way (Sindae add-on or AIO zip).
4. If you use the SCO add-on and do not already have v1.4.3 of it, replace **`ClothMorphSCO.pak`** the same way.
5. Verify the paks against the SHA-256 values in `PAK_SHA256SUMS.txt` if you want to be certain.
6. In BG3 Mod Manager, **Refresh**, then **export the load order** once. The main module should read **1.4.7.0**,
   the Sindae add-on **1.4.7.0** and the SCO add-on **1.4.3.0**.
7. **Start the game again from a full stop.** The Tiefling tail fix of v1.4.3, the skin-matched bodies of v1.4.4, the
   Hide bodies of v1.4.5 and the Tiefling tail mapping of v1.4.7 are module data, which the game reads when it starts.

The body choice stays stored per character as before. The changes listed under *From v1.4.5* apply too. Characters on
the elf body, Shadowheart and characters on the elder body switch to their own skin when the save loads. With **Hide on
SBBF/BCB**, Githyanki characters also lose their natural body markings on SBBF and BCB (see *From v1.4.4 or v1.4.3*). If you had ticked
"Re-apply on save load" in MCM, nothing changes either: that checkbox did nothing and was removed in v1.4.3.

### Coming from v1.4.1 with the Sindae add-on

The add-on changed in v1.4.2 as well: it no longer declares a dependency on BCBPak, so the mod manager no longer
forces BCBPak back into the load order. It works with either **BCBPak** or **BCB Unique Tav Data** (an optional
file on the Nexus 2351 page); with BCB Unique Tav Data, 141 of its 154 original garments are present and routed.
It also needs **Sindae's Texture Pack** (Nexus 9716), which supplies some of the garment materials — not a new
requirement, but one earlier documentation did not name.

**If you already play with BCBPak, do not remove it from an existing playthrough because of this
change.** 18 BCBPak items do not exist in BCB Unique Tav Data and would vanish from your save. The
Sindae add-on no longer needs BCBPak; whether you can drop BCBPak from an existing save is a question
for Sindae's mod.

---

## From v1.3.0

1. With the game closed, replace **`ClothMorphRuntime.pak`** with the one from the Main or AIO zip.
2. If you use SCO, replace **`ClothMorphSCO.pak`** — see *Where each pak comes from*. It is **not**
   byte-identical to v1.3.0: since v1.4.1 it adds the Drow, Druid and Oathbreaker routes.
3. If you use the Sindae add-on, replace **`ClothMorphBCB.pak`** with the 1.4.7.0 file. The file name is unchanged,
   so overwrite the old one rather than ending up with two copies of the add-on in `Mods`. The add-on also needs
   **Sindae's Texture Pack** (Nexus 9716).
4. Verify the paks against the SHA-256 values in `PAK_SHA256SUMS.txt` if you want to be certain.
5. Make sure your **BG3 Script Extender is v29 or newer** and your **Mod Configuration Menu is 1.40.1 or newer**.
6. Check the load order (*Load order* in `README.md`), and do not leave older duplicate ClothMorph paks in the
   `Mods` folder.
7. Start the game from a full stop, and confirm in the Script Extender log that the Tiefling registration applied. If it says
   `legacy-provider-loaded`, go back to the section above.

Nothing else is required. Because all three module UUIDs are unchanged, saved body choices and MCM
settings carry straight over.

---

## The Sindae add-on rename

Since v1.4.1 your mod manager shows **Cloth Morph Sindae Add-On** where it used to show
*Clothing Morph - BCB Add-on*. It is the same mod, the same file (`ClothMorphBCB.pak`) and the same
UUID.

Refresh your mod manager and export the load order once so it picks up the new name and version.

One cosmetic quirk to expect: the mod manager reads **Cloth Morph Sindae Add-On 1.4.7.0** while the
Script Extender log still prints `ClothMorphBCB v1.0`. That second number is the add-on's internal
script revision, not the module version.

---

## From v1.2.x

Do the v1.3 upgrade steps first, then everything above.

The separate `ClothMorphContent.pak` and `ClothMorphGithyanki.pak` were retired in v1.3 because their
content moved inside `ClothMorphRuntime.pak`. Remove them using the same **deactivate → save the load
order → delete** sequence described at the top of this document, and for the same reason.

If you had previously disabled a character with `!cm_revert` back on v1.2.0, run `!cm_revert` (or press **Revert**
in MCM) once more on that character after updating. Save records from that version could not distinguish a revert
from a Vanilla selection.

---

## Uninstalling

**Revert first.** Before you remove the mod, control each character whose shape you changed and press **Revert** in
MCM (*General > Body replacement*) or type `!cm_revert`. Close the menu and wait until the character's clothes are
back on, then save. For a character you cannot control (a dismissed companion or a hireling), use
`!cm_revert <character GUID>`. Only then deactivate every ClothMorph module, **save/export the load order**, and only
then delete the pak files.

Why: a body choice writes data into your save. Every pick, Vanilla included, records a changed equipment-race
setting on the character, and for Tiefling females the mod also stores four fields of its own. Revert puts the
character's original setting back.

ClothMorph adds no save-required items or characters of its own.

**The record file.** Since v1.4.4 the mod keeps `ClothMorphRuntime_basewrites.json` in
`%LOCALAPPDATA%\Larian Studios\Baldur's Gate 3\Script Extender\` and never deletes it. Nothing else reads it. After you
have removed the mod you can delete that file.

**The Githyanki notice.** Mod Configuration Menu remembers in its own settings that the one-time Githyanki notice was
shown. That entry does nothing once this mod is removed. The same goes for the messages about Eve Body.

---

## Going back to v1.4.5

If a character uses both this mod and Eve Body (or Eve Gith Body or Eve Half-Orc Body), press **Revert** for that character first, wait until the clothes are
back on, and save. For everyone else no Revert is needed: v1.4.7 adds no new bodies.

Close the game fully, overwrite `ClothMorphRuntime.pak` with the v1.4.5 file and, if you use the Sindae add-on,
`ClothMorphBCB.pak` with the 1.4.3.0 file (same file names, same UUIDs), refresh and export the load order in BG3 Mod
Manager, and start the game from a full stop. v1.4.5 then behaves as v1.4.5 did:

- Sindae's re-cut outfits go back to their earlier look, and the Vanilla shape shows Eve-shaped clothes with Eve Body
  Global.
- If a save is loaded while a body mod is turned off and then saved, that save forgets the body mod's body as the
  character's original.
- A female Tiefling on the Hide bodies, or a female Tiefling Tav to whom KAVT gives its Tiefling body, has no tail
  again.

---

## Going back to v1.4.4 or v1.4.3

1. **In v1.4.7, Revert first**: control each character whose shape you changed and press **Revert** (or
   `!cm_revert`; for a character you cannot control, `!cm_revert <character GUID>`). Close the menu, wait until the
   clothes are back on, and **save**. A character that used the mod's fallback path can otherwise keep a reference to
   one of the Hide bodies or KAVT-sheet Tiefling bodies of v1.4.5 and later in the save, which the older version does
   not have; for v1.4.3 the same goes for the skin-matched bodies of v1.4.4. Revert also matters for a character whose
   remembered original body is not loaded (its body mod is turned off or was removed): since v1.4.7 that body stays in
   the save, and the older version's Revert would put that missing body back on the character. Revert in v1.4.7
   forgets it.
2. Close the game fully, overwrite `ClothMorphRuntime.pak` with the older file and, if you use the Sindae add-on,
   `ClothMorphBCB.pak` with the 1.4.3.0 file (same file names, same UUIDs), refresh and
   export the load order in BG3 Mod Manager, and start the game from a full stop.
3. Load the save and pick the shape again for each character in the older version (after Revert the mod is off for
   them).
4. v1.4.4 keeps using the record file `ClothMorphRuntime_basewrites.json`; v1.4.3 ignores it, and you can then delete
   it.

With v1.4.4, **Hide on SBBF/BCB** does not apply to characters on the elf body, Shadowheart's body or the elder body,
nor to Tieflings and Githyanki; the human-body Hide body without KAVT has no material again; KAVT's skin is used as
v1.4.4 did, and with KAVT this mod's bodies read the game's tattoo sheet again; and an origin companion whose save
holds a body-shape value the game does not use is left alone again. With v1.4.3, characters on the elf body,
Shadowheart and characters on the elder body also get the human-skinned bodies again, and a body change can carry
over into another save until the game is restarted.

---

## Version numbers you will see

| Module | Version |
|---|---|
| Body and Clothing Morph (Main) | **1.4.7.0** |
| Clothing Morph - SCO Add-on | **1.4.3.0** (**1.4.1.0** with the pak of the v1.4.2 release) |
| Cloth Morph Sindae Add-On | **1.4.7.0** |

The Script Extender log line for the built-in Tiefling bodies ends `Runtime 1.4.7.0)`; in v1.4.5 it ended
`Runtime 1.4.5.0`, in v1.4.4 `Runtime 1.4.4.0`, in v1.4.3 `Runtime 1.4.3.0`, and in v1.4.1 and v1.4.2 `Runtime 1.4.1.0`.
That line tells you which main file a log comes from. The main file's log banners read `BootstrapServer v4.29` and
`BootstrapClient v4.29` (v1.4.5: `v4.26`; v1.4.4: `v4.25`).

Release summary, module UUIDs and the log lines you can check: `RELEASE_NOTES_v1.4.7.md`.
