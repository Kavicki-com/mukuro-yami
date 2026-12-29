// Confere a proposta: sobreposição, portas encostadas e ordem dos poderes.
const {REGIOES, HISTORIA, PONTES, DA} = require("./dados.js"); const S = {}, L = []; let erros = 0; const er = t => { erros++; console.log("ERRO", t); };
const liga = s => s.split(",").map(t => { const m = t.match(/^(\w+)([->])(\w+)(?: (\w+))?$/); if (!m) er(t); return {a: m[1], b: m[3], um: m[2] === ">", g: m[4]}; });
for (const r of REGIOES) { r.salas.split("\n").forEach(l => { const m = l.match(/^(\w+) (-?\d+),(-?\d+),(\d+),(\d+)\|(.+)\|(.+)$/); if (!m) return er(l); S[m[1]] = {r: r.id, x: +m[2], y: +m[3], w: +m[4], h: +m[5]}; });
  for (const l of liga(r.lig)) { L.push(l); const a = S[l.a], b = S[l.b]; if (!a || !b) { er(l.a + l.b); continue; }
    const ox = Math.min(a.x+a.w, b.x+b.w) - Math.max(a.x, b.x), oy = Math.min(a.y+a.h, b.y+b.h) - Math.max(a.y, b.y);
    if (!((ox === 0 && oy > 0) || (oy === 0 && ox > 0))) er(`${l.a} e ${l.b} não encostam (${ox},${oy})`); } }
const ids = Object.keys(S);
for (const i of ids) for (const j of ids) if (i < j && S[i].r === S[j].r) { const a = S[i], b = S[j]; if (a.x < b.x+b.w && b.x < a.x+a.w && a.y < b.y+b.h && b.y < a.y+a.h) er(`${i} sobrepõe ${j}`); }
L.push(...liga(HISTORIA), ...PONTES.map(p => ({a: p[0], b: p[1], g: p[2]})));
const anda = (ini, tem) => { const v = new Set([ini]); tem = new Set(tem); for (let m = true; m;) { m = false; for (const i of v) if (DA[i] && !tem.has(DA[i])) { tem.add(DA[i]); m = true; }
  for (const l of L) { const ok = !l.g || l.g === "at" || tem.has(l.g); if (!ok) continue; if (v.has(l.a) && !v.has(l.b) && l.g !== "at") { v.add(l.b); m = true; } if (v.has(l.b) && !v.has(l.a) && !l.um) { v.add(l.a); m = true; } } } return {v, tem}; };
const {v} = anda("KY1", []); ids.filter(i => !v.has(i)).forEach(i => er("inalcançável " + i));
// em cada etapa da história (poderes ganhos até ali), de toda sala alcançável dá para voltar ao começo?
const ordem = ["pd","ar","parede","veu","garca"];
for (let n = 0; n <= 5; n++) { const tem = ordem.slice(0, n), da = {...DA}; for (const k in DA) if (ordem.indexOf(DA[k]) >= n) delete DA[k];
  const alc = anda("KY1", tem).v; for (const i of alc) if (!anda(i, [...tem, "chave"]).v.has("KY1")) er(`etapa ${n}: preso em ${i}`); console.log("etapa", n, "alcança", alc.size); Object.assign(DA, da); }
const alta = ids.filter(i => S[i].h > 1).length; console.log(ids.length, "salas,", alta, "com 2+ telas de altura; erros:", erros);
const fs = require("fs"), d = __dirname + "/../../../godot/salas/"; for (const i of ids) if (!fs.existsSync(d + i.toLowerCase() + ".tscn")) console.log("não existe hoje:", i);
fs.readdirSync(d).filter(f => /^[a-z]{2}\d+\.tscn$/.test(f)).forEach(f => { if (!S[f.slice(0,-5).toUpperCase()]) console.log("faltou:", f); });
