# Sibun Romanum — TypeScript Edition

A browser-based TypeScript port of Sibun Romanum. The game rules follow the supplied Python implementation:

- 5×5 board, initially filled with random values I–V.
- Place the NEXT value (I–IV) on a field. Values above VII wrap to zero; VII locks a field.
- Orthogonal neighbors receive I for a placed II, or II for a placed III/IV.
- A locked neighbor changes moss → ochre → terracotta → zero.
- Four one-use jokers can replace NEXT. Clicking the selected joker again cancels the selection.
- Toggle Roman and Arabic numerals.

## Build

Requires Node.js and npm.

```sh
npm install
npm run build
```

Then open `index.html` in a modern browser. The TypeScript compiler writes `dist/main.js`.

No web server is needed: `dist/main.js` is loaded as a classic script, so `index.html` also works when opened directly from disk.

## License

MIT — Copyright (c) 2019–2026 Andreas Strauch.
