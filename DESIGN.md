# Design system

StoryPalace is neo-brutalist: flat colour, thick ink outlines, hard offset shadows, heavy type, and controls that behave like physical objects. The loudness is in the structure; each colour has one job. All tokens and components live in `scripts/ui.gd`; screens use them and nothing ad hoc.

## Colour

| Token | Light | Dark | Used for |
|---|---|---|---|
| `TEXT` | `#14121C` | `#F6F3FF` | primary text |
| `MUTED` / `SUBTLE` | `#4A4658` / `#696479` | `#BDB6D2` / `#9A92B3` | secondary text / captions, disabled |
| `BG` | `#E3DEFF` | `#17132A` | app background |
| `SURFACE` / `SUNKEN` | `#FFFFFF` / `#C9C1F5` | `#241E3D` / `#0E0B1B` | panels, inputs / the pinboard around a room |
| `BORDER` | `#14121C` | `#F6F3FF` | every outline and rule |
| `SHADOW` | `#14121C` | `#6357E8` | every hard shadow |
| `ACCENT` | `#4F46E5` | `#5F54EE` | the path, number tags, checked controls; text on it is white |
| `ACCENT_TINT` | `#DDD9FF` | `#3A3170` | the selected row |
| `ACTION` | `#FFD22E` | `#FFD22E` | the one primary action, hover on quiet buttons, the start triangle |
| `SKY` / `MINT` / `PINK` | `#8FD3FF` / `#7FE3B0` / `#FF9BC8` | slightly deeper | panel headers: rooms and help / the room itself / memories and the run card |
| `CORAL` | `#FF9A8B` | `#FF8D7D` | missed, delete |
| `FOCUS` | `#4F46E5` | `#FFD22E` | keyboard focus ring |

`ON_FILL` (`#14121C`) is the text colour on every bright fill, in both themes. Markers and the path are drawn on room art, which is light in both themes, so their ink stays dark too.

State never relies on colour alone: a remembered memory gets a check badge and the words "Got it", a missed one is crossed out and labelled "Missed".

## Light and dark

The app follows the system until the user picks. The sun/moon switch in the toolbar flips it; the ⋮ menu offers Light, Dark and Match system. Every token needs a value in both `UI.LIGHT` and `UI.DARK` and a line in `UI.set_dark`.

## Type

One family, Inter, from 400 to 900. Emoji fall back to the system colour emoji font.

| Style | Size / weight | Used for |
|---|---|---|
| Hero | 36 / 900 | the line on the home screen |
| Display | 28 / 900 | memory title on the run card, results, picker titles |
| H2 | 17 / 800 | toolbar titles, card names |
| H3 | 14 / 700 | rows |
| Body / Muted | 15 / 400, 13 / 500 | text / secondary text |
| Caps | 11 / 800 | group headers in lists |

## Space and shape

- Spacing uses a 4-pt grid: `S1` 4, `S2` 8, `S3` 12, `S4` 16, `S6` 24, `S8` 32.
- Every outline is 2 px (`LINE`) and every corner 4 px (`RADIUS`). Map markers are the only round thing.
- Shadows are solid offset copies, never blurred: 4 px under panels, cards and popups (`UI.hard`), 3 px under buttons (`UI.Lift`). Leave that much room on the right and bottom inside scroll areas, or they get cut off.

## Components

- **Buttons:** primary (yellow), default (surface), both with a shadow; flat and icon buttons are quiet until hovered, then fill yellow with an outline; `HeadButton` is the icon button for coloured headers; confirm dialogs use coral because they all delete something, and focus starts on Cancel.
- **`UI.Lift`:** add it as a child of any button to make it physical. It draws the shadow and moves the whole button, content included, without disturbing the layout.
- **Panel** (`UI.panel`): outlined surface, 42 px coloured header, hard shadow.
- **Segmented control** (`UI.segments`), **theme switch** (`UI.ThemeSwitch`), **check boxes and radio items**, **badge**, **number tag**, **keycaps** (`UI.keys`), **toast** with optional Undo, **progress bar** under the run toolbar.
- **Menus** (`UI.open_menu`) open under their button, or at the pointer on right-click.
- **Map markers** (`scripts/course.gd`): white disc, accent ring, ink outline and shadow, square number tag; a yellow triangle starts the path, a yellow outer ring finishes it.

## Layout

- **Home:** toolbar, the hero line, help, then a grid of 288 px palace cards.
- **Editor:** toolbar, Rooms (240 px), room canvas (flexible), Memories (27%, 320–400 px), status bar.
- **Run and test:** toolbar with the progress bar, room canvas, card panel (30%, 340–440 px).
- **Responsive:** under 1200 px the Rooms panel folds to thumbnails (104 px); under 1100 px Run, Test and the Palaces breadcrumb drop their labels. Minimum window is 1024 × 680.

## Motion

Motion answers an action; nothing loops on its own (the app sleeps when idle).

- Buttons and cards lift 2 px on hover, push flat onto their shadow when pressed, and spring back.
- Cards, popups, toasts and run cards slam in from 28 px below with a small overshoot (240 ms), cards 50 ms apart.
- Answers and results are stamped: they land at 125% and settle. Results sit on a sticker tilted 1.5°.
- Changing the theme pulls the old one off like a sheet of paper, with a yellow edge (450 ms).
- New markers pop in; while the course runs, the map eases toward the memory and the next leg draws itself.
- **Off switch:** ⋮ → Animations. Until the user chooses, the app follows the system's reduced-motion setting (`UI.still()`).
- Inside containers, animate `offset_transform_*`, never `position`.

## 3D

Rooms are unlit and flat-coloured with the same palette as the 2D art. Each memory stands on a post with an accent-and-white flag and shows its picture inside an ink-outlined accent ring. The path is an accent ribbon on the floor.
