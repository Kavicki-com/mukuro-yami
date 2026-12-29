// Gera godot/sistema/planta.gd: a planta que a tela de mapa (godot/interface/mapa_tela.gd) desenha.
// Rodar na raiz do projeto:  node tools/planta_godot.js
//
// De onde vem cada coisa:
//  - POSIÇÃO e tamanho de cada sala na grade da região: a tabela PLANTA abaixo, FEITA À MÃO (1 casa = 1 tela,
//    esquemática). Parte dos desenhos aprovados em docs/mapa_novo/<regiao>.json e kyoto_ampliada.json, com as
//    20 salas novas encaixadas. Não sai das portas: os laços das salas não fecham geometricamente.
//  - Nome, portas (quem liga com quem, queda só de ida), lanterna, Jizō, chefe, sensei etc.: lidos dos .tscn.
//  - Pontos das regiões sobre a pintura do Japão (art_map, 1536x864): tabela JAPAO, com os pontos do mapa geral
//    do HTML (MAPP). A rota liga os pontos em linha reta, na ordem da viagem, como lá.
// O script confere: toda sala de godot/salas está na PLANTA (e vice-versa), nenhuma sala fica por cima de
// outra, e avisa quando duas salas ligadas por porta não são vizinhas na grade (a ligação vira um risco).
// Sala nova: pôr a linha dela em PLANTA e rodar de novo.

const fs = require('fs'), path = require('path');
const DIR = 'godot/salas/', SAIDA = 'godot/sistema/planta.gd';

// id da região, nome, ponto na pintura, deslocamento da etiqueta do nome (em px da tela)
// Os pontos são os do mapa geral do jogo em HTML (MAPP, game/index.html): Kyoto, Osaka, Himeji (lá "O bambuzal
// de Kobe"), Onomichi, Iwakuni, Miyajima e Fukuoka. O HTML tem um ponto só para o prólogo inteiro (Kyoto):
// Bambuzal, Vila, Casa de chá e Ponte foram repartidos em linha reta entre Kyoto e Osaka.
const JAPAO = [
  ['ky', 'Estrada de Kyoto', [1430, 150], [-123, -54]],
  ['bb', 'Bambuzal', [1398, 170], [50, 30]],
  ['vi', 'Vila dos arrozais', [1366, 190], [-99, -33]],
  ['ch', 'Casa de chá', [1334, 210], [70, 45]],
  ['po', 'Ponte da névoa', [1302, 230], [75, 75]],
  ['os', 'Osaka', [1270, 250], [-40, 55]],
  ['ko', 'Himeji', [1100, 215], [-80, -8]],
  ['on', 'Onomichi', [960, 330], [45, 38]],
  ['iw', 'Iwakuni', [740, 375], [-20, -42]],
  ['mi', 'Miyajima', [860, 388], [20, 45]],
  ['fu', 'Fukuoka', [150, 560], [95, -10]],
];
// a rota, como no HTML: linha reta de ponto em ponto, na ordem da viagem
const ROTA = JAPAO.map(r => r[2]);

// sala: [coluna, linha, largura, altura] em telas; 's' no fim = sala secreta (não aparece como vizinha)
const PLANTA = {
  ky: { ky1: [0, 2, 3, 1], ky2: [3, 1, 4, 2], ky3: [7, 1, 2, 2], ky4: [9, 2, 3, 2], ky8: [7, 3, 2, 1], ky9: [12, 2, 2, 1],
    ky5: [14, 2, 3, 1], ky6: [9, 1, 6, 1], ky10: [11, 0, 2, 1], ky7: [15, 1, 2, 1, 's'] },
  bb: { bb1: [0, 2, 3, 1], bb9: [3, 2, 2, 1], bb2: [5, 1, 2, 2], bb7: [3, 1, 2, 1, 's'], bb3: [7, 2, 1, 2], bb4: [8, 3, 3, 1],
    bb5: [9, 2, 2, 1], bb6: [7, 1, 4, 1], bb8: [8, 0, 3, 1] },
  vi: { vi1: [0, 3, 3, 1], vi2: [3, 1, 2, 3], vi7: [1, 1, 2, 1, 's'], vi8: [3, 0, 1, 1], vi3: [5, 3, 3, 1], vi9: [8, 3, 2, 1],
    vi10: [8, 2, 2, 1], vi6: [5, 1, 5, 1], vi4: [10, 0, 1, 4], vi5: [11, 0, 2, 1] },
  ch: { ch1: [0, 2, 3, 1], ch9: [1, 1, 2, 1], ch7: [1, 0, 2, 1, 's'], ch2: [3, 0, 2, 3], ch6: [5, 0, 4, 1], ch10: [9, 0, 1, 1], ch3: [5, 2, 2, 1],
    ch4: [6, 3, 2, 1], ch8: [8, 3, 2, 1], ch5: [10, 0, 1, 4] },
  po: { po1: [0, 0, 2, 1], po2: [2, 0, 3, 1], po8: [0, 1, 2, 1], po6: [0, 2, 5, 1], po3: [5, 0, 2, 3], po7: [7, 0, 2, 1, 's'],
    po4: [7, 2, 3, 1], po9: [10, 2, 2, 1], po5: [12, 2, 2, 1] },
  os: { os1: [0, 1, 2, 1], os2: [2, 0, 2, 2], os11: [4, 1, 2, 1], os3: [6, 1, 3, 1], os4: [9, 1, 1, 2], os5: [6, 2, 3, 1],
    os8: [4, 2, 2, 1, 's'], os7: [4, 0, 7, 1], os10: [11, 0, 2, 1, 's'], os6: [10, 1, 2, 1], os9: [12, 1, 2, 1], os12: [14, 1, 1, 1] },
  ko: { ko1: [0, 3, 2, 1], ko10: [0, 2, 2, 1, 's'], ko2: [2, 2, 2, 2], ko3: [4, 3, 2, 1], ko11: [6, 3, 2, 1], ko5: [4, 2, 4, 1],
    ko4: [8, 1, 1, 3], ko6: [9, 1, 2, 1], ko9: [9, 2, 2, 1, 's'], ko8: [8, 0, 2, 1], ko12: [10, 0, 1, 1], ko7: [11, 0, 1, 2] },
  on: { on1: [0, 0, 2, 1], on2: [2, 0, 2, 3], on10: [4, 0, 2, 1, 's'], on3: [4, 1, 2, 1], on11: [4, 2, 2, 1], on6: [2, 3, 4, 1],
    on4: [6, 1, 1, 4], on5: [7, 4, 2, 1], on9: [8, 3, 2, 1, 's'], on12: [9, 4, 2, 1], on7: [11, 4, 2, 1], on8: [13, 4, 2, 1], on13: [15, 4, 1, 1] },
  iw: { iw1: [0, 1, 2, 1], iw9: [0, 2, 2, 1, 's'], iw2: [2, 1, 2, 2], iw3: [4, 1, 4, 1], iw4: [4, 2, 4, 1], iw5: [8, 0, 1, 3],
    iw10: [9, 0, 2, 1], iw6: [11, 0, 2, 1], iw8: [11, 1, 2, 1, 's'], iw7: [13, 0, 3, 1], iw11: [16, 0, 1, 1] },
  mi: { mi1: [0, 2, 2, 1], mi8: [0, 1, 2, 1, 's'], mi2: [2, 1, 2, 2], mi7: [4, 1, 4, 1], mi9: [5, 0, 2, 1], mi3: [4, 2, 3, 1],
    mi4: [7, 2, 1, 2], mi10: [8, 3, 2, 1], mi5: [10, 3, 3, 1], mi6: [13, 3, 2, 1] },
  fu: { fu1: [0, 3, 2, 1], fu10: [0, 2, 2, 1, 's'], fu2: [2, 2, 2, 2], fu3: [4, 3, 3, 1], fu9: [4, 2, 3, 1], fu11: [5, 1, 2, 1],
    fu4: [7, 1, 1, 3], fu12: [8, 1, 2, 1], fu6: [10, 1, 2, 1], fu5: [10, 2, 2, 1], fu8: [10, 0, 2, 1], fu7: [12, 0, 1, 2] },
};

// Regiões já remontadas (29/12/2026): a posição e o tamanho vêm da proposta aprovada (dados.js); as secretas continuam as mesmas
const REMONTADAS = ['ky', 'bb', 'vi', 'ch', 'po', 'os', 'ko', 'on', 'iw', 'mi', 'fu'];
for (const g of require('../docs/mapa_novo/proposta_geral/dados.js').REGIOES) {
  const r = g.id.toLowerCase(); if (!REMONTADAS.includes(r)) continue;
  const topo = Math.min(...g.salas.split('\n').map(l => +l.match(/ (-?\d+),(-?\d+),/)[2]));
  for (const l of g.salas.split('\n')) { const [, id, x, y, w, h] = l.match(/^(\w+) (-?\d+),(-?\d+),(\d+),(\d+)/); const k = id.toLowerCase(); PLANTA[r][k] = [+x, +y - topo, +w, +h, ...(PLANTA[r][k][4] ? ['s'] : [])]; }
}

// ---------- leitura dos .tscn ----------
const ids = fs.readdirSync(DIR).filter(f => /^[a-z]{2}\d+\.tscn$/.test(f)).map(f => f.slice(0, -5));
const S = {};
for (const id of ids) {
  const t = fs.readFileSync(DIR + id + '.tscn', 'utf8').replace(/\r/g, '');
  const blocos = t.split(/\n(?=\[)/);
  const ext = {};
  for (const b of blocos) { const m = b.match(/^\[ext_resource .*path="([^"]+)" id="([^"]+)"\]/); if (m) ext[m[2]] = m[1]; }
  const cab = b => { const l = b.split('\n')[0]; return { n: (l.match(/name="([^"]+)"/) || [])[1], p: (l.match(/parent="([^"]+)"/) || [])[1], i: (l.match(/instance=ExtResource\("([^"]+)"\)/) || [])[1], no: /^\[node /.test(l) }; };
  const pos = b => { const m = b.match(/^position = Vector2\(([-\d.e]+), ([-\d.e]+)\)/m); return m ? [+m[1], +m[2]] : [0, 0]; };
  const prop = (b, k) => (b.match(new RegExp('^' + k + ' = "?([^"\\n]*)"?', 'm')) || [])[1];
  const raiz = blocos.find(b => cab(b).no && !cab(b).p);
  const pecas = blocos.find(b => cab(b).n == 'Pecas');
  const B = Buffer.from(pecas.match(/PackedByteArray\("([^"]*)"\)/)[1], 'base64');
  let x0 = 1e9, y0 = 1e9, x1 = -1e9, y1 = -1e9;
  for (let i = 2; i + 12 <= B.length; i += 12) { const x = B.readInt16LE(i), y = B.readInt16LE(i + 2); x0 = Math.min(x0, x); y0 = Math.min(y0, y); x1 = Math.max(x1, x); y1 = Math.max(y1, y); }
  const X0 = Math.max(0, x0);   // a coluna -1 é a parede de fora
  const r = { nome: prop(raiz, 'nome') || id.toUpperCase(), no: cab(raiz).n, px: [X0 * 64, y0 * 64, (x1 + 1 - X0) * 64, (y1 + 1 - y0) * 64], portas: [], entradas: {}, tem: {} };
  for (const b of blocos) {
    const c = cab(b); if (!c.no || !c.n) continue;
    const sc = (b.match(/^script = ExtResource\("([^"]+)"\)/m) || [])[1];
    const arq = path.basename(ext[sc] || ext[c.i] || '');
    const p = pos(b);
    if (c.p == 'Entradas') r.entradas[c.n] = p;
    if (arq == 'porta.gd' || arq == 'entrada.gd') r.portas.push({ no: c.n, dentro: arq == 'entrada.gd', x: p[0], y: p[1], destino: prop(b, 'destino') || '', entrada: prop(b, 'entrada') || '' });
    else if (arq == 'lanterna.tscn') r.tem.lanterna = true;
    else if (arq == 'jizo.gd' || arq == 'jizo_quebrado.gd') r.tem.jizo = 'jizo/' + id + '/' + c.n;
    else if (arq == 'chefe.tscn') r.tem.chefe = 'chefe_' + c.n.toLowerCase();
    else if (arq == 'sensei.gd') r.tem.sensei = true;
    else if (arq == 'ferreiro.gd') r.tem.ferreiro = true;
    else if (arq == 'velhinha.gd') r.tem.cha = true;
    else if (arq == 'cartografo.gd') r.tem.cartografo = true;
  }
  S[id] = r;
}

// ---------- conferência ----------
let erros = 0; const avisos = [];
const P = {};
JAPAO.forEach(([reg], i) => { for (const id in PLANTA[reg] || {}) { const v = PLANTA[reg][id]; P[id] = { r: i, x: v[0], y: v[1], w: v[2], h: v[3], sec: v[4] == 's' }; if (!id.startsWith(reg)) { console.log('ERRO: ' + id + ' está na região ' + reg); erros++; } } });
for (const id of ids) if (!P[id]) { console.log('FALTA NA PLANTA: ' + id + ' (' + S[id].nome + ')'); erros++; }
for (const id in P) if (!S[id]) { console.log('SOBRA NA PLANTA (não existe godot/salas/' + id + '.tscn): ' + id); erros++; }
const lst = Object.keys(P).filter(i => S[i]);
for (let i = 0; i < lst.length; i++) for (let j = i + 1; j < lst.length; j++) {
  const a = P[lst[i]], b = P[lst[j]]; if (a.r != b.r) continue;
  if (Math.min(a.x + a.w, b.x + b.w) > Math.max(a.x, b.x) && Math.min(a.y + a.h, b.y + b.h) > Math.max(a.y, b.y)) { console.log('ERRO: ' + lst[i] + ' e ' + lst[j] + ' ocupam a mesma casa'); erros++; }
}

// ---------- ligações ----------
// porta entre duas salas vizinhas: um ponto na parede comum; senão, um risco entre os pontos mais próximos
const lig = [], saidas = [], visto = {}, ancoras = {};
const limita = (v, a, b) => a > b ? (a + b) / 2 : Math.min(b, Math.max(a, v));
// onde o Mukuro está na sala a (px) quando usa a porta p, e a casa da grade que a proporção da sala daria
const lugar = (a, p, b) => { const v = S[b].portas.find(q => q.destino == a), e = v && S[a].entradas[v.entrada] || [p.x, p.y], x = S[a].px;
  return [limita(e[0], x[0], x[0] + x[2]), limita(e[1], x[1], x[1] + x[3])]; };
const casaX = (a, x) => P[a].x + P[a].w * (x - S[a].px[0]) / S[a].px[2];
// âncora: o marcador do Mukuro, neste ponto da sala, cai neste ponto da grade (a bolinha da porta)
const ancorar = (s, px, g) => (ancoras[s] = ancoras[s] || []).push([...px, ...g]);
const meio = (a0, a1, b0, b1) => { const lo = Math.max(a0, b0), hi = Math.min(a1, b1); return hi > lo ? (lo + hi) / 2 : null; };
const perto = (a0, a1, b0, b1) => { const m = meio(a0, a1, b0, b1); if (m !== null) return [m, m]; return a1 <= b0 ? [a1, b0] : [a0, b1]; };
for (const a of lst) for (const p of S[a].portas) {
  const b = p.destino;
  if (!S[b]) { console.log('ERRO: ' + a + '.' + p.no + ' leva a "' + b + '", que não existe'); erros++; continue; }
  if (!P[b]) continue;
  if (P[a].r != P[b].r) {
    const L = p.x > S[a].px[0] + S[a].px[2] / 2 ? 'L' : 'O';
    saidas.push([a, L, JAPAO[P[b].r][0]]);
    continue;
  }
  const k = [a, b].sort().join('-');
  const volta = S[b].portas.some(q => q.destino == a);
  if (visto[k]) continue;
  visto[k] = true;
  const A = P[a], B_ = P[b];
  let p1, p2, vizinha = true;
  const my = meio(A.y, A.y + A.h, B_.y, B_.y + B_.h), mx = meio(A.x, A.x + A.w, B_.x, B_.x + B_.w);
  if (my !== null && (A.x + A.w == B_.x || B_.x + B_.w == A.x)) {
    // parede vertical comum; a porta fica na altura real dela dentro da sala A, presa ao trecho comum
    const lo = Math.max(A.y, B_.y), hi = Math.min(A.y + A.h, B_.y + B_.h);
    // o gatilho pode ser mais alto que a sala: a altura certa é a da entrada por onde se chega de B (o chão da passagem)
    const vem = S[b].portas.find(q => q.destino == a), ent = vem && S[a].entradas[vem.entrada];
    const fy = A.y + A.h * Math.min(1, Math.max(0, ((ent ? ent[1] - 32 : p.y) - S[a].px[1]) / S[a].px[3]));
    const y = hi - lo > 1 ? Math.min(hi - 0.5, Math.max(lo + 0.5, Math.floor(fy) + 0.5)) : (lo + hi) / 2;
    const x = A.x + A.w == B_.x ? B_.x : A.x; p1 = p2 = [x, y];
  } else if (mx !== null && (A.y + A.h == B_.y || B_.y + B_.h == A.y)) {
    // a bolinha fica entre os lugares reais da passagem nas duas salas, dentro do trecho comum
    const lo = Math.max(A.x, B_.x), hi = Math.min(A.x + A.w, B_.x + B_.w);
    const xb = S[b].entradas[p.entrada], xa = casaX(a, lugar(a, p, b)[0]);
    const x = limita(xb ? (xa + casaX(b, xb[0])) / 2 : xa, lo + 0.25, hi - 0.25);
    const y = A.y + A.h == B_.y ? B_.y : A.y; p1 = p2 = [x, y];
  } else {
    vizinha = false;
    const xs = perto(A.x, A.x + A.w, B_.x, B_.x + B_.w), ys = perto(A.y, A.y + A.h, B_.y, B_.y + B_.h);
    p1 = [xs[0], ys[0]]; p2 = [xs[1], ys[1]];
    avisos.push(a + ' -> ' + b + ' (' + p.no + '): não são vizinhas na grade; vira um risco');
  }
  lig.push([a, b, p1, p2, !volta]);
  ancorar(a, lugar(a, p, b), p1);
  if (S[b].entradas[p.entrada]) ancorar(b, S[b].entradas[p.entrada], p2);
}

// ---------- saída ----------
const v2 = p => `Vector2(${+p[0].toFixed(3)}, ${+p[1].toFixed(3)})`;
const q = s => JSON.stringify(s);
let o = `extends RefCounted
## Planta do mapa: onde cada sala fica na grade da região dela, o que tem nela e as ligações entre as salas.
## GERADO por tools/planta_godot.js (node tools/planta_godot.js). Não editar aqui: a posição de cada sala
## fica na tabela PLANTA daquele script; nomes, portas e objetos são lidos dos .tscn.
## A tela que desenha isto é interface/mapa_tela.gd.

## arte do Japão (assets/interface/art_map.webp): tamanho em que os pontos foram medidos
const ARTE := Vector2(1536, 864)

## as 11 regiões na ordem do jogo: ponto na pintura e para onde vai a etiqueta do nome
const REGIOES := [
`;
JAPAO.forEach(([id, nome, pt, et], i) => {
  const chefe = lst.filter(s => P[s].r == i && S[s].tem.chefe).map(s => S[s].tem.chefe)[0] || '';
  o += `\t{"id": ${q(id)}, "nome": ${q(nome)}, "ponto": ${v2(pt)}, "etiqueta": ${v2(et)}, "chefe": ${q(chefe)}},\n`;
});
o += `]

## a rota de Kyoto a Fukuoka: linha reta de ponto em ponto, como no mapa do HTML
const ROTA := [${ROTA.map(v2).join(', ')}]

## sala: r = região, x y w h = casa na grade (1 casa = 1 tela), px = retângulo real da sala em pixels,
## no = nome do nó raiz (a visita fica em Mapa.feito["visitou/<no>"]), tem = o que aparece como ícone
const SALAS := {
`;
for (const id of lst) {
  const a = P[id], s = S[id];
  const tem = Object.entries(s.tem).map(([k, v]) => `${q(k)}: ${v === true ? 'true' : q(v)}`).join(', ');
  o += `\t${q(id)}: {"r": ${a.r}, "nome": ${q(s.nome)}, "no": ${q(s.no)}, "x": ${a.x}, "y": ${a.y}, "w": ${a.w}, "h": ${a.h}, "px": Rect2(${s.px.join(', ')}), "secreta": ${a.sec}, "tem": {${tem}}},\n`;
}
o += `}

## [sala, sala, ponto, ponto, só de ida]: pontos iguais = porta na parede comum; diferentes = risco entre as duas
const LIGACOES := [
`;
for (const l of lig) o += `\t[${q(l[0])}, ${q(l[1])}, ${v2(l[2])}, ${v2(l[3])}, ${l[4]}],\n`;
o += `]

## sala: [[ponto da porta em pixels da sala, ponto da porta na grade], ...]: o marcador do Mukuro passa por eles
const PORTAS := {
`;
for (const s in ancoras) o += `\t${q(s)}: [${ancoras[s].map(n => `[${v2(n)}, ${v2(n.slice(2))}]`).join(', ')}],\n`;
o += `}

## [sala, lado ("L" leste, "O" oeste), região para onde a porta leva]
const SAIDAS := [
`;
for (const s of saidas) o += `\t[${q(s[0])}, ${q(s[1])}, ${q(s[2])}],\n`;
o += `]
`;

console.log(`${ids.length} salas em godot/salas, ${lst.length} na planta, ${lig.length} ligações, ${saidas.length} portas entre regiões.`);
if (avisos.length) console.log('Avisos (' + avisos.length + '):\n  ' + avisos.join('\n  '));
if (erros) { console.log(erros + ' ERRO(S): planta.gd NÃO foi gravado.'); process.exit(1); }
const antes = fs.existsSync(SAIDA) ? fs.readFileSync(SAIDA, 'utf8') : '';
if (antes != o) fs.writeFileSync(SAIDA, o);
console.log(antes != o ? 'Gravado ' + SAIDA : SAIDA + ' já estava em dia.');
