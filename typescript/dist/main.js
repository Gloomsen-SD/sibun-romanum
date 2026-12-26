"use strict";
const SIZE = 5;
const GOAL = 7;
const SPREAD = { 1: 0, 2: 1, 3: 2, 4: 2 };
const ROMAN = ["N", "I", "II", "III", "IV", "V", "VI", "VII"];
/** Game rules, deliberately independent from the browser UI. */
class Game {
    constructor() {
        this.availableJokers = new Set([1, 2, 3, 4]);
        this.selectedJoker = null;
        this.values = Array.from({ length: SIZE * SIZE }, () => randomInt(1, 5));
        this.stages = Array.from({ length: SIZE * SIZE }, () => 0);
        this.rolled = randomInt(1, 4);
    }
    get given() {
        return this.selectedJoker ?? this.rolled;
    }
    get won() {
        return this.values.every(value => value === GOAL);
    }
    chooseJoker(number) {
        if (this.availableJokers.has(number) && !this.won) {
            this.selectedJoker = this.selectedJoker === number ? null : number;
        }
    }
    play(index) {
        if (index < 0 || index >= this.values.length || this.values[index] === GOAL || this.won)
            return;
        const value = this.given;
        this.add(index, value);
        const row = Math.floor(index / SIZE);
        const col = index % SIZE;
        const neighbors = [
            [row - 1, col], [row + 1, col], [row, col - 1], [row, col + 1]
        ];
        const share = SPREAD[value];
        if (share > 0) {
            for (const [r, c] of neighbors) {
                if (r >= 0 && r < SIZE && c >= 0 && c < SIZE)
                    this.hit(r * SIZE + c, share);
            }
        }
        if (this.selectedJoker !== null)
            this.availableJokers.delete(this.selectedJoker);
        this.selectedJoker = null;
        this.rolled = randomInt(1, 4);
    }
    add(index, amount) {
        const total = this.values[index] + amount;
        this.values[index] = total <= GOAL ? total : 0;
        this.stages[index] = 0;
    }
    hit(index, share) {
        if (this.values[index] !== GOAL) {
            this.add(index, share);
        }
        else if (this.stages[index] < 2) {
            this.stages[index] = (this.stages[index] + 1);
        }
        else {
            this.values[index] = 0;
            this.stages[index] = 0;
        }
    }
}
function randomInt(min, max) {
    return Math.floor(Math.random() * (max - min + 1)) + min;
}
class SibunApp {
    constructor() {
        this.game = new Game();
        this.roman = true;
        this.board = required("board");
        this.jokers = required("jokers");
        this.statusLabel = required("status-label");
        this.nextValue = required("next-value");
        this.numeralToggle = required("numeral-toggle");
        this.dialog = required("dialog");
        this.dialogTitle = required("dialog-title");
        this.dialogContent = required("dialog-content");
        required("new-game").addEventListener("click", () => this.newGame());
        this.numeralToggle.addEventListener("click", () => {
            this.roman = !this.roman;
            this.draw();
        });
        required("rules-button").addEventListener("click", () => this.showRules());
        required("info-button").addEventListener("click", () => this.showInfo());
        required("dialog-close").addEventListener("click", () => this.dialog.close());
        this.draw();
    }
    format(value) {
        return this.roman ? ROMAN[value] : String(value);
    }
    newGame() {
        this.game = new Game();
        this.draw();
    }
    draw() {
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
    showRules() {
        this.showDialog("Rules", [
            ["Goal", `Bring all 25 fields to ${this.format(GOAL)}.`],
            ["Placing", `Place the NEXT value (${this.format(1)} to ${this.format(4)}) on a field. It is added. Above ${this.format(GOAL)} the field resets to ${this.format(0)}. At exactly ${this.format(GOAL)} the field is locked.`],
            ["Neighbors (up, down, left, right)", "Placed → received:   I → 0   II → I   III → II   IV → II"],
            ["Locked fields", `Each share received changes the color: moss → ochre → terracotta → reset to ${this.format(0)}.`],
            ["Jokers", "Each can be used once per game. Click a selected joker again to deselect it. A joker is consumed when you place a number."],
            ["Numerals", "N (nulla) stands for zero. Switch between Roman and Arabic numerals with the button below the board."]
        ]);
    }
    showInfo() {
        this.showDialog("Info", [
            ["Sibun Romanum", "TypeScript browser port · Version 1.0.0"],
            ["Author", "Andreas Strauch"],
            ["License", "MIT"],
            ["Requirements", "A modern web browser. No runtime dependencies."]
        ]);
    }
    showDialog(title, sections) {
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
function required(id) {
    const element = document.getElementById(id);
    if (!element)
        throw new Error(`Required element #${id} was not found.`);
    return element;
}
new SibunApp();
