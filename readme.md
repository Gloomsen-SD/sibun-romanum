<img width="65" height="66" alt="Screenshot 2026-12-26 183301" src="https://github.com/user-attachments/assets/233c3ade-b885-42e2-9f72-31e0962c014e" />

# Sibun Romanum

A 5×5 number puzzle with an antique stone look.

[Ports](#ports) · [How to Play](#how-to-play) · [AI Note](#ai-note) · [License](#author-and-license)

**Sibun Romanum** is a port of my first self-written game *Sibun*, which I created in 2019 using LiveCode Community 8 / 9.5.0. Since the Community edition has since been discontinued and I have moved on to other languages, I am now porting *Sibun* to additional systems and stacks. *(Yep, I'm single and I have a lot of time.)*

## Ports

| Port | Folder | Interface | You need |
|---|---|---|---|
| [LiveCode](#livecode-original-2019-baseline) | `livecode/` | Desktop, the original | LiveCode Community 8+ |
| [Python](#python) | `python/` | Tkinter window | Python 3.8+ with Tkinter |
| [JavaScript](#javascript) | `web/` | Browser | A browser. That's it. |
| [TypeScript](#typescript) | `typescript/` | Browser | Node.js and npm (build only) |
| [C#](#c--windows-forms) | `CSharp/` | Windows Forms | Windows 10/11, .NET 10 SDK |
| [BASIC](#basic-purely-for-why-not-science) | `basic/` | 80×25 text mode | QBasic or FreeBASIC |
| [PWA](#pwa) | `web/` | Installable web app | HTTPS hosting or localhost |
| [C64](#commodore-64) | `c64/` | 40×25, BASIC V2 | A C64 or VICE |
| [Game Boy](#game-boy) | `gameboy/` | 160×144, D-pad | GBDK-2020, emulator or flash cart |
| [Godot](#godot) | `godot/` | Touch or mouse | Godot 4 |
| [Terminal](#terminal-rust) | `terminal/` | Colored text, typed commands | Rust (rustc) |
| [Excel](#excel-vba) | `excel/` | Shapes on a worksheet | Desktop Excel with macros |

All commands below start in the project root.

### LiveCode (original 2019 baseline)

<img width="25%" height="25%" alt="image" src="https://github.com/user-attachments/assets/2512672d-5533-4f8f-9222-15d93feb5cd9" />
<img width="25%" height="25%" alt="image" src="https://github.com/user-attachments/assets/d51f7ced-b8e4-4517-9644-336416f8521e" />


`livecode/Sibun.livecode` is where it all began. If you still have a copy of **LiveCode Community** 8 or newer (ideally 9.5.x), you can open it and play, or try porting from the original yourself. Compatibility is not guaranteed in newer versions or in the Community edition's successor.

The ports are not museum replicas. Compared to the original:

* A selected joker can be taken back. In 2019, a click was a click. No mercy.
* Locked fields color the stone (moss, ochre, terracotta) instead of the numeral (green, yellow, red).
* The original script can also reset to an empty board (all zeros). The ports always start with random values.

### Python

<img width="25%" height="25%" alt="image" src="https://github.com/user-attachments/assets/6d90f501-6c51-4098-a6a5-e5087457b0a2" />


No third-party packages. On Debian/Ubuntu you may need `sudo apt install python3-tk`.

```sh
cd python
python sibun_romanum.py
```

Optional: install the [Cinzel](https://fonts.google.com/specimen/Cinzel) font for extra Roman vibes. More in [`python/README.md`](python/README.md).

#### Windows EXE build

Run `python\build_windows_onefile.bat`. It installs PyInstaller and builds `python\dist\SibunRomanum.exe`.

### JavaScript

<img width="25%" height="25%" alt="image" src="https://github.com/user-attachments/assets/5e7e3340-6924-4b71-af57-ce7262f09d9e" />


Open `web/index.html` in a browser. No build step; the `web` folder can be hosted as-is.

Note for hosting: the page loads the Cinzel font from Google Fonts. If privacy rules (hello, GDPR) matter to you, host the font yourself or remove the link.

### PWA

The web version can be installed like an app and works offline. Service workers need HTTPS or localhost (opening the file directly still plays, it just can't be installed):

```sh
python -m http.server 8000 -d web
```

Then open `http://localhost:8000`. Offline, a fallback font may replace Cinzel. After changing web files, bump the cache name in `web/sw.js`.

### TypeScript

<img width="25%" height="25%" alt="image" src="https://github.com/user-attachments/assets/bd9c0a9c-0d03-4723-89ce-1753225dc1e7" />

```sh
cd typescript
npm install
npm run build
```

Then open `typescript/index.html`. The compiler outputs `dist/main.js` as a classic script, so no web server is needed. More in [`typescript/README.md`](typescript/README.md).

### C# / Windows Forms

```powershell
cd CSharp
dotnet run
```

Standalone EXE (no installed .NET runtime required):

```powershell
dotnet publish -c Release -r win-x64 --self-contained true -p:PublishSingleFile=true
```

Output: `CSharp/bin/Release/net10.0-windows/win-x64/publish/`.

More in [`CSharp/README.md`](CSharp/README.md).

### BASIC (purely for "why not?" science)

`basic/sibun.bas` runs in 80×25 text mode with keyboard controls instead of a mouse. The rules sit to the right of the board, and there are no stone/piece effects: squares are gray, and the 7-step levels use green, brown, and red.

* **QBasic 1.1** (e.g., in DOSBox): `qbasic /run sibun.bas`
* **FreeBASIC**: `fbc -lang qb sibun.bas`, then run the compiled program

Run these from inside `basic/`.

Controls: **Arrows** move, **Enter** or **Space** places, **1–4** select a joker, **R** switches numerals, **N** starts a new game, **Esc** quits.

### Commodore 64

Because 80×25 was too much luxury. Convert the listing with `petcat` (part of VICE) and run it:

```sh
petcat -w2 -o c64/sibun.prg -- c64/sibun.bas
x64sc c64/sibun.prg
```

Controls: **CRSR** move, **Return** or **Space** places, **1–4** joker, **R** numerals, **N** new game, **Q** quits.

### Game Boy

Build with [GBDK-2020](https://github.com/gbdk-2020/gbdk-2020) and load the ROM into an emulator:

```sh
lcc -o gameboy/sibun.gb gameboy/sibun.c
```

Controls: **D-pad** moves, **A** places, **B** cycles jokers, **Select** switches numerals, **Start** new game. No colors here: stars under a locked field count down (three, two, one, gone).

### Godot

Import `godot/project.godot` in Godot 4 and press **F5**. Includes synthetic stone clicks. For an Android build, install the export templates and Android SDK, then add an Android export preset.

### Terminal (Rust)

The spiritual heir of the BASIC port. No crates. Needs a terminal with ANSI colors (e.g. Windows Terminal).

```sh
rustc --edition 2021 -O terminal/sibun.rs -o terminal/sibun
./terminal/sibun
```

Type a field (`b3`), a joker (`j2`), `r`, `n` or `q`, then press Enter.

### Excel VBA

"No boss, this is a very important spreadsheet." In the VBA editor (**Alt+F11**), import `excel/SibunRomanum.bas`, then run the macro `StartSibun`. It adds a new worksheet with the game. Save as `.xlsm` if you want to keep the code.

## How to Play

Bring all 25 fields to **VII**. Every game starts with random values from **I** to **V**.

1. Click a field to add the **NEXT** value (**I–IV**). Above **VII**, the field resets to zero; at exactly **VII**, it locks.
2. Neighboring fields (up, down, left, right) receive a share: **I → 0**, **II → I**, **III → II**, **IV → II**.
3. A locked field that receives a share shifts from moss to ochre to terracotta, then resets.
4. Each of the four jokers replaces the **NEXT** value once per game. Click it again to deselect.

### What goes where

| You place | The clicked field gets | Each neighbor gets |
|---|---|---|
| I | +1 | nothing |
| II | +2 | +1 |
| III | +3 | +2 |
| IV | +4 | +2 |

Neighbors follow the same overflow rule: above **VII** means back to zero.

### Survival tips from the quarry

* **I** is your scalpel: it touches only one field.
* Jokers don't regrow. Spend them like your last denarius.
* A moss-green field can take two more hits. A terracotta one is one hit from disaster.

**N** (*nulla*) stands for zero. Use the button below the board to toggle between Roman and Arabic numerals.

## More Ports?

Suggestions, issues, and pull requests are welcome. The original wishlist is done. Your stack is missing? Speak up.

**House rule for porters (human or silicon):** port the game, don't redesign it. *Yes, Qwen, I'm looking at you...*

## AI Note

Because I don't speak every programming language fluently, I use a few AI helpers along the way:

### Local AI (Top 3 Used)

Hardware: Win11 (Core i5, RTX 5060, 32 GB DDR5) and an Ubuntu 24.04 server (Core i7, CPU-only, 64 GB DDR4).

* `unsloth/nvidia-nemotron-3-nano-4b` (mostly for Python and Scripting Languages)
* `Thinkingmachines/Inkling2` (great for planning, reviews and testing)
* `openai/gpt-oss-20b`

> **FAQ: Why not Qwen3.x in the TOP3?**\
> Qwen isn't bad, but it kept redesigning the game mechanics on its own. (¬\_¬ )

### Cloud

Free or basic tiers only — I'm not burning real money on a just-for-fun project:

* **ChatGPT** (Free/Basic): TypeScript, reviews
* **Claude.ai** (Free/Basic): debugging
* **Copilot** (Free/Basic): BASIC and Microsoft's preferred languages

> **FAQ: Why not Gemini?**\
> When Gemini tries for the 10th time in a session to fix an error that doesn't exist, you'll understand...\
> \
> **FAQ: Why CLAUDE only for debugging?**\
> Claude is one of the top dogs when it comes to coding. But it just wouldn't be a challenge...\
> The exception is the Gamboy port—Claude itself had suggested that one.

AI tools were used as supporting assistants (code generation, reviews, debugging, and documentation). Project design, implementation choices, integration, and final responsibility remain with the human developer.

## Author and License

Copyright © 2019–2026 by Andreas Strauch.

Free to use, modify, and distribute under the terms of the [MIT License](LICENSE).

## Trademarks and Affiliation

Product, service, and company names belong to their respective owners. This is an independent project and is not affiliated with, endorsed by, or sponsored by OpenAI, Anthropic, Google, Microsoft, or any other service provider mentioned here.
