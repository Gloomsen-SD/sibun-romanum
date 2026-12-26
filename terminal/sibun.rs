// Sibun Romanum - (c) 2019-2026 Andreas Strauch - SPDX-License-Identifier: MIT
use std::io::{self, BufRead, Write};
use std::time::{SystemTime, UNIX_EPOCH};

const ROMAN: [&str; 8] = ["N", "I", "II", "III", "IV", "V", "VI", "VII"];

struct Game { f: [u8; 25], s: [u8; 25], used: [bool; 5], joker: usize, rolled: u8, seed: u64 }

impl Game {
    fn new(seed: u64) -> Self {
        let mut g = Game { f: [0; 25], s: [0; 25], used: [false; 5], joker: 0, rolled: 1, seed: seed | 1 };
        for i in 0..25 { g.f[i] = g.random(5); }
        g.rolled = g.random(4);
        g
    }
    fn random(&mut self, max: u64) -> u8 {
        // xorshift: no crates were harmed
        self.seed ^= self.seed << 13;
        self.seed ^= self.seed >> 7;
        self.seed ^= self.seed << 17;
        (self.seed % max) as u8 + 1
    }
    fn won(&self) -> bool { self.f.iter().all(|&v| v == 7) }
    fn given(&self) -> u8 { if self.joker > 0 { self.joker as u8 } else { self.rolled } }
    fn add(&mut self, i: usize, a: u8) {
        self.f[i] = if self.f[i] + a > 7 { 0 } else { self.f[i] + a };
        self.s[i] = 0;
    }
    fn hit(&mut self, i: usize, share: u8) {
        if self.f[i] != 7 { self.add(i, share) }
        else if self.s[i] < 2 { self.s[i] += 1 }
        else { self.f[i] = 0; self.s[i] = 0 }
    }
    fn play(&mut self, i: usize) {
        if self.f[i] == 7 || self.won() { return; }
        let v = self.given();
        let share = [0, 0, 1, 2, 2][v as usize];
        self.add(i, v);
        if share > 0 {
            if i >= 5 { self.hit(i - 5, share) }
            if i < 20 { self.hit(i + 5, share) }
            if i % 5 > 0 { self.hit(i - 1, share) }
            if i % 5 < 4 { self.hit(i + 1, share) }
        }
        if self.joker > 0 { self.used[self.joker] = true; }
        self.joker = 0;
        self.rolled = self.random(4);
    }
}

fn num(v: u8, roman: bool) -> String {
    if roman { ROMAN[v as usize].to_string() } else { v.to_string() }
}

fn draw(g: &Game, roman: bool) {
    println!("\x1b[2J\x1b[H  S I B U N   R O M A N U M\n\n     A     B     C     D     E");
    for row in 0..5 {
        print!(" {} ", row + 1);
        for i in row * 5..row * 5 + 5 {
            let bg = if g.f[i] == 7 { [42, 43, 41][g.s[i] as usize] } else { 47 };
            print!("\x1b[30;{}m{:^5}\x1b[0m ", bg, num(g.f[i], roman));
        }
        println!("\n");
    }
    if g.won() { println!(" VICTORY!"); } else { println!(" NEXT: {}", num(g.given(), roman)); }
    let jokers: Vec<String> = (1..5).filter(|&n| !g.used[n])
        .map(|n| if g.joker == n { format!("[{}]", num(n as u8, roman)) } else { num(n as u8, roman) })
        .collect();
    println!(" JOKERS: {}", jokers.join("  "));
    print!(" b3 = place, j2 = joker, r = numerals, n = new, q = quit > ");
    let _ = io::stdout().flush();
}

fn seed() -> u64 {
    SystemTime::now().duration_since(UNIX_EPOCH).map(|d| d.as_nanos() as u64).unwrap_or(42)
}

fn main() {
    let (mut g, mut roman) = (Game::new(seed()), true);
    draw(&g, roman);
    for line in io::stdin().lock().lines() {
        let Ok(line) = line else { break };
        match line.trim().to_lowercase().as_bytes() {
            b"q" => break,
            b"n" => g = Game::new(seed()),
            b"r" => roman = !roman,
            &[b'j', n @ b'1'..=b'4'] => {
                let n = (n - b'0') as usize;
                if !g.used[n] && !g.won() { g.joker = if g.joker == n { 0 } else { n }; }
            }
            &[c @ b'a'..=b'e', r @ b'1'..=b'5'] => g.play((r - b'1') as usize * 5 + (c - b'a') as usize),
            _ => {}
        }
        draw(&g, roman);
    }
}
