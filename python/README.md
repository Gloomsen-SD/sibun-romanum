# Sibun Romanum

A 5x5 number puzzle with an antique stone look. Python port of the LiveCode game *Sibun*.

## Requirements

- Python 3.8 or newer
- Tkinter (included in the Windows and macOS installers from python.org; Debian/Ubuntu: `sudo apt install python3-tk`)
- No third-party packages
- Optional: the [Cinzel](https://fonts.google.com/specimen/Cinzel) font for the best look

## Run

From this folder:

```
python sibun_romanum.py
```

## How to play

Bring all 25 fields to VII. Every game starts with random values from I to V.

1. Click a field to add the **NEXT** value (I–IV). Above VII the field resets to zero; at exactly VII it locks.
2. The fields above, below, left and right receive a share: I → 0, II → I, III → II, IV → II.
3. A locked field that receives a share changes from moss to ochre to terracotta, then resets.
4. Each of the four jokers replaces the NEXT value once per game. Click it again to deselect.

**N** (*nulla*) stands for zero. The button below the board switches between Roman and Arabic numerals.

## Author and license

Andreas Strauch. Released under the [MIT License](LICENSE).
