// Corta as gravações aprovadas (docs/sons/amostras_vozes) em uma fala por arquivo, em godot/assets/sons/vozes.
// Tempos em segundos, tirados das pausas de cada gravação; as respirações ficaram de fora.
// Uso, na raiz do projeto: node tools/cortar_vozes.js
const fs = require('fs'), DE = 'docs/sons/amostras_vozes/', PARA = 'godot/assets/sons/vozes/';
const V = {
  mukuro: ['mukuro_neno', { ataque: [[0, .54], [1.68, 2.39], [3.09, 4.38]], forte: [[5.69, 8.26]], dor: [[8.98, 9.87], [11.39, 12.59]], morte: [[13.46, 16.23]] }],
  hotaru: ['hotaru_leda_2_mais_nova', { mukuro: [[0, .92]], cuidado: [[1.92, 3.41]], riso: [[4.05, 4.88], [8.33, 9.15]], susto: [[7.43, 7.64]], consegui: [[9.88, 10.9]], choro: [[11.73, 13.3], [13.67, 14.38], [15.06, 16.36], [16.93, 18.64]] }],
  inimigo: ['inimigo_riko', { ataque: [[0, .54], [1.3, 2.73], [3.46, 3.74]], dor: [[4.41, 4.69], [5.85, 7.14]], morte: [[7.79, 10.24]] }],
  grande: ['grande_algenib', { ataque: [[0, 2.6], [3.48, 4.68], [5.74, 6.16]], dor: [[6.86, 7.46], [8.07, 9.4]], morte: [[10.06, 13.09]] }],
  kunoichi: ['kunoichi_zephyr', { ataque: [[0, .11], [1.26, 1.56], [2.49, 3.12]], dor: [[4.03, 4.11], [5.17, 5.36]], morte: [[6.48, 7.95]] }],
  fantasma: ['fantasma_enceladus', { ataque: [[.05, 1.79], [3.5, 5.11]], dor: [[6.81, 8.11], [8.47, 9.75]], morte: [[14.52, 16.59]] }],
  sumo: ['chefe_oiwa_charon', { entrada: [[.02, 3.11]], ataque: [[5.41, 6.24], [8.33, 10.51]], dor: [[12.84, 13.46]], morte: [[14.73, 16.18]] }],
  assassino: ['chefe_mukade_sami', { entrada: [[.01, 1.91]], ataque: [[4.94, 5.4], [6.15, 6.36]], dor: [[7.33, 7.5]], morte: [[10.44, 12.61]] }],
  rival: ['chefe_ryuga_orus', { entrada: [[0, 1.35]], ataque: [[2.73, 3.04], [3.76, 4.55]], dor: [[5.47, 5.76]], morte: [[7.33, 9.16]] }],
  feiticeiro: ['chefe_yomikage_algieba', { entrada: [[.26, 2.94]], ataque: [[4.15, 5], [6.03, 7.58]], dor: [[8.38, 9.34]], morte: [[10.47, 13.98]] }],
  ninja: ['chefe_kagero_kira', { entrada: [[0, 1.87]], ataque: [[3.2, 3.45], [4.05, 4.38]], dor: [[4.87, 5.11]], morte: [[7.31, 9.14]] }],
};
fs.mkdirSync(PARA, { recursive: true });
let n = 0;
for (const q in V) {
  const b = fs.readFileSync(DE + V[q][0] + '.wav'), sr = b.readUInt32LE(24), tot = (b.length - 44) >> 1;
  for (const tipo in V[q][1]) V[q][1][tipo].forEach(([a, z], i) => {
    const x0 = Math.max(0, Math.round((a - .03) * sr)), x1 = Math.min(tot, Math.round((z + .1) * sr)), m = x1 - x0;
    const y = new Float32Array(m); let pico = 1e-6;
    for (let j = 0; j < m; j++) { y[j] = b.readInt16LE(44 + 2 * (x0 + j)) / 32768; pico = Math.max(pico, Math.abs(y[j])); }
    const g = Math.min(.89 / pico, 8), ent = .008 * sr, sai = .08 * sr, o = Buffer.alloc(44 + 2 * m);
    b.copy(o, 0, 0, 44); o.writeUInt32LE(36 + 2 * m, 4); o.writeUInt32LE(2 * m, 40);
    for (let j = 0; j < m; j++) o.writeInt16LE(Math.round(y[j] * g * Math.min(1, j / ent, (m - j) / sai) * 32767), 44 + 2 * j);
    fs.writeFileSync(`${PARA}${q}_${tipo}_${i}.wav`, o); n++;
  });
}
console.log(n, 'falas em', PARA);
