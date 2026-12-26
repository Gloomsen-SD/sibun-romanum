const SIZE = 5;
const GOAL = 7;
const SPREAD: Record<number, number> = { 1: 0, 2: 1, 3: 2, 4: 2 };
const ROMAN = ["N", "I", "II", "III", "IV", "V", "VI", "VII"];

type Stage = 0 | 1 | 2;

/** Game rules, deliberately independent from the browser UI. */
class Game {
  values: number[];
  stages: Stage[];
  availableJokers = new Set<number>([1, 2, 3, 4]);
  selectedJoker: number | null = null;
  rolled: number;

  constructor() {
    this.values = Array.from({ length: SIZE * SIZE }, () => randomInt(1, 5));
    this.stages = Array.from({ length: SIZE * SIZE }, () => 0 as Stage);
    this.rolled = randomInt(1, 4);
  }

  get given(): number {
    return this.selectedJoker ?? this.rolled;
  }

  get won(): boolean {
    return this.values.every(value => value === GOAL);
  }

  chooseJoker(number: number): void {
    if (this.availableJokers.has(number) && !this.won) {
      this.selectedJoker = this.selectedJoker === number ? null : number;
    }
  }

  play(index: number): void {
    if (index < 0 || index >= this.values.length || this.values[index] === GOAL || this.won) return;

    const value = this.given;
    this.add(index, value);
    const row = Math.floor(index / SIZE);
    const col = index % SIZE;
    const neighbors: Array<[number, number]> = [
      [row - 1, col], [row + 1, col], [row, col - 1], [row, col + 1]
    ];
    const share = SPREAD[value];
    if (share > 0) {
      for (const [r, c] of neighbors) {
        if (r >= 0 && r < SIZE && c >= 0 && c < SIZE) this.hit(r * SIZE + c, share);
      }
    }

    if (this.selectedJoker !== null) this.availableJokers.delete(this.selectedJoker);
    this.selectedJoker = null;
    this.rolled = randomInt(1, 4);
  }

  private add(index: number, amount: number): void {
    const total = this.values[index] + amount;
    this.values[index] = total <= GOAL ? total : 0;
    this.stages[index] = 0;
  }

  private hit(index: number, share: number): void {
    if (this.values[index] !== GOAL) {
      this.add(index, share);
    } else if (this.stages[index] < 2) {
      this.stages[index] = (this.stages[index] + 1) as Stage;
    } else {
      this.values[index] = 0;
      this.stages[index] = 0;
    }
  }
}

function randomInt(min: number, max: number): number {
  return Math.floor(Math.random() * (max - min + 1)) + min;
}

class SibunApp {
  private game = new Game();
  private roman = true;
  private readonly board = required<HTMLDivElement>("board");
  private readonly jokers = required<HTMLDivElement>("jokers");
  private readonly statusLabel = required<HTMLDivElement>("status-label");
  private readonly nextValue = required<HTMLDivElement>("next-value");
  private readonly numeralToggle = required<HTMLButtonElement>("numeral-toggle");
  private readonly dialog = required<HTMLDialogElement>("dialog");
  private readonly dialogTitle = required<HTMLHeadingElement>("dialog-title");
  private readonly dialogContent = required<HTMLDivElement>("dialog-content");

  constructor() {
    required<HTMLButtonElement>("new-game").addEventListener("click", () => this.newGame());
    this.numeralToggle.addEventListener("click", () => {
      this.roman = !this.roman;
      this.draw();
    });
    required<HTMLButtonElement>("rules-button").addEventListener("click", () => this.showRules());
    required<HTMLButtonElement>("info-button").addEventListener("click", () => this.showInfo());
    required<HTMLButtonElement>("dialog-close").addEventListener("click", () => this.dialog.close());
    this.draw();
  }

  private format(value: number): string {
    return this.roman ? ROMAN[value] : String(value);
  }

  private newGame(): void {
    this.game = new Game();
    this.draw();
  }

  private draw(): void {
    this.board.replaceChildren();
    this.game.values.forEach((value, index) => {
      const tile = document.createElement("button");
      const done = value === GOAL;
      tile.type = "button";
      tile.className = `tile${done ? ` done stage-${this.game.stages[index]}` : ""}`;
      tile.textContent = this.format(value);
      tile.setAttribute("aria-label", `Row ${Math.floor(index / SIZE) + 1}, column ${index % SIZE + 1}: ${value}${done ? ", locked" : ""}`);
      tile.disabled = done || this.game.won;
      tile.addEventListener("click", () => {
        this.game.play(index);
        this.draw();
      });
      this.board.append(tile);
    });

    this.jokers.replaceChildren();
    for (let number = 1; number <= 4; number++) {
      const tile = document.createElement("button");
      tile.type = "button";
      tile.className = `tile joker-tile${this.game.selectedJoker === number ? " selected" : ""}${this.game.availableJokers.has(number) ? "" : " used"}`;
      tile.textContent = this.format(number);
      tile.disabled = !this.game.availableJokers.has(number) || this.game.won;
      tile.setAttribute("aria-label", `Use joker ${number}`);
      tile.addEventListener("click", () => {
        this.game.chooseJoker(number);
        this.draw();
      });
      this.jokers.append(tile);
    }

    this.statusLabel.textContent = this.game.won ? "VICTORY!" : "NEXT";
    this.nextValue.textContent = this.game.won ? "✦" : this.format(this.game.given);
    this.numeralToggle.textContent = this.roman ? "123 · Arabic" : "I II III · Roman";
  }

  private showRules(): void {
    this.showDialog("Rules", [
      ["Goal", `Bring all 25 fields to ${this.format(GOAL)}.`],
      ["Placing", `Place the NEXT value (${this.format(1)} to ${this.format(4)}) on a field. It is added. Above ${this.format(GOAL)} the field resets to ${this.format(0)}. At exactly ${this.format(GOAL)} the field is locked.`],
      ["Neighbors (up, down, left, right)", "Placed → received:   I → 0   II → I   III → II   IV → II"],
      ["Locked fields", `Each share received changes the color: moss → ochre → terracotta → reset to ${this.format(0)}.`],
      ["Jokers", "Each can be used once per game. Click a selected joker again to deselect it. A joker is consumed when you place a number."],
      ["Numerals", "N (nulla) stands for zero. Switch between Roman and Arabic numerals with the button below the board."]
    ]);
  }

  private showInfo(): void {
    this.showDialog("Info", [
      ["Sibun Romanum", "TypeScript browser port · Version 1.0.0"],
      ["Author", "Andreas Strauch"],
      ["License", "MIT"],
      ["Requirements", "A modern web browser. No runtime dependencies."]
    ]);
  }

  private showDialog(title: string, sections: Array<[string, string]>): void {
    this.dialogTitle.textContent = title;
    this.dialogContent.replaceChildren();
    for (const [heading, body] of sections) {
      const section = document.createElement("section");
      section.className = "dialog-section";
      const h3 = document.createElement("h3");
      h3.textContent = heading;
      const p = document.createElement("p");
      p.textContent = body;
      section.append(h3, p);
      this.dialogContent.append(section);
    }
    this.dialog.showModal();
  }
}

function required<T extends HTMLElement>(id: string): T {
  const element = document.getElementById(id);
  if (!element) throw new Error(`Required element #${id} was not found.`);
  return element as T;
}

new SibunApp();
