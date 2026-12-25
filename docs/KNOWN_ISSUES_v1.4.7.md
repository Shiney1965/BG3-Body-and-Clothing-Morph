# Known issues and out-of-scope notes — v1.4.7

Read this before reporting a bug. Several of the things people report most often are either working as
designed, or are limitations of the source item rather than of the morph.

---

## Race support — what v1.4.7 does and does not cover

### Supported

- **Human, elf, half-elf and drow females**, including the drow subraces.
- **Githyanki females**, including Lae'zel.
- **Standard-body Tiefling females.** Body switching between Vanilla, SBBF and BCB works, and the
  bodies ship inside the main pak, so BCBPak is not required for this. In v1.4.1 and v1.4.2 setting
  the body removed the character's tail; v1.4.3 restores it — see *New in v1.4.3* below. In v1.4.5 the tail was
  missing again on the Hide bodies and on the bodies for a Tiefling Tav whose body comes from KAVT; v1.4.7 restores it
  there — see *New in v1.4.7* below.
- **Base-game body armour on Tieflings**, which routes through the human female refit library.
- **Tiefling underwear** — 35 refit rows, new in v1.4.1.

### Not supported

- **Dwarf, halfling, gnome, dragonborn and half-orc females.** This mod has no body for them. A shape pick on one
  still changes her clothes to fits made for the human body; press Revert to undo it.
- **Strong-body Tieflings, including Karlach.** The mod recognises only the standard Tiefling female
  build — internally it matches body type 1, body shape 0, and returns nothing for anything else.
  Anything else is left alone, deliberately, rather than given a body that would not fit. This is the
  main remaining gap in Tiefling support.
- **The Tiefling Corset camp outfit is excluded.**

### Out of scope by design, on every race

**Footwear and headwear are never changed.** The body morph does not alter the feet or the head, so
nothing it does can affect boots or helmets. A few items are assigned to the head or foot slot but
render on the body; if one of those misbehaves, please report it by name so it can be excluded
explicitly.

---

## New in v1.4.7 — Sindae's re-cut outfits, Eve Body, BG3 Jiggle Physics, two fixes

### Sindae's re-cut outfits: what is covered

Sindae made many outfits by re-cutting base-game clothes, for example Ribcage Armour and Hide Pants. They come with
**BCBPak** and with **BCB Unique Tav Data**. The outfits below need the main file 1.4.7.0 **and** the Sindae add-on
1.4.7.0; for BCB mode the main file alone is enough.

- **BCB mode:** with BCBPak, 75 of these outfits show Sindae's own meshes. With BCB Unique Tav Data they already did,
  apart from the six named under the limits, and Juicy Thicc Deva Outfit now does too.
- **Vanilla and SBBF modes:** an outfit gets fits made from Sindae's own meshes only when every piece of it has one.
  That is so for 45 outfits on Vanilla and 49 on SBBF with BCBPak, and for 44 and 47 with BCB Unique Tav Data. A few
  pieces use a fit this mod already had.
- **The game's own clothes** are not part of this. They are handled as before in every mode, also when they use the
  same piece as one of Sindae's outfits.

**Fits on both Vanilla and SBBF, with either mod (42 outfits):** Alternate Isobel Outfit; Astarion Shirt and Skirt;
Astarion's Shirt Bottomless; Baldurian Princess Platemail; Bandit Armour; Bard Dress; Bard Ensemble; Blacksmith Apron;
Blouse and Panties; Blouse and Torn Skirt; Bra and Culottes; Coat and High Waisted Pants; Corset, Frilly Shirt, and
Leggings; Crop Top and Pants; Crop Top and Shorts; Crotchless Hide Pants; Daisy Playsuit; Deep V Shirt and Sarong;
Doublet and Panties; Fancy Robe and Accessories; Fancy Shirt and Leggings; Frilly Shirt and Leggings; Full Length
Plate Boots; Leather Bustier and Plate Boots; Long Shirt and Metal Leg Straps; Long Skirt and Battle Bra; Open Dress;
Plate Corset; Plate Set; Princess Platemail; Puffy Shirt with Corset and Medium Skirt; Puffy Shirt with Corset and
Pants; Rags and Hide Pants; Ribcage Armour and Hide Pants; Rich Dress; Rich Shirt Bottomless; Ruined Outfit; Shar Robe
and Cut Offs; Short Robe and Metal Leg Straps; Short Skirt and Short Corset; Topless Torn Skirt; Torn Clothing.

**Fits in some cases only.** Where no fit is listed, the outfit looks as in v1.4.5.

| Outfit | Fits with BCBPak | Fits with BCB Unique Tav Data |
|---|---|---|
| `ARM_Demon_A_KEL` (internal name) | SBBF | none |
| Bottomless Myrkul Cultist | SBBF | SBBF |
| Druid Body Armour | SBBF | SBBF |
| Leather Strap Body | SBBF | SBBF |
| Myrkul Cultist Outfit | SBBF | SBBF |
| Office Lady with Jacket | Vanilla, SBBF | none |
| Skimpy Druid Outfit | SBBF | SBBF |
| Skimpy Halsin Set | Vanilla | Vanilla |
| Strap Bra and Capris | Vanilla | Vanilla |

**No new fit on Vanilla and SBBF; these look as in v1.4.5 there:** Absolute Robe and Shorts; Bane Chest and Skirt;
Bhaal Robe; Blouse and Short Skirt; Coat and Panties; Corset and Capris (both items); Corset and Fluffy Skirt; Corset
and Skirt; Druid Guardian Armour; Druid Guardian Armour Pantsless; Elaborate Wavemother Dress; Jacket and Panties;
Juicy Thicc Deva Outfit; Mizora Body Transform; Myrkul Breastplate w/ Platform Heels; Open Jacket and Low Rise Velvet
Pants; Street Walker Outfit; Tattered Jacket with Culottes.

**Every piece already had a fit before v1.4.7:** Bhaal Rags; Devil Blacksmith; Form Fitting Top and Sarong; Gortash's
Sorcerer Outfit; Heavy Jacket and Sarong; Shadowheart's Cheer Uniform. They change only in BCB mode with BCBPak,
except Form Fitting Top and Sarong, which does not change.

### Sindae's re-cut outfits: limits

- **Tieflings** keep the earlier look where the new fit is not used for them: Ribcage Armour and Hide Pants (Vanilla
  and SBBF); Strap Bra and Capris (Vanilla); Alternate Isobel Outfit, Bottomless Myrkul Cultist, Leather Strap Body,
  Myrkul Cultist Outfit and, with BCBPak, `ARM_Demon_A_KEL` (SBBF).
- **Githyanki** use the same fits as humans, because they share the human clothing route. Some of these outfits
  therefore fit a Githyanki less well on Vanilla and SBBF, with skin showing through the cloth or less cover at the
  bust, for example Short Skirt and Short Corset, Alternate Isobel Outfit, and Ribcage Armour and Hide Pants.
- **Seen from the side,** these fits show more of the nipple than Sindae's own fit: Astarion Shirt and Skirt,
  Astarion's Shirt Bottomless, Blacksmith Apron and Rich Dress (Vanilla and SBBF); Alternate Isobel Outfit, Doublet
  and Panties, Fancy Shirt and Leggings, and Short Robe and Metal Leg Straps (Vanilla); Bottomless Myrkul Cultist,
  Leather Strap Body, Myrkul Cultist Outfit, and Ribcage Armour and Hide Pants (SBBF).
- **Panties of the Hide Pants** (Ribcage Armour and Hide Pants, Rags and Hide Pants): in BCB mode with BCBPak the
  whole outfit, panties included, comes from BCBPak itself, and this mod does not change it. On Vanilla and SBBF with
  BCBPak, the fitted panties use the game's own cloth material.
- **Juicy Thicc Deva Outfit** exists only in BCB Unique Tav Data. It brings its own body and has no Vanilla or SBBF
  fit. In BCB mode it shows Sindae's mesh, except when BCBPak loads below BCB Unique Tav Data; then it looks as in
  v1.4.5.
- **With BCB Unique Tav Data alone,** six outfits contain a base-game piece and look as in v1.4.5 in every mode:
  `ARM_Demon_A_KEL`, Corset and Fluffy Skirt, Druid Guardian Armour, Druid Guardian Armour Pantsless, Office Lady with
  Jacket, and Open Jacket and Low Rise Velvet Pants.
- **With both BCBPak and BCB Unique Tav Data** (you need only one of them), BCBPak below BCB Unique Tav Data is the
  recommended order. In the other order Office Lady with Jacket has no fit on Vanilla and SBBF, and Juicy Thicc Deva
  Outfit shows Sindae's mesh in BCB mode; the numbers are then 44 outfits on Vanilla and 48 on SBBF.
- **A later version of Sindae's mods:** the fits are made from the meshes Sindae's mods had when this release was
  made. If a later version changes a mesh but keeps its file name, Vanilla and SBBF modes keep showing the older cut.
  If it changes the file name or path, the outfit goes back to its earlier look.
- **An outfit you opted out** with `!cm_optout` stays opted out. Wear it and run `!cm_optout off` to get the new fit.

### Eve Body

**Eve Body** (Nexus 27679) and this mod are both body switchers, so use one of them per character. They can be
installed together, in any order relative to each other. The following is made for Eve Body 8.

- **Both on for one character:** when you pick a shape for a character who has Eve Body switched on, this mod is in
  control of the body and the clothes. A message says so, at the pick or when a save with such a
  character loads, once per character on your PC, in Mod Configuration Menu's notification window. If that window
  cannot be shown, the text goes to the Script Extender console instead, and can come again. It names the character and
  says how to use only one of the two mods.
- **Revert** in the same session as the pick brings Eve Body's body and clothes back at once. If you have loaded the
  save since the pick, Revert gives the character's normal body with the game's clothes, and Eve Body's look returns
  at the next load.
- **Eve Body's switch flipped while this mod is in control** is sorted out at the next load. Until then the
  character's body can fall back when the game rebuilds the character.
- **With KAVT or another Unique Tav body on the same character,** skin and tattoos can be wrong from a pick until the
  next load.
- **Skin:** a character on Eve Body's elf body or Shadowheart's Eve Body keeps her own skin on this mod's bodies.
- **Eve Body removed from a playthrough:** before you remove it, switch its toggle (Passives row of the hotbar) off for
  every character that uses it, and save. This mod no longer keeps Eve Body's clothing setting as a character's
  original, and corrects an older record when the save loads. A character with a record in this mod, but with no shape
  set, who still has Eve Body's setting gets the game's setting back at the load.
- **Eve Gith Body** (Nexus 27704) and **Eve Half-Orc Body** (Nexus 27758) are recognised in the same way. Half-Orc
  females are still not supported: a shape pick on one changes her clothes, but this mod has no body for her. Use
  Revert.

### Eve Body Global

Eve Body Global changes the game's own regular female bodies and their clothes, for NPCs too. On the **Vanilla** shape
this mod now shows its copies of the game's own clothes with it, as it does with BCBPak. This mod's SBBF and BCB
bodies and fits are the same with it.

- **What stays Eve-shaped on Vanilla:** 400 of the 877 human garments Eve Body Global changes, mostly boots, gloves
  and headwear, and 39 of its 40 Tiefling-only ones have no copy in this mod.
- **On SBBF and BCB,** garments this mod has no fit for are Eve-shaped too.

### BG3 Jiggle Physics

BG3 Jiggle Physics (Nexus 27854) and this mod can be installed side by side.

- This mod's bodies, and the clothes it has fitted meshes for, do not have the bones that BG3 Jiggle Physics moves, so
  they do not move with it. Clothes that use the game's own mesh files do have them: most clothes on the Vanilla
  shape, and pieces without a fit on SBBF and BCB. They can move over a body that does not. For a character in the
  game's shape that moves with BG3 Jiggle Physics, use **Revert**, not **Vanilla**.
- **Do not run its Patcher on this mod's paks.** The Patcher names its work files by file name only, and this mod has
  many files with the same name in different folders (one per body shape), so the body shapes can get mixed up.

### The two fixes of v1.4.7

- **The Tiefling tail.** In v1.4.5 a female Tiefling had no tail, and the patch of body where the tail attaches was
  missing, in two cases: on SBBF and BCB with the tattoo setting **Hide on SBBF/BCB**, and, for a female Tiefling Tav
  to whom KAVT gives its Tiefling body, on all three shapes (Vanilla, SBBF and BCB). v1.4.7 attaches the game's own
  female Tiefling tail to every Tiefling body of this mod. With KAVT this is the game's tail, not KAVT's; see *With a
  mod that gives Tieflings its own body and tail*, under *New in v1.4.3*.
- **A body mod turned off for a while.** In v1.4.5, loading a save while the body mod that gave a character her
  original body (for example KAVT) was turned off, and then saving, made the save forget that body. Since v1.4.7 the
  remembered original body stays in the save and is used again when the body mod is back. See *A body mod removed from
  a playthrough*, under *New in v1.4.4*, which also says what to do with a save that v1.4.5 already changed.

---

## New in v1.4.5 — Hide on every supported race, KAVT's skin and tattoo sheet, origin body shapes

### Hide on SBBF/BCB and Githyanki body markings

Since v1.4.5 the MCM setting **Hide on SBBF/BCB** works for every supported race. It turns off the body tattoo layer
of the SBBF and BCB bodies. The game draws a Githyanki's natural body markings the same way as tattoos, so on a
Githyanki (Lae'zel and Githyanki Tavs) **Hide also removes those markings**, together with any tattoo. **Match
Vanilla** shows both. The Vanilla shape is not affected by the setting.

- The MCM text of the setting carries this warning. The first time a Githyanki gets a Hide body, a notice appears in
  game in Mod Configuration Menu's notification window; it is shown once. If that window cannot be shown, the same
  text goes to the Script Extender console instead, at each save load. The Script Extender log also writes a warning
  line for each Githyanki on a Hide body, at each save load.
- Hide turns off the tattoo layer only. Art that a mod paints into the skin texture itself is part of the skin and is
  not hidden.

### KAVT's skin: which characters get it

With KAVT installed, the mod uses KAVT's skin only for a human, half-elf, elf or drow Tav to whom KAVT gives its body:
on **Match Vanilla** (SBBF and BCB) and on the **Vanilla** shape. **Hide on SBBF/BCB** never uses KAVT's skin. Every
other character gets the base-game skin on every shape.

- **What counts** is the body the mod remembers as the character's original (see *The remembered original body*,
  below): it must be one of KAVT's player bodies for that character. A Tav whose shape was first set while KAVT was
  **not** installed therefore gets the base-game skin and the game's tattoo sheet on Match Vanilla and Vanilla after
  you add KAVT, so with KAVT installed she can show a large full-body pattern on this mod's bodies (**Hide on
  SBBF/BCB** removes it on SBBF and BCB). **What to do**, to fix it on every shape: Revert that character, **save
  the game**, quit to desktop, start the game, load that save, then pick the shape again. (Picking again in the same game session is not enough: until the game restarts,
  the character still shows the game body Revert put back, and the mod would remember that body again.)
- The mod recognises KAVT's player bodies from a fixed list made from KAVT NVP 2.0. A KAVT version whose player
  bodies are not on that list is not recognised; its Tavs get the base-game skin bodies on Match Vanilla and Vanilla,
  and with that KAVT version they can show the same large full-body pattern.
- **Tiefling and Githyanki Tavs with KAVT** get the base-game skin of their race on every shape, as in v1.4.4. This
  mod has no bodies with KAVT's Tiefling or Githyanki skin. A female Tiefling Tav to whom KAVT gives its Tiefling
  body reads KAVT's tattoo sheet; see the next section.
- `!cm_status` has a `Tattoos :` line (what the tattoo setting selects for the character on SBBF and BCB) and a
  `Vanilla :` line (which skin the Vanilla shape gets, and, for a Tiefling, whether it reads KAVT's tattoo sheet).

### Body tattoos with KAVT: KAVT's tattoo sheet

KAVT's own bodies draw body tattoos from KAVT's own tattoo sheet, not from the game's. Since v1.4.5 this mod's bodies
do the same for these Tavs:

- **A human, half-elf, elf or drow Tav to whom KAVT gives its body:** her KAVT bodies on SBBF and BCB with **Match
  Vanilla**, and on the Vanilla shape. With standard KAVT and with KAVT NVP.
- **A female Tiefling Tav to whom KAVT gives its Tiefling body:** this mod's Tiefling bodies on the Vanilla shape, and
  on SBBF and BCB with **Match Vanilla**. Her skin stays the base-game Tiefling skin. For her, what counts is that KAVT
  is installed and its Tiefling body for her look loads, not the body remembered when her shape was first set, so
  this also applies when her shape was first set before KAVT was installed.

What this means:

- A Tav with no body tattoo shows none on these bodies. In earlier versions she could show a large full-body
  pattern on this mod's bodies.
- KAVT, KAZSTRA and TFW body tattoos show the same designs as on KAVT's own body (on SBBF and BCB they can sit
  slightly differently; see *Tattoos*, below).
- **Look change:** a body tattoo picked from a tattoo mod made for the game's tattoo sheet (for example Rogue Tattoo)
  shows KAVT's art at that slot on these bodies, as it does on KAVT's own body.
- **Hide on SBBF/BCB** is unchanged: the base-game skin with the tattoo layer off. Companions and Githyanki Tavs are
  not affected by this change.
- A human, half-elf, elf or drow Tav whose shape was first set while KAVT was not installed keeps the game's tattoo
  sheet, so with KAVT installed she can show the same large full-body pattern on this mod's bodies. **Hide on
  SBBF/BCB** removes it on SBBF and BCB; to fix it on every shape, see the previous section.

### Tiefling bodies from another mod

If another mod supplies the Tiefling body family in place of this mod's built-in Tiefling bodies, **Hide on SBBF/BCB**
cannot change those bodies; they are left as they are, and the Script Extender log says so once per save load. Those bodies do
not get KAVT's tattoo sheet either.

### A body-shape value the game does not use

The game gives every origin companion body shape 0 or 1. If a save holds another value for one of them (for example
2), the mod uses the shape the game gives that origin, as long as the save's body type is the origin's own: Astarion,
Lae'zel, Gale, Shadowheart, Wyll, Karlach, Jaheira, Minthara, Minsc, Halsin and Alfira. The Script Extender log notes
it once per character (`… body shape 2 in the save is not a value the game uses; ClothMorph uses 0, the shape the
game gives this origin …`), and `!cm_status` shows the stored value on its BodyShape line. The mod never writes the
body shape itself. Karlach's game shape is the strong body, which stays unsupported.

Any other character with such a value — a Tav, a hireling or a character from another mod — is left alone, as in
earlier versions: this mod's body picks do not apply to it.

---

## New in v1.4.4 — skin-matched bodies, the body-change record, SBBF garment fixes

### Skin-matched bodies: who gets them

Since v1.4.4 a character keeps its own skin on the SBBF, BCB and Vanilla bodies when its original game body is one of
these three: the **elf body** (High Elf, Wood Elf and Drow Tavs, and companions and NPCs on that body, such as
Minthara), **Shadowheart's own body**, or the game's **elder female body** (Jaheira and other characters on it). The
character's game body decides it, not the race. Everyone else gets the same bodies as before.

- **Tattoos:** with **Match Vanilla** these characters get the plain skin-matched body. Since v1.4.5 **Hide on
  SBBF/BCB** applies to them too: their own skin with the tattoo layer off. This mod's KAVT tattoo-variant bodies do
  not apply to them.
- **With KAVT or another body replacer:** what counts is the body the character had when its shape was first set in
  that save. A Tav whose body was another replacer's player body at that point keeps the human-skinned bodies, as in
  v1.4.3 (since v1.4.7 this does not apply to Eve Body's elf body: see *Eve Body*, under *New in v1.4.7*). An elf Tav whose body was KAVT's player body gets KAVT's skin on Match Vanilla, since v1.4.5 also on the
  Vanilla shape, and since v1.4.5 her own elf game skin on Hide (see *KAVT's skin: which characters get it*, under *New in v1.4.5*). A character first set
  without KAVT keeps its skin-matched body when you later play with KAVT, and Revert puts the game's own body back,
  also over KAVT's. Shadowheart is not on KAVT's player bodies, so with KAVT she gets her own-skin body.
- `!cm_status` has a `Skin :` line that says which bodies the character's picks use.

### Loading another save in the same game session

A body change is made on the game's shared character model and lasts until the game is restarted. Since v1.4.4 the
mod records each change in a file, `ClothMorphRuntime_basewrites.json`, in
`%LOCALAPPDATA%\Larian Studios\Baldur's Gate 3\Script Extender\`, and puts the original body back when another save
loads, or a new game starts, in the same game session. It does that only when:

- the body shown is still the one this mod applied (if another mod changed it afterwards, nothing is touched), and
- the mod list is the same as when the change was made.

Otherwise it leaves the body as it is and forgets the record, and the change lasts until the game is restarted. So:
**if you change the mod list without restarting the game, restart before playing another save.** If the Script
Extender log says the mod "could not save the base-body ledger file", the same applies: restart the game before
loading another save.

Saves in which the character has a stored shape (SBBF, BCB or Vanilla, not Revert) are not affected either way: the
mod applies that save's own shape when it loads.

**Clothes are not put back.** The above covers the body only. If you pick a shape and then, in the same game session,
load a save in which the character has no shape from this mod (for example one made before the pick), she can show her
own body in clothes fitted for the picked shape. Revert then says that this mod has not changed the character, and if
Eve Body is switched on for her in that save, its body does not appear. **After a pick, restart the game before you
load a save made before it.** If it has already happened, restart the game and load that save again. If you picked a
shape in that state and saved, restart the game, load that save and press Revert.

### Characters that share a body model

A body pick is stored on the character's body model (the game's CharacterVisual), which the game can share between
characters — for example two player characters of the same race and subrace, or a hireling from another mod built on
a player model. Characters that share one show the shape picked last. To keep them apart, give each its own
appearance (for example a different race or subrace).

### The remembered original body

The first time you pick a shape for a character in a save, the mod remembers the body the character had then, and
Revert puts that body back. If that body is not loaded (its body mod is turned off or was removed), the mod keeps it
in the save but does not use it; see *A body mod removed from a playthrough*. Revert forgets the remembered body
once it has put a body back, and the next pick remembers the body shown at that time. The console command `!cm_resetorig` (optionally with
a character GUID) forgets it without changing the body.

**Which character the console commands act on.** In the client console, `!cm_resetorig` and `!cm_revert` with no
argument (or with `selected`) act on the character you control. In the server console they act on the host's
character. Both print the character they acted on (the `Character :` line); if that is not the one you meant, run the
command again with that character's GUID.

Revert puts the remembered body back even when another mod changed the body after this mod did; the log says so.

**If the remembered original is wrong** — another mod had swapped the character's body when the shape was first picked
(the log warns about a KAVT player body that the character does not normally have), or Revert shows the wrong
body: run `!cm_revert` (or `!cm_resetorig`) on that character, wait until its clothes are back on, **save the
game**, quit to desktop, start the game, load
that save, then pick the shape again. In the same game session the mod would otherwise take the same original again
from its record, and without the save the forgetting is lost.

**Saves that picked up a carried-over body under v1.4.3** have one of this mod's bodies remembered as the original.
The log warns about it at each load. Quit to desktop, start the game and load that save; if the character's shape is
not set (for example after Revert), pick the shape once. Then **save the game**. The mod then remembers the
character's own body, and the warning stops.

### A body mod removed from a playthrough

If you pick a shape while a body mod is installed — for example KAVT, BCB Unique Tav Data or another mod that
replaces player bodies — the remembered original is that mod's body. If that mod is then removed from the
playthrough, or only turned off, that body is not loaded. The mod checks this at each save load:

- The remembered original **stays in the save**. While it is not loaded the mod does not use it and never puts it
  back.
- Meanwhile the mod uses the body the game gives the character now: Revert puts that body back, and a character on
  the elf body gets her own skin. If the game's body cannot be read at that moment (the character still shows one of
  this mod's bodies), Revert uses this mod's vanilla-shaped body for her race.
- The Script Extender log says so at each save load, and `!cm_status` shows the remembered original as
  `(not loaded; kept; using <body>)`.
- When the body mod is loaded again, the mod uses the remembered body again: the character gets that mod's skin and
  tattoo sheet on this mod's bodies as before, and Revert puts back that mod's body. No steps are needed.
- A record of body changes kept for other saves whose original is not loaded is dropped, and nothing is touched.

**If the body mod is gone for good,** the log line appears at each load of that save. To stop it, Revert the
character once (or run `!cm_resetorig` on it), pick the shape again and save the game: the mod then remembers the
body the game gives the character now.

**Revert or `!cm_resetorig` while the body mod is turned off** forgets that mod's body for the character, like any
Revert. A shape picked after that, while the body mod is still off, remembers the game's body. With the body mod
back on, the character then counts as one whose shape was first set without it: a human, half-elf, elf or drow Tav
keeps the base-game skin and the game's tattoo sheet (she can show the large full-body pattern), and Revert puts back
the game's body. To avoid this, turn the body mod back on before you pick the shape again; a shape picked with the
body mod on remembers that mod's body.

**Saves that were loaded and saved with v1.4.5 while the body mod was turned off.** v1.4.5 forgot the body mod's body
in that case and remembered the game's body instead, so such a save is in the state described in the previous
paragraph. v1.4.7 does not change it. To get the body mod's body back as the character's original, turn the body mod
on and follow *If the remembered original is wrong*, under *The remembered original body*, above: `!cm_revert` (or
`!cm_resetorig`) on that character, wait until its clothes are back on, **save the game**, quit to desktop, start
the game, load that save, then pick the shape again.

### SBBF garments that can still clip at the buttocks

v1.4.4 fixes Scale Mail, Armour of Agility, Half Plate Armour +2 and Reaper's Embrace at the buttocks in SBBF shape.
These SBBF garments are **not changed** and can still clip there: the back of the skirt or lower hem lies partly inside
the SBBF buttocks, so the trousers or the body under it can show through from behind.

- Half Plate Armour, and the common Half Plate Armour +1 (the end-game Half Plate Armour +1, which looks like Armour
  of Agility, is fixed)
- The Rogue's starting Leather Armour
- Chain Shirt +1 (and the other chain shirts that use its mesh)
- Padded Armour +2
- Simple Jerkin
- Cerebral Citadel Armour
- Dreamwalker Plate

The same garments sit clear, or much clearer, on the BCB and Vanilla bodies. In SBBF shape, Half Plate Armour, the
common Half Plate Armour +1 and the Rogue's Leather Armour carry no cloth data, which their BCB versions have.
**Workaround: use BCB or Vanilla mode for these items.**

### Scale Mail +1 in SBBF shape

Scale Mail +1 is unchanged in v1.4.4, v1.4.5 and v1.4.7. In SBBF shape the trousers show slightly through the mail at the back of the
thigh. **Workaround: use Vanilla mode for this item.**

### Distance meshes of the re-lifted SBBF garments

From a distance the game draws lower-detail meshes. On Half Plate Armour +2, Reaper's Embrace and the Paladin oath
armours (hips), those are not refitted, so the trousers or the body can show through the back of the skirt when seen
from a distance. The two lowest-detail meshes of Scale Mail +2 are also as in v1.4.3. Close up, all of them use the
fixed meshes.

### Multiplayer: change the body shape on the host only

In co-op, change the body shape only on the host — in MCM, with the hotkeys and with console commands. A pick made by
a guest (in MCM, with a hotkey, or with a console command that names no character) can be applied to the host's
character instead of the guest's.

---

## New in v1.4.3 — the Tiefling tail, BCB bust fixes, the Revert button

v1.4.3 restores the tail of Tiefling females, which v1.4.1 and v1.4.2 removed in all three body shapes. The limits
that come with this release are below.

### Tiefling underwear at the tail hole

v1.4.3 reshapes the tail opening of the SBBF and BCB Tiefling bodies, and refits 16 Tiefling underwear meshes round
the tail hole to match (11 BCB, 5 SBBF). Even so, in **BCB** shape some of them still show a little skin at the tail
hole, or the cloth stands off the skin there. The BCB meshes concerned (internal names):

- `TIF_F_CLT_Tieflings_Underwear_A` (the default Tiefling underwear)
- `TIF_F_CLT_Githyanki_Underwear_A`
- `TIF_F_CLT_Humans_Underwear_A`
- `TIF_F_CLT_Humans_Underwear_C`
- `HUM_F_CLT_Dwarves_Underwear_A`
- `TIF_F_CLT_Halflings_Underwear_A`

Two BCB files were **not** refitted and are still fitted to the old opening: `TIF_F_CLT_Succubus_Underwear_A` and
`TIF_F_CLT_Elves_Underwear_A`.

### With a mod that gives Tieflings its own body and tail

Some mods give Tieflings their own body model and their own tail — for example **KAVT NVP** (its pak is
`unique_tav.pak` — not to be confused with Sindae's **BCB Unique Tav Data**, which is a different mod and is
discussed further down this page). While one of this mod's three shapes is set, the character has this mod's body,
and the tail shown is **the game's own female Tiefling tail**, not that mod's tail. Since v1.4.7 this holds for
every Tiefling body of this mod, the Hide bodies and the bodies that read KAVT's tattoo sheet included.

To go back to that mod's body and tail, use the MCM **Revert** button or `!cm_revert`.

### Shadowheart's default camp top has a wider front opening in BCB shape

Since v1.4.3 the **BCB** mesh of Shadowheart's default camp top has the shape of Sindae's own BCB mesh of
that garment. That stops breast skin showing through the cloth, and it also opens the front wider than
before. The wider opening is part of Sindae's shape for the BCB body, not a fitting error. Only this
garment's BCB mesh was changed.

### BCB bust fixes change the look of some garments

The bust fixes of v1.4.3 move cloth off the BCB breast. On some garments that is visible: **Bloodguzzler Garb**'s
cups are larger and rounder, and at the furthest camera zoom a patch of the blue top can show through the chest
wrap; the **Drow Outfit**'s panels sit off the skin and look more angular; the **Angelic Scion Outfit**'s cups are
larger, with flat facets on their lower half. The same meshes serve **Cloth Armour** and **Enraging Heart Garb**
(Bloodguzzler Garb's meshes) and **Minthara's At-Ease Clothes** and the **Cut-Throat Leather Ensemble** (the Drow
Outfit's mesh).

### Five BCB garments where bust skin can still show

In these BCB meshes skin can show in front of the cloth at the bust. They are **not fixed** in v1.4.3, v1.4.4, v1.4.5 or v1.4.7:

| Garment | Mesh (BCB) |
|---|---|
| Barbarian Clothes | `HUM_F_ARM_Barbarian_A_Body` |
| Bonespike Garb (also Barbarian Armour) | `HUM_F_ARM_BarbarianMagical_B_Body` |
| Karlach's starting armour (an item with no English name) | `HUM_F_ARM_Barbarian_Karlach_A_Body` |
| Cloth of Authority | `HUM_F_ARM_Gortash_Body_Jacket` |
| Unwanted Masterwork Scalemail | `HUM_F_ARM_Devils_Blacksmith_Body` (on its distance mesh only) |

More skin can show on the distance (lower-detail) mesh of each than close up. These BCB meshes are unchanged from
v1.4.2. No workaround is offered.

### Robes of the New Moon, Angelic Scion Outfit and Dreamwalker Plate with BCB Unique Tav Data

Sindae's **BCB Unique Tav Data** changes these three Larian items:

- **Robes of the New Moon:** it replaces the item's robe with its own BCB-fit robe, which has a BCB torso built in.
  No route in this release covers that robe, so the item keeps Sindae's BCB shape in **every** mode, including
  Vanilla, and the main file's BCB fix for this robe is not drawn.
- **Angelic Scion Outfit and Dreamwalker Plate:** it redefines the Larian visual of each with Sindae's own mesh
  (Dreamwalker Plate: another design). Without BCBPak, the main file's Vanilla rows for such items are off, so in
  **Vanilla** mode these two items are expected to draw Sindae's mesh and change design when you switch to SBBF or
  BCB. In BCB mode the Angelic Scion Outfit draws this mod's mesh.

Planned for a later version. Without BCB Unique Tav Data these items use this mod's routes as before.

---

## Githyanki females wear human-shaped clothing

**Githyanki females share the human female clothing route.** That is how the game and this mod route
them, and it is not a defect in any individual garment. When the body is set to **Vanilla**, several
garments are drawn using the human-shaped mesh on the Githyanki body, which can show slight clipping —
most often skin or a tattoo at the abdomen.

This shows on several base-game underwear items in Vanilla mode (the plain Underwear in its white, red
and orange variants, Lae'zel's Underwear, Wyll's Underwear, Minsc's Underwear and the Netherese Briefs).
In **SBBF** and **BCB** modes the underwear rows fit correctly. Everything in this group is clean on
human-family females.

Some of Sindae's re-cut outfits also fit Githyanki less well; see *Sindae's re-cut outfits: limits*, under *New in
v1.4.7*.

A Githyanki-specific clothing route is tracked as future work. **Workaround: use SBBF or BCB mode.**

---

## `Underwear_Helper` renders nude

The base-game item whose visual is `Underwear_Helper` renders nude. It does so **even in Vanilla mode,
where this mod defines no row for it at all**, so the cause is at the item level rather than in the
morph. It is deliberately excluded from the new underwear refits. No further investigation is
scheduled; please do not report it as a refit failure.

---

## The fourteen underwear refits for BCBPak and Eve Body Global

With **BCBPak** installed, the main file (since v1.4.1) adds 14 extra underwear refits that replace BCBPak's versions
of base-game underwear with the game's own meshes in **Vanilla** mode. They carry no new geometry — they point at
Larian's own unmodified meshes. Since v1.4.7 they are also added with **Eve Body Global**.

Without either mod these rows never register: the Script Extender log reads
`RegisterExternalRefits(BuiltinHumanUnderwear): added=28` rather than `added=42`.

**`!cm_bcbpak on|off` cannot toggle these 14 rows.** The check for them runs once when the session
loads, and the toggle re-runs only the clothing passes, never the external registration. Restart the
session instead.

---

## With BCBPak installed, base-game garments BCBPak redefines are corrected in Vanilla mode only

**If you use BCBPak:** BCBPak replaces many of the game's own garments in place. This mod corrects
those garments in **Vanilla** mode, and has done since the clean-vanilla clones landed — this is not
new in v1.4.1. In **SBBF** mode it does not: **42** of the base-game garments BCBPak redefines have a
Vanilla correction but no SBBF one, so on an SBBF body they are drawn with BCBPak's BCB-shaped art. A
further **42** have no correction in any mode (18 base-game — mostly Githyanki — and 24 of BCBPak's own,
mostly footwear; since v1.4.7 two of these 24 are fitted as part of the outfits listed under *New in
v1.4.7*). **Six** render as nothing at all, because BCBPak points them at a file that is not in the pak:
the two Leather Armour sleeve pieces (in all three modes) and the two Shadowheart Chain Shirt sleeve
pieces, the Flaming Fist leather sleeves and Orin's jewellery (in SBBF and BCB modes). In **BCB** mode
everything in this group is correct.

This section is about the game's own garments. Sindae's outfits that are built on them are under *Sindae's re-cut
outfits*, in *New in v1.4.7*.

**Workaround: use BCB mode with BCBPak.** Closing the SBBF gap is planned.

---

## Working as designed — please don't report these

### Items that don't change shape at all

**If an item is not in one of the covered sets, it passes through unchanged. That is by design.** The
body still morphs; only that garment is out of scope.

**Mercenary Armor (Light Armor)** is the usual example. It does not morph, and that is **expected, not
a defect** — it is a base-game item this mod does not cover. It may be added in a future pass.

### Garments with a body baked into the mesh

Some garments have the body modelled into the garment mesh itself. Those keep their original BCB look
on the BCB body by design.

### Umberlee Set (BCB Unique Tav Data) brings its own body

**Umberlee Set** from Sindae's **BCB Unique Tav Data** brings its own body; it is not affected by body
mode. While the set is worn it draws a body of its own in place of the character's body, and that body
has clearly larger hips and buttocks than the ordinary BCB body. Choosing Vanilla, SBBF or BCB does not
change it. This is Sindae's design for that outfit, not a fitting error, and it ends when the set is
taken off.

The C-string that belongs to the set also exists as a separate item, **Umberlee's C String Panties**.
It is excluded as well: it has no refit and keeps Sindae's own shape in Vanilla, SBBF and BCB mode.

### Bimbo-fit outfits of Sindae's Imported Outfits are not refitted

The Bimbo-fit outfits of Sindae's **Imported Outfits** have no route. They keep their own shape on every
body. What the Sindae add-on does refit of Sindae's Imported Outfits since v1.4.3 is under *Sindae add-on:
what it covers, and what it does not*, below.

---

## Source-item limitations — not morph defects

### Nightsong's Armor renders nude on the player

**This is a limitation of the base item, not of the morph.** Nightsong's Armor is Aylin's NPC armor and
has no proper player-body visual, so it renders nude when a player character wears it. The problem is
at the item-definition level, above anything this mod does. **Won't fix**; it would require replacing
the source item.

### Monk Robe (SCO)

**Known exclusion.** Neither SCO template for it spawns, so the item appears to be unobtainable, and it
is unsupported. To be revisited in a future version.

---

## Real, open issues

### Some underwear can clip through some clothing or armour

Some underwear can partly clip through some clothing or armour. Whether it does depends on the combination of
underwear and garment, so put the combination on to check it.

### A body change can still carry over into another save in some cases

Since v1.4.4 the mod puts the original body back when another save loads in the same game session. It leaves the body
alone when another mod changed it after this mod (that mod's body then stays), when the mod list changed without a
game restart, or when its record file cannot be saved. In the last two cases this mod's body can still show in the
other save until the game is restarted. Fitted clothes can carry over too, without any of these conditions.
Details and what to do: *Loading another save in the same game session*, under *New in v1.4.4* above.

### Per-save opt-outs can carry over into another save until the game is restarted

Opt-outs set with `!cm_optout` are stored in the save, and the mod reads them again at every save load. But the change
an opt-out makes to the item lasts for the whole game session, and loading another save does not undo it. So, in one
game session, an item opted out in one save can stay opted out in another save, and an opt-out stored in the second
save may not take effect on an item the session has already handled.

**What to do:** restart the game between saves that use different opt-outs, or, after loading, equip the item and run
`!cm_optout` (to opt it out) or `!cm_optout off` (to opt it back in) again.

### Leather Armour has no sleeves when BCBPak is installed

The sleeve piece of the common Leather Armour is deliberately left unrefitted, and BCBPak points it at
a file that is not in the pak, so the sleeves render as nothing. The companion sleeve visual
(`HUM_F_ARM_Leather_A_2_Sleeves`) has the same fault, and both are invisible in **all three modes** for
a BCBPak user.

This is a **known trade-off, not a new fault**, and it is closed as a documented limitation. Refitting
that piece was removed because it caused a worse problem on the multi-piece Moonshadow outfit, where
the unrefitted sleeve clone visibly mismatched the refitted body and pants. Users without BCBPak are
unaffected.

### An NPC appearance mod can override the morph

If another mod pins a garment directly into a character's appearance definition, that mod and this one
are both writing the same thing, and whichever loads later wins. The symptom is one specific NPC whose
outfit or body refuses to change while everyone else works normally.

This is a load-order conflict between two mods, not a fault in either. If one character misbehaves and
the rest are fine, look for another mod that alters that character's appearance.

### Some Sindae BCB garments look too large in Vanilla mode

> **Some garments from Sindae's BCB.pak may appear too large in Vanilla mode, resulting in partial
> nudity.**

This is Sindae's revealing BCB art showing through at the smaller vanilla proportions, not a fit
failure. Affects a handful of camp-clothing tops.

### Faceted / angular bust on the BCB body (SCO garments)

Some SCO garments show a faceted, low-polygon-looking bust on the **BCB** body — most visibly Scalemail
Armor. The garment's baked-in body is low-poly and flat-shaded at that spot. It is **pre-existing in
the source art**, not introduced by this mod. The cause is not yet known.

### Some SCO garments clip because they were never successfully refitted

A set of SCO garments — including **Surgeon's Attire (the base and Alt variants, not Type C or Type D),
Orin's outfit, and the Butler outfit**, about 16 in total — could not be converted. They ship **SCO's
original mesh in every mode**, so they fit the vanilla body and clip on SBBF and BCB.

No offset or tightening pass can fix a mesh that was never deformed; these need a different conversion
route, which is planned. **If a specific SCO garment clips badly on SBBF or BCB, it is probably one of
these.**

### SCO coverage — what the add-on does not do

*Note added in v1.4.3:* the SCO add-on of this release (and of v1.4.4, v1.4.5 and v1.4.7) is v1.4.3 (first published on 2026-11-16). It changes
some of the entries below: with BCBScantily loaded below Scantily Camp Outfit, the Bard Dress (both items) and both
Nurse Dress items follow the body setting, and the Mizora Dress whose mesh is `Mizora_Dress_Alt` shows Scantily Camp
Outfit's original shape in SBBF. Its own changelog, `CHANGELOG_SCO_addon_v1.4.3.md` (in the SCO add-on zip and in
the AIO), has the detail.

Three different counts appear in this document and they measure different things: the ~**16** above are
garments that ship SCO's original mesh in every mode; the **seven** below are in-scope body garments
with no refit at all; a full count finds **25** in-scope source visuals with no refit (12 deliberate
exclusions plus 13 unmapped BCBScantily component meshes). None of the three contradicts the others.

- **Seven in-scope SCO body garments get no refit in any mode**: Robe of Authority (base and Alt),
  Bonespike Armor, Drow Leather Armor Alt, Black Bikini Leather Armor Alt, Necromancer Attire and
  Necromancer Bikini. They are excluded as non-enclosing geometry.
- **Four SBBF routes render SCO's original proportions**: Bhaalist Armor (human and Aasimar), Mizora
  Dress Type C and Viconia Robe.
- **Butler Suit renders the wrong colour in SBBF.** It is not fixed.
- **Bard Dress is not corrected by this add-on in Vanilla or SBBF** (except with BCBScantily loaded below
  Scantily Camp Outfit — see the note above).
- **If you run BCBScantily**, it changes what **16** SCO items point at. **Six** of those then land on
  meshes this add-on does not refit — Bard Dress, Bard Dress Alt, Nightsong Armour (two items) and the
  two Nurse Dress items — so with BCBScantily active those six are effectively uncovered. Three more
  land only partly on refit meshes (Desiree Robe Alt, Druid Robe Alt, Helldusk Armor Alt) and one, Soul
  Vest Alt, is aliased onto a different visual and so never reaches its refit. *(Changed by the SCO add-on v1.4.3: it now detects BCBScantily's load position, and with BCBScantily loaded
  below Scantily Camp Outfit the Bard Dress (both items) and both Nurse Dress items follow the body setting;
  Nightsong Armour (two items) is still uncovered.)*

### Oathbreaker routes supplied by BCBScantily do not switch correctly

Oathbreaker routes supplied by BCBScantily still do not switch correctly among Vanilla, SBBF and BCB.
That work is unfinished and is not included in this release. (This is separate from the new Oathbreaker
routes in the SCO add-on, which do work — see the changelog.)

### 27 Sindae BCB garments are excluded entirely

They cannot currently be converted. The full list is in **EXCLUDED_27.md**.

### Sindae add-on — five unfixed items

Five items clip or mismatch and are **not fixed in this release**: the Wedding Body Suit, the Satin Thong,
the Serious Business Lady outfit and the Sexy Catsuit (groin/genital clipping in Vanilla and/or SBBF), and
the Jeweled Dancer Alt (colour mismatch between BCB and the other modes).

### Sindae add-on: what it covers, and what it does not

The Sindae add-on registers up to three sources, each only when its mod is in the load order: the original 154
garments (always registered; they take effect where BCBPak or BCB Unique Tav Data supplies the garment), **Sindae's Imported Outfits** (new in v1.4.3) and **21 pieces of BCB Unique
Tav Data** (new in v1.4.3). Since v1.4.7 it also has fits for whole outfits that Sindae re-cut from base-game clothes; see
*Sindae's re-cut outfits: what is covered*, under *New in v1.4.7*.

**Sindae's Imported Outfits** (Nexus 18009; the refits were built from its 2026-10-10 version). 21 items are routed,
through 17 of its visuals:

| Item(s) | Modes with a refit |
|---|---|
| Dark Kiss Dress and Accessories, Dark Kiss Dress Only, Dark Kiss Panties | Vanilla, SBBF |
| Super Skimpy Maid, Super Skimpy Maid Shiny, Super Skimpy Maid Underwear | Vanilla, SBBF |
| BCB Virgin Killer Sweater and Boots, BCB Virgin Killer Sweater | Vanilla, SBBF |
| BCB Guardian Angel Underwear, BCB Soulreaper Bodysuit, BCB Banquet Dress, BCB - Svelte Dress, BCB - Cowgirl Swimsuit, BCB - Amorous Dress | Vanilla, SBBF |
| BCB Traveling Maiden, BCB Traveling Maiden Robe Only, Traveling Maiden - Default Body, Traveling Maiden Robe Only - Default Body (the loincloth piece) | Vanilla, SBBF |
| Recluse - Default Body | SBBF, BCB |
| Artist Dress - Default Body, Artist Undies | SBBF, BCB |

In the modes not listed the item draws Sindae's own mesh, which was made for that body. In Vanilla mode BCB Guardian
Angel Underwear and BCB - Amorous Dress cover slightly less of the nipple than Sindae's own fit. Recluse - Default
Body in BCB mode: the neckline dips to nipple height between the breasts. All other items of Sindae's Imported
Outfits have no route and keep Sindae's own shape in every mode. **Bimbo-fit outfits are excluded**; they keep their
own shape on every body.

**The original 154 garments — routes that still lose nipple cover.** Of the 308 published routes, 37 gave less
nipple cover than Sindae's own fit. v1.4.3 reworks 16 of those 37 (see the changelog). Look changes of the reworked
meshes: Gothic Dress Bottomless has narrower panels in Vanilla and SBBF and, in Vanilla, an inside-out lining patch
under each arm; the front hem of Super Skimpy Crop Top and Skirt and of Transparent Tank Top sits above the back hem
in Vanilla. The other 21 keep their v1.4.2 meshes. Among them, in Vanilla mode: Gtihyanki Raider Armour and Pantless
Gtihyanki Raider Armour (Sindae's spelling), Strap Top and Miniskirt, Club Dress Short, Mizora Dress with Sleeves,
Recluse Dress, Recluse Dress Alt, Dawn Recluse, Dawn Recluse Alt, Bikini Top and Skirt, Bikini, Tank Top Bottomless
and Tank Top and Skirt; in SBBF mode: Boss Business Lady.

**21 pieces of BCB Unique Tav Data.** BCB Unique Tav Data gives some of Larian's garments its own ids. 21 of those
pieces now follow the body mode, using the main file's fits of the same Larian garment; BCB mode keeps Sindae's own
mesh. Only pieces whose design matches Larian's were routed. Where an outfit has one of the new fits of v1.4.7, that fit is
used instead.

| Piece (internal mesh name) | Items that wear it |
|---|---|
| `HUM_F_ARM_BarbarianMagical_B_Chest` | Strap Bra and Capris — **Vanilla only** (see below) |
| `HUM_F_ARM_Bard_BodyBot` | Bandit Armour, Bard Ensemble, Corset and Skirt, Shadowheart's Cheer Uniform |
| `HUM_F_ARM_Bhaal_Rags_Body` | Bhaal Rags, Rags and Hide Pants |
| `HUM_F_ARM_Devils_Blacksmith_Body`, `..._Pants` | Devil Blacksmith |
| `HUM_F_ARM_Elven_Umberlee_Chainshirt_Body` | Elven Chain and Boots |
| `HUM_F_ARM_Gortash_Body_Jacket` | Gortash's Sorcerer Outfit, Heavy Jacket and Sarong |
| `HUM_F_ARM_Jaheira_Pants` | Coat and High Waisted Pants |
| `HUM_F_ARM_Jaheira_Skirt` | Long Skirt and Battle Bra |
| `HUM_F_ARM_Monk_A_Pants` | Alternate Isobel Outfit |
| `HUM_F_ARM_PlateMail_A_0_Skirt` | Plate Set |
| `HUM_F_ARM_PlateMail_A_1_Body` | Princess Platemail |
| `HUM_F_ARM_Robe_Shar_Body_B` | Shar Robe and Cut Offs |
| `HUM_F_ARM_Robe_Umberlee_A_Shoulderpads_A` | Elaborate Wavemother Dress (the main file has no SBBF fit of it; SBBF mode uses its Vanilla fit) |
| `HUM_F_CLT_Camp_Citizen_Shirt_B` | Form Fitting Top and Sarong |
| `HUM_F_CLT_Camp_Halsin_Body` | Skimpy Halsin Set |
| `HUM_F_CLT_Camp_Minsc_Body` | Crop Top and Pants, Crop Top and Shorts |
| `HUM_F_CLT_Camp_Shar_Body` | Shadowheart's Cheer Uniform |
| `HUM_F_CLT_Doublet_Rich_C_Skirt_A_1` | Blouse and Short Skirt |
| `HUM_F_CLT_Refugees_Corset_A` | Short Skirt and Short Corset |
| `HUM_F_CLT_Refugees_Corset_B` | Puffy Shirt with Corset and Medium Skirt, Puffy Shirt with Corset and Pants |

- **Strap Bra and Capris keeps Sindae's own shape in SBBF mode.** On Vanilla the whole outfit is fitted since v1.4.7.
- **Mixed outfits.** Some outfits without a new fit in v1.4.7 wear one of these pieces together with a piece that
  keeps Sindae's BCB shape in every mode: Corset and Skirt, Blouse and Short Skirt, Elaborate Wavemother Dress, and
  Elven Chain and Boots (Vanilla and SBBF), and Skimpy Halsin Set (SBBF). In Vanilla and SBBF mode the two pieces are
  then fitted to different bodies.

### Sindae add-on with BCB Unique Tav Data instead of BCBPak — the coverage boundary

New in v1.4.2: the Sindae add-on no longer requires BCBPak and also works with Sindae's **BCB Unique
Tav Data** (an optional file on the Nexus 2351 page). The add-on's garment list was built from BCBPak,
so with BCB Unique Tav Data alone:

- **141 of the 154** garments are present in BCB Unique Tav Data and are routed to their refits.
- **13 of the 154 exist only in BCBPak**, so without BCBPak there is nothing for them to refit. By
  internal visual name: `HUM_F_ARM_ElfPally_BCB_KEL`, `HUM_F_ARM_ElfPallyArmourOnly_BCB_KEL`,
  `HUM_F_ARM_ElfPallyBodysuitOnly_BCB_KEL`, `HUM_F_ARM_ElfPallyCleavage_BCB_KEL`,
  `HUM_F_ARM_ElfPally_ArmsLegs_BCB_KEL`, `HUM_F_CLT_KeeperDressOnly_BCB_KEL2`,
  `HUM_F_CLT_KeeperDressOnly_Trans_BCB_KEL`, `HUM_F_ARM_RingmailA0_Body_Revealing_BCB_KEL`,
  `HUM_F_ARM_RobeA2Body_BCB_KEL`, `HUM_F_CLT_TinyBikini_BCB_KEL`, `HUM_F_CLT_ScantilyGithThong_BCB_KEL`,
  `HUM_F_ARM_GithyankiAccessoryA_BCB_KEL` (one of two visuals with that name; the other is present) and
  `DRYAD_F_Body`.
- **143 of BCB Unique Tav Data's 355 visuals have no fit** in this add-on (v1.4.2: 214; v1.4.3: 193; v1.4.7 fits 50
  more, as part of the outfits listed under *New in v1.4.7*). Some of them are bodies and tails rather than garments.
  They keep their BCB shape in every mode.
- **With none of BCBPak, BCB Unique Tav Data and Sindae's Imported Outfits installed, the add-on does nothing** — there are no
  Sindae garments for it to refit. It is harmless to leave enabled.
- **Sindae's Texture Pack (Nexus 9716) is also required.** 37 of the 147 materials the add-on's garments
  use come from that pak.

**If you already play with BCBPak, do not remove it from an existing playthrough because of this
change.** 18 BCBPak items do not exist in BCB Unique Tav Data and would vanish from your save. The
Sindae add-on no longer needs BCBPak; whether you can drop BCBPak from an existing save is a question
for Sindae's mod.

### Genitals can look wrong in Vanilla and SBBF mode when BCB is installed

The body and the genitals are two different slots. This mod changes the **body**, and deliberately
never touches the **Private Parts** slot.

BCB replaces the game's own genital options with its own meshes, shaped to fit the BCB body. So if you
run BCB and switch to Vanilla or SBBF, you get this mod's body next to BCB's genital part, and the two
were made for differently shaped bodies. The result is a hard-edged panel at the join, which looks flat
and lacks the surrounding skin detail. BCB also puts that part on the elf skin material, which has no
subsurface-scattering profile, and that is why it reads flat rather than merely misaligned.

In **BCB mode** both halves match and it looks correct, which is the quickest way to confirm you are
seeing this and not something else.

**Not a texture fault.** This mod ships no textures at all and never writes a material; its bodies use
base-game body materials or copies of them: the human body material that BCB's own body uses and, since v1.4.4, for
characters on the elf body, Shadowheart's body or the elder body, the game's own skin material of that body. Since
v1.4.5 the Hide on SBBF/BCB bodies use copies of those game materials with only the tattoo layer switched off. With
KAVT, its KAVT bodies use copies of KAVT's own body material, and its Tiefling bodies for a KAVT Tiefling Tav a copy
of the game's Tiefling material that reads KAVT's tattoo sheet.

**Workarounds:** use BCB mode, or select **Vulva B**, which is the one option BCB does not replace.
Mapping the genital slot alongside the body is on the list for a future version.

---

## Tattoos

### The tattoo display fix

v1.3 added the **SBBF/BCB body tattoos** setting in MCM, with **Match Vanilla** (the default) and
**Hide on SBBF/BCB**. You can switch between them while playing. v1.4.1, v1.4.2 and v1.4.3 did not change
any tattoo behaviour. v1.4.4 gave characters on the elf body, Shadowheart's body or the elder body the plain
skin-matched body in every case, so **Hide on SBBF/BCB** did not apply to them.

**Since v1.4.5:**

- **Match Vanilla** (default): the body shows your body tattoos. With KAVT installed, a human, half-elf, elf or drow
  Tav to whom KAVT gives its body shows KAVT's skin on SBBF and BCB; everyone else shows the base-game skin. (Her
  Vanilla shape shows KAVT's skin whatever the setting.) Since v1.4.5 her bodies, and those of a female Tiefling Tav
  to whom KAVT gives its Tiefling body, read KAVT's tattoo sheet — see *Body tattoos with KAVT: KAVT's tattoo sheet*,
  under *New in v1.4.5*.
- **Hide on SBBF/BCB:** the body shows the character's own base-game skin with the body tattoo layer turned off, on
  every supported race; KAVT's body skin is not used. On a Githyanki it also removes her natural body markings. See
  *New in v1.4.5*, above.
- The Vanilla shape is not affected by the setting. Your tattoo selection is kept: switch back to Match Vanilla to
  see it again.
- Without KAVT, the human-body Hide body had no material in earlier versions; v1.4.5 includes it.

Body tattoos can still be distorted or misplaced on the SBBF and BCB bodies in a way no policy fixes,
because those bodies' texture coordinates diverge from the vanilla body's and the tattoo art is
authored against vanilla. If tattoo fidelity matters more to you than body shape, use Vanilla mode.

---

## Platform limitations

- **Body coverage:** human, elf, half-elf and drow females; Githyanki females; and standard-body
  Tiefling females. Strong-body Tieflings, including Karlach, are not supported.
- **Draped and slinky dresses on BCB conform only approximately.**
- **Shar Leggings and Oathbreaker Heels are excluded.**
- **Multiplayer is limited and experimental.** Change the body shape (MCM, hotkeys or console) on the host only.
- **Moonshadow Armor (SBBF):** its small decorative top layer is absent when BCBPak is installed.
- **Script Extender v29 or newer is required.**
- **Mod Configuration Menu 1.40.1 or newer is required** (1.40.1 is the declared dependency).
