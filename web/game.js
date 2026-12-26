// Sibun Romanum - (c) 2019-2026 Andreas Strauch - SPDX-License-Identifier: MIT
"use strict";

const SIZE = 5, GOAL = 7;
const SPREAD = { 1: 0, 2: 1, 3: 2, 4: 2 };
const ROMAN = ["N", "I", "II", "III", "IV", "V", "VI", "VII"];
const random = max => 1 + Math.floor(Math.random() * max);
const $ = id => document.getElementById(id);

let game, roman = true;

function createGame() {
  return {
    values: Array.from({ length: SIZE * SIZE }, () => random(5)),
    stage: Array(SIZE * SIZE).fill(0),
    jokers: new Set([1, 2, 3, 4]),
    joker: null,
    rolled: random(4),
  };
}

const given = () => game.joker ?? game.rolled;
const won = () => game.values.every(v => v === GOAL);

function add(i, amount) {
  const total = game.values[i] + amount;
  game.values[i] = total <= GOAL ? total : 0;
  game.stage[i] = 0;
}

function hit(i, share) {
  if (game.values[i] !== GOAL) add(i, share);
  else if (game.stage[i] < 2) game.stage[i]++;
  else game.values[i] = game.stage[i] = 0;
}

function play(i) {
  if (game.values[i] === GOAL || won()) return;
  const value = given(), share = SPREAD[value];
  add(i, value);
  const row = Math.floor(i / SIZE), col = i % SIZE;
  if (share) {
    for (const [r, c] of [[row - 1, col], [row + 1, col], [row, col - 1], [row, col + 1]]) {
      if (r >= 0 && r < SIZE && c >= 0 && c < SIZE) hit(r * SIZE + c, share);
    }
  }
  game.jokers.delete(game.joker);
  game.joker = null;
  game.rolled = random(4);
}

const number = v => (roman ? ROMAN[v] : String(v));

// Tiles are created once and only updated, so keyboard focus is kept
function tile(parent, onClick) {
  const button = document.createElement("button");
  button.type = "button";
  button.addEventListener("click", () => { onClick(); draw(); });
  parent.append(button);
  return button;
}

const cells = Array.from({ length: SIZE * SIZE }, (_, i) => tile($("board"), () => play(i)));
const jokers = [1, 2, 3, 4].map(n => tile($("jokers"), () => {
  if (!won()) game.joker = game.joker === n ? null : n;
}));

function draw() {
  cells.forEach((cell, i) => {
    const value = game.values[i], done = value === GOAL;
    cell.textContent = number(value);
    cell.className = "stone tile" + (done ? ` pressed stage${game.stage[i]}` : "");
  });
  jokers.forEach((button, index) => {
    const n = index + 1, chosen = game.joker === n;
    button.textContent = number(n);
    button.hidden = !game.jokers.has(n);
    button.className = "stone tile" + (chosen ? " pressed chosen" : "");
    button.setAttribute("aria-pressed", chosen);
  });
  $("label").textContent = won() ? "VICTORY!" : "NEXT";
  $("next").textContent = won() ? "" : number(given());
  $("toggle").textContent = roman ? "1 2 3" : "I II III";
  document.querySelectorAll("[data-n]").forEach(el => { el.textContent = number(Number(el.dataset.n)); });
}

$("new").addEventListener("click", () => { game = createGame(); draw(); });
$("toggle").addEventListener("click", () => { roman = !roman; draw(); });
game = createGame();
draw();
