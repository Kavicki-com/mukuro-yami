// Corta os efeitos (água e barril) gerados no Gemini Omni em um arquivo por som: mono, 48 kHz, 16 bits.
// uso: node tools/cortar_efeitos.js <pasta de saída>
const fs = require('fs'), path = require('path');
const ORIG = path.join(__dirname, '../docs/sons/amostras_efeitos/originais');
// nome: [arquivo, procura o começo a partir de, fim, limiar do começo em dB, sumiço no fim em s]
const CORTES = {
  agua_cai_0: ['agua', 0.79, 2.70, -26, 0.5], agua_cai_1: ['agua', 3.76, 5.70, -26, 0.5],
  agua_afunda_0: ['agua', 6.45, 7.65, -48, 0.2],
  agua_passo_0: ["passos", 1.15, 1.60, -40, 0.15], agua_passo_1: ["passos", 3.15, 3.60, -40, 0.15], agua_passo_2: ["passos", 5.15, 5.60, -40, 0.15],
  agua_passo_3: ["passos", 7.15, 7.60, -40, 0.15], agua_passo_4: ["passos", 9.15, 9.60, -40, 0.15],
  barril_quebra_0: ['barril', 0.65, 2.50, -30, 0.4], barril_quebra_1: ['barril', 4.10, 6.10, -30, 0.4], barril_quebra_2: ['barril', 7.70, 9.70, -30, 0.4],
};
function le(nome) {
  const b = fs.readFileSync(path.join(ORIG, nome + '.wav')); let o = 12, sr = 48000, ch = 2;
  while (o < b.length - 8) {
    const id = b.toString('latin1', o, o + 4), n = b.readUInt32LE(o + 4);
    if (id === 'fmt ') { ch = b.readUInt16LE(o + 10); sr = b.readUInt32LE(o + 12); }
    if (id === 'data') {
      const q = Math.floor(Math.min(n, b.length - o - 8) / (2 * ch)), x = new Float32Array(q);
      for (let i = 0; i < q; i++) { for (let c = 0; c < ch; c++) x[i] += b.readInt16LE(o + 8 + (i * ch + c) * 2) / 32768 / ch; }
      return { x, sr };
    }
    o += 8 + n + (n & 1);
  }
}
const som = { agua: le('agua'), barril: le('barril'), passos: le('passos') };
const db = (x, a, n) => { let s = 0; for (let i = a; i < a + n; i++) s += (x[i] || 0) ** 2; return 10 * Math.log10(s / n + 1e-10); };
const saida = process.argv[2]; fs.mkdirSync(saida, { recursive: true });
for (const nome in CORTES) {
  const [arq, de, ate, lim, some] = CORTES[nome], { x, sr } = som[arq], w = Math.floor(sr * 0.005);
  let a = Math.floor(de * sr); const z = Math.floor(ate * sr);
  while (a < z && db(x, a, w) < lim) a += w;
  a = Math.max(0, a - Math.floor(sr * 0.004));
  const n = z - a, y = x.slice(a, z); let pico = 0;
  for (const v of y) pico = Math.max(pico, Math.abs(v));
  const g = 0.89 / pico, fi = sr * 0.003, fo = some * sr, b = Buffer.alloc(44 + n * 2);
  b.write('RIFF', 0); b.writeUInt32LE(36 + n * 2, 4); b.write('WAVEfmt ', 8); b.writeUInt32LE(16, 16); b.writeUInt16LE(1, 20); b.writeUInt16LE(1, 22);
  b.writeUInt32LE(sr, 24); b.writeUInt32LE(sr * 2, 28); b.writeUInt16LE(2, 32); b.writeUInt16LE(16, 34); b.write('data', 36); b.writeUInt32LE(n * 2, 40);
  for (let i = 0; i < n; i++) b.writeInt16LE(Math.round(y[i] * g * Math.min(1, i / fi, (n - i) / fo) * 32767), 44 + i * 2);
  fs.writeFileSync(path.join(saida, nome + '.wav'), b);
  console.log(nome, 'de', (a / sr).toFixed(3), 'dura', (n / sr).toFixed(2), 'ganho', (20 * Math.log10(g)).toFixed(1) + ' dB');
}
