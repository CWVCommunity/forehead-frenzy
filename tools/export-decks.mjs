// Writes decks.json from the DECKS list in index.html.
// Run from the repository root: node tools/export-decks.mjs
import { readFileSync, writeFileSync } from "node:fs";

const html = readFileSync(new URL("../index.html", import.meta.url), "utf8");
const start = html.indexOf("const DESCRIBE");
const end = html.indexOf("];", html.indexOf("const DECKS")) + 2;
const DECKS = new Function(html.slice(start, end) + "; return DECKS;")();
const out = DECKS.map(d => ({
  id: d.id, name: d.name, tagline: d.tag, rule: d.rule,
  background: d.bg, text: d.fg, cards: d.cards
}));
writeFileSync(new URL("../decks.json", import.meta.url), JSON.stringify(out, null, 2) + "\n");
console.log(out.map(d => `${d.name}: ${d.cards.length}`).join(", "),
  "| total", out.reduce((n, d) => n + d.cards.length, 0));
