# Body and Clothing Morph for SBBF and BCB — v1.4.7

*Pick a female body shape per character — Vanilla, SBBF, or BCB — and your armor or clothing refits to match.*

**Source code:** https://github.com/Shiney1965/BG3-Body-and-Clothing-Morph

**Supported bodies:** the regular (medium) female body only — human, elf, half-elf, drow, Githyanki and standard-body Tiefling females. No strong body type is supported, on any race; that includes Karlach. Male bodies are not supported.

## Overview

Body and Clothing Morph lets you choose a vanilla, SBBF or BCB female body shape per character and applies it to the currently controlled character. This works for female medium sized (i.e., BT1) characters only. The choice is stored per character in your save game and persists across save/load. If you are wearing a garment (torso clothing or armor) covered by the mod, your equipped clothing or armor is automatically refitted to the selected body. Almost all garments shipping with the vanilla game are covered, plus others. You can change the shape three ways: the **MCM** (Mod Configuration Menu) UI, **console commands** (e.g. `!cm_setbody vanilla|sbbf|bcb`), or optional **hotkeys**.

## Changes & updates

v1.4.7 comes as four zips: **Main** (`ClothMorphRuntime.pak`), **SCO add-on**, **Sindae add-on** and **AIO**. The main file and the Sindae add-on changed; the SCO add-on is the v1.4.3 file. **Upgrading from v1.4.5, v1.4.4 or v1.4.3:** replace `ClothMorphRuntime.pak` and, if you use the Sindae add-on, `ClothMorphBCB.pak`; then restart the game fully. **Upgrading from v1.4.2 or v1.4.1:** replace `ClothMorphRuntime.pak`, replace `ClothMorphBCB.pak` if you use the Sindae add-on, and replace `ClothMorphSCO.pak` unless you already have the SCO add-on v1.4.3; then restart the game fully. **Upgrading from v1.3.0:** replace all three paks. **Upgrading from v1.2.x:** deactivate and remove the retired `ClothMorphContent.pak` and `ClothMorphGithyanki.pak` first. In every case, deactivate and save/export the load order *before* deleting any pak file. See **UPGRADING_TO_v1.4.7.md** for the complete sequence, including what to do before you uninstall or go back to an earlier version.

## What's new in v1.4.7

### The headline: Sindae's re-cut outfits keep Sindae's cut

Sindae made many outfits by re-cutting base-game clothes, for example Ribcage Armour and Hide Pants. With BCBPak, this mod swapped those pieces for its fits of the base-game clothes, and Sindae's cut was lost. With BCB Unique Tav Data, many of them stayed BCB-sized on a Vanilla or SBBF body. Now:

- **BCB mode** now shows Sindae's own meshes for these outfits with BCBPak too. With BCB Unique Tav Data it already did, apart from a few listed in the known issues.
- **Vanilla and SBBF modes** have new fits that keep Sindae's cut: with BCBPak for 45 outfits on Vanilla and 49 on SBBF, with BCB Unique Tav Data for 44 and 47. Some outfits keep their earlier look; the known issues list them.
- **Long Skirt and Battle Bra:** with BCB Unique Tav Data the bra now fits the Vanilla and SBBF bodies; with BCBPak the underwear bra is now hidden under it.
- **The new Vanilla and SBBF fits need both new files:** `ClothMorphRuntime.pak` and, from the Sindae add-on, `ClothMorphBCB.pak`. BCB mode needs only the main file.

### Works beside Eve Body and Eve Body Global

- **Eve Body 8 (Nexus 27679):** you can have both mods installed. If you pick a shape for a character who has Eve Body switched on, this mod takes over and a message tells you so. To give the character back to Eve Body, press Revert, then save and load.
- **Eve Body Global:** the Vanilla shape now shows the game's own clothes with it, wherever this mod has a copy of them. Most boots, gloves and headwear stay Eve-shaped.

### Fixed

- **Tiefling tail:** it is back on SBBF and BCB with **Hide on SBBF/BCB**, and on every shape for a female Tiefling Tav to whom KAVT gives its Tiefling body.
- **A body mod turned off for a while** (for example KAVT) no longer makes a save forget that mod's body for a character. When the body mod is back on, its body is used again.

Restart the game fully after installing. Every change is in **CHANGELOG_v1.4.7.md**; the limits are in **KNOWN_ISSUES_v1.4.7.md**.

## Earlier — what's new in v1.4.5

### The headline: "Hide on SBBF/BCB" now works for every supported race

The MCM tattoo setting **Hide on SBBF/BCB** now applies to every body this mod supports, on the SBBF and BCB shapes. With it, the body shows the character's own base-game skin with the body tattoo layer turned off, and KAVT's body skin is not used. Restart the game fully after installing.

- **Characters on the elf body, Shadowheart and characters on the elder body** (High Elf, Wood Elf and Drow Tavs, Minthara on her elf body, Shadowheart, Jaheira): Hide now gives them their own skin with the tattoo layer off. In v1.4.4 Hide did not apply to them.
- **Other characters on the human body (such as human and Half-Elf Tavs):** Hide gives the base-game human skin with the tattoo layer off, also with KAVT installed (in v1.4.4, with KAVT, Hide used KAVT's skin).
- **Tieflings and Githyanki, including Lae'zel:** Hide is new for them and gives their own base-game skin with the tattoo layer off.
- **WARNING — Githyanki:** Hide also removes a Githyanki's natural body markings, because the game draws them the same way as tattoos. Choose **Match Vanilla** to keep them. The MCM text says so, and a one-time notice appears in game the first time a Githyanki gets a Hide body.
- The Vanilla shape is not affected by this setting. Your tattoo selection is kept: switch back to Match Vanilla to see it again.

### KAVT's skin only where KAVT gives the body

- **Vanilla shape with KAVT:** a human, half-elf, elf or drow Tav to whom KAVT gives its player body now gets KAVT's skin on the Vanilla shape too, the same skin **Match Vanilla** shows on SBBF and BCB. In v1.4.4 she got the base-game human skin on Vanilla.
- **Characters KAVT does not touch** get the base-game skin on every shape, also with KAVT installed: on Vanilla the vanilla body with their own skin, and with Match Vanilla the base-game skin SBBF and BCB bodies. In v1.4.4 a human-body character KAVT does not touch got this mod's KAVT tattoo-variant bodies on Match Vanilla.
- **Tiefling and Githyanki Tavs with KAVT** get the base-game skin of their race on every shape, as in v1.4.4. A female Tiefling Tav to whom KAVT gives its Tiefling body now reads KAVT's tattoo sheet on this mod's bodies (see *Fixed*).

### Fixed

- **KAVT body tattoos on Match Vanilla:** for a human, half-elf, elf or drow Tav to whom KAVT gives its body, this mod's KAVT bodies (SBBF and BCB with Match Vanilla, and the Vanilla shape) now read KAVT's own body tattoo sheet, as KAVT's own body does, instead of the game's. A Tav with no body tattoo no longer shows a large full-body pattern, and KAVT, KAZSTRA and TFW body tattoos show the same designs as on KAVT's own body (on SBBF and BCB a tattoo can sit slightly differently; see the known issues). **Look change:** a body tattoo picked from a tattoo mod made for the game's tattoo sheet (for example Rogue Tattoo) now shows KAVT's art at that slot, as it does on KAVT's own body.
- **Female Tiefling Tavs with KAVT:** when KAVT is installed and gives a female Tiefling Tav its Tiefling body, this mod's Tiefling bodies now read KAVT's tattoo sheet too — on the Vanilla shape, and on SBBF and BCB with Match Vanilla — so she no longer shows the large full-body pattern. Her skin stays the base-game Tiefling skin, and Hide on SBBF/BCB is unchanged. This also applies when her shape was first set before KAVT was installed.
- **Origin companions with a body-shape value the game does not use:** the game gives every origin companion body shape 0 or 1. When a save holds another value (for example 2) for Astarion, Lae'zel, Gale, Shadowheart, Wyll, Karlach, Jaheira, Minthara, Minsc, Halsin or Alfira, and the save's body type is the origin's own, the mod now uses the shape the game gives that origin, so a supported companion's body picks work. The Script Extender log notes it once per character. Any other character with such a value is still left alone.
- **Hide on SBBF/BCB on the human body without KAVT:** the material of that body was missing from the mod in earlier versions. It is now included.
- **Revert after a body mod was removed:** Revert no longer puts a character on a body that no longer exists (for example KAVT's body after KAVT was removed). The mod forgets the missing body and takes the character's original body again from the body the game gives her now; if that cannot be read, Revert uses this mod's vanilla-shaped body for her race. (Changed in v1.4.7: the missing body stays in the save and is used again when its body mod is back; see *What's new in v1.4.7*.)
- **Tiefling characters are no longer unequipped and re-equipped at every save load** when nothing needs changing.
- **A load step that fails now writes a warning to the Script Extender console** instead of failing silently.
- **Mod manager text:** the main file's description now names Mod Configuration Menu 1.40.1 or newer (it said "Requires MCM 1.19+") and includes Tiefling females. The MCM text of the tattoo setting is rewritten.

### The add-ons

The SCO add-on v1.4.3 and the Sindae add-on 1.4.3.0 are unchanged and work with this main file; their zips are re-issued with requirement texts that name v1.4.5.

## Earlier — what's new in v1.4.4

### The headline: your own skin on every body shape

Characters the game gives the **elf body** (High Elf, Wood Elf and Drow Tavs, and companions and NPCs on that body, such as Minthara), **Shadowheart**, and characters on the game's **elder female body** (such as Jaheira) turned human-skinned as soon as a body shape was picked. The main file now carries skin-matched versions of its SBBF, BCB and Vanilla bodies for each of those three game bodies and applies the one that matches the character's original body. Existing saves switch when they load. Restart the game fully after installing.

- **Tattoos:** in v1.4.4 these characters always got the plain skin-matched body (the one Match Vanilla uses without KAVT); **Hide on SBBF/BCB** did not apply to them. Since v1.4.5 Hide applies to them too.
- **With KAVT or another body replacer:** what counts is the body the character had when its shape was first set in that save. A Tav whose body was that mod's player body then keeps the human-skinned bodies, as in v1.4.3 (since v1.4.5, with KAVT, see *KAVT's skin only where KAVT gives the body* above). Shadowheart now gets her own-skin body with KAVT too.

### Fixed — body changes no longer carry over into another save

A body change lasts on the game's shared character model until the game is restarted, and could show up in another save loaded in the same game session. The mod now keeps a small record file, `ClothMorphRuntime_basewrites.json`, in the Script Extender folder and puts the original body back when another save loads, as long as the mod list is the same and no other mod changed the body since. **Revert** now also forgets the remembered original body, and the new console command `!cm_resetorig` does that without changing the body. `!cm_status` gains `Ledger` and `Skin` lines.

### Fixed — SBBF garments

- **Scale Mail** and **Armour of Agility** (and the end-game Half Plate Armour +1, which looks like it): the skirt no longer sits inside the buttocks and the trousers no longer show through; the hem flaps now sway in SBBF as in BCB and Vanilla. Look change: Armour of Agility's back cloth panel sits under the rigid skirt, so less of it shows from behind.
- **Paladin oath armours** (Scale Mail of Devotion, of the Ancients, of Vengeance and of the Crown) and **Scale Mail +2:** no more folds or dents under the breasts; the sleeves no longer crumple at the forearms.
- **Half Plate Armour +2** and **Reaper's Embrace:** lifted at the hips.
- **Scale Mail of the Crown:** its tabard now sways in all three shapes, like the other oath armours'.
- From a distance, the lower-detail meshes of Half Plate Armour +2, Reaper's Embrace and the Paladin hips are as before. Other SBBF garments that can still clip at the buttocks are listed in the known issues.

### The add-ons

The SCO add-on v1.4.3 and the Sindae add-on 1.4.3.0 were unchanged in v1.4.4 and worked with that main file.

## Earlier — what's new in v1.4.3

### The headline: the Tiefling tail is restored

In v1.4.1 and v1.4.2 a Tiefling female lost her whole tail as soon as the mod set her body, in all three shapes (Vanilla, SBBF and BCB), leaving an opening where the tail attaches. Reported by a Nexus user. The game attaches the tail by body model, and the mod's three Tiefling bodies were not on its list. The main file now carries a tail attachment mapping that pairs each of them with the game's own female Tiefling tail, so the tail is back in all three shapes. Restart the game fully after installing.

- **The tail opening of the SBBF and BCB Tiefling bodies is reshaped** to meet the game's tail (92 / 173 vertex positions).
- **16 Tiefling underwear meshes are refitted round the tail hole** (11 BCB, 5 SBBF).
- **The SBBF and BCB Tiefling body definitions list one model level instead of five**; no visible change is expected.

### New — a Revert button in MCM

*General > Body replacement > Revert to original body.* It does what `!cm_revert` does for your controlled character: the mod stops managing that character, and the body and clothing go back to what the character had before this mod changed them, including another body mod's body. **Vanilla** is not the same: it applies this mod's own vanilla-shaped body. The "Re-apply on save load" checkbox, which did nothing, is removed; saved body choices are still re-applied on load. Revert each changed character and save before you uninstall.

### Fixed — breast skin through the cloth on BCB garments

- **Fixed in BCB shape:** Scale Mail of the Crown (also in SBBF shape), Halsin's Grove Garments, Minsc's Fantastical Relaxation Garb, Bloodguzzler Garb, Drow Outfit, Studded Leather Armour, Damaged Githyanki Half Plate, Mutilated Carapace, Angelic Scion Outfit, Lacey Garb, the ragged Dark Urge epilogue top, Viconia's Priestess Robe (distance mesh), the chest piece of Simple Cloth and Vest of Soul Rejuvenation, Robes of the New Moon, and Cloth Armour and Enraging Heart Garb (Bloodguzzler Garb's meshes).
- **The look changes:** Bloodguzzler Garb's cups are larger and rounder, and at the furthest camera zoom a patch of the blue top can show through the chest wrap; the Drow Outfit's panels sit off the skin and look more angular; the Angelic Scion Outfit's cups are larger, with flat facets on their lower half. Halsin's and Minsc's BCB meshes now carry Sindae's BCB shape above the waist.
- **Shadowheart's default camp top in BCB shape** now has the shape of Sindae's own BCB mesh, which stops breast skin showing through. Its front opening is wider — Sindae's design for the BCB body.

### Sindae add-on 1.4.3.0

- **Sindae's Imported Outfits are now refitted** (optional; Nexus 18009): 21 items, 34 routes, among them Dark Kiss Dress and Accessories, Super Skimpy Maid, BCB Virgin Killer Sweater and Boots, and Recluse - Default Body. Bimbo-fit outfits are excluded.
- **16 refit meshes of the published add-on were reworked** where the bust edge sat lower than in Sindae's own fit, among them Gothic Dress Bottomless. Look changes: Gothic Dress Bottomless has narrower front panels, and in Vanilla shape a lining patch may show under each arm; the front hem of Super Skimpy Crop Top and of Transparent Tank Top sits higher than the back.
- **21 garment pieces of BCB Unique Tav Data now follow the body mode** (21 in Vanilla, 20 in SBBF), using the main file's fits of the same Larian garment — for example Devil Blacksmith, Puffy Shirt with Corset and Pants, Corset and Skirt, Bard Ensemble and Bhaal Rags. Strap Bra and Capris keeps Sindae's own shape in SBBF mode.

### SCO add-on v1.4.3

The file first published on 2026-11-16, unchanged; it is used as is with this main file.

### Earlier — the SCO add-on v1.4.3 (2026-11-16)

**New — BCBScantily support for the Bard Dress and the Nurse Dresses.** With Sindae's BCBScantily active, the Bard Dress (both versions) and both Nurse Dress items stayed BCB-sized on a Vanilla or SBBF body. They now follow the body setting: fitted Bard Dress meshes in Vanilla (top, thong, skirt) and SBBF (top), and Scantily Camp Outfit's own Nurse Dress and its SBBF refit in those two modes. The routes switch on only when BCBScantily is loaded below Scantily Camp Outfit; otherwise the four dresses behave as in v1.4.2.

**Changed — Mizora Dress (mesh `Mizora_Dress_Alt`) in SBBF.** Its SBBF refit clipped all over; in SBBF it now shows Scantily Camp Outfit's original shape. This applies with or without BCBScantily.

## Earlier — what's new in v1.4.2

- **v1.4.2 changes only the Sindae add-on.** `ClothMorphRuntime.pak` and `ClothMorphSCO.pak` are byte-identical to v1.4.1 and stay at version 1.4.1.0; the Sindae add-on is now 1.4.2.0. Module UUIDs are unchanged, so it is an in-place upgrade — replace `ClothMorphBCB.pak` (overwrite the old one; do not keep two copies).
- **Changed — the Sindae add-on no longer requires BCBPak.** It now works with either BCBPak or BCB Unique Tav Data (Sindae's BCB build for Unique Tav, an optional file on the same Nexus 2351 page). Its declared dependency on BCBPak is removed, so your mod manager no longer forces BCBPak back into the load order. The garment content is unchanged — 154 refits; only the add-on's `meta.lsx` changed.
- With BCB Unique Tav Data instead of BCBPak, 141 of the 154 garments are present and are routed to their refits; the other 13 exist only in BCBPak. BCB Unique Tav Data's other visuals (214, some of them bodies and tails) had no refit and kept their BCB shape.
- **If you already play with BCBPak, do not remove it from an existing playthrough because of this change:** 18 BCBPak items do not exist in BCB Unique Tav Data and would vanish from your save.
- **The Sindae add-on also needs Sindae's Texture Pack (Nexus 9716).** 37 of the 147 materials its garments use come from that pak. This is not a change in v1.4.2 — the add-on's garment content is unchanged — but earlier documentation did not name it.

## Earlier — what's new in v1.4.1 (every change since v1.3.0)

- **v1.4.1 is the first public release since v1.3.0.** (An interim v1.3.2 was prepared but never published, so everything it contained is folded in here.) All three paks change in this release. Module UUIDs are unchanged, so it is an in-place upgrade — your per-character body choices and MCM settings carry over.
- **New — Tiefling female bodies, built in.** Standard-body Tiefling females can now use all three body shapes — Vanilla, SBBF and BCB — the same choice the mod already offered to human-body and Githyanki females. The bodies ship inside the required `ClothMorphRuntime.pak`, so BCBPak is no longer needed to give a Tiefling a morphed body. Base-game body armour routes through the human female refit library.
- **New — Tiefling underwear refits.** Base-game underwear carrying a Tiefling-specific visual is now refitted: 35 refit rows over 17 source visuals. One item, `Underwear_Helper`, is deliberately excluded — see the known issues.
- **New — human-family base-game underwear refits.** 42 refit rows over 14 base-game human-female underwear visuals (12 mesh stems), one row each for Vanilla, SBBF and BCB. 28 of the 42 register in every install; the remaining 14 register only when BCBPak is present and replace BCBPak's versions of base-game underwear with the game's own meshes in Vanilla mode.
- **Changed — the Script Extender requirement moves to v29.** `ScriptExtender/Config.json` now declares `RequiredVersion` 29, up from 20. Update BG3SE before launching.
- **Changed — the documented MCM requirement is now 1.40.1.** The mod's own `meta.lsx` has always declared MCM 1.40.1 as its dependency; earlier documentation said "1.19+", which was wrong. Nothing about the mod changed here — the documentation now matches the file.
- **Fixed — four garment refit meshes** prepared after v1.3 are included for the first time: the Umberlee (Wavemother's) Robe body and the Shar (Viconia's Priestess) Robe body and the Daisy Dress on BCB, and the Daisy Playsuit on SBBF. The Shar robe can show a tiny transient dot of skin on the left breast that disappears as the character moves.
- **Fixed — behaviour.** `!cm_revert` now restores clothing correctly for a character whose body came from a body family; a body choice whose provider is missing recovers safely and is reapplied if the provider returns; refits re-run when the mod's own asset pak or BCBPak appears or disappears mid-session; an add-on offering a mapping the Runtime already holds with the same value is correctly counted as unchanged rather than reported as a conflict.
- **Changed — how a failed body change is reported (affects all races).** When a body change made with a hotkey or a console command cannot be applied, the mod now says so instead of reporting success. You will see `body applied: <choice> (not available for this character)` in the console, and the MCM body-shape selector no longer moves to a choice that did not take effect. A failed pick made in the MCM picker itself leaves the picker on that choice; the Script Extender log names the cause. *(Wording corrected in v1.4.3.)* Successful changes behave exactly as before.
- **Changed — the SCO add-on gains Drow, Druid and Oathbreaker routes.** Drow Armour, Druid Armour (main and torso) and Oathbreaker ordinary and Alternate (main, underwear, underwear alt) are now refitted in Vanilla and SBBF: 383 → 395 routes, 163 → 175 files. This add-on is not byte-identical to v1.3.0 — reinstall it if you use SCO.
- **Changed — the BCB add-on is now the Sindae add-on.** It is called **Cloth Morph Sindae Add-On** in your mod manager. Same UUID, same file name `ClothMorphBCB.pak` (overwrite the old one; do not keep two copies), and the garment content is unchanged from v1.3.0 — 154 refits.
- **Changed — version numbers.** Main 1.4.1.0, SCO add-on 1.4.1.0, Sindae add-on 1.4.1.0. All three agree for the first time.

## Please read the boundary before reporting a bug

- **Strong-body Tieflings, including Karlach, are not supported.** The mod recognises only the standard Tiefling female build and deliberately leaves anything else alone rather than fitting it with a body that would be wrong. This is the main remaining gap.
- **Githyanki females wear human-shaped clothing.** That is how the game routes them, and it can produce slight clipping — usually skin or a tattoo at the abdomen — most visibly in Vanilla mode. Use SBBF or BCB mode if it bothers you.
- **Footwear and headwear are unchanged by design**, on every race — the body morph does not touch the feet or the head.
- The Tiefling Corset camp outfit is excluded.
- If you use the other BCB or SBBF body mods (or other body modification mods), those will affect NPCs, and this mod will not change those mods' behavior for NPCs. This mod only applies to characters that you control (i.e., are in your party) and to which you apply this mod's body morph command. (To my knowledge you cannot use both of the original BCB and SBBF body mods at the same time.)
- My mod does not support any other body type and I cannot fulfill requests to add other body types. Sorry about that!

***Note:** this mod adapts existing textures and meshes on garments and bodies — with permission where the items were previously modded. **It contains no original garment textures or body meshes.** Many thanks to the mod authors whose permissions made this possible; see Credits.*

**FAQ:** see the pinned post in the comments.

## Body tattoo display fix — choose your policy in MCM

The mod includes a body tattoo display fix for supported naked bodies: you choose whether the SBBF and BCB bodies show body tattoos, and with KAVT, the bodies of the Tavs named below read KAVT's own tattoo sheet. Open MCM and find **SBBF/BCB body tattoos**:

- **Match Vanilla** — the default. The body shows your body tattoos. With KAVT installed, a human, half-elf, elf or drow Tav to whom KAVT gives its body shows KAVT's skin, and her bodies read KAVT's tattoo sheet, as KAVT's own body does: with no body tattoo picked she shows none, and KAVT, KAZSTRA and TFW body tattoos show the same designs as on KAVT's own body (on SBBF and BCB a tattoo can sit slightly differently; see the known issues). A body tattoo picked from a tattoo mod made for the game's tattoo sheet (for example Rogue Tattoo) shows KAVT's art at that slot, as it does on KAVT's own body.
- **Female Tiefling Tavs with KAVT:** a female Tiefling Tav to whom KAVT gives its Tiefling body keeps the base-game Tiefling skin, and her bodies read KAVT's tattoo sheet in the same way — on the Vanilla shape, and on SBBF and BCB with Match Vanilla — also when her shape was first set before KAVT was installed.
- **Hide on SBBF/BCB** — the body shows the character's base-game skin with the body tattoo layer turned off; KAVT's body skin is not used. Since v1.4.5 this works for every supported race: human, elf, half-elf, drow, Githyanki and standard-body Tiefling females, Shadowheart and elder-body characters included.
- **WARNING — Githyanki:** Hide also removes a Githyanki's natural body markings, because the game draws them the same way as tattoos. Choose Match Vanilla to keep them.
- The Vanilla shape is not affected by this setting. Your tattoo selection is kept: switch back to Match Vanilla to see it again.
- **With KAVT, a human, half-elf, elf or drow Tav whose shape was first set while KAVT was not installed** keeps the base-game skin and the game's tattoo sheet, so with KAVT installed she can show the same large full-body pattern on this mod's bodies. **Hide on SBBF/BCB** removes it on SBBF and BCB; to fix it on every shape, Revert her, save the game, quit to desktop, start the game, load that save, then pick the shape again — see the known issues.
- You can switch policies while playing. KAVT is optional; no KAVT tattoo textures are included.

## Example load order for KAVT and tattoo mods

This mod works with KAVT and the tattoo mods below. They are listed in a working top-to-bottom load order; other mods can sit between them:

1. **UT/KAVT Universal Automatic Patcher**
2. **KAVT NVP - KAZSTRA Virtual Tav x Tattoo, Makeup & Scar Extender**
3. **Rogue Tattoo**
4. **KAZSTRA CC Body Tattoo Selector**
5. **KAZSTRA Virtual Tav x Tattoo, Makeup & Scar Extender - Customization Patch**
6. **KAZSTRA Virtual Tav x Tattoo, Makeup & Scar Extender - EotB Patch**
7. **BhaalistTats**
8. **More Makeup and Tattoos**
9. **More Makeup and Tattoos - Unique Tav Patch**
10. **More Makeup and Tattoos Icons**

None of these mods is required: KAVT and the tattoo mods are optional. Rogue Tattoo is made for the game's tattoo sheet; on a Tav whose bodies read KAVT's tattoo sheet, its picks show KAVT's art at that slot (see above).

## What's included (garment counts)

Full per-garment included/excluded lists are in **GARMENT_LISTS_v1.3.md** (shipped alongside this file; the base-game garment lists are unchanged since v1.4.1 — v1.4.3 reshapes some BCB meshes and v1.4.4 some SBBF meshes, not the lists).

- **Main file (ClothMorphRuntime):** the body switcher, tattoo fix, Githyanki support, Tiefling support, and base-game garment library in one required PAK. It contains **342 distinct base-game garment meshes** (the pak ships 343 mesh files in each of its SBBF and BCB folders; 342 of them are referenced by the refit bank) and **1,321 active visual refits** (479 Vanilla, 437 SBBF, and 405 BCB), including proper SBBF meshes for **32 camp-clothing variants backed by 18 meshes**, plus the three Tiefling bodies. New in v1.4.1 and registered separately from the 1,321: **35 Tiefling underwear rows** and **42 human-family underwear rows** (28 always, 14 only when BCBPak or, since v1.4.7, Eve Body Global is installed).
- **Sindae add-on (ClothMorphBCB):** **154** garments from Sindae's BCB.pak, morphed to fit Vanilla and SBBF (they keep their native fit on the BCB body). **27** of the 181 scoped BCB garments are excluded (a complex-mesh conversion limitation). 16 of their refit meshes were reworked at the bust in v1.4.3. It works with BCBPak or BCB Unique Tav Data (141 of the 154 are routed with the latter). New in v1.4.3: **21 items of Sindae's Imported Outfits** (34 routes; optional source) and **21 pieces of BCB Unique Tav Data** (41 routes) that now follow the body mode. New in v1.4.7: **fits for Sindae's outfits re-cut from base-game clothes** (with BCBPak 45 outfits on Vanilla and 49 on SBBF; with BCB Unique Tav Data 44 and 47). Called **Cloth Morph Sindae Add-On**, version 1.4.7.0.
- **Scantily Camp Outfits (SCO) add-on (ClothMorphSCO):** Covers Scantily Camp Outfits (or SCO) and BCB Scantily garments. **395 refit routes over 135 source garment visuals** (135 Vanilla, 131 SBBF, 129 BCB; since the SCO add-on v1.4.3, 403 when BCBScantily loads below Scantily Camp Outfit), backed by **86 SBBF, 79 BCB and 9 Vanilla** meshes (four of them the Bard Dress meshes the SCO add-on v1.4.3 added for BCBScantily). The v1.3 tightening pass gives tighter SBBF and BCB fits on 32 garments. **16** unconvertible garments still use SCO's original mesh and may clip on SBBF/BCB. New in v1.4.1: the Drow, Druid and Oathbreaker routes.
- **Githyanki and Tiefling support:** the body switch and clothing refits for Githyanki females, including **Lae'zel**, bundled in the Main Runtime.

## Features

- **BCB and SBBF mods are not required** to run the basic version of this mod, but one or the other is compatible (in part) with this mod.
- **Per-character body shape** — Vanilla / SBBF / BCB, applied to the controlled character and saved per character. In practice you can swap the body of your Tav or Durge if they use a human/elf/half-elf/drow/half-drow body, a **standard-body Tiefling female** body, or a Githyanki female body — and of **Shadowheart** and **Lae'zel**. Hirelings, Minthara, or an extra Tav/Durge from another mod should also be covered if they use a supported body type. If you run the standalone BCB or SBBF body mods, that mod governs every human-type character other than your Tav/Durge — but you should be able to control the body of any player-controlled character with this mod.
- **Automatic clothing/armor refit** to the chosen body.
- **Own skin kept** (since v1.4.4) for characters on the elf body, Shadowheart and characters on the elder body, in all three shapes.
- **Tiefling body support** — three body shapes for standard-body Tiefling females, with no BCBPak dependency, plus Tiefling underwear refits and, since v1.4.3, the Tiefling tail in all three shapes (since v1.4.7 also on SBBF and BCB with Hide on SBBF/BCB, and on every shape for a Tiefling Tav whose body comes from KAVT).
- **Base-game underwear refits** for the human family, in all three modes.
- **Sindae (BCB) clothing add-on** — morphs 154 BCB outfits so they fit Vanilla and SBBF too (native BCB fit retained); since v1.4.3 also 21 items of Sindae's Imported Outfits and 21 pieces of BCB Unique Tav Data, and since v1.4.7 Sindae's outfits re-cut from base-game clothes.
- **Githyanki support** — the body switch and refits for Githyanki females (Lae'zel).
- **Improved SCO fits** — the SBBF chest-opening correction, tightening extended to the BCB cuts, six corrected Scalemail Armor/Soul Vest meshes, and the new Drow, Druid and Oathbreaker routes.
- **SCO Add-On Works with BCB Scantily Armor mod**, but that mod is not required for the add-on.
- **Tattoo policy in MCM** — **Match Vanilla** or **Hide on SBBF/BCB** for naked SBBF/BCB bodies, on every supported race since v1.4.5.
- **MCM configuration UI** — a "Body shape" radio picker and, since v1.4.3, a **Revert** button.
- **Console commands** — `!cm_setbody`, `!cm_revert`, `!cm_resetorig` (since v1.4.4), plus diagnostics.
- **Optional hotkeys** via MCM keybindings (cycle + direct-set), all unbound by default — you bind them yourself.
- **Permission-flag system** letting other clothing-mod authors opt their items in (see *For mod authors*).
- **Compatible with BCB and SBBF** — you can change the body of any character while you control it, including eligible companions, overriding the body those mods set.
- **Works beside Eve Body and Eve Body Global** (since v1.4.7) — see *Coverage & Limitations*.
- Please report any questions or problems — and if you like the mod, please endorse it.

**Incompatibilities:** Any mod that changes bodies or clothing may be incompatible. The mod is most reliable for base-game clothing in a game without the original BCB mod or SBBF mod separately loaded, and without any other body-changing mod. Most modded garments are not supported at this time (they may still work, and if made for the BCB or SBBF body will probably fit that body). SCO and the full BCB.pak (Sindae) clothing catalog are partially covered by their add-ons (each with a short exclusion list — see the garment lists). A mod that pins a garment directly into a specific character's appearance definition will override this mod for that one character; that is a load-order conflict between two mods rather than a fault in either.

## Requirements (hard)

- **BG3 Mod Configuration Menu (MCM)** — Nexus 9162, by Volitio/AtilioA — **v1.40.1 or newer** (the mod's own `meta.lsx` declares 1.40.1).
- **BG3 Script Extender (BG3SE)** — by Norbyte — **v29 or newer**.
- **For the SCO add-on only:** Scantily Clad Camp Outfits (SCO) by Crosscrusade — Nexus 2617. The Mod.io version will probably work as well.
- **For the Sindae add-on only:** BCB.pak by Sindae — Nexus 2351 — **or** Sindae's **BCB Unique Tav Data** (an optional file on the same page). Plus **Sindae's Texture Pack** by Sindae — Nexus 9716 — which supplies some of the garment materials. **Sindae's Imported Outfits** (Nexus 18009) is optional.
- Each add-on bundles only the fitted refit meshes; the garments themselves come from the game or source mod, so that source mod is required for that particular add-on. The base mod (which uses base-game garments) needs none of these additional mods.

## Soft requirements (optional for the base mod)

- **SBBF — Stylized Beautiful Body for Female** (Nexus 4864, FredKarrera) + its **Vanilla Outfits Patch** (Nexus 5040) — for SBBF bodies on NPCs and SBBF-only clothing. (Note that clothing will not morph for other body types.)
- **BCB by Sindae** (Nexus 2351) — for the BCB body on NPCs and BCB-only clothing designed by Sindae. (Note only some of that clothing will morph for other body types.)
- To my knowledge you cannot use Stylized Beautiful Body for Female (Nexus 4864, FredKarrera) and BCB.pak or BCB UT in the same game without conflicts.

## Installation & load order

Install the hard requirements, then install Body and Clothing Morph with your mod manager and set the load order as in **Load order** below. Component paks:

- **ClothMorphRuntime** *(required / Main)* — engine, body switcher, base-game garment refits, underwear refits, Githyanki support, Tiefling support, and tattoo fix.
- **ClothMorphBCB** *(optional)* — the Sindae (BCB) clothing add-on, shown as **Cloth Morph Sindae Add-On** (requires BCBPak or BCB Unique Tav Data, Nexus 2351, plus Sindae's Texture Pack, Nexus 9716; Sindae's Imported Outfits, Nexus 18009, optional).
- **ClothMorphSCO** *(optional)* — the SCO add-on (requires SCO, Nexus 2617).

## Load order

In BG3 Mod Manager the active mods load from the top of the list down: a mod lower in the list loads later, and where two mods change the same thing, the lower one wins. Only the pairs below need a set order. Leave out any pair for a mod you do not use; other mods can sit between them. Names are as your mod manager shows them.

- **Mod Configuration Menu** (Nexus 9162) above **Body and Clothing Morph** (`ClothMorphRuntime.pak`, the main file), which declares it as a dependency.
- *With the SCO add-on:* **Scantily Camp Outfit** (Nexus 2617) above **Clothing Morph - SCO Add-on** (`ClothMorphSCO.pak`), which declares it as a dependency.
- *With BCBScantily* (Sindae, Nexus 2351; optional for the SCO add-on): **BCBScantily** below **Scantily Camp Outfit**. Only then do the SCO add-on's Bard Dress and Nurse Dress routes switch on.
- *With both BCBPak and BCB Unique Tav Data* (both by Sindae; you need only one of them): **BCBPak** below **BCB Unique Tav Data** is recommended. The other order works too, but Office Lady with Jacket then keeps its earlier look on Vanilla and SBBF.

Apart from these, the ClothMorph paks (the main file and its add-ons) have no required position: they can sit anywhere relative to each other, to BCBPak or BCB Unique Tav Data, and to Eve Body or Eve Body Global. The add-ons' descriptions in your mod manager say to load the main file above them; that order works, and so does any other.

**BG3 Script Extender** is not a load-order entry: it is installed into the game folder and does not appear in the mod manager's list.

## How to use

- **MCM:** open the Mod Configuration Menu and use the "Body shape" radio picker (Vanilla / SBBF / BCB) for the controlled character. Use **SBBF/BCB body tattoos** to select **Match Vanilla** or **Hide on SBBF/BCB**.
- **Hotkeys:** in MCM keybindings, bind the "cycle body" key and/or the direct-set keys. Unbound by default (requires MCM 1.40.1 or newer).
- **Console:** `!cm_setbody vanilla|sbbf|bcb`, plus the diagnostic commands.
- **Revert:** MCM > General > Body replacement > **Revert to original body** (or `!cm_revert`) turns the mod off for the controlled character and forgets the remembered original body. If that body is not loaded (its body mod is turned off or was removed), Revert puts back the body the game gives the character now. Revert each changed character, wait until the clothes are back on, and save before you uninstall — see **UPGRADING_TO_v1.4.7.md**.
- **`!cm_resetorig`** forgets a wrong remembered original body without changing the body — see the known issues.
- **Multiplayer:** change the body shape (MCM, hotkeys or console) on the host only; a pick made by a guest can be applied to the host's character.

## Coverage & Limitations (as of v1.4.7)

- **Body coverage:** human/elf/half-elf/drow females, Githyanki females, and **standard-body Tiefling females**. **Strong-body Tieflings, including Karlach, are not supported.**
- **Skin:** characters on the elf body, Shadowheart and characters on the elder body keep their own skin (since v1.4.4). With KAVT, KAVT's skin is used only for a human, half-elf, elf or drow Tav to whom KAVT gives its body, on Match Vanilla and on the Vanilla shape; **Hide on SBBF/BCB** never uses it. A Tav whose shape was first set while KAVT was not installed does not count as one: she keeps the base-game skin and the game's tattoo sheet, so she can show the same large full-body pattern on this mod's bodies (**Hide on SBBF/BCB** removes it on SBBF and BCB) — see the known issues for the fix on every shape. An elf Tav whose body was another replacer's player body when her shape was first set keeps the human-skinned bodies, as in v1.4.4; with Eve Body's elf body she keeps her elf skin (since v1.4.7).
- **Hide on SBBF/BCB** turns off the body tattoo layer only; on a Githyanki it also hides her natural body markings. Tiefling and Githyanki Tavs with KAVT get the base-game skin of their race on every shape; a female Tiefling Tav to whom KAVT gives its Tiefling body reads KAVT's tattoo sheet (Vanilla shape, and SBBF and BCB with Match Vanilla).
- **Body shape outside the game's values:** an origin companion whose save holds a body-shape value the game does not use is read with the shape the game gives that origin (since v1.4.5). Any other character with such a value is left alone.
- **Tiefling tail:** a Tiefling female shows the game's own tail in all three shapes (since v1.4.3) and on every Tiefling body of this mod, including SBBF and BCB with Hide on SBBF/BCB and every shape for a Tiefling Tav whose body comes from KAVT (since v1.4.7). In BCB shape some Tiefling underwear may still show a little skin or stand off round the tail hole.
- **Tiefling clothing:** base-game body armour routes through the human female refit library. Tiefling underwear refits (35 rows), except `Underwear_Helper`. Footwear and headwear are unchanged by design on every race.
- **Githyanki clothing:** Githyanki females share the human female clothing route, so some garments are drawn with a human-shaped mesh on the Githyanki body and can clip slightly at the abdomen — most visibly in **Vanilla** mode. The same items are clean on human-family females. They also get the same fits of Sindae's re-cut outfits as humans, and some of those fit a Githyanki less well.
- **Base-game garments (Vanilla / SBBF / BCB):** broad coverage (342 distinct meshes / 1,321 active refits) plus the optional SCO add-on.
- **Base-game underwear:** 42 refit rows for the human family; 14 of them register only when BCBPak or, since v1.4.7, Eve Body Global is installed.
- **Sindae add-on:** 154 garments morphed to Vanilla/SBBF (native BCB fit retained); 27 excluded — see the garment lists. With BCB Unique Tav Data instead of BCBPak, 141 of the 154 are routed; 143 of BCB Unique Tav Data's 355 visuals have no fit in the add-on. 21 published routes still give less nipple cover than Sindae's own fit. Strap Bra and Capris keeps Sindae's own shape in SBBF mode.
- **Sindae's re-cut outfits (since v1.4.7):** in BCB mode with BCBPak, 75 of these outfits show Sindae's own meshes. On Vanilla and SBBF an outfit gets the new look only when every piece of it has a fit; the others look as in v1.4.5, for example Bhaal Robe, Corset and Skirt, and Juicy Thicc Deva Outfit. Tieflings keep the earlier look on a few more. The known issues have the full lists.
- **SCO:** the SBBF chest-aperture improvement, tightening extended to BCB, six Scalemail Armor/Soul Vest corrections, and the new Drow/Druid/Oathbreaker routes. Sixteen unconvertible garments still use SCO's original mesh and may clip on SBBF/BCB.
- **Leather Armour sleeves:** with BCBPak installed, the sleeve piece renders as nothing. This is a known trade-off — refitting it caused a worse problem on the Moonshadow outfit. Users without BCBPak are unaffected.
- **With BCBPak installed,** the base-game garments BCBPak redefines are corrected in **Vanilla** mode only. See the known issues for the exact numbers.
- **Sindae's Imported Outfits:** 21 items are refitted by the Sindae add-on since v1.4.3. Its other items, and every Bimbo-fit outfit (excluded), keep Sindae's own shape in every mode.
- **Five BCB garments can still show bust skin** — Barbarian Clothes, Bonespike Garb, Karlach's starting armour, Cloth of Authority, Unwanted Masterwork Scalemail. Not fixed yet.
- **With BCB Unique Tav Data:** Robes of the New Moon keeps Sindae's BCB-fit robe, with a BCB torso built in, including in Vanilla mode; Angelic Scion Outfit and Dreamwalker Plate are expected to draw Sindae's mesh in Vanilla mode. Umberlee Set brings its own body and is not affected by body mode; Umberlee's C String Panties are excluded.
- **Another save in the same game session (v1.4.4):** the mod puts the original body back when another save loads. It cannot when the mod list changed without a game restart or its record file cannot be saved; then restart the game before playing another save. This covers the body only: after a body pick, restart the game before you load a save made before that pick, or the character can keep clothes fitted for the picked body.
- **Characters that share a body model:** a body pick is stored on the character's body model (the game's CharacterVisual), which the game can share between characters — for example two player characters of the same race and subrace, or a hireling from another mod built on a player model. Characters that share one show the shape picked last; give each its own appearance (for example a different race or subrace) to keep them apart. See the known issues.
- **A body mod removed from a playthrough** (KAVT, BCB Unique Tav Data or another body replacer) after a shape was picked with it: the remembered original body stays in the save but is not used while it is not loaded (the Script Extender log says so at each save load), and Revert puts back the body the game gives the character now. When the body mod is loaded again, its body is used again. Revert or `!cm_resetorig` while the body mod is off forgets its body; a save that was loaded and saved with v1.4.5 while the body mod was off has already forgotten it — see the known issues for how to get its body back.
- **Eve Body 8 (Nexus 27679):** it and this mod do the same job, so use one of them per character. A pick in this mod takes the character over; to use Eve Body again, press Revert, then save and load. Flipping Eve Body's switch while this mod is in control takes effect at the next load. With KAVT or another Unique Tav body on the same character, skin and tattoos can be wrong from a pick until the next load.
- **Eve Body Global:** garments this mod has no fit or copy for stay Eve-shaped in every mode; these are mostly boots, gloves and headwear.
- **BG3 Jiggle Physics (Nexus 27854):** the two can be installed side by side. This mod's bodies and fitted clothes do not have its bones, so they do not move with it; clothes that use the game's own mesh files (most of them on the Vanilla shape) can move over the still body. For movement in the game's shape use Revert, not Vanilla. Do not run its Patcher on this mod's paks: it names its work files by file name only, and this mod has many files with the same name in different folders.
- **SBBF garments that can still clip at the buttocks:** Half Plate Armour and the common Half Plate Armour +1, the Rogue's starting Leather Armour, Chain Shirt +1, Padded Armour +2, Simple Jerkin, Cerebral Citadel Armour and Dreamwalker Plate. Use BCB or Vanilla mode for them.
- **Scale Mail +1 (SBBF):** the trousers show slightly through the mail at the back of the thigh. Use Vanilla mode for it.
- **Underwear:** some underwear can partly clip through some clothing or armour, depending on the combination; put the combination on to check it.
- **Vanilla-mode note:** *Some garments from Sindae's BCB.pak may appear too large in Vanilla mode, resulting in partial nudity.* These use Sindae's revealing BCB designs.
- **Revealing BCB designs:** in BCB mode, some vanilla armours render Sindae's own revealing BCB look (e.g. a chest-cutout). That is the BCB art, by design.
- **Items outside the covered sets pass through unchanged** — that is by design. For example, *Mercenary Armor* is a vanilla item this mod does not cover, so it looks the same in all modes; the body still morphs, only that armor is out of scope.
- **Nightsong's Armor** renders nude on the player because it is Aylin's NPC armor (no proper player-body visual) — a base-game/source limitation, not a morph defect.
- **Moonshadow Armor (SBBF):** shows the leather body and pants correctly; its small decorative top layer is absent when BCB (BCBPak) is installed.
- **Draped/slinky dresses on BCB** conform only approximately (a conservative reverse-deform, to avoid flattening the flare).
- **Baked-body garments** (e.g. *Full Metal Dress* / CorsetSkirtArm) keep their original BCB version by design.
- **Shar Leggings + Oathbreaker Heels** is excluded (the morph does not apply).
- **Genital slot:** this mod never touches the Private Parts slot. If you run BCB and switch to Vanilla or SBBF, BCB's own genital mesh stays and will not match. Use BCB mode, or select Vulva B. See the known issues.
- **Multiplayer** support is limited/experimental. Change the body shape (MCM, hotkeys or console) on the host only.

**Full detail is in KNOWN_ISSUES_v1.4.7.md.**

## For mod authors

Clothing-mod authors can opt their items in to automatic refitting by shipping a small marker file, **ClothMorphPermission.json**, inside their pak (under `Mods/<TheirModFolder>/`). It records their permission, the credit line to show, and which bodies/items are in scope. No third-party assets are adapted without permission (posted or provided), and the author's credit line ships verbatim. Full spec in the mod's docs.

## Permissions

This mod is **FREE** and must always stay free; it is not for sale. Because it ships KAVT compatibility definitions under the KAVT author's published permission terms, **Donation Points must remain disabled**.

**No use in any mod that asks for money.** Permission is not granted to use this mod in any way — its code, its files or its assets, in whole or in part, including as the model for a rewrite made by hand or with AI tools — for any mod whose author solicits donations or compensation of any sort. This includes tip and donation links (for example Ko-fi, Patreon, PayPal or Buy Me a Coffee), paid or early access, paywalls, commissions and Nexus Donation Points.

## Credits

- **Sindae** — BCB and BCB Unique Tav Data (Nexus 2351), Sindae's Imported Outfits (Nexus 18009) — body and clothing assets, used with permission and credit. This mod's BCB support would not exist without Sindae's work. The bundled BCB-shaped Tiefling body and the BCB underwear meshes are Sindae's own meshes; since v1.4.3 this mod reshapes the body's tail opening and the tail holes of 11 Tiefling underwear meshes (vertex positions only). Shadowheart's default camp top and Halsin's and Minsc's camp clothes carry Sindae's BCB shape in their BCB meshes. The Sindae add-on's refits are Sindae's meshes reshaped by this mod. Sindae's Imported Outfits' terms exclude Donation Points on mods that use its assets.
- **FredKarrera** — SBBF (Nexus 4864) and the SBBF(L) Vanilla Outfits Patch (Nexus 5040). The bundled SBBF-shaped Tiefling body is FredKarrera's own mesh, and the SBBF meshes for the base-game underwear refits come from the Vanilla Outfits Patch. Since v1.4.3 this mod reshapes the body's tail opening (92 vertex positions) and the tail holes of 5 Tiefling underwear meshes; those changes are this mod's, not FredKarrera's. Used under the SBBF page's terms: "You are allowed to use the assets in this file without permission as long as you credit me."
- **Larian Studios** — the Vanilla-mode clone meshes are the game's own, read from `Models.pak` and unmodified. Since v1.4.4 the skin-matched bodies use the game's own elf, Shadowheart and elder-body skin materials; since v1.4.5 the Hide bodies use copies of the game's own skin materials with the tattoo layer switched off, and the Tiefling bodies for KAVT Tavs a copy of the game's Tiefling skin material that reads KAVT's tattoo sheet; and, as before, many SBBF and BCB garment meshes are the game's own meshes reshaped by this mod (since v1.4.4 also the SBBF meshes of Scale Mail and Armour of Agility).
- **Volitio / AtilioA** — Mod Configuration Menu (Nexus 9162).
- **Norbyte** — BG3 Script Extender.
- **Crosscrusade** — Scantily Clad Camp Outfits (Nexus 2617), for the SCO add-on. The SCO add-on v1.4.3 also bundles four of Sindae's BCBScantily Bard Dress meshes (Nexus 2351) with their vertex positions changed by this mod; credit: Sindae.
- **Kazstralities / Astralities / Kaz** — KAVT - Kazstra's Virtual Tav x Tattoo Makeup and Scar Extender (Nexus 16325), for the compatibility definitions. **No KAVT tattoo textures are bundled.**

Full statement in **CREDITS_AND_PERMISSIONS.md**.

## Source code

https://github.com/Shiney1965/BG3-Body-and-Clothing-Morph

## AI disclosure

This mod was made with the assistance of Claude (Fable 5, Opus 5.6 and prior variants) and GPT 5.6 Sol for coding, including modifying garment meshes to fit alternative body shapes, and documentation drafting.  No textures or artwork were generated by AI. The concept, scope, steering, design, and significant architecture choices are the human author's, as is all in-game debugging. (In other words — Claude is great, but it's still a helluva lot of work.)
