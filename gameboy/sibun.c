/* Sibun Romanum - (c) 2019-2026 Andreas Strauch - SPDX-License-Identifier: MIT */
#include <gb/gb.h>
#include <gbdk/console.h>
#include <stdio.h>
#include <stdint.h>
#include <rand.h>

static const char *ROMAN[] = {"N", "I", "II", "III", "IV", "V", "VI", "VII"};
static uint8_t f[25], s[25], used[5], joker, rolled, cur, roman = 1;

static uint8_t won(void) {
    uint8_t i;
    for (i = 0; i < 25; i++) if (f[i] != 7) return 0;
    return 1;
}
static void add(uint8_t i, uint8_t a) {
    f[i] += a;
    if (f[i] > 7) f[i] = 0;
    s[i] = 0;
}
static void hit(uint8_t i, uint8_t share) {
    if (f[i] != 7) add(i, share);
    else if (s[i] < 2) s[i]++;
    else f[i] = s[i] = 0;
}
static void play(void) {
    uint8_t v = joker ? joker : rolled, share = (v == 3) ? 2 : v / 2;
    if (f[cur] == 7 || won()) return;
    add(cur, v);
    if (share) {
        if (cur >= 5) hit(cur - 5, share);
        if (cur < 20) hit(cur + 5, share);
        if (cur % 5) hit(cur - 1, share);
        if (cur % 5 < 4) hit(cur + 1, share);
    }
    if (joker) used[joker] = 1;
    joker = 0;
    rolled = (uint8_t)rand() % 4 + 1;
}
static void new_game(void) {
    uint8_t i;
    for (i = 0; i < 25; i++) { f[i] = (uint8_t)rand() % 5 + 1; s[i] = 0; }
    for (i = 1; i <= 4; i++) used[i] = 0;
    joker = 0; cur = 12;
    rolled = (uint8_t)rand() % 4 + 1;
}
static void number(uint8_t v) {
    if (roman) printf("%s", ROMAN[v]); else printf("%d", (int)v);
}
static void clear(uint8_t x, uint8_t y, uint8_t n) {
    gotoxy(x, y);
    while (n--) putchar(' ');
    gotoxy(x, y);
}
static void draw(void) {
    uint8_t i, n, x, y;
    for (i = 0; i < 25; i++) {
        x = (i % 5) * 4; y = 2 + (i / 5) * 2;
        clear(x, y, 4);
        putchar(i == cur ? '>' : ' ');
        number(f[i]);
        clear(x, y + 1, 4);
        /* locked: one star per hit the stone still survives, plus one */
        if (f[i] == 7) { putchar(' '); for (n = s[i]; n < 3; n++) putchar('*'); }
    }
    clear(0, 13, 19);
    if (won()) printf("VICTORY! START");
    else { printf("NEXT "); number(joker ? joker : rolled); }
    clear(0, 15, 19);
    printf("JOKER ");
    for (i = 1; i <= 4; i++) {
        if (used[i]) continue;
        if (joker == i) putchar('>');
        number(i);
        putchar(' ');
    }
}
void main(void) {
    uint8_t key;
    printf("\n\n   SIBUN ROMANUM\n\n\n    PRESS START");
    waitpad(J_START);
    initrand(DIV_REG);
    waitpadup();
    cls();
    gotoxy(3, 0); printf("SIBUN ROMANUM");
    gotoxy(0, 16); printf("A:PLACE  B:JOKER\nSEL:123 START:NEW");
    new_game();
    while (1) {
        draw();
        key = waitpad(0xFF);
        if ((key & J_UP) && cur >= 5) cur -= 5;
        if ((key & J_DOWN) && cur < 20) cur += 5;
        if ((key & J_LEFT) && cur % 5) cur--;
        if ((key & J_RIGHT) && cur % 5 < 4) cur++;
        if (key & J_A) play();
        if ((key & J_B) && !won()) {
            do joker = (joker + 1) % 5; while (joker && used[joker]);
        }
        if (key & J_SELECT) roman = !roman;
        if (key & J_START) new_game();
        waitpadup();
    }
}
