#!/usr/bin/env python3
"""Sibun Romanum - a 5x5 number puzzle carved in stone.

Copyright (c) 2019-2026 Andreas Strauch
SPDX-License-Identifier: MIT
"""
import random
import sys
import tkinter as tk
import tkinter.font
from pathlib import Path

__version__ = "1.0.0"
__author__ = "Andreas Strauch"

SIZE, GOAL = 5, 7
SPREAD = {1: 0, 2: 1, 3: 2, 4: 2}  # placed value -> share for each neighbor
ROMAN = ["N", "I", "II", "III", "IV", "V", "VI", "VII"]  # N = nulla (zero)
BG, STONE, CHOSEN, TEXT = "#6f6658", "#b9ad96", "#8f8370", "#2e271d"
STAGES = ["#8f9e6e", "#c4a35a", "#a8604c"]  # moss, ochre, terracotta
FONTS = ("Trajan Pro", "Cinzel", "Palatino Linotype", "Times New Roman", "Times")


def resource(name):
    """Path to a bundled file, both from source and from the PyInstaller EXE."""
    return Path(getattr(sys, "_MEIPASS", Path(__file__).resolve().parent)) / name


def set_icon(root):
    if sys.platform == "win32":  # own taskbar entry instead of the Python icon
        import ctypes
        ctypes.windll.shell32.SetCurrentProcessExplicitAppUserModelID("Sibun.Romanum")
    try:
        root.icon = tk.PhotoImage(file=resource("assets/app.png"))  # keep a reference
        root.iconphoto(True, root.icon)  # True: dialogs inherit the icon
    except tk.TclError:
        pass  # a missing icon must not stop the game


class Game:
    """Game logic without any user interface."""

    def __init__(self):
        self.values = [random.randint(1, 5) for _ in range(SIZE * SIZE)]
        self.stage = [0] * (SIZE * SIZE)
        self.jokers = {1, 2, 3, 4}
        self.joker = None  # selected, but not yet used
        self.rolled = random.randint(1, 4)

    @property
    def given(self):
        return self.joker or self.rolled

    @property
    def won(self):
        return all(v == GOAL for v in self.values)

    def use_joker(self, number):
        if number in self.jokers and not self.won:
            self.joker = None if self.joker == number else number

    def play(self, index):
        if self.values[index] == GOAL or self.won:
            return
        value = self.given
        self._add(index, value)
        row, col = divmod(index, SIZE)
        if SPREAD[value]:
            for r, c in ((row - 1, col), (row + 1, col), (row, col - 1), (row, col + 1)):
                if 0 <= r < SIZE and 0 <= c < SIZE:
                    self._hit(r * SIZE + c, SPREAD[value])
        self.jokers.discard(self.joker)
        self.joker = None
        self.rolled = random.randint(1, 4)

    def _add(self, index, amount):
        total = self.values[index] + amount
        self.values[index] = total if total <= GOAL else 0
        self.stage[index] = 0

    def _hit(self, index, share):
        if self.values[index] != GOAL:
            self._add(index, share)
        elif self.stage[index] < len(STAGES) - 1:
            self.stage[index] += 1
        else:
            self.values[index] = self.stage[index] = 0


class App:
    def __init__(self, root):
        self.root = root
        root.title("Sibun Romanum")
        root.configure(bg=BG)
        root.resizable(False, False)
        families = set(tk.font.families(root))
        self.family = next((f for f in FONTS if f in families), "Times")
        self.roman = True
        self.dialog = None

        bar = tk.Menu(root)
        bar.add_command(label="Rules", command=self.show_rules)
        bar.add_command(label="Info", command=self.show_info)
        root.config(menu=bar)

        board = tk.Frame(root, bg=BG, highlightthickness=6, highlightbackground="#4a4236",
                         highlightcolor="#4a4236", padx=8, pady=8)
        board.pack(padx=14, pady=(14, 8))
        self.cells = []
        for i in range(SIZE * SIZE):
            cell = self._tile(board, lambda i=i: self.click(i))
            cell.grid(row=i // SIZE, column=i % SIZE, padx=3, pady=3)
            self.cells.append(cell)

        panel = tk.Frame(root, bg=STONE, padx=16)
        panel.pack()
        self.info = tk.Label(panel, bg=STONE, fg=TEXT, font=(self.family, 16, "bold"))
        self.info.pack(side="left")
        self.next = tk.Label(panel, bg=STONE, fg=TEXT, font=(self.family, 32, "bold"))
        self.next.pack(side="left", padx=(10, 0))

        row = tk.Frame(root, bg=BG)
        row.pack(pady=8)
        self.jokers = {}
        for n in range(1, 5):
            self.jokers[n] = self._tile(row, lambda n=n: self.joker(n))
            self.jokers[n].grid(row=0, column=n, padx=3)

        buttons = tk.Frame(root, bg=BG)
        buttons.pack(pady=(0, 14))
        new = self._tile(buttons, self.new, 150, 38)
        new.pack(side="left", padx=4)
        self._carve(new, "NEW GAME", size=13)
        self.toggle = self._tile(buttons, self.toggle_numerals, 150, 38)
        self.toggle.pack(side="left", padx=4)
        self.new()

    # --- actions -------------------------------------------------------
    def new(self):
        self.game = Game()
        self.draw()

    def click(self, index):
        self.game.play(index)
        self.draw()

    def joker(self, number):
        self.game.use_joker(number)
        self.draw()

    def toggle_numerals(self):
        self.roman = not self.roman
        self.draw()

    # --- drawing -------------------------------------------------------
    def number(self, value):
        return ROMAN[value] if self.roman else str(value)

    def draw(self):
        g = self.game
        for cell, value, stage in zip(self.cells, g.values, g.stage):
            done = value == GOAL
            self._carve(cell, self.number(value), STAGES[stage] if done else STONE, done)
        for n, tile in self.jokers.items():
            if n in g.jokers:
                self._carve(tile, self.number(n), CHOSEN if g.joker == n else STONE,
                            g.joker == n)
                tile.grid()
            else:
                tile.grid_remove()
        self._carve(self.toggle, "1 2 3" if self.roman else "I II III", size=13)
        self.info.config(text="VICTORY!" if g.won else "NEXT")
        self.next.config(text="" if g.won else self.number(g.given))

    def _tile(self, parent, command, width=62, height=62):
        tile = tk.Canvas(parent, width=width, height=height, highlightthickness=0,
                         bd=0, cursor="hand2")
        tile.bind("<Button-1>", lambda _event: command())
        return tile

    def _carve(self, canvas, text, color=STONE, pressed=False, size=16):
        """Stone slab with grain, bevels and chiseled lettering."""
        w, h = int(canvas["width"]), int(canvas["height"])
        canvas.delete("all")
        canvas.configure(bg=color)
        grain = random.Random(str(canvas))  # stable pattern per tile
        for _ in range(w * h // 18):
            x, y = grain.randrange(w), grain.randrange(h)
            shade = grain.choice(("#8d8270", "#a1957f", "#cbc0aa", "#ddd4c0"))
            canvas.create_rectangle(x, y, x + 1, y + 1, outline=shade)
        x, y = grain.randrange(8, w - 8), 0
        for _ in range(3):  # fine crack
            nx, ny = x + grain.randint(-6, 6), y + grain.randint(3, 7)
            canvas.create_line(x, y, nx, ny, fill="#8d8270")
            x, y = nx, ny
        light, dark = "#e8dfcb", "#5c5345"
        top, bottom = (dark, light) if pressed else (light, dark)
        canvas.create_polygon(0, 0, w, 0, w - 4, 4, 4, 4, 4, h - 4, 0, h, fill=top)
        canvas.create_polygon(w, h, 0, h, 4, h - 4, w - 4, h - 4, w - 4, 4, w, 0, fill=bottom)
        for offset, ink in ((1, "#f3ecdc"), (-1, "#2a231a"), (0, "#584d3d")):
            canvas.create_text(w // 2 + offset, h // 2 + offset, text=text,
                               font=(self.family, size, "bold"), fill=ink)

    # --- dialogs -------------------------------------------------------
    def show_rules(self):
        n = self.number
        self._dialog("Rules", (
            ("Goal", f"Bring all 25 fields to {n(7)}."),
            ("Placing", f"Place the NEXT value ({n(1)} to {n(4)}) on a field.\n"
                        f"It is added. Above {n(7)} the field resets to {n(0)}.\n"
                        f"At exactly {n(7)} the field is locked."),
            ("Neighbors (up, down, left, right)",
             "Placed → received:   " + "   ".join(f"{n(k)} → {n(v)}" for k, v in SPREAD.items())),
            (f"Locked fields", "Each share received changes the color:\n"
                               f"moss → ochre → terracotta → reset to {n(0)}."),
            ("Jokers", "Each can be used once per game.\n"
                       "Click again to take the choice back."),
        ))

    def show_info(self):
        self._dialog("Info", (
            ("Sibun Romanum", f"Version {__version__}"),
            ("Author", __author__),
            ("License", "MIT"),
            ("Requirements", "Python 3.8 or newer with Tkinter.\nNo third-party packages."),
        ))

    def _dialog(self, title, sections):
        if self.dialog and self.dialog.winfo_exists():
            self.dialog.destroy()
        win = self.dialog = tk.Toplevel(self.root, bg=BG)
        win.title(title)
        win.resizable(False, False)
        win.transient(self.root)
        slab = tk.Frame(win, bg=STONE, bd=5, relief="ridge", padx=24, pady=12)
        slab.pack(padx=12, pady=12)
        tk.Label(slab, text=title.upper(), bg=STONE, fg=TEXT,
                 font=(self.family, 20, "bold")).pack(pady=(0, 6))
        for heading, body in sections:
            tk.Frame(slab, bg=CHOSEN, height=2).pack(fill="x", pady=6)
            for text, font in ((heading, (self.family, 13, "bold")), (body, (self.family, 11))):
                tk.Label(slab, text=text, bg=STONE, fg=TEXT, font=font,
                         justify="left").pack(anchor="w")
        close = self._tile(win, win.destroy, 120, 36)
        close.pack(pady=(0, 12))
        self._carve(close, "CLOSE", size=12)
        win.bind("<Escape>", lambda _event: win.destroy())
        win.wait_visibility()
        win.grab_set()


def main():
    root = tk.Tk()
    set_icon(root)
    App(root)
    root.mainloop()


if __name__ == "__main__":
    main()
