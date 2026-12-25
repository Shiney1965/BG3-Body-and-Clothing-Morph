# Body and Clothing Morph for SBBF and BCB — v1.4.7

Pick a female body shape per character — **Vanilla, SBBF, or BCB** — and your equipped armor or clothing refits to match. The choice is stored per character in your save and persists across save/load.

This is the quick-start. The full write-up is in **NEXUS_DESCRIPTION_v1.4.7.md**; the complete per-garment coverage is in **GARMENT_LISTS_v1.3.md**.

## What's new in v1.4.7 (since v1.4.5)

- **Sindae's re-cut outfits keep Sindae's cut.** Outfits that Sindae made by re-cutting base-game clothes, for example Ribcage Armour and Hide Pants, now show Sindae's own meshes in BCB mode and have new fits that keep the cut on Vanilla and SBBF: with BCBPak 45 outfits on Vanilla and 49 on SBBF, with BCB Unique Tav Data 44 and 47. Some outfits keep their earlier look; the known issues list them.
- **Long Skirt and Battle Bra:** with BCB Unique Tav Data the bra now fits the Vanilla and SBBF bodies; with BCBPak the underwear bra is now hidden under it.
- **Works beside Eve Body and Eve Body Global.** If you pick a shape for a character who has Eve Body switched on, this mod takes over and a message tells you so. With Eve Body Global, the Vanilla shape shows the game's own clothes wherever this mod has a copy of them.
- **Fixed — the Tiefling tail** on SBBF and BCB with **Hide on SBBF/BCB**, and on every shape for a female Tiefling Tav to whom KAVT gives its Tiefling body.
- **Fixed — a body mod turned off for a while** (for example KAVT) no longer makes a save forget that mod's body for a character. A save already changed that way by v1.4.5 is not repaired — see the known issues for how to get the body back.
- **Two files changed: the main file and the Sindae add-on (both 1.4.7.0).** If you use the Sindae add-on, replace both. The SCO add-on is the v1.4.3 file (1.4.3.0). Restart the game fully after installing.
- Full list: **CHANGELOG_v1.4.7.md**.

## What's new in v1.4.5 (since v1.4.4)

- **Hide on SBBF/BCB works for every supported race.** The SBBF and BCB bodies show the character's own base-game skin with the body tattoo layer off, and KAVT's body skin is not used: characters on the elf body, Shadowheart and characters on the elder body keep their own skin, other characters on the human body (such as human and Half-Elf Tavs) get the base-game human skin, and Tieflings and Githyanki (including Lae'zel) get Hide bodies too. The Vanilla shape is not affected; your tattoo selection is kept.
- **WARNING — Githyanki:** Hide also removes a Githyanki's natural body markings, because the game draws them the same way as tattoos. Choose **Match Vanilla** to keep them. The MCM text says so, and a one-time notice appears in game.
- **KAVT's skin only where KAVT gives the body.** With KAVT, a human, half-elf, elf or drow Tav to whom KAVT gives its body now gets KAVT's skin on the Vanilla shape too; characters KAVT does not touch get the base-game skin on every shape.
- **Fixed — KAVT body tattoos:** with KAVT, the bodies of those Tavs (Match Vanilla and the Vanilla shape), and this mod's Tiefling bodies for a female Tiefling Tav to whom KAVT gives its Tiefling body, now read KAVT's own tattoo sheet, as KAVT's own body does. A Tav with no body tattoo no longer shows a large full-body pattern; KAVT, KAZSTRA and TFW tattoos show the same designs as on KAVT's body. Look change: a pick from a tattoo mod made for the game's tattoo sheet (for example Rogue Tattoo) now shows KAVT's art at that slot.
- **Fixed:** an origin companion whose save holds a body-shape value the game does not use (for example 2) is read with the shape the game gives that origin, so a supported companion's body picks work; the human-body Hide body without KAVT had no material; Revert no longer puts a character on a body that no longer exists (for example after KAVT was removed): the mod takes the original again from the body the game gives the character now (since v1.4.7 the missing body stays in the save and is used again when its body mod is back); Tieflings are no longer unequipped and re-equipped at every save load when nothing needs changing; a failed load step now writes a warning to the Script Extender console.
- **Texts:** the mod manager description now names MCM 1.40.1 or newer and includes Tiefling females; the MCM tattoo text is rewritten.
- **Only the main file changed.** The SCO and Sindae add-ons are the v1.4.3 files (1.4.3.0).
- Full list: **CHANGELOG_v1.4.7.md**.

## What's new in v1.4.4 (since v1.4.3)

- **Own skin kept on every body shape.** Characters the game gives the elf body (High Elf, Wood Elf and Drow Tavs, and companions and NPCs on that body, such as Minthara), Shadowheart, and characters on the game's elder female body (such as Jaheira) no longer turn human-skinned when you pick SBBF, BCB or Vanilla. Existing saves switch when they load. (In v1.4.4 the **Hide on SBBF/BCB** tattoo setting did not apply to them; since v1.4.5 it does.)
- **Body changes no longer carry over into another save** in the same game session. The mod keeps a small record file, `ClothMorphRuntime_basewrites.json`, in the Script Extender folder and puts the original body back when another save loads (same mod list, body not changed by another mod since).
- **Revert now forgets the remembered original body**, and the new console command `!cm_resetorig` does that without changing the body.
- **SBBF fixes:** Scale Mail and Armour of Agility (and the end-game Half Plate Armour +1, which looks like it) no longer clip at the buttocks and their hem flaps now sway; the Paladin oath armours (Devotion, Ancients, Vengeance, Crown) and Scale Mail +2 no longer fold at the chest or crumple at the forearms; Half Plate Armour +2 and Reaper's Embrace are lifted at the hips. Scale Mail of the Crown's tabard now sways in all three shapes. Look change: Armour of Agility shows less of its back cloth panel from behind.
- **Only the main file changed.** The SCO and Sindae add-ons are the v1.4.3 files (1.4.3.0).
- Full list: **CHANGELOG_v1.4.7.md**.

## What's new in v1.4.3 (since v1.4.2)

- **The Tiefling tail is restored.** v1.4.1 and v1.4.2 removed the tail of a Tiefling female as soon as the mod set her body, in all three shapes. The main file now maps each of its Tiefling bodies to the game's own female Tiefling tail. Restart the game fully after installing.
- **Tiefling tail opening and underwear:** the SBBF and BCB Tiefling bodies are reshaped at the tail opening, and 16 Tiefling underwear meshes are refitted round the tail hole.
- **New — a Revert button in MCM** (*General > Body replacement > Revert to original body*): turns the mod off for your controlled character, the same as `!cm_revert`. The "Re-apply on save load" checkbox, which did nothing, is gone.
- **Fixed — breast skin through the cloth on BCB garments**, in BCB shape (Scale Mail of the Crown also in SBBF): Scale Mail of the Crown, Halsin's Grove Garments, Minsc's Fantastical Relaxation Garb, Bloodguzzler Garb, Drow Outfit, Studded Leather Armour, Damaged Githyanki Half Plate, Mutilated Carapace, Angelic Scion Outfit and several more, plus Shadowheart's default camp top. Some cups look larger or more angular.
- **Sindae add-on 1.4.3.0:** refits 21 items of Sindae's Imported Outfits (optional), reworks 16 of its refit meshes at the bust, and makes 21 garment pieces of BCB Unique Tav Data follow the body mode. Strap Bra and Capris keeps Sindae's own shape in SBBF mode.
- **SCO add-on v1.4.3:** the file published on 2026-11-16, unchanged; it is used as is with this main file.
- Full list: **CHANGELOG_v1.4.7.md**.

## What's new in v1.4.2 (since v1.4.1)

- **Only the Sindae add-on changed.** It no longer requires BCBPak: it works with either **BCBPak** or **BCB Unique Tav Data** (an optional file on the Nexus 2351 page), and your mod manager no longer forces BCBPak back into the load order. With BCB Unique Tav Data, 141 of its 154 garments are present and routed; the other 13 exist only in BCBPak. The add-on also needs **Sindae's Texture Pack** (Nexus 9716) — not a new requirement, but one earlier documentation did not name.
- **Versions in v1.4.2:** Main and SCO add-on stayed **1.4.1.0** (byte-identical to v1.4.1); Sindae add-on **1.4.2.0**.
- **If you already play with BCBPak, do not remove it from an existing playthrough because of this change** — 18 BCBPak items do not exist in BCB Unique Tav Data and would vanish from your save.

## What's new in v1.4.1 (since v1.3.0)

- **Tiefling female bodies, built in** — all three body shapes for standard-body Tiefling females, with **no BCBPak dependency**.
- **Tiefling underwear refits** — 35 rows.
- **Human-family base-game underwear refits** — 42 rows (28 always; 14 only when BCBPak is installed).
- **Four garment meshes** — Umberlee Robe and Shar Robe bodies and the Daisy Dress on BCB, Daisy Playsuit on SBBF.
- **Reliability fixes** — `!cm_revert` on a family-body character, safe recovery when a body provider is missing, refits re-run when a pak reappears, and a failed body change from a hotkey or console command now reports failure instead of success.
- **Script Extender requirement is now v29**; the documented **MCM requirement is 1.40.1** (matching what the mod file always declared).
- **SCO add-on** gains Drow, Druid and Oathbreaker routes — 383 → 395 routes. **Reinstall it if you use SCO.**
- **The BCB add-on is now "Cloth Morph Sindae Add-On"** — same file name, same UUID, same garments.
- **All three paks changed in v1.4.1** and all three read version 1.4.1.0 in that release.

**Not included:** strong-body Tieflings, including **Karlach**, are not supported. Githyanki females wear human-shaped clothing and can clip slightly at the abdomen, most visibly in Vanilla mode. Footwear and headwear are unchanged by design on every race.

**If you were given any private `ClothMorph*_TEST.pak` build, you must remove it** — deactivate it and save/export your load order *before* deleting the file. See **UPGRADING_TO_v1.4.7.md**. Deleting a pak that is still listed in your load order makes the game discard your whole mod list.

## Downloads — pick what you need

The add-ons are optional; each needs the main file and its own source mod. The main file needs none.

| Zip | Contents | Requires |
|------|----------|----------|
| `BodyAndClothingMorph_v1.4.7_Main.zip` | `ClothMorphRuntime.pak` 1.4.7.0 + docs | MCM 1.40.1 or newer, BG3SE v29+ |
| `BodyAndClothingMorph_v1.4.7_SCO_addon.zip` | `ClothMorphSCO.pak` 1.4.3.0 (unchanged since v1.4.3) | Main + **Scantily Clad Camp Outfits by Crosscrusade (Nexus 2617)** |
| `BodyAndClothingMorph_v1.4.7_Sindae_addon.zip` | `ClothMorphBCB.pak` 1.4.7.0 (new) | Main + **BCBPak or BCB Unique Tav Data by Sindae (Nexus 2351)** + **Sindae's Texture Pack (Nexus 9716)**; Sindae's Imported Outfits (Nexus 18009) optional |
| `BodyAndClothingMorph_v1.4.7_AIO.zip` | all three paks + docs | as above, per pak |

The Main mod (`ClothMorphRuntime.pak`) is required by every add-on. It contains the body switcher, base-game garments, underwear refits, Githyanki support, Tiefling support, and the tattoo fix.

**Upgrading from v1.4.5, v1.4.4 or v1.4.3:** replace `ClothMorphRuntime.pak` and, if you use the Sindae add-on, `ClothMorphBCB.pak`, and start the game again from a full stop. **Upgrading from v1.4.2 or v1.4.1:** replace `ClothMorphRuntime.pak`, replace `ClothMorphBCB.pak` if you use the Sindae add-on, replace `ClothMorphSCO.pak` unless you already have the SCO add-on v1.4.3, and restart the game fully. **Upgrading from v1.3.0:** replace all three paks.

## Requirements

**Hard (base mod):**
- **BG3 Mod Configuration Menu (MCM)** — Nexus 9162 — **1.40.1 or newer** (the mod's own file declares 1.40.1).
- **BG3 Script Extender (BG3SE)** — by Norbyte — **v29 or newer**.

**Per add-on (only if you install that add-on):**
- Sindae add-on → **BCBPak** or **BCB Unique Tav Data** by Sindae (Nexus 2351), plus **Sindae's Texture Pack** (Nexus 9716). **Sindae's Imported Outfits** (Nexus 18009) is optional.
- SCO add-on → **Scantily Clad Camp Outfits** (Nexus 2617). (The Mod.io version will probably work too.)

**Soft (optional, base mod):** SBBF (Nexus 4864) + its Vanilla Outfits Patch (5040); BCB by Sindae (2351) — for the SBBF/BCB body on NPCs or their body-specific clothing.

## Install

1. Install the hard requirements (MCM 1.40.1 or newer, BG3SE v29+).
2. If you have any private ClothMorph TEST pak, remove it using the order in **UPGRADING_TO_v1.4.7.md**.
3. If upgrading from v1.2.x, deactivate and remove the retired `ClothMorphContent.pak` and `ClothMorphGithyanki.pak` first, same order.
4. Install the Main Runtime, then any add-ons whose source mods you have.
5. **Load order:** Mod Configuration Menu above the main file; with the SCO add-on, Scantily Camp Outfit above it and BCBScantily below Scantily Camp Outfit. If you use both BCBPak and BCB Unique Tav Data, BCBPak below BCB Unique Tav Data is recommended. The ClothMorph paks have no other required position. The full list is in *Load order* in **README.md**. Do not leave duplicate older ClothMorph PAKs in the Mods folder.

## Use

- **MCM:** open the Mod Configuration Menu → "Body shape" radio picker (Vanilla / SBBF / BCB) for the character you currently control. To set another party member, switch to control them and set it again. The **SBBF/BCB body tattoos** setting selects **Match Vanilla** (default) or **Hide on SBBF/BCB**. In multiplayer, change the body shape (MCM, hotkeys or console) on the host only.
- **Turn the mod off for one character:** MCM > General > Body replacement > **Revert** (or `!cm_revert`). Vanilla is not the same: it applies this mod's own vanilla-shaped body.
- **Hotkeys:** bind the "cycle body" / direct-set keys in MCM keybindings (unbound by default; requires MCM 1.40.1 or newer).
- **Console:** `!cm_setbody vanilla`, `!cm_setbody sbbf`, `!cm_setbody bcb`. `!cm_resetorig` forgets a wrong remembered original body (see the known issues).
- **Uninstalling or going back to an earlier version:** revert each character whose shape you changed, wait until the clothes are back on, and save first (for a character you cannot control, `!cm_revert <character GUID>`) — see **UPGRADING_TO_v1.4.7.md**. After uninstalling you can delete `ClothMorphRuntime_basewrites.json` from the Script Extender folder.

## What's in this release (counts)

- **Main Runtime:** 342 distinct base-game garment meshes / 1,321 active refits, plus 35 Tiefling underwear rows and 42 human-family underwear rows, Githyanki support, Tiefling body support, and the tattoo fix.
- **Sindae add-on:** 154 garments morphed (27 excluded — see garment lists); with BCB Unique Tav Data instead of BCBPak, 141 of the 154 are present and routed. New in v1.4.3: 21 items of Sindae's Imported Outfits (34 routes) and 21 pieces of BCB Unique Tav Data (41 routes). New in v1.4.7: fits for Sindae's outfits re-cut from base-game clothes (with BCBPak 45 on Vanilla and 49 on SBBF; with BCB Unique Tav Data 44 and 47).
- **SCO add-on:** 395 refit routes over 135 source garment visuals (403 with BCBScantily below Scantily Camp Outfit); 86 SBBF, 79 BCB and 9 Vanilla meshes. Sixteen unconvertible garments still use SCO's original mesh.
- **Tiefling:** three body shapes for standard-body Tiefling females, bundled in Main.

## Notes & limitations (short version — full list in KNOWN_ISSUES_v1.4.7.md)

- **Tattoo fix:** use MCM to choose **Match Vanilla** or **Hide on SBBF/BCB**. Hide works on every supported race and turns off the body tattoo layer only; on a Githyanki it also removes her natural body markings.
- **With KAVT:** KAVT's skin is used only for a human, half-elf, elf or drow Tav to whom KAVT gives its body (Match Vanilla and the Vanilla shape). Their bodies, and the Tiefling bodies of a female Tiefling Tav to whom KAVT gives its Tiefling body, read KAVT's tattoo sheet. A Tav whose shape was first set while KAVT was not installed gets the base-game skin and the game's tattoo sheet, so she can show the same large full-body pattern on this mod's bodies (Hide on SBBF/BCB removes it on SBBF and BCB); to fix it on every shape, Revert her, save, quit to desktop, start the game, load and pick the shape again. Tiefling and Githyanki Tavs with KAVT get the base-game skin of their race on every shape.
- **With another body replacer:** an elf Tav whose body was that mod's player body when her shape was first set keeps the human-skinned bodies.
- **SBBF garments that can still clip at the buttocks:** Half Plate Armour and the common Half Plate Armour +1, the Rogue's starting Leather Armour, Chain Shirt +1, Padded Armour +2, Simple Jerkin, Cerebral Citadel Armour and Dreamwalker Plate. Use BCB or Vanilla mode for them.
- **Scale Mail +1 (SBBF):** the trousers show slightly through the mail at the back of the thigh. Use Vanilla mode for it.
- **Underwear:** some underwear can partly clip through some clothing or armour, depending on the combination; put the combination on to check it.
- With BCB or SBBF installed you can still change the body of any character **while you control it**.
- **Sindae's re-cut outfits:** some keep their earlier look on Vanilla and SBBF; Tieflings keep it on a few more, and some of the new fits suit Githyanki less well. The lists are in the known issues.
- **Eve Body:** use this mod or Eve Body per character, not both. To use Eve Body again, press Revert, then save and load. **Eve Body Global:** most boots, gloves and headwear stay Eve-shaped.
- **BG3 Jiggle Physics (Nexus 27854):** the two can be installed side by side, but this mod's bodies and fitted clothes do not move with it, while clothes that use the game's own files can. Do not run its Patcher on this mod's paks.
- Some Sindae BCB garments may look too large in **Vanilla** mode (partial nudity) — that's Sindae's revealing BCB art.
- **Leather Armour has no sleeves when BCBPak is installed** — a known trade-off, documented in the known issues.
- With BCBPak installed, the base-game garments it redefines are corrected in **Vanilla** mode only.
- Strong-body Tieflings (Karlach) are not supported; `Underwear_Helper` renders nude and is excluded.
- **Tiefling underwear in BCB shape** may still show a little skin or stand off round the tail hole.
- **Five BCB garments can still show bust skin** (Barbarian Clothes, Bonespike Garb, Karlach's starting armour, Cloth of Authority, Unwanted Masterwork Scalemail) — not fixed yet.
- **With BCB Unique Tav Data:** Robes of the New Moon keeps Sindae's BCB-fit robe in every mode, including Vanilla; Angelic Scion Outfit and Dreamwalker Plate are expected to show Sindae's mesh in Vanilla mode.
- **Umberlee Set** (BCB Unique Tav Data) brings its own body and is not affected by body mode; Umberlee's C String Panties are excluded.
- **A body change can still carry over into another save** when the mod list changed without a game restart, or when the mod's record file cannot be saved: restart the game before playing another save. Fitted clothes can always carry over: after a pick, restart the game before you load a save made before it.
- **Characters that share a body model** (for example two player characters of the same race and subrace) show the shape picked last; give each its own appearance to keep them apart — see the known issues.
- **Loading and saving with a body mod (such as KAVT) turned off** no longer makes the save forget that mod's body: it stays remembered and is used again when the body mod is back on (Revert or `!cm_resetorig` while the body mod is off still forgets it). A save that was loaded and saved that way with v1.4.5 has already forgotten it — see the known issues for how to get it back.
- **If you remove a body mod (KAVT, BCB Unique Tav Data …) from a playthrough** after picking a shape with it, the mod does not use the missing body: it uses the body the game gives the character now, so Revert does not put back a body that no longer exists — see the known issues.
- **Shadowheart's default camp top in BCB shape** has a wider front opening since v1.4.3 (Sindae's shape).
- Items outside the covered sets pass through unchanged by design. Multiplayer is limited/experimental.

## Credits & permissions

FREE, and must stay free. Not permitted for use in any way in a mod whose author solicits donations or compensation of any sort (full wording: *Permissions* in README.md). Donation Points must remain disabled because the mod ships KAVT compatibility definitions under the KAVT author's published terms (and Sindae's Imported Outfits' terms exclude them too). Credits: Sindae (BCB and BCB Unique Tav Data 2351, Imported Outfits 18009), FredKarrera (SBBF 4864 + Vanilla Outfits Patch 5040), Larian Studios (the vanilla clone meshes), Volitio/AtilioA (MCM 9162), Norbyte (BG3SE), Crosscrusade (SCO 2617), and Kazstralities/Astralities/Kaz (KAVT 16325). See **CREDITS_AND_PERMISSIONS.md** for the full statement and the AI-assistance disclosure.

Source: https://github.com/Shiney1965/BG3-Body-and-Clothing-Morph
