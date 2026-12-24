// Renderiza a música do jogo em HTML (game/index.html, linhas 624-678 e 1129-1352) em arquivos WAV que
// emendam em laço, para o Godot tocar. Nada é composto aqui: notas, volumes, filtros e envelopes são os do
// HTML, e o sequenciador (musStep) foi copiado quase linha a linha.
// uso: node tools/musica.js                 -> grava tudo em godot/assets/sons/musica
//      node tools/musica.js ky final       -> só esses temas
//      node tools/musica.js --mede          -> lê os WAV gravados e imprime a tabela de medidas
//      node tools/musica.js --notas         -> confere a afinação das melodias nos WAV gravados
// Cada tema é uma volta do laço de 8 compassos com a trilha no peso 1 e o andamento parado no alvo. A cauda
// (cordas, eco) que passa do fim é somada no começo, então o fim continua no começo.
const fs = require('fs'), path = require('path');
const SAIDA = path.join(__dirname, '../godot/assets/sons/musica');
const SR = 44100;          // o navegador do HTML roda a 44,1 ou 48 kHz; a corda (ks) e o eco dependem da taxa
const MUS_VOL = 0.11;      // l.625
const REV_G = 0.22;        // l.636 (AU.revMusG)
const MASTER = 0.9;        // l.630
const DRONE_REF = 0.04;    // nível com que o zumbido é gravado (o de exploração, l.1245-1246)
const DRONE_SOMBRIO_REF = 0.045 * 0.35;   // parte sombria: nível de Fukuoka × .35 (l.678)

/* ---------- acaso com semente fixa (no HTML é Math.random: só mexe no timbre, nunca nas notas) ---------- */
function semente(a) {
  return function () {
    a |= 0; a = a + 0x6D2B79F5 | 0; let t = Math.imul(a ^ a >>> 15, 1 | a);
    t = t + Math.imul(t ^ t >>> 7, 61 | t) ^ t; return ((t ^ t >>> 14) >>> 0) / 4294967296;
  };
}
let rnd = semente(1);

/* ---------- compressor do navegador: só o ganho fixo de compensação (makeup) ----------
   DynamicsCompressor do Chromium: curva estática com joelho, e ganho de saída = (1/curva(1))^0,6.
   A música sozinha fica abaixo do limiar (ver "pico antes do compressor" na tabela), então o que sobra do
   compressor (-14 dB, 4:1, joelho 30) e do limitador (-3 dB, 20:1, joelho 0) é esse ganho fixo. */
function compensacao(thrDb, kneeDb, ratio) {
  const lin = d => Math.pow(10, d / 20), dbv = x => 20 * Math.log10(x), thr = lin(thrDb);
  const curva = (x, k) => x < thr ? x : thr + (1 - Math.exp(-k * (x - thr))) / k;
  const incl = (x, k) => { const x2 = x * 1.001; return (dbv(curva(x2, k)) - dbv(curva(x, k))) / (dbv(x2) - dbv(x)); };
  let k = 5;
  if (kneeDb > 0) {
    const x = lin(thrDb + kneeDb); let a = 0.1, b = 10000;
    for (let i = 0; i < 15; i++) { k = Math.sqrt(a * b); if (incl(x, k) < 1 / ratio) b = k; else a = k; }
  }
  const joelho = lin(thrDb + kneeDb), yJoelhoDb = dbv(curva(joelho, k));
  const sat = x => x < joelho ? curva(x, k) : lin(yJoelhoDb + (dbv(x) - (thrDb + kneeDb)) / ratio);
  return Math.pow(1 / sat(1), 0.6);
}
const COMP = compensacao(-14, 30, 4) * compensacao(-3, 0, 20);

/* ---------- filtro biquad do WebAudio (lowpass tem o Q em dB; bandpass, Q direto) ---------- */
function coef(tipo, f, q) {
  const w0 = 2 * Math.PI * Math.min(f, SR * 0.499) / SR, c = Math.cos(w0), s = Math.sin(w0);
  let al, b0, b1, b2;
  if (tipo === 'lowpass') { al = s / (2 * Math.pow(10, q / 20)); b0 = (1 - c) / 2; b1 = 1 - c; b2 = b0; }
  else { al = s / (2 * q); b0 = al; b1 = 0; b2 = -al; }
  const a0 = 1 + al; return [b0 / a0, b1 / a0, b2 / a0, -2 * c / a0, (1 - al) / a0];
}
// filtra no lugar; fq(i) opcional devolve a frequência na amostra i (atualizada a cada 16 amostras)
function filtra(x, tipo, f, q, fq) {
  let k = coef(tipo, f, q), x1 = 0, x2 = 0, y1 = 0, y2 = 0;
  for (let i = 0; i < x.length; i++) {
    if (fq && (i & 15) === 0) k = coef(tipo, fq(i), q);
    const v = x[i], y = k[0] * v + k[1] * x1 + k[2] * x2 - k[3] * y1 - k[4] * y2;
    x2 = x1; x1 = v; y2 = y1; y1 = y; x[i] = y;
  }
  return x;
}
// env() do HTML (l.640): 0,0001 -> pico em a (rampa exponencial) -> 0,0001 em a+d
function env(u, a, pico, d) {
  if (u < a) return 0.0001 * Math.pow(pico / 0.0001, u / a);
  if (u < a + d) return pico * Math.pow(0.0001 / pico, (u - a) / d);
  return 0.0001;
}

/* ---------- mesa: seco e mandada de eco, em estéreo, com a volta do laço ---------- */
let M = null;
function mesa(L) { M = { L, sL: new Float64Array(L), sR: new Float64Array(L), eL: new Float64Array(L), eR: new Float64Array(L) }; }
// soma um som mono a partir do tempo t: pan (-1..1, null = mono no centro), eco = quanto vai para o eco
function poe(buf, t, pan, eco) {
  let gl = 1, gr = 1;
  if (pan != null) { const x = (pan + 1) / 2 * Math.PI / 2; gl = Math.cos(x); gr = Math.sin(x); }   // StereoPanner, entrada mono
  const L = M.L; let j = ((Math.round(t * SR) % L) + L) % L;
  for (let i = 0; i < buf.length; i++) {
    const v = buf[i];
    M.sL[j] += v * gl; M.sR[j] += v * gr;
    if (eco) { M.eL[j] += v * gl * eco; M.eR[j] += v * gr * eco; }
    if (++j === L) j = 0;
  }
}

/* ---------- instrumentos (l.641-672 e 1188-1213) ---------- */
let NB = null, CACHE = {};
function nz(t, dur, tipo, f0, f1, q, pico, a, eco) {
  a = a || 0.005;
  const n = Math.floor((dur + a + 0.05) * SR), b = new Float64Array(n);
  const vel = 0.8 + rnd() * 0.4, ini = rnd() * 1.5 * SR, nd = dur * SR;
  for (let i = 0; i < n; i++) {
    const p = ini + i * vel, p0 = Math.floor(p);
    if (p0 + 1 >= NB.length) break;                 // o ruído do HTML tem 2 s e não repete: acabou, calou
    b[i] = NB[p0] + (NB[p0 + 1] - NB[p0]) * (p - p0);
  }
  filtra(b, tipo, f0, q, f1 ? i => f0 * Math.pow(f1 / f0, Math.min(i, nd) / nd) : null);
  for (let i = 0; i < n; i++) b[i] *= env(i / SR, a, pico, dur);
  poe(b, t, null, eco ? 1 : 0);
}
function tri(p) { p -= Math.floor(p); return p < 0.25 ? 4 * p : p < 0.75 ? 2 - 4 * p : 4 * p - 4; }
function osc(t, tipo, f0, f1, dur, pico, a, eco) {
  a = a || 0.004;
  const n = Math.floor((dur + a + 0.05) * SR), b = new Float64Array(n); let ph = 0;
  for (let i = 0; i < n; i++) {
    const u = i / SR, f = f1 ? f0 * Math.pow(f1 / f0, Math.min(u, dur) / dur) : f0;
    b[i] = (tipo === 'sine' ? Math.sin(2 * Math.PI * ph) : tri(ph)) * env(u, a, pico, dur);
    ph += f / SR;
  }
  poe(b, t, null, eco ? 1 : 0);
}
// Karplus-Strong (l.645-651), copiado
function ks(freq, bright, decay, dur, buzz) {
  const key = [freq | 0, bright, decay, buzz].join();
  if (CACHE[key]) return CACHE[key];
  const N = Math.round(SR / freq), len = Math.floor(SR * dur), d = new Float32Array(len);
  const r = new Float32Array(N); for (let i = 0; i < N; i++) r[i] = rnd() * 2 - 1;
  for (let p = 0; p < 3 - bright * 2; p++) for (let i = 1; i < N; i++) r[i] = (r[i] + r[i - 1]) * .5;
  let idx = 0;
  for (let i = 0; i < len; i++) { const nx = (idx + 1) % N; const v = r[idx]; let o = v; if (buzz) o = Math.tanh(v * 3) * .6 + v * .4; d[i] = o; r[idx] = (v + r[nx]) * .5 * decay; idx = nx; }
  for (let i = 0; i < Math.min(len, 200); i++) d[i] += (rnd() * 2 - 1) * (1 - i / 200) * .35;
  CACHE[key] = d; return d;
}
// mpluck (l.652-658, sempre "dark"): koto ou shamisen de fundo, com eco cheio
function mpluck(t, f, vol, timbre, pan) {
  const src = timbre === 'sham' ? ks(f, .78, .995, .85, 1) : ks(f, .38, .998, 1.6, 0);
  let b;
  if (timbre !== 'sham' && rnd() < 0.12) {          // oshi-de: a velocidade sobe de 1 a 1,02 entre 0,18 e 0,42 s
    const o = []; let p = 0;
    for (let i = 0; ; i++) {
      const p0 = Math.floor(p); if (p0 + 1 >= src.length) break;
      o.push(src[p0] + (src[p0 + 1] - src[p0]) * (p - p0));
      const u = i / SR; p += u < 0.18 ? 1 : u < 0.42 ? 1 + 0.02 * (u - 0.18) / 0.24 : 1.02;
    }
    b = Float64Array.from(o);
  } else b = Float64Array.from(src);
  filtra(b, 'lowpass', Math.min(3400, f * 10), 1);
  for (let i = 0; i < b.length; i++) b[i] *= vol;
  poe(b, t, pan || 0, 1);
}
function shamHit(ts, f, vol, acc, pan) {
  const b = Float64Array.from(ks(f, .98, .9935, 1.5, 1)), g = vol * (acc === 3 ? 1.5 : acc === 2 ? 1.18 : .76);
  filtra(b, 'lowpass', Math.min(5600, f * 14 + 1800), 1);
  for (let i = 0; i < b.length; i++) b[i] *= g;
  poe(b, ts, pan || 0, acc === 3 ? 0.13 : 0);
  nz(ts, acc === 3 ? .11 : .04, acc >= 2 ? 'lowpass' : 'bandpass', acc === 3 ? 2400 : acc === 2 ? 1600 : 2700,
    acc >= 2 ? 300 : 1500, acc >= 2 ? .8 : 2, vol * (acc === 3 ? .8 : acc === 2 ? .45 : .4), .001, acc === 3);
  if (acc === 3) mpluck(ts, f / 2, vol * .45, 'sham', pan);
}
function shamRun(ts, R, root, oct, vol, pan, dir, n, span) {
  const up = [0, 1, 2, 3, 5, 6, 7, 8, 10, 11];
  for (let i = 0; i < n; i++) {
    const k = n === 1 ? 0 : Math.round(i * (up.length - 1) / (n - 1));
    const deg = root + (dir > 0 ? up[k] : up[up.length - 1 - k]);
    shamHit(ts + span * i / n, nfR(R, deg, oct), vol * (.72 + .5 * i / Math.max(1, n - 1)), i === n - 1 ? 2 : 1, pan);
  }
}
function shamTrem(ts, f, vol, pan, n, span) {
  for (let i = 0; i < n; i++) shamHit(ts + span * i / n, f, vol * (.7 + .55 * i / Math.max(1, n - 1)), i === n - 1 ? 2 : 1, pan);
}
function taiko(t, vol, size) {
  size = size || 1; const f = 88 / size;
  osc(t, 'sine', f * 1.6, f, .08, vol * .9, .002, false); osc(t + .004, 'sine', f, f * .62, .55 * size, vol, .004, true);
  nz(t, .05, 'lowpass', 900, 300, .7, vol * .6, .001, false); nz(t, .18 * size, 'bandpass', 180, 120, 1.2, vol * .35, .003, false);
}
function kaKi(t, vol) { nz(t, .035, 'bandpass', 1150, 720, 2.4, vol, .001, false); osc(t, 'triangle', 620, 460, .035, vol * .3, .001, false); }
// shakuhachi (l.664-669), sempre "dark"
function shaku(t, f, dur, vol) {
  const n = Math.floor((dur + 0.05) * SR), b = new Float64Array(n); let p1 = 0, p2 = 0;
  for (let i = 0; i < n; i++) {
    const u = i / SR;
    const sobe = u < .14 ? .965 * Math.pow(1 / .965, u / .14) : 1;                       // entra por baixo
    const cai = u < dur * .82 ? 1 : u < dur ? Math.pow(.982, (u - dur * .82) / (dur * .18)) : .982;   // cai no fim (só a fundamental)
    const prof = u < dur * .35 ? 0 : u < dur * .75 ? f * .010 * (u - dur * .35) / (dur * .4) : f * .010;
    const lfo = Math.sin(2 * Math.PI * 4.4 * u) * prof;
    b[i] = tri(p1) + .25 * Math.sin(2 * Math.PI * p2);
    p1 += (f * (u < .14 ? sobe : cai) + lfo) / SR; p2 += (f * 2 * sobe + lfo) / SR;
  }
  filtra(b, 'lowpass', f * 3, 1);
  for (let i = 0; i < n; i++) {
    const u = i / SR;
    b[i] *= u < .12 ? .0001 * Math.pow(vol / .0001, u / .12) : u < dur * .7 ? vol :
      u < dur * .85 ? vol * Math.pow(.7, (u - dur * .7) / (dur * .15)) :
        u < dur ? vol * .7 * Math.pow(.0001 / (vol * .7), (u - dur * .85) / (dur * .15)) : .0001;
  }
  poe(b, t, null, 1);
  nz(t, dur * .9, 'bandpass', f * 1.7, f * 1.5, 5, vol * .16, .08, true);
}
function rin(t, vol, f) {
  const g = Math.min(220, (f || 820) * .32); osc(t, 'sine', g, g * .66, .5, vol * 1.5, .002, true);
  nz(t, .05, 'bandpass', g * 2.6, g * 1.5, 1.6, vol * .8, .001, false);
}

/* ---------- a música (l.1138-1352), copiada ---------- */
const MU = { ctx: 'explore', reg: 0, sd: 60 / 78 / 4, w: { exp: 0, bat: 0, boss: 0, fin: 0 } };
function nfR(R, d, o) { const sc = R.sc, n = sc[((d % 5) + 5) % 5] + 12 * (Math.floor(d / 5) + (o || 0)) + R.tr; return 146.83 * Math.pow(2, n / 12); }
const MU_REG = [
  { n: 'Estrada de Kyoto', tr: -2, sc: [0, 1, 5, 7, 8], bpm: 78, lead: 'shaku', arp: [0, 6, 10, 14], rin: 0, heart: 2, sham: .27,
    ch: [0, 0, 1, 3, 0, 1, 4, 0],
    mel: [[8, 3], [7, 1], [6, 2], [5, 2], [6, 3], [7, 1], [8, 2], [7, 2], [6, 3], [5, 1], [3, 2], [5, 2], [6, 3], [5, 1], [3, 2], [2, 2]] },
  { n: 'Bambuzal', tr: -3, sc: [0, 1, 5, 6, 10], bpm: 70, lead: 'shaku', arp: [0, 6, 10], rin: 0, heart: 2, sham: .1, knock: 1,
    ch: [0, 1, 0, 3, 0, 1, 4, 0],
    mel: [[6, 3], [null, 1], [5, 2], [3, 2], [5, 3], [null, 1], [7, 3], [6, 1], [5, 2], [null, 2], [3, 3], [5, 1], [6, 2], [5, 2], [3, 2], [null, 2]] },
  { n: 'Vila dos arrozais', tr: 0, sc: [0, 1, 5, 7, 8], bpm: 88, lead: 'koto', arp: [0, 4, 6, 10, 12, 14], rin: 0, heart: 1, sham: .2, groove: 1,
    ch: [0, 1, 3, 1, 0, 3, 1, 0],
    mel: [[7, 2], [6, 1], [5, 1], [6, 2], [8, 2], [7, 2], [6, 2], [5, 2], [3, 2], [5, 2], [6, 2], [7, 2], [8, 2], [7, 1], [6, 1], [5, 2], [3, 2], [5, 2]] },
  { n: 'Casa de chá', tr: -2, sc: [0, 1, 5, 7, 8], bpm: 64, lead: 'koto', arp: [0, 6, 10], rin: 1, heart: 0, low: 1, sham: .08,
    ch: [0, 1, 3, 1, 0, 4, 1, 0],
    mel: [[6, 3], [5, 1], [6, 2], [null, 2], [7, 3], [6, 1], [5, 2], [3, 2], [5, 3], [6, 1], [7, 2], [6, 2], [5, 3], [3, 1], [5, 2], [null, 2]] },
  { n: 'Ponte da névoa', tr: 2, sc: [0, 1, 5, 7, 8], bpm: 62, lead: 'shaku', arp: [0, 10], rin: 1, heart: 0, low: 1, sham: .07,
    ch: [0, 0, 1, 3, 0, 0, 1, 0],
    mel: [[5, 3], [6, 1], [null, 2], [7, 2], [6, 3], [5, 1], [null, 2], [3, 2], [5, 3], [6, 1], [7, 2], [6, 2], [5, 3], [3, 1], [2, 2], [null, 2]] },
  { n: 'Osaka', tr: -2, sc: [0, 1, 6, 7, 10], bpm: 100, lead: 'sham', arp: [0, 4, 6, 10, 12, 14], rin: 0, heart: 1, groove: 1,
    ch: [0, 0, 1, 3, 0, 1, 3, 1],
    mel: [[7, 1], [6, 1], [5, 1], [6, 1], [8, 2], [7, 2], [6, 1], [5, 1], [3, 2], [5, 2], [6, 1], [7, 1], [8, 2], [7, 2], [6, 2], [5, 2], [3, 1], [5, 1], [6, 2], [null, 2], [3, 2]] },
  { n: 'Kobe / Himeji', tr: 0, sc: [0, 1, 5, 7, 8], bpm: 86, lead: 'koto', arp: [0, 6, 10, 14], rin: 1, heart: 1, sham: .15, groove: 1,
    ch: [0, 1, 3, 1, 0, 1, 4, 0],
    mel: [[8, 3], [7, 1], [6, 2], [null, 2], [7, 3], [6, 1], [5, 2], [3, 2], [6, 3], [7, 1], [8, 2], [7, 2], [6, 3], [5, 1], [3, 2], [5, 2]] },
  { n: 'Okayama / Onomichi', tr: -2, sc: [0, 1, 5, 6, 10], bpm: 90, lead: 'sham', arp: [0, 4, 6, 10, 14], rin: 0, heart: 1, sway: 1, groove: 1,
    ch: [0, 1, 3, 1, 0, 1, 4, 0],
    mel: [[7, 2], [6, 2], [5, 2], [null, 2], [6, 2], [7, 2], [8, 2], [7, 2], [6, 2], [5, 2], [3, 2], [5, 2], [6, 2], [5, 2], [3, 2], [null, 2]] },
  { n: 'Iwakuni', tr: 2, sc: [0, 1, 5, 7, 8], bpm: 88, lead: 'koto', arp: [0, 4, 6, 10, 14], rin: 0, heart: 1, sham: .15, groove: 1,
    ch: [0, 3, 1, 3, 0, 1, 4, 0],
    mel: [[8, 2], [7, 1], [6, 1], [7, 2], [8, 2], [null, 2], [7, 2], [6, 2], [5, 2], [3, 2], [5, 2], [6, 2], [7, 2], [6, 1], [5, 1], [3, 2], [5, 2], [null, 2]] },
  { n: 'Miyajima', tr: 5, sc: [0, 1, 5, 7, 8], bpm: 68, lead: 'shaku', arp: [0, 6, 10], rin: 2, heart: 0, low: 1, sham: .07,
    ch: [0, 1, 0, 3, 0, 1, 4, 0],
    mel: [[7, 3], [null, 1], [6, 2], [5, 2], [null, 2], [8, 3], [7, 1], [6, 2], [null, 2], [7, 3], [6, 1], [5, 2], [3, 2], [5, 2], [null, 2], [7, 2]] },
  { n: 'Fukuoka', tr: 1, sc: [0, 1, 6, 7, 8], bpm: 72, lead: 'shaku', arp: [0, 6, 10], rin: 1, heart: 1, low: 1, sham: .09, dark: 1,
    ch: [0, 0, 1, 0, 0, 3, 1, 0],
    mel: [[6, 3], [null, 1], [5, 2], [3, 2], [null, 2], [8, 3], [7, 1], [6, 2], [null, 2], [5, 3], [3, 1], [2, 2], [null, 2], [3, 4], [null, 2]] }];
MU_REG.forEach(R => { R.melMap = {}; let pos = 0; R.mel.forEach(([d, du]) => { R.melMap[Math.round(pos * 4)] = [d, du]; pos += du; }); });
const MU_RIFF = [0, 0, -1, 1, 0, 1, 6, 5, 0, 0, -1, 1, 3, 1, 1, 0, 0, 0, -1, 1, 0, 1, 6, 5, 8, 6, 6, 5, 3, 5, 1, 3];
const MU_TANTAN = [3, 1, 1, 2, 1, 1, 2, 1, 3, 1, 1, 2, 1, 2, 1, 2];
const MU_BAT_CH = [0, 0, 1, 0, 0, 0, 1, 3];
const MU_TAIKO_BAT = ['X...x...X...x...', 'X.....x.X...x...', 'X...x...X..xX...', 'X...x...XX..x...'];
const MU_TAIKO_BOSS = ['X...X...XX..X...', 'X..xX...X...X.x.', 'XX......X...X...', 'X...XX..X..xXX..'];
const MU_FIN_MEL = {}; [[6, 3], [5, 1], [null, 2], [5, 2], [3, 2], [null, 2], [8, 3], [7, 1], [6, 2], [null, 2], [5, 3], [3, 1], [2, 2], [null, 2], [3, 4]].reduce((p, e) => { MU_FIN_MEL[p * 4] = e; return p + e[1]; }, 0);
function musStep(s, ts) {
  const bar = Math.floor(s / 16) % 8, b16 = s % 16, w = MU.w;
  const R = MU_REG[MU.reg], ch = R.ch[bar], tones = [ch, ch + 2, ch + 4, ch + 5];
  const sw = b16 % 2 ? MU.sd * .1 : 0;
  /* ---- exploração / título: tema da região ---- */
  if (w.exp > .03) {
    const v = w.exp;
    const m = R.melMap[bar * 16 + b16];
    if (m && m[0] != null) {
      const f = nfR(R, m[0], R.low ? -1 : 0), du = MU.sd * 4 * m[1];
      if (R.lead === 'shaku') shaku(ts + sw, f, du * .94, .15 * v);
      else if (R.lead === 'sham') shamHit(ts + sw, f, .2 * v, 3, .18);
      else {
        mpluck(ts + sw, f, .19 * v, 'koto', -.1);
        if (m[1] >= 3) mpluck(ts + sw + MU.sd * 6, nfR(R, m[0] - 5, R.low ? -1 : 0), .065 * v, 'koto', -.3);
      }
    }
    const ai = R.arp.indexOf(b16);
    if (ai >= 0) mpluck(ts + sw, nfR(R, tones[ai % 4], -1), .08 * v, 'koto', -.32);
    if (b16 === 0) mpluck(ts, nfR(R, ch, -1), .26 * v, 'koto', 0);
    if (b16 === 10 && bar % 2) mpluck(ts + sw, nfR(R, ch + 1, -1), .1 * v, 'koto', 0);
    {
      const acc = MU_TANTAN[b16], tit = MU.ctx === 'title';
      if ((R.groove || tit) && (bar === 3 || bar === 7) && b16 >= 12) {
        if (b16 === 12) shamRun(ts + sw, R, ch, 0, (tit ? .16 : R.lead === 'sham' ? .15 : .13) * v, .26, bar === 3 ? 1 : -1, 6, MU.sd * 4);
      }
      else if (!R.groove && R.sham && bar === 6 && b16 >= 12) {
        if (b16 === 12) shamRun(ts + sw, R, ch, 0, R.sham * .95 * v, .26, 1, 4, MU.sd * 4);
      }
      else if (R.lead === 'sham' || R.groove || tit) {
        const deg = acc >= 2 ? (b16 % 8 === 6 ? ch + 4 : b16 === 14 ? ch + 2 : ch) : ch;
        if (!(R.lead === 'sham' && R.melMap[bar * 16 + b16]))
          shamHit(ts + sw, nfR(R, deg, 0), (tit ? .19 : R.lead === 'sham' ? .175 : .16) * v, acc, .26);
      }
      else if (R.sham >= .14) {
        shamHit(ts + sw, nfR(R, acc >= 2 && b16 % 8 === 6 ? ch + 4 : ch, 0), R.sham * .78 * v, acc, .26);
      }
      else if (R.sham && bar % 2 === 0 && (b16 === 0 || b16 === 2 || b16 === 4 || b16 === 8 || b16 === 10 || b16 === 12))
        shamHit(ts + sw, nfR(R, ch, 0), R.sham * 1.15 * v, acc, .26);
    }
    if (MU.ctx === 'title' && (b16 === 0 || b16 === 8)) taiko(ts, b16 === 0 ? .34 * v : .22 * v, 1.5);
    else if (R.heart && b16 === 0 && bar % R.heart === 0) taiko(ts, .2 * v, 1.45);
    if (R.groove && (b16 === 6 || b16 === 14)) kaKi(ts + sw, .032 * v);
    if (R.knock && b16 === 13 && bar % 2) kaKi(ts + sw, .035 * v);
    if (R.rin && b16 === 0 && bar % (R.rin === 2 ? 4 : 8) === 0) rin(ts, .045 * v, R.rin === 2 ? 523 : 587);
    if (bar === 6 && b16 === 12) {
      mpluck(ts, nfR(R, 7, 0), .05 * v, 'koto', .35);
      mpluck(ts + MU.sd * 4, nfR(R, 6, 0), .04 * v, 'koto', .35);
    }
  }
  /* ---- batalha / chefe: faixa própria ---- */
  const bw = w.bat + w.boss;
  if (bw > .03) {
    const heavy = w.boss, root = MU_BAT_CH[bar], ph = bar % 4;
    const rd = MU_RIFF[(bar % 2) * 16 + b16], acc = MU_TANTAN[b16];
    const dyn = .8 + .36 * (b16 / 15) + (ph === 3 ? .1 : 0);
    const stop = ph === 3 && b16 >= (heavy > .5 ? 6 : 8) && b16 < 14;
    const runUp = ph === 1 && b16 >= 12, runDn = (ph === 2 || (heavy > .5 && ph === 0)) && b16 >= 12;
    if (stop) { }
    else if (ph === 3 && b16 === 14) {
      shamHit(ts + sw, nfR(R, root, 0), (.24 + .06 * heavy) * bw, 3, .25);
      taiko(ts + sw, (.5 + .16 * heavy) * bw, 1.8);
    }
    else if (ph === 3 && b16 === 15)
      shamTrem(ts + sw, nfR(R, root, 0), (.16 + .04 * heavy) * bw, .25, 3, MU.sd);
    else if (runUp) { if (b16 === 12) shamRun(ts + sw, R, root, 0, (.15 + .04 * heavy) * bw, .25, 1, 8, MU.sd * 4); }
    else if (runDn) { if (b16 === 12) shamRun(ts + sw, R, root, heavy > .5 ? -1 : 0, (.15 + .04 * heavy) * bw, .25, -1, 8, MU.sd * 4); }
    else if (ph === 0 && b16 === 8)
      shamTrem(ts + sw, nfR(R, root + (rd >= 0 ? rd : 0), 0), (.17 + .045 * heavy) * bw * dyn, .25, 4, MU.sd);
    else shamHit(ts + sw, nfR(R, root + (acc >= 2 && rd >= 0 ? rd : 0), 0), (.2 + .05 * heavy) * bw * dyn, acc, .25);
    if (!stop && b16 % 2 === 0) mpluck(ts + sw, nfR(R, root, -1), b16 % 4 === 0 ? .2 * bw : .11 * bw, 'koto', -.2);
    if (!stop && b16 === 12 && bar % 2) mpluck(ts + sw, nfR(R, root + 6, -1), .11 * bw, 'koto', -.35);
    const pat = (heavy > .5 ? MU_TAIKO_BOSS : MU_TAIKO_BAT)[ph], c = pat[b16];
    if (!stop && !(ph === 3 && b16 === 14)) {
      if (c === 'X') taiko(ts + sw, (.42 + .14 * heavy) * bw, heavy > .5 && b16 % 8 === 0 ? 1.75 : 1.3);
      else if (c === 'x') taiko(ts + sw, .26 * bw, .95);
    }
    if (!stop && (b16 === 6 || b16 === 14)) kaKi(ts + sw, .05 * bw);
    if (bar % 4 === 3 && b16 === 0) shaku(ts, nfR(R, 6, 0), MU.sd * 8, .11 * bw);
    if (heavy > .5 && b16 === 0 && bar % 4 === 0) rin(ts, .05 * heavy, 392);
  }
  /* ---- chefe final: tema do Yomikage ---- */
  if (w.fin > .03) {
    const v = w.fin;
    const m = MU_FIN_MEL[bar * 16 + b16];
    if (m && m[0] != null) shaku(ts, nfR(R, m[0], -1), MU.sd * 4 * m[1] * .96, .155 * v);
    const stop = (bar === 3 && b16 >= 8 && b16 < 14) || (bar === 7 && b16 >= 6 && b16 < 14);
    const dyn = .82 + .3 * (b16 / 15);
    if (b16 === 0) taiko(ts, .48 * v, 1.9);
    if (!stop && b16 === 10 && bar % 2) taiko(ts + sw, .26 * v, 1.45);
    if (stop) { }
    else if ((bar === 3 || bar === 7) && b16 === 14) {
      shamHit(ts + sw, nfR(R, 0, -1), .21 * v, 3, .2); taiko(ts + sw, .52 * v, 1.9);
    }
    else if ((bar === 3 || bar === 7) && b16 === 15)
      shamTrem(ts + sw, nfR(R, 0, -1), .14 * v, .2, 3, MU.sd);
    else if (bar === 2 && b16 >= 12) { if (b16 === 12) shamRun(ts + sw, R, 0, -1, .135 * v, .2, -1, 6, MU.sd * 4); }
    else if (bar === 6 && b16 >= 12) { if (b16 === 12) shamRun(ts + sw, R, 0, -1, .135 * v, .2, 1, 6, MU.sd * 4); }
    else if (bar === 4 && b16 === 8)
      shamTrem(ts + sw, nfR(R, 0, -1), .15 * v, .2, 4, MU.sd);
    else {
      const acc = MU_TANTAN[b16];
      if (b16 % 2 === 0 || b16 === 7 || b16 === 15)
        shamHit(ts + sw, nfR(R, b16 % 8 < 4 ? 0 : 1, b16 % 8 < 4 ? -1 : 0), .13 * v * dyn, acc, .2);
    }
    if (b16 === 0 && bar % 4 === 0) rin(ts, .06 * v, 311);
    if (bar === 7 && b16 === 14) kaKi(ts + sw, .03 * v);
  }
}

/* ---------- eco (l.635-636): convolução com ruído de 1,8 s, depois passa-baixa em 2000 Hz ---------- */
const TW = {};
function fft(re, im, inv) {
  const n = re.length;
  let t = TW[n];
  if (!t) { t = TW[n] = { c: new Float64Array(n / 2), s: new Float64Array(n / 2) }; for (let i = 0; i < n / 2; i++) { t.c[i] = Math.cos(2 * Math.PI * i / n); t.s[i] = Math.sin(2 * Math.PI * i / n); } }
  for (let i = 1, j = 0; i < n; i++) {
    let b = n >> 1; for (; j & b; b >>= 1) j ^= b; j ^= b;
    if (i < j) { let x = re[i]; re[i] = re[j]; re[j] = x; x = im[i]; im[i] = im[j]; im[j] = x; }
  }
  for (let len = 2; len <= n; len <<= 1) {
    const h = len >> 1, p = n / len;
    for (let i = 0; i < n; i += len) for (let k = 0; k < h; k++) {
      const c = t.c[k * p], s = inv ? t.s[k * p] : -t.s[k * p], a = i + k, b = a + h;
      const xr = re[b] * c - im[b] * s, xi = re[b] * s + im[b] * c;
      re[b] = re[a] - xr; im[b] = im[a] - xi; re[a] += xr; im[a] += xi;
    }
  }
  if (inv) for (let i = 0; i < n; i++) { re[i] /= n; im[i] /= n; }
}
let IR = null; const IRF = {};
function resposta() {
  if (IR) return IR;
  const r = semente(1868), L2 = Math.floor(SR * 1.8), d = [new Float64Array(L2), new Float64Array(L2)]; let pot = 0;
  for (let c = 0; c < 2; c++) { let lp = 0; for (let i = 0; i < L2; i++) { lp += (r() * 2 - 1 - lp) * .22; d[c][i] = lp * Math.pow(1 - i / L2, 2.6); pot += d[c][i] * d[c][i]; } }
  // ConvolverNode.normalize (padrão ligado): deixa a resposta com RMS de -58 dB (0,00125), corrigido pela taxa
  const esc = 0.00125 * (44100 / SR) / Math.sqrt(pot / (2 * L2));
  for (let c = 0; c < 2; c++) for (let i = 0; i < L2; i++) d[c][i] *= esc;
  return IR = d;
}
// convolução em que o que passa do fim volta para o começo (o laço em regime)
function eco(x, canal) {
  const ir = resposta()[canal], L = x.length; let n = 1; while (n < L + ir.length) n <<= 1;
  const k = n + ':' + canal;
  if (!IRF[k]) { const hr = new Float64Array(n), hi = new Float64Array(n); hr.set(ir); fft(hr, hi, false); IRF[k] = [hr, hi]; }
  const [hr, hi] = IRF[k], re = new Float64Array(n), im = new Float64Array(n); re.set(x); fft(re, im, false);
  for (let i = 0; i < n; i++) { const a = re[i] * hr[i] - im[i] * hi[i]; im[i] = re[i] * hi[i] + im[i] * hr[i]; re[i] = a; }
  fft(re, im, true);
  const y = new Float64Array(L); for (let i = 0; i < L + ir.length; i++) y[i % L] += re[i];
  return y;
}
// filtro em regime no laço: aquece no último segundo e roda a volta
function filtraLaco(x, tipo, f, q) {
  const k = coef(tipo, f, q), L = x.length; let x1 = 0, x2 = 0, y1 = 0, y2 = 0;
  const y = new Float64Array(L);
  for (let i = -SR; i < L; i++) {
    const v = x[(i + L) % L], o = k[0] * v + k[1] * x1 + k[2] * x2 - k[3] * y1 - k[4] * y2;
    x2 = x1; x1 = v; y2 = y1; y1 = o; if (i >= 0) y[i] = o;
  }
  return y;
}
// seco × 0,11 + eco × 0,22, tudo × 0,9 e o ganho fixo do compressor. Devolve [E, D] e o pico antes do compressor
function mixa(sL, sR, eL, eR, ganho) {
  const rL = filtraLaco(eco(eL, 0), 'lowpass', 2000, 1), rR = filtraLaco(eco(eR, 1), 'lowpass', 2000, 1);
  const L = sL.length, oL = new Float64Array(L), oR = new Float64Array(L); let pre = 0;
  for (let i = 0; i < L; i++) {
    const a = (sL[i] * MUS_VOL + rL[i] * REV_G) * MASTER * ganho, b = (sR[i] * MUS_VOL + rR[i] * REV_G) * MASTER * ganho;
    pre = Math.max(pre, Math.abs(a), Math.abs(b)); oL[i] = a * COMP; oR[i] = b * COMP;
  }
  return { oL, oR, pre };
}
function grava(nome, oL, oR, sr) {
  const n = oL.length, b = Buffer.alloc(44 + n * 4);
  b.write('RIFF', 0); b.writeUInt32LE(36 + n * 4, 4); b.write('WAVEfmt ', 8); b.writeUInt32LE(16, 16); b.writeUInt16LE(1, 20); b.writeUInt16LE(2, 22);
  b.writeUInt32LE(sr, 24); b.writeUInt32LE(sr * 4, 28); b.writeUInt16LE(4, 32); b.writeUInt16LE(16, 34); b.write('data', 36); b.writeUInt32LE(n * 4, 40);
  const q = v => Math.max(-32768, Math.min(32767, Math.round(v * 32767)));
  for (let i = 0; i < n; i++) { b.writeInt16LE(q(oL[i]), 44 + i * 4); b.writeInt16LE(q(oR[i]), 46 + i * 4); }
  fs.mkdirSync(SAIDA, { recursive: true }); fs.writeFileSync(path.join(SAIDA, nome + '.wav'), b);
}

/* ---------- temas ---------- */
// nome do arquivo: [trilha, região (índice de MU_REG), BPM]. Os BPM de título, batalha, chefe e final são os de musTick (l.1234-1235).
// Batalha e chefe usam a escala da região, então há um arquivo por escala; regiões de escala igual dividem o arquivo.
const PREFIXO = ['ky', 'bb', 'vi', 'ch', 'po', 'os', 'ko', 'on', 'iw', 'mi', 'fu'];
const TEMAS = { titulo: ['title', 0, 84] };
PREFIXO.forEach((p, i) => { TEMAS[p] = ['exp', i, MU_REG[i].bpm]; });
// batalha: ky serve à Casa de chá, vi a Kobe, po a Iwakuni (mesma escala e transposição)
for (const p of ['ky', 'bb', 'vi', 'po', 'os', 'on', 'mi', 'fu']) TEMAS['batalha_' + p] = ['bat', PREFIXO.indexOf(p), 146];
// chefe: só onde há chefe (Osaka, Kobe/Himeji, Onomichi, Iwakuni); o Yomikage tem o tema "final", na escala de Fukuoka
for (const p of ['os', 'ko', 'on', 'iw']) TEMAS['chefe_' + p] = ['boss', PREFIXO.indexOf(p), 156];
TEMAS.final = ['fin', 10, 100];

function tema(nome) {
  const [trilha, reg, bpm] = TEMAS[nome];
  rnd = semente(1000 + Object.keys(TEMAS).indexOf(nome)); CACHE = {};
  NB = new Float32Array(SR * 2); for (let i = 0; i < NB.length; i++) NB[i] = rnd() * 2 - 1;
  MU.reg = reg; MU.sd = 60 / bpm / 4; MU.ctx = trilha === 'title' ? 'title' : 'explore';
  MU.w = { exp: 0, bat: 0, boss: 0, fin: 0 }; MU.w[trilha === 'title' ? 'exp' : trilha] = 1;
  mesa(Math.round(128 * MU.sd * SR));
  let t = 0; for (let s = 0; s < 128; s++) { musStep(s, t); t += MU.sd; }
  const { oL, oR, pre } = mixa(M.sL, M.sR, M.eL, M.eR, 1);
  grava(nome, oL, oR, SR);
  return pre;
}

/* ---------- zumbido contínuo (drone, l.673-678) ----------
   Afinação fixa, não segue a região e nunca para: fica em arquivo próprio, tocado por baixo de qualquer tema.
   50 s cabem um número inteiro de ciclos de 49, 49,3, 73,42 e 98 Hz. Gravado no nível .04; o Godot ajusta. */
function tabelaSerra() {
  // serra do Chromium: série de Fourier com 1023 parciais numa tabela de 2048, normalizada pelo pico
  const t = new Float64Array(2048); let mx = 0;
  for (let i = 0; i < 2048; i++) { let v = 0; for (let n = 1; n < 1024; n++) v += (n % 2 ? 1 : -1) * 2 / (n * Math.PI) * Math.sin(2 * Math.PI * n * i / 2048); mx = Math.max(mx, Math.abs(v)); }
  return 1 / mx;
}
function serra(f, N, esc) {
  // só as parciais abaixo de 8 kHz: depois vem o passa-baixa de 320 Hz
  const K = Math.floor(8000 / f), b = new Float64Array(N), per = SR / f;
  const tb = new Float64Array(8192);
  for (let i = 0; i < 8192; i++) { let v = 0; for (let n = 1; n <= K; n++) v += (n % 2 ? 1 : -1) * 2 / (n * Math.PI) * Math.sin(2 * Math.PI * n * i / 8192); tb[i] = v * esc; }
  for (let i = 0; i < N; i++) { const p = (i / per) % 1 * 8192, p0 = Math.floor(p); b[i] = tb[p0] + (tb[(p0 + 1) & 8191] - tb[p0]) * (p - p0); }
  return b;
}
function drone(nome, vozes, ref) {
  const T = 50, N = T * SR, x = new Float64Array(N), esc = tabelaSerra();
  for (const [tipo, f] of vozes) {
    const fl = Math.round(f * T) / T;       // número inteiro de ciclos no laço
    if (tipo === 'saw') { const s = serra(fl, N, esc); for (let i = 0; i < N; i++) x[i] += s[i]; }
    else for (let i = 0; i < N; i++) x[i] += tri(i * fl / SR);
  }
  const d = filtraLaco(x, 'lowpass', 320, 1);
  const { oL, oR, pre } = mixa(d, d, d, d, ref);
  // metade da taxa (22,05 kHz): acima de 2 kHz não sobra nada. Passa-baixa de 127 pontos antes de tirar uma amostra sim, outra não
  const h = []; for (let k = -63; k <= 63; k++) h.push((k === 0 ? 0.45 : Math.sin(Math.PI * 0.45 * k) / (Math.PI * k)) * (0.5 + 0.5 * Math.cos(Math.PI * k / 64)));
  const meia = o => { const y = new Float64Array(N / 2); for (let i = 0; i < N / 2; i++) { let v = 0; for (let k = -63; k <= 63; k++) v += h[k + 63] * o[(2 * i - k + N) % N]; y[i] = v; } return y; };
  grava(nome, meia(oL), meia(oR), SR / 2);
  return pre;
}
const DRONES = {
  drone: () => drone('drone', [['saw', 49], ['saw', 49.3], ['tri', 73.42], ['tri', 98]], DRONE_REF),
  // serra de 51,91 Hz com ganho .35 (vira 51,92 para fechar o laço de 50 s)
  drone_sombrio: () => drone('drone_sombrio', [['saw', 51.91]], DRONE_SOMBRIO_REF),
};

/* ---------- medidas ---------- */
function le(nome) {
  const b = fs.readFileSync(path.join(SAIDA, nome + '.wav')), sr = b.readUInt32LE(24), n = b.readUInt32LE(40) / 4;
  const l = new Float32Array(n), r = new Float32Array(n);
  for (let i = 0; i < n; i++) { l[i] = b.readInt16LE(44 + i * 4) / 32768; r[i] = b.readInt16LE(46 + i * 4) / 32768; }
  return { l, r, sr, n, bytes: b.length };
}
function mede(nomes) {
  const db = v => (20 * Math.log10(v + 1e-12)).toFixed(1);
  console.log('tema            dur(s)   MB   pico   pico dB  RMS dB  emenda  maior passo  RMS 1os 50ms  RMS ult. 50ms  dB');
  for (const nome of nomes) {
    const { l, r, sr, n, bytes } = le(nome); let pico = 0, s2 = 0, passo = 0;
    for (let i = 0; i < n; i++) {
      pico = Math.max(pico, Math.abs(l[i]), Math.abs(r[i])); s2 += l[i] * l[i] + r[i] * r[i];
      if (i) passo = Math.max(passo, Math.abs(l[i] - l[i - 1]), Math.abs(r[i] - r[i - 1]));
    }
    const emenda = Math.max(Math.abs(l[0] - l[n - 1]), Math.abs(r[0] - r[n - 1])), w = Math.floor(sr * 0.05);
    const rms = (a, z) => { let s = 0; for (let i = a; i < z; i++) s += l[i] * l[i] + r[i] * r[i]; return Math.sqrt(s / (2 * (z - a))); };
    console.log(nome.padEnd(15), (n / sr).toFixed(2).padStart(6), (bytes / 1048576).toFixed(1).padStart(5), pico.toFixed(3).padStart(6), db(pico).padStart(8),
      db(Math.sqrt(s2 / (2 * n))).padStart(7), emenda.toFixed(4).padStart(7), passo.toFixed(4).padStart(11), db(rms(0, w)).padStart(13), db(rms(n - w, n)).padStart(14));
  }
}
// afinação. O pico do espectro é procurado a até ±1 semitom e meio da nota esperada (nfR), em passos de 3 cents.
// notas(false): em cada nota da melodia, no WAV gravado. O acompanhamento e a nota anterior tocam junto e podem
//   ganhar da melodia quando estão a um semitom (a escala tem dois pares de semitom).
// notas(true): cada nota da melodia tocada sozinha pelo mesmo instrumento, sem eco.
function pico(l, r, sr, a, n, f) {
  let mf = 0, mm = 0;
  for (let c = -150; c <= 150; c += 3) {
    const ff = f * Math.pow(2, c / 1200); let re = 0, im = 0;
    for (let i = 0; i < n; i++) { const w = 0.5 - 0.5 * Math.cos(2 * Math.PI * i / n), v = (l[a + i] + r[a + i]) * w, p = 2 * Math.PI * ff * i / sr; re += v * Math.cos(p); im += v * Math.sin(p); }
    const m = re * re + im * im; if (m > mm) { mm = m; mf = c; }
  }
  return mf;
}
function notas(sozinha) {
  console.log(sozinha ? 'CADA NOTA DA MELODIA SOZINHA (mesmo instrumento, sem acompanhamento nem eco)' : 'NO WAV GRAVADO (mistura completa)');
  console.log('tema   notas  maior desvio (cents)  fora de ±30 cents');
  for (const nome of [...PREFIXO, 'final']) {
    const [trilha, reg, bpm] = TEMAS[nome], R = MU_REG[reg], sd = 60 / bpm / 4, sopro = R.lead === 'shaku' || trilha === 'fin';
    const mapa = trilha === 'fin' ? MU_FIN_MEL : R.melMap, oit = trilha === 'fin' || R.low ? -1 : 0, arq = sozinha ? null : le(nome);
    let tot = 0, pior = 0; const fora = [];
    if (sozinha) { rnd = semente(1000 + Object.keys(TEMAS).indexOf(nome)); CACHE = {}; NB = new Float32Array(SR * 2); for (let i = 0; i < NB.length; i++) NB[i] = rnd() * 2 - 1; }
    for (const k in mapa) {
      const [d, du] = mapa[k]; if (d == null) continue; tot++;
      const f = nfR(R, d, oit), dur = sd * 4 * du; let mf;
      if (sozinha) {
        mesa(Math.round((dur + 2) * SR));
        if (sopro) shaku(0, f, dur * .94, .15); else if (R.lead === 'sham') shamHit(0, f, .2, 3, .18); else mpluck(0, f, .19, 'koto', -.1);
        mf = pico(M.sL, M.sR, SR, Math.floor((sopro ? 0.2 : 0.03) * SR), Math.floor(Math.min(dur * 0.75, 0.6) * SR), f);
      } else mf = pico(arq.l, arq.r, arq.sr, Math.floor((k * sd + (sopro ? 0.2 : 0.03)) * arq.sr), Math.floor(Math.min(dur * 0.75, 0.6) * arq.sr), f);
      pior = Math.max(pior, Math.abs(mf)); if (Math.abs(mf) > 30) fora.push(`passo ${k}: ${f.toFixed(1)} Hz, achou ${mf > 0 ? '+' : ''}${mf}`);
    }
    console.log(nome.padEnd(6), String(tot).padStart(5), String(pior).padStart(12), '         ', fora.join('; ') || '-');
  }
}

/* ---------- principal ---------- */
const args = process.argv.slice(2), todos = [...Object.keys(TEMAS), ...Object.keys(DRONES)];
if (args[0] === '--mede') mede(todos.filter(n => fs.existsSync(path.join(SAIDA, n + '.wav'))));
else if (args[0] === '--notas') { notas(false); notas(true); }
else {
  console.log('ganho fixo do compressor + limitador:', COMP.toFixed(3), '(' + (20 * Math.log10(COMP)).toFixed(2) + ' dB)');
  for (const nome of (args.length ? args : todos)) {
    const t0 = Date.now(), pre = TEMAS[nome] ? tema(nome) : DRONES[nome]();
    console.log(nome.padEnd(15), 'pico antes do compressor', pre.toFixed(3), '(' + (20 * Math.log10(pre)).toFixed(1) + ' dB; limiar -14)', ((Date.now() - t0) / 1000).toFixed(1) + ' s');
  }
}
