{
const $ = (s, n = document) => n.querySelector(s);
const esc = s => String(s).replace(/[&<>"']/g, c => `&#${c.charCodeAt(0)};`);
// as vozes e as músicas viram cenas também: ouvir o que há e decidir se fica
const NOMES = {ataque:"ataque",forte:"golpe forte",dor:"dor",morte:"morte",entrada:"entrada",mukuro:"chama o Mukuro",cuidado:"“cuidado!”",riso:"riso",susto:"susto",consegui:"“consegui!”",choro:"choro"};
const TUDO = [...CENAS];
TUDO.push(["Vozes", Object.entries(VOZES).flatMap(([nome, [k, falas]]) => Object.entries(falas).map(([f, n]) =>
  [`voz_${k}_${f}`, `${nome}: ${NOMES[f]}`, "Voz gerada por IA. Ouça e decida.", Array.from({length: n}, (_, i) => [n > 1 ? `Gravação ${i + 1}` : "Gravação", `v/${k}_${f}_${i} .8`]), "fica"]))]);
TUDO.push(["Músicas", Object.entries(MUSICAS).map(([k, nome]) => [`mus_${k}`, nome, "Música feita por script. Ouça e decida.", [["Música atual", `m/${k} .9`]], "fica"])]);
TUDO.push(["Ainda sem som", FALTAM.map(([id, n, q]) => [id, n, q, [], "novo"])]);
const EXTRA = {fica: [["fica", "Manter"], ["troca", "Trocar"], ["mudo", "Tirar do jogo"]], novo: [["quero", "Quero este som"], ["mudo", "Não precisa"]], normal: [["nenhum", "Nenhum serve"], ["mudo", "Sem som"]]};
const cenas = TUDO.flatMap(([g, l]) => l.map(([id, nome, quando, ops, tipo]) => ({g, id, nome, quando, ops, tipo: tipo || "normal"})));
const porId = Object.fromEntries(cenas.map(c => [c.id, c]));

// ---- guardar ----
const CHAVE = "sons-mukuro-1";
let E = {}; try { E = JSON.parse(localStorage.getItem(CHAVE)) || {}; } catch {}
let db = null; const fila = {}, indo = {};
const est = t => $("#est").textContent = t;
async function envia(id) {
  if (!db || indo[id]) return;
  indo[id] = true;
  while (fila[id]) { delete fila[id];
    try { await db.doc("escolhas/" + id).set(E[id]); est("Escolhas guardadas"); }
    catch { est("Guardado só neste navegador"); } }
  delete indo[id];
}
function guarda(id, muda) {
  const c = porId[id], s = {op: "", nota: "", ...E[id], ...muda, t: Date.now(), nome: c.nome};
  const i = "ABCDEFGHIJ".indexOf(s.op);
  s.rotulo = s.op.length === 1 && c.ops[i] ? c.ops[i][0] : (EXTRA[c.tipo].find(x => x[0] === s.op) || ["", ""])[1];
  s.receita = s.op.length === 1 && c.ops[i] ? c.ops[i][1] : "";
  E[id] = s; try { localStorage.setItem(CHAVE, JSON.stringify(E)); } catch {}
  fila[id] = 1; clearTimeout(guarda[id]); guarda[id] = setTimeout(() => envia(id), 500);
  pinta(id); conta();
}

// ---- tocar ----
let AC, saida, tocando = [], vez = 0; const BUF = {}, ultimo = {};
function liga() {
  if (!AC) { AC = new (window.AudioContext || webkitAudioContext)(); saida = AC.createGain(); const lim = AC.createDynamicsCompressor(); lim.threshold.value = -4; lim.ratio.value = 12; saida.connect(lim).connect(AC.destination); volume(); }
  if (AC.state === "suspended") AC.resume();
}
const volume = () => { if (saida) saida.gain.value = $("#vol").value / 100; };
const arq = s => SMP[s] ? `a/${SMP[s][2] || "banco"}.mp3` : s + ".mp3";
const bytes = {};
const baixa = u => bytes[u] ||= fetch(u).then(r => { if (!r.ok) throw Error(r.status); return r.arrayBuffer(); }).catch(e => { delete bytes[u]; throw e; });
const buffer = u => BUF[u] ||= baixa(u).then(b => AC.decodeAudioData(b.slice(0))).catch(e => { delete BUF[u]; throw e; });
const camadas = r => r.split("|").map(c => { const [s, v, t, a, lp] = c.split(" "); return {s: s.split(","), v: +v, t: +(t || 1), a: +(a || 0) / 1000, lp: +(lp || 0)}; });
function sorteia(l) { if (l.length === 1) return l[0]; const k = l.join(); let i = Math.floor(Math.random() * l.length); if (i === ultimo[k]) i = (i + 1) % l.length; ultimo[k] = i; return l[i]; }
function para() { vez++; for (const s of tocando) try { s.stop(); } catch {} tocando = []; document.querySelectorAll(".o.som").forEach(o => { o.classList.remove("som"); $(".t", o).textContent = "▶"; }); }
async function toca(receita, vezes = 1, passo = 0.42) {
  liga(); para(); const eu = vez, cs = camadas(receita);
  await Promise.all([...new Set(cs.flatMap(c => c.s.map(arq)))].map(buffer));
  if (eu !== vez) return 0;
  const t0 = AC.currentTime + 0.03; let fim = 0;
  for (let n = 0; n < vezes; n++) for (const c of cs) {
    const s = sorteia(c.s), b = await buffer(arq(s)), f = AC.createBufferSource(), g = AC.createGain();
    f.buffer = b; f.playbackRate.value = c.t * (receita[1] === "/" ? 1 : 2 ** ((Math.random() * 100 - 50) / 1200)); g.gain.value = c.v;
    let no = f; if (c.lp) { const q = AC.createBiquadFilter(); q.type = "lowpass"; q.frequency.value = c.lp; no = no.connect(q); }
    no.connect(g).connect(saida);
    const [ini, dur] = SMP[s] || [0, b.duration], t = t0 + n * passo + c.a;
    f.start(t, ini, dur + 0.03); const d = dur / f.playbackRate.value;
    g.gain.setValueAtTime(c.v, t + d * 0.98); g.gain.linearRampToValueAtTime(0, t + d + 0.03);
    tocando.push(f); fim = Math.max(fim, n * passo + c.a + d);
  }
  return fim;
}
async function aperta(o, vezes) {
  if (o.classList.contains("som") && vezes === 1) return para();
  const c = porId[o.closest(".c").id], r = c.ops[o.dataset.i][1]; 
  try { const p = toca(r, vezes), eu = vez; o.classList.add("som"); $(".t", o).textContent = "■"; const d = await p; if (eu === vez) setTimeout(() => { if (eu === vez) para(); }, d * 1000 + 60); }
  catch { para(); est("Não consegui abrir este som. Tente de novo."); }
}

// ---- desenho da onda, a partir das próprias gravações ----
const onda = new IntersectionObserver(es => { for (const e of es) if (e.isIntersecting) { onda.unobserve(e.target); desenha(e.target); } }, {rootMargin: "300px"});
let banco;
async function desenha(svg) {
  const c = porId[svg.closest(".c").id], r = c.ops[svg.closest(".o").dataset.i][1];
  if (r[1] === "/") return svg.remove();
  try {
    const cs = camadas(r), D = 1.2, N = 60, h = new Float32Array(N);
    const OF = window.OfflineAudioContext || webkitOfflineAudioContext;
    for (const k of cs) { const s = k.s[0], u = arq(s);
      const b = await ((banco ||= {})[u] ||= baixa(u).then(x => new OF(1, 1, 22050).decodeAudioData(x.slice(0))));
      const x = b.getChannelData(0), [ini, dur] = SMP[s] || [0, b.duration], sr = b.sampleRate;
      for (let i = 0; i < N; i++) { const t = (i / N * D - k.a) * k.t; if (t < 0 || t > dur) continue; let m = 0; const a = Math.floor((ini + t) * sr), z = a + Math.floor(D / N * sr); for (let j = a; j < z; j += 4) m = Math.max(m, Math.abs(x[j] || 0)); h[i] = Math.min(1, h[i] + m * k.v); } }
    svg.innerHTML = [...h].map((v, i) => { const a = Math.max(1, v * 16); return `<rect x="${i * 2}" y="${8 - a / 2}" width="1.3" height="${a}" fill="currentColor"/>`; }).join("");
  } catch { svg.remove(); }
}

// ---- página ----
const LET = "ABCDEFGHIJ", slug = i => "secao-" + (i + 1);
$("#lista").innerHTML = TUDO.map(([g, l], i) => `<section id="${slug(i)}"><h2>${esc(g)}</h2>${l.map(([id]) => { const c = porId[id]; return `<div class="c" id="${id}"><div><h3>${esc(c.nome)}</h3><p>${esc(c.quando)}</p></div><div><div class="ops">${c.ops.map(([r], n) =>
  `<div class="o" data-i="${n}"><button class="t" aria-label="Ouvir ${esc(r)}">▶</button><button class="n" ${c.tipo === "normal" ? `data-op="${LET[n]}" aria-pressed="false"` : 'data-ouve="1"'}>${esc(r)}<svg viewBox="0 0 120 16" preserveAspectRatio="none" aria-hidden="true"></svg></button>${c.tipo === "normal" ? '<button class="v" title="Tocar 4 vezes seguidas" aria-label="Tocar 4 vezes seguidas">4×</button>' : ""}</div>`).join("")}</div>
  <div class="ex">${EXTRA[c.tipo].map(([k, t]) => `<button data-op="${k}" aria-pressed="false">${t}</button>`).join("")}<input id="nota_${id}" placeholder="Recado, se quiser" aria-label="Recado sobre ${esc(c.nome)}"></div></div></div>`; }).join("")}</section>`).join("");
document.querySelectorAll(".o svg").forEach(s => onda.observe(s));
function pinta(id) { const n = document.getElementById(id), s = E[id] || {}; if (!n) return;
  n.classList.toggle("ok", !!s.op); n.querySelectorAll("[data-op]").forEach(b => { const m = b.dataset.op === s.op; b.setAttribute("aria-pressed", m); if (b.classList.contains("n")) b.parentNode.classList.toggle("m", m); });
  const i = $("input", n); if (document.activeElement !== i) i.value = s.nota || ""; }
function conta() {
  const f = cenas.filter(c => E[c.id]?.op).length; $("#conta").textContent = `${f} de ${cenas.length} escolhidos`; $("#prog i").style.width = f / cenas.length * 100 + "%";
  $("#nav").innerHTML = TUDO.map(([g, l], i) => `<a href="#${slug(i)}">${esc(g)}<b>${l.filter(x => E[x[0]]?.op).length}/${l.length}</b></a>`).join("");
  $("#txt").value = cenas.filter(c => E[c.id]?.op || E[c.id]?.nota).map(c => { const s = E[c.id]; return `${c.id} = ${s.op || "?"} (${c.nome}: ${s.rotulo || "sem escolha"})${s.nota ? " | " + s.nota : ""}`; }).join("\n");
}
function filtra() {
  const q = $("#busca").value.toLowerCase().trim(), so = $("#falta").getAttribute("aria-pressed") === "true"; let ha = 0;
  for (const c of cenas) { const v = (!q || (c.nome + c.quando + c.g).toLowerCase().includes(q)) && (!so || !E[c.id]?.op); document.getElementById(c.id).hidden = !v; ha += v; }
  document.querySelectorAll("section").forEach(s => s.hidden = ![...s.querySelectorAll(".c")].some(c => !c.hidden)); $("#nada").hidden = ha > 0;
}
$("#lista").addEventListener("click", e => { const b = e.target.closest("button"); if (!b) return; const o = b.closest(".o"), id = b.closest(".c").id;
  if (b.classList.contains("t") || b.dataset.ouve) aperta(o, 1); else if (b.classList.contains("v")) aperta(o, 4);
  else if (b.dataset.op) { const tira = E[id]?.op === b.dataset.op; guarda(id, {op: tira ? "" : b.dataset.op}); if (o && !tira && !o.classList.contains("som")) aperta(o, 1); } });
$("#lista").addEventListener("input", e => guarda(e.target.closest(".c").id, {nota: e.target.value.slice(0, 500)}));
$("#busca").oninput = filtra; $("#vol").oninput = volume; $("#para").onclick = para;
$("#falta").onclick = e => { e.target.setAttribute("aria-pressed", e.target.getAttribute("aria-pressed") !== "true"); filtra(); };
$("#copia").onclick = async e => { try { await navigator.clipboard.writeText($("#txt").value); e.target.textContent = "Copiado"; } catch { $("#txt").select(); e.target.textContent = "Selecionei a lista: use Ctrl+C"; } setTimeout(() => e.target.textContent = "Copiar minhas escolhas", 2500); };
cenas.forEach(c => pinta(c.id)); conta();
baixa("a/banco.mp3").then(() => { if (!db) est("Sons prontos"); }, () => est("Não consegui abrir os sons. Recarregue a página."));
(async () => {
  db = window.claude?.use ? await claude.use("db") : null;
  if (!db) return est("Guardado só neste navegador");
  try { const r = await db.collection("escolhas").get(); 
    for (const d of r.docs) { const v = d.data(); if (porId[d.id] && (v.t || 0) > (E[d.id]?.t || 0)) E[d.id] = {...v}; }
    try { localStorage.setItem(CHAVE, JSON.stringify(E)); } catch {}
    const la = Object.fromEntries(r.docs.map(d => [d.id, d.data().t || 0]));
    for (const id in E) if (porId[id] && (E[id].t || 0) > (la[id] || 0)) { fila[id] = 1; envia(id); }
    cenas.forEach(c => pinta(c.id)); conta(); est("Escolhas guardadas sozinhas");
  } catch { est("Guardado só neste navegador"); }
})();
}
