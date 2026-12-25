# Changelog — Body and Clothing Morph for SBBF and BCB

## v1.4.7 — 2026-12-25

**The main file and the Sindae add-on change.** `ClothMorphRuntime.pak` is now 1.4.7.0 and `ClothMorphBCB.pak` is now
1.4.7.0 (it was 1.4.3.0). The SCO add-on (`ClothMorphSCO.pak`) is the v1.4.3 file, unchanged, and stays at 1.4.3.0;
its zip is re-issued only because its requirement text now names the main file v1.4.7. They come as four zips: Main,
SCO add-on, Sindae add-on and AIO. Module UUIDs are unchanged, so this is an **in-place upgrade**: replace
`ClothMorphRuntime.pak` and, if you use the Sindae add-on, `ClothMorphBCB.pak`, then **start the game again from a
full stop**. The full sequence, and what to do before you uninstall or go back to an earlier version, is in
`UPGRADING_TO_v1.4.7.md`.

v1.4.6 was not released; its changes are part of v1.4.7.

### Fixed — Sindae's re-cut outfits keep Sindae's cut (main file and Sindae add-on)

- **Before:** Sindae made many outfits by re-cutting base-game clothes. BCBPak does this under the game's own garment
  ids, so this mod replaced those pieces with its fits of the base-game clothes, in all three modes, and Sindae's cut
  was lost (for example the open thighs and the panties of Ribcage Armour and Hide Pants). BCB Unique Tav Data gives
  them ids of their own; many of those pieces had no fit and stayed BCB-shaped on a Vanilla or SBBF body.
- **Now, BCB mode (main file):** with BCBPak, 75 of these outfits show Sindae's own meshes. With BCB Unique Tav Data,
  Juicy Thicc Deva Outfit does too; the others already did, apart from six that contain a base-game piece.
- **Now, Vanilla and SBBF modes (main file and Sindae add-on together):** new fits made from Sindae's own meshes, set
  per outfit (a few pieces use a fit this mod already had). With BCBPak: 45 outfits on Vanilla, 49 on SBBF. With BCB
  Unique Tav Data: 44 on Vanilla, 47 on SBBF. The add-on has 140 new mesh files for them. They keep Sindae's materials
  and body masks; only the fitted panties of the Hide Pants for BCBPak use the game's own cloth material instead.
- **An outfit is switched only when every piece of it has a fit** in that mode; otherwise it looks as in v1.4.5. The
  game's own clothes keep their fits, also where they share a piece with one of these outfits.
- **Tieflings** get the new fits except on a few outfits. `KNOWN_ISSUES_v1.4.7.md` lists the outfits with and without
  new fits and the limits.

### Fixed — Long Skirt and Battle Bra on Vanilla and SBBF (main file and Sindae add-on)

- With BCB Unique Tav Data the battle bra kept Sindae's BCB shape on every body; it is now fitted to the Vanilla and
  SBBF bodies. With BCBPak the bra of the underwear is now hidden under it.

### New — works beside Eve Body and Eve Body Global (main file)

- **Eve Body 8** (Nexus 27679; **Eve Gith Body**, Nexus 27704, and **Eve Half-Orc Body**, Nexus 27758, are recognised
  too): the mod no longer records Eve Body's clothing setting as a character's original, and corrects such a record
  from an earlier version when the save loads.
- **Revert** makes the clothes follow the body that is showing: Eve Body's clothes with Eve Body's body, the game's
  clothes with the game's body. When Eve Body has been removed, a character with a record in this mod but no shape set
  gets the game's clothing setting back at the load.
- **A message** tells you when a character has a shape from this mod and Eve Body switched on, at the pick or when the
  save loads, once per character on your PC.
- **The picked shape stays** when Eve Body moves the character to another body model, at a load or when a companion
  joins the party again. The load order of the two mods does not matter.
- **Skin:** a character on Eve Body's elf body, and Shadowheart on hers, gets her own skin on this mod's bodies.
- **Eve Body Global:** the Vanilla shape uses this mod's copies of the game's own clothes with it, as it does with
  BCBPak, and the 14 Vanilla underwear refits are added too.
- Without any of these mods, nothing changes.

### Fixed — the Tiefling tail on the Hide bodies and on the bodies for KAVT Tiefling Tavs (main file)

- **Before:** in v1.4.5 a female Tiefling had no tail, and the patch of body where the tail attaches was missing,
  when (a) her body was SBBF or BCB and the tattoo setting was **Hide on SBBF/BCB**, or (b) she was a Tav to whom KAVT
  gives its Tiefling body (KAVT installed), with any body choice: Vanilla, SBBF or BCB. A Tiefling whose body does not come
  from KAVT, on the Vanilla shape or on SBBF and BCB with **Match Vanilla**, was not affected. v1.4.4 and earlier were not affected.
- **Now:** the game's own female Tiefling tail is attached to every Tiefling body of this mod, as on the plain
  Tiefling bodies since v1.4.3. Restart the game fully after installing.

### Fixed — a body mod turned off for a while no longer costs a character that mod's body (main file)

- **Before:** if you pick a shape while a body mod is installed (for example KAVT), the mod remembers that mod's body
  as the character's original. In v1.4.5, loading a save while that body mod was turned off and then saving made the
  save forget it. With the body mod back on, a human, half-elf, elf or drow Tav who had KAVT's body got the base-game
  skin and the game's tattoo sheet (so she could show the large full-body pattern), and for any character who had
  KAVT's body Revert put back the game's body instead of KAVT's.
- **Now:** the remembered original stays in the save. While that body is not loaded the mod does not use it: it uses
  the body the game gives the character now, and Revert puts that body back. When the body mod is loaded again, the
  mod uses the remembered body again, with no steps needed.
- A save that was already loaded and saved with v1.4.5 while the body mod was turned off is not changed: it holds the
  game's body as the character's original. `KNOWN_ISSUES_v1.4.7.md` (*A body mod removed from a playthrough*) has the
  steps that put the body mod's body back.

### Changed (main file and Sindae add-on)

- **Permissions:** new paragraph *No use in any mod that asks for money*; see *Permissions* in `README.md`.
- **Log:** when a remembered original body is not loaded, the Script Extender log says so at each save load in an
  information line (it was a warning): the body stays in the save, and which body is used meanwhile.
- **`!cm_status`:** the `BaseBody` line marks a remembered original that is not loaded as
  `(not loaded; kept; using <body>)`.
- **Revert and `!cm_resetorig`** still forget the remembered original, also one that is not loaded; the log now says
  so when that happens. A shape picked after that while the body mod is still off remembers the game's body.
- **`!cm_bcbpak`:** `on`, `off` and `auto` now re-run every clothing pass they affect; `off` also turns off the rules
  for BCBPak's outfits; `auto` reads the load order again (it used to act like `off`). The report line names Eve Body
  Global when that mod is what keeps the Vanilla copies on.
- **New log lines** for the re-cut outfits, for Eve Body and for Eve Body Global: see `RELEASE_NOTES_v1.4.7.md`.
- **Sindae add-on, mod manager description:** rewritten; it now names both of Sindae's mods and the re-cut outfits.

### Known issues — changed in v1.4.7

- Added: *Loading another save in the same game session* now says that fitted clothes, unlike the body, are not put
  back; *Not supported* names the dwarf, halfling, gnome, dragonborn and half-orc females.
- New: *Sindae's re-cut outfits* (what is covered, and the limits); *Eve Body*; *Eve Body Global*; *BG3 Jiggle
  Physics*.
- Rewritten: *The remembered original body* and *A body mod removed from a playthrough* (it now also covers saves that
  were loaded and saved with v1.4.5 while the body mod was turned off).
- Changed: the number of BCB Unique Tav Data visuals without a fit (143; it was 193); the mixed outfits; the 14
  underwear refits, which are now also added with Eve Body Global; the Tiefling tail note under *With a mod that gives
  Tieflings its own body and tail*.

### No other functional change

- The SCO add-on is unchanged and works with this main file.
- No mesh of the main file changed, and the fits the Sindae add-on already had are unchanged.
- The mod stores one new value in your saves, and only for a character it met with Eve Body (or a sibling of it)
  switched on: which clothing setting of that mod the character had.
- The log banners read `BootstrapServer v4.29` and `BootstrapClient v4.29`, and the line for the built-in Tiefling
  bodies now ends `Runtime 1.4.7.0)`.
- `meta.lsx`: main file 1.4.5.0 → **1.4.7.0**; Sindae add-on 1.4.3.0 → **1.4.7.0**.

## v1.4.5 — 2026-12-14

**Only the main file changes.** `ClothMorphRuntime.pak` is now 1.4.5.0. The SCO add-on (`ClothMorphSCO.pak`) and the
Sindae add-on (`ClothMorphBCB.pak`) are the v1.4.3 files, unchanged, and stay at 1.4.3.0; their zips are re-issued only
because their requirement texts now name the main file v1.4.5. They come as four zips: Main, SCO add-on, Sindae add-on
and AIO. Module UUIDs are unchanged, so this is an **in-place upgrade**: replace `ClothMorphRuntime.pak`, then **start
the game again from a full stop**. The full sequence, and what to do before you uninstall or go back to an earlier
version, is in `UPGRADING_TO_v1.4.7.md`.

### Changed — "Hide on SBBF/BCB" works for every supported race (main file)

- **What it does now:** with the MCM setting **Hide on SBBF/BCB**, the SBBF and BCB bodies show the character's own
  base-game skin with the body tattoo layer turned off, and KAVT's body skin is not used. The Vanilla shape is not
  affected by the setting, and the character's tattoo selection is kept.
- **Characters on the elf body, Shadowheart and characters on the elder body** (High Elf, Wood Elf and Drow Tavs,
  Minthara on her elf body, Shadowheart, Jaheira): Hide now gives them their own skin with the tattoo layer off. In
  v1.4.4 they always got the plain skin-matched body, and Hide did not apply to them. An elf Tav whose body is KAVT's
  gets the game's elf skin on Hide.
- **Other characters on the human body** (such as human and Half-Elf Tavs): Hide gives the base-game human skin with
  the tattoo layer off. With KAVT
  installed, v1.4.4 used KAVT's skin for Hide; v1.4.5 does not.
- **Tieflings and Githyanki, including Lae'zel:** new Hide bodies for the SBBF and BCB shapes, with their own
  base-game skin and the tattoo layer off. In v1.4.4 the setting did not change their bodies.
- **Githyanki:** the game draws a Githyanki's natural body markings the same way as tattoos, so Hide also removes
  those markings. **Match Vanilla** keeps them. The MCM text warns about it, and the first time a Githyanki gets a
  Hide body a notice appears in Mod Configuration Menu's notification window, once. If that window cannot be shown,
  the same text goes to the Script Extender console instead, at each save load.
- Changing the setting while playing re-applies the bodies of the characters that have SBBF or BCB set, Tieflings and
  Githyanki included. Existing saves get the new bodies when they load.

### Changed — KAVT's skin only for characters KAVT gives its body (main file)

- **Vanilla shape:** a human, half-elf, elf or drow Tav to whom KAVT gives its player body now gets KAVT's skin on the
  Vanilla shape, the same skin **Match Vanilla** shows on SBBF and BCB. In v1.4.4 the Vanilla shape gave her the
  base-game human skin.
- **Match Vanilla:** KAVT's tattoo-variant bodies are used only for such a Tav. A character KAVT does not touch now
  gets the base-game skin bodies on SBBF and BCB also with KAVT installed; in v1.4.4 a human-body character KAVT does
  not touch got the KAVT tattoo-variant bodies.
- **Which characters count:** the body the mod remembers as the character's original must be one of KAVT's player
  bodies for that character. A Tav whose shape was first set while KAVT was not installed does not count; see
  `KNOWN_ISSUES_v1.4.7.md` for how to change that.
- Tiefling and Githyanki Tavs with KAVT keep the base-game skin of their race on every shape, as in v1.4.4 (a female
  Tiefling Tav's bodies now read KAVT's tattoo sheet; see *Fixed — KAVT: female Tiefling Tavs*).
- `!cm_status` has new `Tattoos :` and `Vanilla :` lines: what the tattoo setting selects for the character on SBBF and
  BCB, and which skin the Vanilla shape gets.

### Fixed — KAVT: body tattoos on Match Vanilla (main file)

- **Before:** for a human, half-elf, elf or drow Tav to whom KAVT gives its body, this mod's KAVT bodies (SBBF and BCB
  with **Match Vanilla**) drew body tattoos from the game's tattoo sheet, while KAVT's own body draws them from KAVT's
  sheet. A KAVT Tav with no body tattoo could show a large full-body pattern on SBBF and BCB, and KAVT, KAZSTRA and
  TFW body tattoos showed the game's art at that slot instead.
- **Now:** these bodies, and the KAVT-skin Vanilla bodies new in v1.4.5, read KAVT's own tattoo sheet, as KAVT's own
  body does, with standard KAVT and with KAVT NVP. A Tav with no body tattoo shows none, and KAVT, KAZSTRA and TFW
  body tattoos show the same designs as on KAVT's own body (on SBBF and BCB they can sit slightly differently; see
  the tattoo notes in `KNOWN_ISSUES_v1.4.7.md`). The skin is unchanged.
- **Look change:** a body tattoo picked from a tattoo mod made for the game's tattoo sheet (for example Rogue Tattoo)
  now shows KAVT's art at that slot on these bodies, as it does on KAVT's own body.
- **Hide on SBBF/BCB** is unchanged. A Tav whose shape was first set while KAVT was not installed keeps the base-game
  skin and the game's tattoo sheet, so with KAVT installed she can show the same large full-body pattern on this mod's
  bodies (Hide on SBBF/BCB removes it on SBBF and BCB); `KNOWN_ISSUES_v1.4.7.md` says how to fix it on every shape.

### Fixed — KAVT: female Tiefling Tavs (main file)

- **Before:** KAVT's female Tiefling look draws body tattoos from KAVT's tattoo sheet, but this mod's Tiefling bodies
  drew them from the game's, so a KAVT Tiefling Tav could show the same large full-body pattern on the Vanilla, SBBF
  and BCB shapes.
- **Now:** when KAVT is installed and its Tiefling body for her look loads, a female Tiefling Tav gets copies of this
  mod's Tiefling bodies that read KAVT's tattoo sheet: on the Vanilla shape, and on SBBF and BCB with **Match
  Vanilla**. Her skin stays the base-game Tiefling skin. This also applies when her shape was first set before KAVT
  was installed. Existing saves get these bodies when they load.
- **Hide on SBBF/BCB** is unchanged (the Tiefling Hide bodies). Companions, Githyanki and characters without KAVT are
  not affected.
- `!cm_status`: for such a Tav the `Vanilla :` line, and with Match Vanilla the `Tattoos :` line, name `KAVT's tattoo
  sheet`; a body pick logs
  `tiefling body, KAVT's tattoo sheet`.

### Fixed — origin companions with a body-shape value the game does not use (main file)

- The game gives every origin companion body shape 0 or 1. When a save held another value for one of them (for
  example 2), the mod found no body for that shape and left the companion alone: body picks did not apply.
- **Now:** for Astarion, Lae'zel, Gale, Shadowheart, Wyll, Karlach, Jaheira, Minthara, Minsc, Halsin and Alfira, when
  the save's body type is the origin's own, the mod uses the shape the game gives that origin, so a supported
  companion's body picks work. The Script Extender log notes it once per character (`… body shape 2 in the save is not
  a value the game uses; ClothMorph uses 0, the shape the game gives this origin …`), and the `!cm_status` BodyShape
  line shows the stored value. The mod never writes the body shape itself.
- Any other character with such a value (a Tav, a hireling, a character from another mod) is left alone, as before.

### Fixed (main file)

- **Hide on SBBF/BCB without KAVT, human body:** the material that body uses was missing from the mod in earlier
  versions. It is now included.
- **Revert after a body mod was removed:** Revert no longer puts a character on a body that no longer exists (for
  example KAVT's body after KAVT was removed from the playthrough). When the remembered original body is not loaded,
  the mod forgets it (the Script Extender log says so at each load until the game is saved) and takes the original again from the body the game gives
  the character now; if that cannot be read, Revert uses this mod's vanilla-shaped body for her race. A record of
  body changes kept for other saves whose original is not loaded is dropped, and nothing is touched. An elf Tav whose original was KAVT's body
  therefore gets her own skin again once KAVT is gone.
- **Tiefling characters are no longer unequipped and re-equipped at every save load** when nothing needs changing.
- **A load step that fails now writes a warning to the Script Extender console** instead of failing silently:
  `<event>: load step <step> failed: <error>`, once per step and save load.

### Changed — texts (main file)

- **Mod manager description** (`meta.lsx`): now names Mod Configuration Menu 1.40.1 or newer and BG3 Script Extender
  as the requirements (it said "Requires MCM 1.19+"), and lists standard-body Tiefling females among the covered bodies.
- **MCM text of the SBBF/BCB body tattoos setting:** rewritten for the new behaviour, with the Githyanki warning.

### Known issues — changed in v1.4.5

- Removed: the tattoo setting **Hide on SBBF/BCB** not applying to characters on the elf body, Shadowheart's body or
  the elder body, and the note about a flat or wrongly coloured Hide body without KAVT.
- Rewritten: *A body mod removed from a playthrough* (Revert no longer uses the missing body; the `!cm_resetorig`
  procedure for it is no longer needed).
- New: Hide removes a Githyanki's natural body markings; Hide turns off the tattoo layer only; which characters get
  KAVT's skin, and a Tav first set without KAVT; KAVT versions whose player bodies the mod does not recognise; Tiefling
  and Githyanki Tavs with KAVT; Tiefling bodies supplied by another mod; body tattoos with KAVT (KAVT's tattoo sheet);
  a body-shape value the game does not use; loading and saving with a body mod turned off; characters that share a
  body model.

### No other functional change (main file)

- The SCO and Sindae add-ons are unchanged and work with this main file; nothing their routes use was removed.
- No garment mesh changed. The new bodies of v1.4.5 (Hide bodies, KAVT-skin Vanilla bodies, KAVT-sheet Tiefling
  bodies) are copies of the mod's existing body meshes. MCM settings and their choices are unchanged; only the text of
  the tattoo setting changed.
- The log banners read `BootstrapServer v4.26` and `BootstrapClient v4.26`, and the line for the built-in Tiefling
  bodies now ends `Runtime 1.4.5.0)`.
- `meta.lsx`: version 1.4.4.0 → **1.4.5.0**.

## v1.4.4 — 2026-12-06

**Only the main file changes.** `ClothMorphRuntime.pak` is now 1.4.4.0. The SCO add-on (`ClothMorphSCO.pak`) and the
Sindae add-on (`ClothMorphBCB.pak`) are the v1.4.3 files, unchanged, and stay at 1.4.3.0; their zips are re-issued only
because their requirement texts now name the main file v1.4.4. They come as four zips: Main, SCO add-on, Sindae add-on
and AIO. Module UUIDs are unchanged, so this is an **in-place upgrade**: replace `ClothMorphRuntime.pak`, then **start
the game again from a full stop**. The full sequence, and what to do before you uninstall or go back to v1.4.3, is in
`UPGRADING_TO_v1.4.7.md`.

### Fixed — elf, Shadowheart and elder-body skin is kept on every body shape (main file)

- **What was wrong:** every body this mod applies (SBBF, BCB, Vanilla and the tattoo variants) carried the game's
  human skin material. Characters whose own game body has a different skin material turned human-skinned as soon as a
  body shape was picked, in all three shapes, from MCM, the console or a hotkey; only Revert gave the skin back.
- **Who it affects:** characters the game gives the **elf body** (High Elf, Wood Elf and Drow Tavs, and companions and
  NPCs on that body, such as Minthara), **Shadowheart**, whose game body has her own skin, and characters on the game's
  **elder female body**, such as Jaheira. What decides it is the character's own game body, not the race: Half-Elf Tavs,
  for example, already have the human body and are not affected.
- **Fix:** the main file adds a skin-matched copy of each of its three plain bodies (SBBF, BCB and Vanilla) for each of
  those three game bodies: nine bodies with the same meshes and the game's own skin material of that body. When you
  pick a shape, the mod applies the copy that matches the character's original body.
- Characters already set to a shape in an existing save switch to their own skin when the save loads; nothing needs
  to be picked again.
- **Tattoos for these characters:** they always get the plain skin-matched body, the one **Match Vanilla** uses
  without KAVT. The **Hide on SBBF/BCB** setting and this mod's KAVT tattoo-variant bodies do not apply to them. The Script
  Extender log notes it when it happens.
- **With KAVT or another body replacer:** what counts is the body the character had when its shape was first set in
  that save. A Tav whose body was KAVT's (or another replacer's) player body at that point keeps the human-skinned
  bodies, as in v1.4.3. Shadowheart is not on KAVT's player bodies, so with KAVT she now gets her own-skin body instead
  of this mod's KAVT tattoo-variant body. A character first set without KAVT keeps its skin-matched body later with KAVT, and
  Revert puts the game's own body back.
- Tiefling and Githyanki bodies are unchanged: they already kept their own race's skin.
- `!cm_status` shows the skin the body picks use for the character (new `Skin :` line).

### Fixed — a body change no longer carries over into another save in the same game session (main file)

- **What was wrong:** a body change is made on the game's shared character model and lasts until the game is
  restarted. The mod's record of these changes was lost at every save load, so loading another save in the same game
  session could show the previous save's body on a character that has no choice stored there, and Revert could not
  put it right.
- **Fix:** the mod now keeps that record in a file, `ClothMorphRuntime_basewrites.json`, in the Script Extender folder
  (`%LOCALAPPDATA%\Larian Studios\Baldur's Gate 3\Script Extender\`). It is written after every body change and read
  whenever the mod's scripts start. When another save loads, or a new game starts, in the same game session, the mod
  puts the original body back before that save's own choices are applied, as long as the body shown is still the one
  this mod applied and the mod list is the same. Otherwise it leaves the body alone and forgets the record.
- **Revert now also forgets the remembered original body** once it has put it back. The next body pick records the
  original again.
- **New console command `!cm_resetorig [charGuid|selected]`** forgets the remembered original body of a character
  without changing the body. It is for a wrong original (see `KNOWN_ISSUES_v1.4.7.md`).
- An original that is one of this mod's own bodies is never recorded. A save that recorded one under v1.4.3 has it
  cleared at the next load or body pick, and the log warns about it at each load until you save after that; see
  `UPGRADING_TO_v1.4.7.md` for the steps.
- The log warns when the body being recorded as the original is a KAVT player body that the character does not
  normally have, and once per save record for such an original recorded earlier, with the steps to correct it.
- When Revert puts the original back over a body that another mod applied after this mod, the log says so. Revert did
  this in v1.4.3 too.
- `!cm_status` shows what the mod would put back on another save load (new `Ledger :` line).

### Fixed — SBBF garments: skirts at the buttocks, Paladin chest, sleeves (main file)

- **Scale Mail** (and Damaged Scale Mail, the same mesh) and **Armour of Agility** (and the end-game Half Plate
  Armour +1, which looks like Armour of Agility and uses the same mesh), SBBF shape: the scale skirt no
  longer sits inside the buttocks, and the trousers no longer show through the back of the skirt. Their SBBF meshes are
  rebuilt on the game's own meshes and now carry the game's cloth data, so their hem flaps sway in SBBF shape as they do
  in BCB and Vanilla (in v1.4.3 their SBBF versions had no cloth data). **Look change:** on Armour of Agility the back cloth panel now
  sits under the rigid skirt, so less of it shows from behind, as on the BCB body.
- **The Paladin oath armours** — Scale Mail of Devotion, of the Ancients, of Vengeance and of the Crown, which share
  one mesh — and **Scale Mail +2**, SBBF shape: the chest no longer folds or shows dented wedges under the breasts, and
  the sleeves are rebuilt so the forearms no longer crumple.
- **Half Plate Armour +2** and **Reaper's Embrace**, SBBF shape: the hips are lifted, so the skirt no longer sits inside
  the buttocks and the trousers no longer show through.
- **Scale Mail of the Crown, all three shapes:** it now carries the game's cloth data, so its tabard sways like the other
  oath armours' (it had no cloth data in any shape).
- **From a distance** (the lower-detail meshes the game draws further away): Half Plate Armour +2, Reaper's Embrace
  and the hips of the Paladin oath armours are as in v1.4.3 and can still show the old fault; the two lowest-detail
  meshes of Scale Mail +2 are as in v1.4.3.
- **Not changed:** the other SBBF garments that can still clip at the buttocks, among them the common Half Plate
  Armour +1, and Scale Mail +1, whose trousers show slightly through the mail at the back of the thigh in SBBF shape.
  They are listed in `KNOWN_ISSUES_v1.4.7.md`.

### Known issues — changed in v1.4.4

- *A body change can carry over into another save until the game is restarted* and *Revert cannot fix a body carried
  over from another save* are replaced by what the new record still leaves; see `KNOWN_ISSUES_v1.4.7.md`.
- *Per-save opt-outs can carry over into another save* stays: the opt-out list is read again at every save load, but
  the change an opt-out makes to an item lasts for the whole game session. The workaround is unchanged, with one more
  way: run `!cm_optout` (or `!cm_optout off`) again for the item.
- New: the SBBF garments that can still clip at the buttocks, Scale Mail +1 in SBBF shape, underwear that can clip
  through some clothing or armour, the distance meshes of the re-lifted SBBF garments, the
  tattoo setting for skin-matched characters, which character the console commands act on, a body mod removed from a
  playthrough, and multiplayer guidance for changing the body shape (MCM, hotkeys and console).

### No other functional change (main file)

- The SCO and Sindae add-ons are unchanged and work with this main file; nothing their routes use was removed.
- MCM settings are unchanged.
- The log banners read `BootstrapServer v4.25` and `BootstrapClient v4.25`, and the line for the built-in Tiefling
  bodies now ends `Runtime 1.4.4.0`.
- `meta.lsx`: version 1.4.3.0 → **1.4.4.0**.

## v1.4.3 — 2026-11-29

**Three paks are released as v1.4.3:** the main file `ClothMorphRuntime.pak` (1.4.3.0), the Sindae add-on
`ClothMorphBCB.pak` (1.4.3.0, new in this release) and the SCO add-on `ClothMorphSCO.pak` (1.4.3.0 — the file
first published on 2026-11-16, unchanged). They come as four zips: Main, SCO add-on, Sindae add-on and AIO (all three
paks and the documents). Module UUIDs are unchanged, so this is an **in-place upgrade**: replace the paks, then
**restart the game fully**. The full sequence, and what to do before you uninstall, is in `UPGRADING_TO_v1.4.7.md`.

### Fixed — the Tiefling tail is restored (main file)

- In v1.4.1 and v1.4.2 a Tiefling female lost her whole tail as soon as the mod set her body, in all
  three shapes (Vanilla, SBBF and BCB), leaving an opening where the tail attaches. Reported by a Nexus
  user.
- **Cause:** the game attaches the tail by body model id. Its own table
  (`Mods/Shared/EquipmentSettings/VisualAttachmentMappings.lsf` in `Shared.pak`) maps the game's
  `TIF_F_NKD_Body_A` to `TIF_F_NKD_Tail_A`, and the mod's three Tiefling body models were not listed.
- **Fix:** a new file, `Mods/ClothMorphRuntime/EquipmentSettings/VisualAttachmentMappings.lsf`, with
  three pairs: each of the mod's Tiefling bodies → the game's own female Tiefling tail. The tail is back in
  all three shapes.
- **A full game restart is needed after installing** — the file is module data.

### Changed — the tail opening of the SBBF and BCB Tiefling bodies (main file)

- The SBBF and BCB Tiefling body meshes are reshaped at the tail opening so that its rim meets the base
  of the game's tail. Vertex positions only: 92 vertices moved on SBBF, 173 on BCB.
- Fitted to the game's own tail; a mod that replaces that tail mesh may not meet the opening.

### Changed — 16 Tiefling underwear meshes refitted round the tail hole (main file)

- The Tiefling underwear refits were fitted to the tail opening as it was before the reshaping above. 16 of
  them are now refitted to the new opening: 11 BCB and 5 SBBF, vertex positions only. Nothing was added or
  removed.
- In BCB shape some Tiefling underwear may still show a little skin or stand off round the tail hole; see
  `KNOWN_ISSUES_v1.4.7.md`.
- The BCB meshes are Sindae's and the SBBF meshes FredKarrera's, with these vertex positions changed by
  this mod; see `CREDITS_AND_PERMISSIONS.md`.

### Changed — the Tiefling body definitions list one model level (main file)

- The SBBF and BCB Tiefling body definitions listed five model levels, but the mesh files only ever held
  the full-detail mesh. They now list that one. Only the Tiefling body bank changed; the body meshes did not.
- No visible change is expected.

### New — a Revert button in MCM (main file)

- MCM, tab **General**, section **Body replacement**: **Revert to original body** (button label *Revert*,
  with a confirmation dialog). It does what the `!cm_revert` console command does, for your currently
  controlled character: the mod stops managing that character, and the body and clothing go back to what
  the character had before this mod changed them — including another body mod's body.
- It is not the same as the **Vanilla** choice: Vanilla applies this mod's own vanilla-shaped body and
  keeps managing the character.
- After a revert the body choice shows **Vanilla**. To turn the mod back on, the button's own help text says:
  pick SBBF or BCB, or use the *Set body: Vanilla* hotkey or `!cm_setbody vanilla`.
- Its answers: "Reverted to the original body.", "Already reverted to the original body.", and on a character
  this mod never changed, "This mod has not changed this character; nothing to revert." In the main menu,
  before a save is loaded: "Load a save and select your character first."
- `!cm_revert` changed the same way: on a character whose clothing the mod never changed, it now leaves the
  clothing alone.

### Removed — the "Re-apply on save load" checkbox (main file)

- The MCM checkbox did nothing. It is gone from the MCM page. Saved body choices are re-applied on load as
  before.

### Fixed — breast skin showing through the cloth on BCB garments (main file)

- **Cause:** on these garments the BCB cloth lay under the BCB skin at the bust, or the refit definition had
  lost Larian's body-mask settings.
- **Fix:** 15 BCB garment meshes reshaped (vertex positions only), and Larian's body-mask settings restored on
  seven refit definitions in three refit banks.
- **Fixed in BCB shape:** Scale Mail of the Crown (also in SBBF shape), Halsin's Grove Garments, Minsc's
  Fantastical Relaxation Garb, Bloodguzzler Garb, Drow Outfit, Studded Leather Armour, Damaged Githyanki Half
  Plate, Mutilated Carapace, Angelic Scion Outfit, Lacey Garb, the ragged Dark Urge epilogue top (no English
  item name), Viconia's Priestess Robe (only its distance mesh changed), the chest piece of Simple Cloth and
  Vest of Soul Rejuvenation, Robes of the New Moon, and Cloth Armour and Enraging Heart Garb (the same two
  meshes as Bloodguzzler Garb).
- **It also changes the look:** Bloodguzzler Garb's cups are larger and rounder, and at the furthest camera
  zoom a patch of the blue top can show through the chest wrap; the Drow Outfit's panels sit off the skin and
  look more angular; the Angelic Scion Outfit's cups are larger, with flat facets on their lower half.
  Halsin's and Minsc's BCB meshes now carry Sindae's BCB shape above the waist, with a small push.
- **Not fixed** — five BCB garments where bust skin can still show, and Robes of the New Moon with BCB Unique
  Tav Data: see `KNOWN_ISSUES_v1.4.7.md`.

### Fixed and changed — Shadowheart's default camp top in BCB shape (main file)

- Item template `ARM_Camp_Body_Shadowheart`. Its BCB mesh now has the shape of Sindae's own BCB mesh of
  this garment (vertex positions only), which stops breast skin showing through the cloth.
- **It also changes the look:** the front opening is wider. That is Sindae's design for the BCB body.

### New — Sindae add-on 1.4.3.0

The add-on was last released as 1.4.2.0.

**Sindae's Imported Outfits are now refitted** (optional second source; needs Sindae's Imported Outfits, Nexus
18009; built from its 2026-10-10 version).

- 21 items, through 17 of that mod's visuals: 34 routes (14 Vanilla, 17 SBBF, 3 BCB), with their own meshes
  in the add-on — among them Dark Kiss Dress and Accessories, Super Skimpy Maid, BCB Virgin Killer Sweater and
  Boots, and Recluse - Default Body.
- **Excluded:** Bimbo-fit outfits. They have no route and keep their own shape on every body.

**16 refit meshes of the published add-on reworked** (vertex positions only).

- 37 of the 308 published routes gave less nipple cover than Sindae's own fit. 16 of those 37 were reworked:
  Gothic Dress Bottomless, Tattered Jacket, Super Skimpy Crop Top and Skirt, Transparent Tank Top (Vanilla and
  SBBF); Jaheira's Wizard Outfit, Dawn Recluse, Dawn Recluse Alt (SBBF); Gothic Bustier and Miniskirt, Skimpy
  Flowing Robe, Boss Business Lady, Mizora's Dress, Tiny Bikini (Vanilla). The rest keep their v1.4.2 meshes
  (see `KNOWN_ISSUES_v1.4.7.md`).
- **It also changes the look:** Gothic Dress Bottomless has narrower front panels, and in Vanilla shape a
  lining patch may show under each arm; the front hem of Super Skimpy Crop Top and of Transparent Tank Top
  sits higher than the back.

**BCB Unique Tav Data: 21 garment pieces now follow the body mode.**

- BCB Unique Tav Data gives some of Larian's garments its own ids, which no route covered, so those pieces
  kept Sindae's BCB shape in every mode. 21 such pieces are now routed: 21 in Vanilla and 20 in SBBF mode, to
  the main file's Vanilla and SBBF fits of the same Larian garment — for example Devil Blacksmith, Puffy Shirt
  with Corset and Pants, Corset and Skirt, Bard Ensemble and Bhaal Rags. BCB mode keeps Sindae's own mesh. Lua
  only: no mesh is added.
- Only pieces whose design is the same as Larian's are routed, so a garment keeps the same cut in every body
  mode.
- **Strap Bra and Capris keeps Sindae's own shape in SBBF mode** (its Vanilla route stays).
- Mixed outfits: in several items one piece follows the body mode and another keeps Sindae's BCB shape
  (for example the capris of Strap Bra and Capris). See `KNOWN_ISSUES_v1.4.7.md`.

**Also:** the add-on works with the main file v1.4.2 or v1.4.3 (every main-file id its routes use exists in
the published 1.4.2 main file).

### The SCO add-on v1.4.3

- Unchanged: the file first published on 2026-11-16 (its own `CHANGELOG_SCO_addon_v1.4.3.md`). Its own
  requirements text names the main file v1.4.2; it also works with this main file.

### No other functional change (main file)

- Comment lines in `BuiltinTieflingOverlay.lua` and `EquipRace.lua` were reworded.
- One log text changed: the Script Extender line for the built-in Tiefling bodies now reads
  `Runtime 1.4.3.0` (was `Runtime 1.4.1.0`).
- `BootstrapServer.lua`, `BootstrapClient.lua`, `MCMIntegration.lua` and `MCM_blueprint.json` changed for the
  Revert button and the removed checkbox; their log banners read `v4.23`.
- `meta.lsx`: version 1.4.1.0 → **1.4.3.0**.

## v1.4.2 — 2026-09-30

**Only the Sindae add-on changed.** `ClothMorphRuntime.pak` and `ClothMorphSCO.pak` are
byte-identical to v1.4.1 and stay at version **1.4.1.0**. Module UUIDs are unchanged, so this is an
**in-place upgrade**: replace `ClothMorphBCB.pak` and keep your Runtime and SCO add-on. The full
sequence is in `UPGRADING_TO_v1.4.7.md`.

### Changed — the Sindae add-on no longer requires BCBPak

- The add-on's declared dependency on **BCBPak** is removed. It now works with either **BCBPak** or
  **BCB Unique Tav Data** (Sindae's BCB build for Unique Tav, an optional file on the same Nexus 2351
  page). Your mod manager no longer forces BCBPak back into the load order.
- Version 1.4.1.0 → **1.4.2.0**. The module description now names BCBPak or BCB Unique Tav Data.
- **Garment content is unchanged**: 154 refits. Only `meta.lsx` differs from v1.4.1.
- **With BCB Unique Tav Data instead of BCBPak:** 141 of the 154 garments are present and are routed
  to their refits; the other 13 exist only in BCBPak. BCB Unique Tav Data's other visuals (214, some
  of them bodies and tails) had no refit and kept their BCB shape.
- **If you already play with BCBPak, do not remove it from an existing playthrough because of this
  change:** 18 BCBPak items do not exist in BCB Unique Tav Data and would vanish from your save.
- The Script Extender log still reads `ClothMorphBCB v1.0` — the add-on's internal script revision,
  not the module version.
- **Documented:** the Sindae add-on also needs **Sindae's Texture Pack** (Nexus 9716). 37 of the 147
  materials its garments use come from that pak. Not a change in the pak — earlier
  documentation did not name it.

## v1.4.1 — 2026-09-22

The first public release since **v1.3.0**. An interim v1.3.2 was prepared but never published, so
everything it contained appears here.

All three module UUIDs are unchanged, so this is an **in-place upgrade**: your per-character body
choices and MCM settings carry over. **All three paks changed** — unlike previous releases, each one
needs replacing.

### New — Tiefling female body support, built in

- Standard-body Tiefling females can now use the **Vanilla, SBBF and BCB** body shapes, the same
  three the mod already offered to human-body and Githyanki females. The bodies ship inside
  `ClothMorphRuntime.pak`; **BCBPak is no longer needed** to give a Tiefling a morphed body.
- Three Tiefling body meshes and three matching character-creation entries were added, one per body
  shape: Sindae's BCB body, FredKarrera's SBBF body and the base game's vanilla body. *(Since v1.4.3
  the SBBF and BCB bodies have their tail opening reshaped — see the v1.4.3 entry.)*
- Base-game body armour refits on Tieflings by way of the human female route.

**IMPORTANT — remove the old Tiefling test pak first.** If you installed the standalone
`ClothMorphTieflingBT1_TEST.pak`, you must remove it. It registers the same Tiefling body family and
takes precedence, so the built-in bodies will not load and you will see this in the Script Extender
log:

```
[ClothMorphRuntime:BuiltinTiefling] native tif_f_bt1 registration not applied: legacy-provider-loaded
  (remove ClothMorphTieflingBT1_TEST.pak to use the built-in Tiefling bodies)
```

**Deactivate it in your mod manager and save/export the load order before deleting the file.**
Deleting a pak while its module is still listed in the load order makes the game discard the whole
mod list. The full sequence is in `UPGRADING_TO_v1.4.7.md`.

### New — Tiefling underwear refits

- **35 refit rows over 17 source visuals** (1 Vanilla, 17 SBBF, 17 BCB). Base-game underwear carrying
  a Tiefling-specific visual is no longer passed through unchanged.
- The Script Extender log reports
  `[ClothMorphRuntime:BuiltinTiefling] experimental clothing overlay: 35 applied, 0 dropped`.
- `Underwear_Helper` is deliberately excluded — it renders nude on its own, even in Vanilla mode where
  this mod defines no row for it. See `KNOWN_ISSUES_v1.4.7.md`.

### New — human-family base-game underwear refits

- **42 refit rows**: 14 base-game human-female underwear visuals over 12 mesh stems, each in a
  Vanilla-clone, an SBBF and a BCB cut.
- **28 of the 42 register in every install.** The remaining **14 register only when BCBPak is
  present**; they replace BCBPak's versions of base-game underwear with the game's own meshes in
  Vanilla mode. Without BCBPak the Script Extender log reads
  `RegisterExternalRefits(BuiltinHumanUnderwear): added=28`; with it, `added=42`.
- Vanilla is Larian's own mesh from `Models.pak`, SBBF is FredKarrera's SBBF(L) Vanilla Outfits Patch
  (Nexus 5040), BCB is Sindae's BCBPak 3.17.

### Changed — Script Extender requirement

- `ScriptExtender/Config.json` now declares `RequiredVersion` **29**, up from **20**. **Update the
  Script Extender to v29 or newer before launching.** An older extender will not run this mod, and may
  refuse to load it.

### Changed — the documented MCM requirement

- The documentation now states **MCM 1.40.1**, which is what the mod's `meta.lsx` has always declared
  as its dependency version. Earlier documents said "1.19+". **Nothing in the mod changed**; the
  documentation was wrong and now matches the file.

### Fixed — four garment meshes

Four refit meshes prepared after v1.3 ship here for the first time:

| Garment | Body folder |
|---|---|
| Umberlee (Wavemother's) Robe, body B | BCB |
| Shar (Viconia's Priestess) Robe, body A | BCB — can show a tiny dot of skin on the left breast that disappears when the character moves |
| Daisy Dress (Elegant Robe main) | BCB |
| Daisy Playsuit (Elegant Robe class 1) | SBBF |

### Fixed — behaviour

- `!cm_revert` now restores clothing correctly for a character whose body came from a body family
  (the Tiefling route). Previously it took the human-family path regardless.
- If a body-shape choice cannot be satisfied because its provider is missing, the mod now recovers
  safely and remembers the choice, reapplying it if the provider returns, instead of leaving the
  character in a half-applied state.
- Clothing refits are now re-run if the mod's own asset pak becomes available again after having been
  detected as missing. Previously that state did not recover within a session.
- Merging refits supplied by an add-on no longer reports a false conflict when the add-on offers a
  mapping the Runtime already has with the same value. It is now correctly counted as unchanged.

### Changed — how a failed body change is reported (affects all races)

When a body change made with a hotkey or a console command cannot be applied, the mod now says so
instead of reporting success. You will see `body applied: <choice> (not available for this character)`
in the console, and the MCM body-shape selector no longer moves to a choice that did not take effect.
Previously the selector always moved, even on a failed apply. A failed pick made in the MCM picker itself
leaves the picker on that choice; the Script Extender log names the cause. *(Wording corrected in v1.4.3:
earlier documents said this of every body change.)* Successful changes behave exactly as before.

### Changed — SCO add-on

- Adds **Drow Armour**, **Druid Armour** (main and torso) and **Oathbreaker** ordinary and Alternate
  (main, underwear, underwear alt) in **Vanilla** and **SBBF**. Refit routes go **383 → 395**; the pak
  goes 163 → 175 files. Nothing was removed.
- Version 1.3.0.0 → **1.4.1.0**. **This pak is not byte-identical to v1.3.0 — reinstall it.**

### Changed — the BCB add-on is now the Sindae add-on

- Renamed to **Cloth Morph Sindae Add-On** in the mod manager. **Same UUID, same file name
  `ClothMorphBCB.pak`** — overwrite the old file rather than adding a second copy.
- **Garment content is unchanged from v1.3.0**: 154 refits. Only `meta.lsx` differs.
- Version 1.0.0.0 → **1.4.1.0**.
- The Script Extender log still reads `ClothMorphBCB v1.0` — that is the add-on's internal script
  revision, not the module version.

### Coverage and limits — please read before reporting a bug

- **Supported:** standard-body Tiefling females; human/elf/half-elf/drow females; Githyanki females.
- **Not supported:** **strong-body Tieflings, including Karlach.**
- **Githyanki females share the human female clothing route**, so a garment can clip slightly at the
  abdomen, most visibly in Vanilla mode.
- **Footwear and headwear are unchanged by design** on every race.
- The Tiefling Corset camp outfit is excluded.

## v1.3 — 2026-08-10

**New**
- **Tattoo correction:** adds the MCM setting **SBBF/BCB body tattoos** with **Match Vanilla** (default) and **Hide on SBBF/BCB**. KAVT is optional; no KAVT tattoo textures are bundled.
- **Consolidated Main Runtime:** `ClothMorphRuntime.pak` now includes the body switcher, base-game garments, Githyanki support, and tattoo fix. The separate `ClothMorphContent.pak` and `ClothMorphGithyanki.pak` are retired.
- **Camp clothing:** adds proper SBBF meshes for 32 outfit variants backed by 18 meshes.

**Improved**
- **SCO SBBF/BCB fits:** tighter fits on 32 garments.
- **Six SCO corrections:** Scalemail Armor, Scalemail Armor Alt, Soul Vest, Soul Vest Alt, Soul Vest Type C, and Soul Vest Type D.
- **Githyanki true Vanilla:** extends the forced true-Vanilla body behavior to Githyanki.

**Packaging / compatibility**
- Distribution is now three PAKs: required Runtime, optional SCO, and optional BCB.
- `ClothMorphBCB.pak` is unchanged from v1.2.1.
- Upgraders must deactivate and remove the retired Content and Githyanki PAKs before installing v1.3.
- Because v1.3 ships KAVT compatibility definitions under the KAVT author's published permission terms, Donation Points must remain disabled.

**Limits**
- Sixteen unconvertible SCO garments still use SCO's original mesh and may clip on SBBF/BCB.
- All other previously documented limitations remain unless specifically changed above.

## v1.2.1 — 2026-07-30 (hotfix)

**Fixed**
- **Vanilla mode now shows the true VANILLA body.** Previously, picking Vanilla restored whatever body your install ships by default — so if you use a body replacer (e.g. Unique Tav with a BCB-shaped body), "Vanilla" still showed the replacer's shape. Vanilla mode now forces the actual vanilla body, exactly like the SBBF and BCB modes force theirs. Applies to the 7 HUM_F-body races (Human, Elf, Half-Elf, Drow subraces); Githyanki and other races keep the previous behavior. Modded/base-game garments already switched to their vanilla shapes in Vanilla mode (the 74 clean-vanilla clones) — that half was working and is unchanged.
- `!cm_revert` still means "mod off for this character" and restores your install's original body (it is NOT the forced vanilla body).

**Note for existing saves:** if you previously used `!cm_revert` to turn the mod off for a character, run `!cm_revert` on that character once after updating — older saves cannot distinguish a revert from a Vanilla pick, so such characters will show the true-vanilla body until you re-revert them.

Updated files: `ClothMorphRuntime.pak` (v4.19) and `ClothMorphContent.pak` (v1.2.0). The BCB, SCO, and Githyanki add-on paks are unchanged.

## v1.2 — 2026-07-28

**New**
- **BCB clothing add-on (ClothMorphBCB):** 154 garments from Sindae's BCB.pak morphed to fit the Vanilla and SBBF bodies (they keep their native fit on the BCB body). 27 of the 181 scoped garments are excluded due to a mesh-conversion limitation (candidates for a future update).
- **Githyanki add-on (ClothMorphGithyanki):** the body switch and clothing refits now work on Githyanki females, including **Lae'zel**.
- **Improved compatibility with SBBF / BCB body mods:** you can now change a party member's body even with those mods installed, for any character while you control it (previously the body mod's shape stuck on companions).

**Improved**
- **SCO on SBBF:** fixed the "chest opening doesn't grow with the bust" problem, so SCO camp outfits fit the SBBF body correctly. 58 of 76 SCO garment meshes got the improved fit; the remaining 18 keep their prior look (mostly meshes that can't yet be converted).
- **Base-game coverage** across all three bodies (Vanilla, SBBF, and BCB) for ~405 garments, plus 74 clean-vanilla clones so revealing tops get a properly covered Vanilla version.
- **Moonshadow Armor (SBBF):** now shows the leather body and pants correctly (its small decorative top layer is still absent when BCBPak is installed — a proper fit is planned).

**Fixed**
- Camp Clothes Wavemother Robe (both variants) reverted to its previously-shipped SBBF mesh after the new fit clipped.

**Known limitations (unchanged)**
- Some Sindae BCB garments may look too large in Vanilla mode (partial nudity) — Sindae's revealing BCB art.
- Tiefling females (e.g. Karlach) not yet supported; HUM_F + Githyanki only. *(Superseded in v1.4.1 for standard-body Tiefling females; strong-body Tieflings including Karlach are still unsupported.)*
- Draped/slinky dresses on BCB conform approximately; baked-body garments keep their original BCB look by design; Shar Leggings + Oathbreaker Heels excluded; multiplayer limited/experimental.

## v1.1

- Added Drow and Half-Drow Tav/Durge support (body switch now works on those subraces).

## v1.0

- Initial release: per-character body shape (Vanilla / SBBF / BCB) applied to the controlled character and saved per character, with automatic refitting of equipped base-game clothing and armor; MCM UI, console commands, and optional hotkeys.
