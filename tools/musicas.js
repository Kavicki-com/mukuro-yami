// Prepara as músicas do Gemini para o jogo: tira silêncio das pontas, emenda o fim no começo (laço) e nivela.
// node tools/musicas.js [nome ...]
const {spawnSync,spawn}=require('child_process'),fs=require('fs'),path=require('path');
const R=path.join(__dirname,'..'),DE=R+'/docs/sons/musicas_gemini/originais/',PARA=R+'/godot/assets/sons/musica/';fs.mkdirSync(PARA,{recursive:true});
const nomes=process.argv.length>2?process.argv.slice(2):fs.readdirSync(DE).filter(f=>f.endsWith('.mp3')).map(f=>f.slice(0,-4)).filter(n=>!FORA.has(n)); // abertura: o final usa a do vídeo original
const SEM_LACO=new Set(['abertura']),FORA=new Set(['abertura']),X=4; // segundos de emenda
const roda=a=>new Promise(ok=>{let e='';const p=spawn('ffmpeg',['-hide_banner','-nostdin','-y','-threads','1',...a]);p.stderr.on('data',d=>e+=d);p.on('close',c=>ok({c,e}))});
const mede=e=>{const m=e.match(/\{\s*"input_i"[\s\S]*?\}/);if(!m)throw Error('sem medida: '+e.slice(-300));return JSON.parse(m[0])};
async function uma(n){
 const f=DE+n+'.mp3',m=await roda(['-i',f,'-af','silencedetect=n=-42dB:d=0.3,loudnorm=I=-18:TP=-2:print_format=json','-f','null','-']);
 const dur=(t=>t[1]*3600+t[2]*60+ +t[3])(m.e.match(/Duration: (\d+):(\d+):([\d.]+)/)),ini=[...m.e.matchAll(/silence_start: ([-\d.]+)/g)].map(x=>+x[1]),fim=[...m.e.matchAll(/silence_end: ([\d.]+)/g)].map(x=>+x[1]);
 let a=ini.length&&ini[0]<.2&&fim.length?fim[0]:0,b=dur;if(ini.length&&(fim.length<ini.length||fim[fim.length-1]>dur-.3))b=ini[ini.length-1];
 const l=mede(m.e),g=(-18-l.input_i).toFixed(2),pico=+l.input_tp+ +g,ganho=(+g-Math.max(0,pico+1.5)).toFixed(2);
 // o laço recomeça depois da emenda: corpo = [a+X, b], com o começo [a, a+X] misturado sobre o fim
 const fc=SEM_LACO.has(n)?`[0]atrim=${a}:${b},asetpts=N/SR/TB,volume=${ganho}dB[o]`:`[0]asplit[p][q];[p]atrim=${a+X}:${b},asetpts=N/SR/TB[c];[q]atrim=${a}:${a+X},asetpts=N/SR/TB[i];[c][i]acrossfade=d=${X}:c1=qsin:c2=qsin,volume=${ganho}dB[o]`;
 const s=await roda(['-i',f,'-filter_complex',fc,'-map','[o]','-map_metadata','-1','-ar','44100','-c:a','libvorbis','-q:a','4',PARA+n+'.ogg']);
 console.log(n.padEnd(14),'LUFS',l.input_i,'ganho',ganho,'pico',l.input_tp,'corte',a.toFixed(1),(dur-b).toFixed(1),'faixa',l.input_lra,s.c?'ERRO '+s.e.slice(-200):Math.round(fs.statSync(PARA+n+'.ogg').size/1024)+' KB');
}
(async()=>{const q=[...nomes];await Promise.all([0,1].map(async()=>{while(q.length)await uma(q.shift())}))})();
