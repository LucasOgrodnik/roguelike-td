# Tower Defense Roguelike — Style Guide & Asset Reference

> This document is the single source of truth for the visual identity of the game.
> Pass it to any AI or artist to generate assets that fit the theme.

---

## 1. Game Overview

**Genre**: Tower Defense Roguelike  
**Engine**: Godot 4.6  
**Viewport**: 960×540 (16:9)  
**Language**: French UI  
**Tone**: Dark Fantasy — oppressive, atmospheric, gothic. Beauty through decay.  
**Visual References**: Dark and Darker, Darkest Dungeon, The Binding of Isaac, Mewgenics, Coop TD

---

## 2. Visual Identity

### Overall Aesthetic
**Dark Fantasy Illustrated** — hand-drawn sprites with a rich, immersive gothic atmosphere.

The game lives in the intersection of:
- Gothic illustrated art (Darkest Dungeon) — heavy ink outlines, painterly shadows, grotesque silhouettes
- Loose hand-drawn grotesque (The Binding of Isaac / Mewgenics) — visible linework, raw energy, ugly-cute
- Dark atmospheric dungeon (Dark and Darker) — oppressive lighting, stone and rust, dread
- Tactical clarity (Coop TD) — readable sprites at small sizes, distinct silhouettes per unit type

The result is a game that feels **cursed and beautiful at the same time** — illustrated by someone who has seen too much.

### Style Summary
- **Line art**: thick, inky, slightly irregular. Not clean vector — human-drawn.
- **Shadows**: painterly, flat or minimal gradients. Heavy contrast.
- **Textures**: stone has cracks, armor is dented, skin has sores. Never pristine.
- **Proportions**: slightly exaggerated — big heads, hunched postures, oversized weapons.
- **Color**: dark and desaturated base, rare warm light accents (torchlight). No neon.
- **Perspective**: top-down, slight oblique tilt (~20–30°). Consistent across all sprites.
- **Light source**: upper-left, warm amber (torch). Every sprite uses the same light direction.

### Mood & Feel
- Oppressive darkness broken only by torch glow and magical light
- A sense of creeping dread — enemies are threats, not obstacles
- UI feels like an ancient tome or a war room in a dying fortress
- Every element looks worn, weathered, or corrupted
- Strategic depth hidden under a coat of grime and atmosphere

### Lore (Light)
The player defends the last standing fortress at the edge of a cursed land.
Waves of corrupted creatures pour from a festering rift in the darkness.
Towers are not built — they are **summoned**, carved from stone, or bound by blood magic.
Gems are **cursed relics** found in the ruins — they empower towers but at unknown cost.

---

## 3. Color Palette

The palette is built around **near-blacks, deep browns, and muted warms** — with rare pops of color used for magical and dangerous elements only.

### Core Background & Structure

| Name | Hex | RGB | Usage |
|------|-----|-----|-------|
| Void Black | `#0A0A0C` | (10, 10, 12) | Deepest background, shadows |
| Dungeon Dark | `#111115` | (17, 17, 21) | Main background |
| Stone Dark | `#1A1A1F` | (26, 26, 31) | Panel backgrounds |
| Stone Mid | `#252530` | (37, 37, 48) | Button normals, card backgrounds |
| Stone Light | `#35353F` | (53, 53, 63) | Button hover, raised surfaces |
| Parchment Dark | `#2A2018` | (42, 32, 24) | Sidebar, info panels |
| Parchment Mid | `#3D2F1E` | (61, 47, 30) | Panel borders, frame inner |
| Rust Brown | `#5C3A1E` | (92, 58, 30) | Decorative borders, metal frames |
| Aged Gold | `#C8922A` | (200, 146, 42) | Primary accent — borders, key labels |
| Pale Gold | `#E8C97A` | (232, 201, 122) | Title text, important UI labels |
| Torch Orange | `#D4621A` | (212, 98, 26) | Warm glow, fire effects, danger |
| Ember | `#8B3A0F` | (139, 58, 15) | Secondary warm accent, burn |
| Blood Red | `#8B1A1A` | (139, 26, 26) | Damage indicators, critical state |
| Bone White | `#D4C9A8` | (212, 201, 168) | Primary text on dark backgrounds |
| Ash Gray | `#8A8070` | (138, 128, 112) | Secondary text, disabled elements |
| Shadow Gray | `#4A4540` | (74, 69, 64) | Inactive icons, empty sockets |

### Magical Accent Colors
Used sparingly — only for magical effects, gem highlights, and special states.

| Name | Hex | Usage |
|------|-----|-------|
| Cursed Purple | `#6B2FA0` | Amethyst gem, slow effect, curse indicators |
| Witch Green | `#2A7A3B` | Emerald gem, poison, range indicators |
| Pale Arcane | `#7AB0D4` | Zircon gem, chain effect, arcane glow |
| Sickly Yellow | `#C8B420` | Topaz gem, crit, old gold |
| Ice Blue | `#4A90C8` | Sapphire gem, cold effects |
| Teal Rot | `#1A8A78` | Tourmaline, decay, bounce effect |

### Difficulty Colors (desaturated — no neon)

| Difficulty | Hex | RGB |
|------------|-----|-----|
| Easy | `#2E7A42` | (46, 122, 66) — muted dungeon green |
| Medium | `#A06820` | (160, 104, 32) — tarnished bronze |
| Hard | `#7A1F1F` | (122, 31, 31) — dried blood |

### Feedback Colors

| State | Hex | Usage |
|-------|-----|-------|
| Valid placement | `#2E6B3A` + 50% alpha | Green phantom tint |
| Invalid placement | `#7A1A1A` + 50% alpha | Blood tint |
| Can afford | `#C8922A` | Gold label (normal state) |
| Cannot afford | `#6B3A2A` | Dimmed rust (greyed out) |
| Victory | `#C8B420` | Pale gold — sober, earned |
| Defeat | `#8B1A1A` | Dark blood red |
| HP Healthy | `#2E7A42` | Dungeon green |
| HP Critical | `#8B1A1A` | Blood red |

### Gem Colors (9 Types) — Desaturated Dark Fantasy Versions

| Gem | Fantasy Name | Hex | Effect |
|-----|-------------|-----|--------|
| Ruby | Blood Shard | `#B83030` | Bonus damage |
| Sapphire | Frost Eye | `#2A5FA0` | Faster fire rate |
| Emerald | Plague Stone | `#287842` | Extended range |
| Topaz | Cursed Amber | `#B88A18` | Critical hit chance |
| Amethyst | Void Crystal | `#6B2FA0` | Slow on hit |
| Tourmaline | Rot Gem | `#1A7A6A` | Bouncing projectiles |
| Citrine | Marrow Stone | `#C07018` | Extra shots |
| Onyx | Brimstone | `#8B2A0A` | Burn damage over time |
| Zircon | Wraith Glass | `#4A88B8` | Chain lightning |

---

## 4. Typography

### Font Direction
The font should feel **engraved, ancient, or hand-lettered** — not clean and modern.
- Preferred: serif or slab-serif with weight, OR a pixel font with gothic proportions
- If using Godot defaults: bold weight with letter-spacing for titles
- No rounded sans-serif. No tech/futuristic fonts.

### Font Hierarchy

| Level | Size | Color | Style | Usage |
|-------|------|-------|-------|-------|
| Game Title | 48px | `#E8C97A` (Pale Gold) | ALL CAPS, bold | Main title screen |
| Subtitle / Tagline | 14px | `#8A8070` (Ash Gray) | spaced caps | "ROGUELIKE", subtitles |
| Panel Header | 14px | `#C8922A` (Aged Gold) | ALL CAPS | Sidebar and panel titles |
| Body / Buttons | 13px | `#D4C9A8` (Bone White) | normal | Most UI text |
| CTA Button | 20px | `#E8C97A` | bold caps | Primary action ("JOUER") |
| Secondary Info | 10px | `#8A8070` | normal | Stats, hints, flavor text |
| Lore / Flavor | 10px | `#8A8070` | italic | Item descriptions, lore blurbs |

### Style Rules
- Titles: ALL CAPS, tracked out (letter-spacing)
- Body: mixed case, readable above all
- Lore text: italic, slightly dimmed — feels like a read excerpt from a book
- No drop shadows on body text — use contrast instead
- Subtle text shadow allowed on titles (dark brown, 1px offset)

---

## 5. Sprites & Illustrated Art

### Style Direction
All sprites use a **hand-drawn illustrated dark fantasy** style — not pixel art.
Think: Darkest Dungeon character sheets, Binding of Isaac monster designs, Coop TD unit clarity.

Key properties:
- **Line art**: thick inky outlines (2–4px equivalent), slightly imperfect, hand-drawn feel
- **Shading**: flat or painterly, strong contrast. Upper-left light source.
- **Texture**: visible in materials — cracked stone, rusted iron, rotting flesh
- **Proportions**: slightly caricatured. Big readable silhouettes.
- **Background**: always transparent (PNG with alpha)
- **Perspective**: top-down oblique (~25° tilt). Consistent across all sprites.
- **No glow baked in** — atmospheric effects are applied in-engine

### Asset Specifications

| Asset Type | Canvas Size | In-Game Size | Format | Notes |
|-----------|-------------|-------------|--------|-------|
| Towers | 256×256px | 32×32 (scaled) | PNG, RGBA | One per tile, transparent bg |
| Enemies | 256×256px | 48×48 (scaled) | PNG, RGBA | Readable silhouette required |
| Projectile | 64×64px | 8–16px (scaled) | PNG, RGBA | Simple, fast-reading shape |
| Tileset | 512×512px source | 256×256 (8×8 grid) | PNG, RGBA | Ground + path tiles |
| Portals | 256×256px per frame | 32×32 per frame | PNG, RGBA | Spritesheet, animated |
| Gem Icons | 64×64px | 16×16 (scaled) | PNG, RGBA | Used in socket slots |
| UI Borders/Frames | Variable | Variable | PNG, RGBA | Ornate, tileable |

> Generated at source size, scaled down in Godot. This preserves line quality.

### Illustrated Style Rules

1. **Thick outline first** — the silhouette must be instantly readable, even at small sizes.
2. **Dark, desaturated base** — start dark, add warmth only where torchlight hits.
3. **Limited color zones** — each sprite has 1–2 main material colors + accent. Not a rainbow.
4. **Imperfect geometry** — stone is cracked, metal is dented, organic forms are asymmetric.
5. **Visible hatching or texture in shadows** — no pure flat fill in dark areas.
6. **No clean highlights** — highlights are warm amber where torchlight hits, cold gray elsewhere.
7. **Grotesque details** — sores, corrosion, tears, rot. Not gore — wrongness.
8. **No background behind sprites** — pure transparent PNG. Light and shadow are painted on.
9. **Consistent light source** — upper-left warm torch. All sprites must match.
10. **Silhouette test** — fill the sprite black. Can you identify what it is? If not, redesign.

### Tower Visual Language
Towers are **dark structures born from the fortress itself** — stone, bone, cursed metal.
Each tower has a distinct silhouette readable even when scaled to 32×32.

| Tower | Fantasy Name | Visual Direction |
|-------|-------------|-----------------|
| BaseTower | Ballista / Bone Cannon | Carved stone base, bone or iron barrel, angular |
| SlowTower | Frost Monolith | Tall thin obelisk, cracked crystal at top, ice rune |
| AoeTower | Cursed Idol / Catapult | Squat and wide, grimacing carved face or catapult arm |
| TrapTower | Bone Snare / Spike Trap | Ground-level, rusty spikes or ribcage teeth, flat |
| BuffTower | Censer / Dark Altar | Ornate plinth, faint smoke or magical aura at top |

### Enemy Visual Language
Enemies are **corrupted, mutated, or undead creatures** — not clean fantasy monsters.

| Enemy | Fantasy Direction | Visual Cues |
|-------|-----------------|-------------|
| BaseEnemy | Plagued Shambler | Hunched, asymmetric, torn clothing, sores |
| RunnerEnemy | Feral Wretch | Low to ground, limbs too long, wild energy |
| TankEnemy | Bloated Hulk | Massive, armored with scavenged plates, slow |
| BossEnemy | Rift Aberration | Unique silhouette, partially translucent, imposing |

All enemies: generated at 256×256, scaled to 48×48 in-engine. Silhouette must be readable at a glance.

### Tile Visual Language
The tileset is 512×512 source (8×8 grid of 64×64 tiles), scaled to 256×256 (32×32 tiles) in-game.

- **Ground tiles**: Cold stone floors, cracked flagstones, compacted dirt. Colors: `#1A1A1F` to `#252530` range with painted texture.
- **Path tiles**: Slightly lighter, worn stone. Cracked edges. Subtle bloodstains or slime allowed.
- **Decoration tiles**: Bones, rubble, moss patches, iron grates — flavor only, non-blocking.
- **Color range**: Near-blacks, dark grays, desaturated brown. No greens or blues in tiles.
- **Mood**: A dungeon floor seen from above. Cold. Damp. Old.

---

## 6. UI Components

### UI Philosophy
The UI should feel like a **war room in a cursed fortress**.
- Panels are made of **aged wood, stone, or parchment**
- Borders are **rusted iron, carved stone, or bone inlay**
- Every frame looks like it was made to last — heavy, ornate, serious
- Inspired by: Darkest Dungeon's roster panels, Dark and Darker's inventory UI

### Buttons

```
Normal state:
  Background:   #252530  (Stone Mid)
  Border:       #5C3A1E  (Rust Brown), 2px
  Text:         #D4C9A8  (Bone White)

Hover state:
  Background:   #35353F  (Stone Light)
  Border:       #C8922A  (Aged Gold), 2px
  Text:         #E8C97A  (Pale Gold)

Pressed state:
  Background:   #1A1A1F  (Stone Dark)
  Border:       #8B3A0F  (Ember), 2px
  Text:         #D4C9A8

Corner radius: 2px (nearly square — gothic, not rounded)
Padding:       12px horizontal, 6px vertical
```

### Panels & Sidebars

```
Main info panels:
  Background:   #1A1A1F  (Stone Dark)
  Border:       #5C3A1E  (Rust Brown), 2–3px
  Inner glow:   none — flat

Sidebar (gem/relic panel):
  Background:   #2A2018  (Parchment Dark) at 95% opacity
  Left border:  #5C3A1E  (Rust Brown), 3px
  Header bar:   #3D2F1E  (Parchment Mid)
  Width:         200px
  Padding:       10px

Overlay panels (rewards, game over):
  Background:   #0A0A0C  at 85% opacity
  Inner panel:  #1A1A1F  with Rust Brown border
```

### Decorative Accents
- Horizontal ruled lines between sections: `#5C3A1E` (Rust Brown), 1px
- Corner ornaments on main panels (crosshatch or rivets, hand-drawn)
- Subtle **noise texture overlay** on all dark backgrounds (2–5% opacity)
- Vertical torchlight gradient on left/right screen edges: `#D4621A` → transparent, 5% opacity

### Tower Range Circle
```
Fill:    rgba(200, 146, 42, 0.06)   — faint gold
Outline: rgba(200, 146, 42, 0.35), 1px dashed
```

### Placement Preview Tint
```
Valid:   rgba(46, 107, 58, 0.50)    — dungeon green
Invalid: rgba(122, 31, 31, 0.50)    — blood red
```

---

## 7. Visual Effects & Feedback

### Gem Drop Highlight
- Golden arc drawn around towers when hovering with gem
- Color: `#C8922A` (Aged Gold) at 70% opacity
- Width: 2px

### Projectile Variants
| Type | Color | Hex | Visual |
|------|-------|-----|--------|
| Normal | Aged bone | `#C8B890` | Small, fast |
| Chain bolt | Wraith glow | `#4A88B8` | Crackles |
| Bounced | Rot pulse | `#1A7A6A` | Trailing |
| Burn | Ember spit | `#C07018` | Sparks |

### Burn Effect
- Modulate to `#C07018` (ember orange), 15ms flash
- Followed by faint `#8B2A0A` for 100ms — cooling embers

### Enemy Health Bars
```
Size:       14×2px drawn above sprite
Background: #1A1A1F
Healthy:    #2E7A42  (dungeon green)
Critical:   #8B1A1A  (blood red)
Style:      flat rectangle, no border — minimal
```

### Gem Icons (In-Engine Unicode Symbols)
| Gem | Symbol | Color |
|-----|--------|-------|
| Ruby (Blood Shard) | ♦ | `#B83030` |
| Sapphire (Frost Eye) | ◈ | `#2A5FA0` |
| Emerald (Plague Stone) | ◆ | `#287842` |
| Topaz (Cursed Amber) | ★ | `#B88A18` |
| Amethyst (Void Crystal) | ✦ | `#6B2FA0` |
| Tourmaline (Rot Gem) | ↺ | `#1A7A6A` |
| Citrine (Marrow Stone) | ⁕ | `#C07018` |
| Onyx (Brimstone) | ✺ | `#8B2A0A` |
| Zircon (Wraith Glass) | ⚡ | `#4A88B8` |

Drawn as small filled circles with a near-black outer ring.

---

## 8. Animation Principles

- **Heavy easing** — UI panels feel like they have weight. Slow in, snap out.
- **Flicker on spawn** — enemies and towers briefly flicker at birth (2–3 frames)
- **Screen shake** — brief and subtle on boss arrival or fortress hit
- **No bouncy easing** — no spring physics, no overshoots. Everything is heavy.
- **Hover feedback** — instant border brighten, no delay
- **Transitions** — fade through black between screens (0.3s each way)
- **Drag preview** — large gem symbol follows cursor, dim and slightly transparent

---

## 9. Gem System — Visual Design Reference

Gems are **cursed relics** — fragments of shattered magic items found in the ruins.
They empower towers but their origins are unknown. Flavor text should hint at dark lore.

### Tiers
| Tier | Relic Name | Visual State | Display |
|------|-----------|-------------|---------|
| 1 | Cracked | Dull, chipped | I |
| 2 | Bound | Wrapped in iron filigree | II |
| 3 | Awakened | Faint inner glow, ornate | III |

Two identical gems fuse together with a brief dark flash effect.

### Socket Buttons
- Size: 48×48px
- Empty: Stone socket with "○" in `#4A4540` (Shadow Gray)
- Filled: Gem symbol in gem color, tier numeral below in Ash Gray

### Reward Cards (Relic Selection)
- Size: 240×120px
- Background: `#252530` (Stone Mid)
- Border: `#5C3A1E` (Rust Brown), 2px
- Hover: Border upgrades to `#C8922A` (Aged Gold), background to `#35353F`
- Selected: Green tint `#2E7A42` at 30%
- Gem name: Pale Gold, bold
- Description: Bone White, 10px, italic flavor included

---

## 10. Asset Generation Prompts (ComfyUI / AI Reference)

All prompts target a **hand-drawn dark fantasy illustrated** style.
Style anchors: Darkest Dungeon, The Binding of Isaac, Mewgenics, Coop TD.

### Universal Style Tags (add to every prompt)
```
dark fantasy illustrated game sprite, hand-drawn ink outline, painterly shadows,
gothic atmosphere, top-down oblique view, desaturated dark palette, transparent background,
upper-left torchlight, thick black line art, grotesque detail, no background,
isolated on white, game asset, Darkest Dungeon style
```

### Universal Negative Tags (add to every prompt)
```
pixel art, pixelated, 3D render, photorealistic, smooth gradient, modern clean,
neon colors, bright cheerful, watermark, text, multiple characters, background scene,
symmetric pristine, anime style, cartoon cute, flat vector, ui icons
```

---

### For Tower Sprites (256×256, transparent bg)
> "dark fantasy tower game sprite, top-down oblique view, [TOWER TYPE], hand-drawn illustration, thick ink outline, cracked stone and rusted iron, painted shadows upper-left torch, gothic architecture, dark desaturated palette, dungeon aesthetic, isolated on transparent background, Darkest Dungeon style, grotesque detail"

**Variants by tower:**
- BaseTower: `bone cannon tower, carved stone base, iron barrel wrapped in bone, angular silhouette`
- SlowTower: `frost monolith tower, tall thin cracked obelisk, ice crystal at top, rune-carved stone`
- AoeTower: `cursed idol tower, squat wide stone idol, grimacing carved face, catapult arm, threatening`
- TrapTower: `bone snare trap, ground-level rusty iron spikes, ribcage teeth emerging from stone floor`
- BuffTower: `dark altar censer, ornate stone plinth, faint smoke wisps rising, magical sigils carved`

---

### For Enemy Sprites (256×256, transparent bg)
> "dark fantasy creature sprite, top-down oblique view, [ENEMY TYPE], hand-drawn illustration, thick ink outline, corrupted mutated monster, hunched grotesque silhouette, painterly dark shadows, muted dark colors, dungeon setting, transparent background, Darkest Dungeon meets Binding of Isaac style"

**Variants by enemy:**
- BaseEnemy: `plagued shambler, hunched asymmetric figure, torn decayed clothing, open sores, slow threat`
- RunnerEnemy: `feral wretch, low to ground, limbs too long, wild frenzied energy, lean predatory`
- TankEnemy: `bloated hulk, massive armored figure, scavenged plate armor, heavily built, imposing`
- BossEnemy: `rift aberration, unique otherworldly silhouette, partially translucent void form, imposing large`

---

### For Tilesets (512×512, 8×8 grid of 64×64 tiles)
> "dark fantasy dungeon tileset, 512x512 sheet, 8x8 grid of 64x64 tiles, top-down view, hand-drawn illustration, cracked stone floor tiles and worn path tiles, near-black desaturated palette, painted texture and hatching, no bright colors, cold damp ancient dungeon floor, Darkest Dungeon style"

---

### For UI Frames & Panels
> "dark fantasy gothic UI frame, [PANEL TYPE], hand-drawn illustration style, aged wood and stone texture, rusted iron border with rivets, ornate carved bone details, dark browns and near-blacks, worn weathered aesthetic, transparent background, Darkest Dungeon inventory UI style"

---

### For Gem Icons (64×64, transparent bg)
> "dark fantasy gem icon, hand-drawn illustration, [GEM TYPE], [HEX COLOR], precious cursed stone, cracked or corrupted appearance, faint inner glow, thick dark outline, isolated transparent background, 64x64, painterly, Darkest Dungeon relic style"

---

### For Background / Atmosphere
> "dark fantasy dungeon background, top-down fortress interior, 960x540, stone walls with torch sconces, warm amber torch glow, deep cold shadows, atmospheric haze, muted stone palette, hand-painted illustration style, oppressive gothic atmosphere, Darkest Dungeon environment art"

---

## 11. Lore Reference (Flavor Only)

The following is used for item descriptions, tooltips, and UI copy. Keep it brief, ominous, evocative.

**Setting**: The last fortress at the edge of the Withered Marches. A rift has opened.  
**Player role**: The last Warden — neither hero nor monster. A function.  
**Enemies**: Corrupted rift-spawn. Once human, now wrong.  
**Towers**: Ancient war-engines re-awakened. Each has a cost.  
**Gems (Relics)**: Shards of old power. Found in the rubble. Trust none of them.  
**Waves**: Called "Vagues" — they are tides of ruin, not armies.

**Tone for text**: Terse. Fatalistic. No exclamation marks. No heroism.
- Bad: "Incredible critical hit power! Your enemies will fall!"  
- Good: "Something in it wants blood. Point it outward."

---

## 12. What to Avoid

- Any color that reads as "bright", "cheerful", or "clean"
- Neon or saturated colors outside the magical gem accents
- Rounded corners (more than 2px) — gothic = angular
- Modern flat design aesthetics (no Material Design, no iOS feel)
- Pixel art or pixelated rendering
- Symmetric, pristine sprites — imperfection is the aesthetic
- Blue-tinted dark backgrounds (use warm dark browns/blacks instead)
- Light gray UI — everything should be darker than expected
- Cartoonish proportions on enemies (they should feel threatening)
- Happy or whimsical design choices of any kind
- Smooth clean gradients — texture and hatching instead
- Anime or manga influence in character design

---

*Last updated: 2026-04-15*
