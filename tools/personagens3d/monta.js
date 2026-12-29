// Junta os quadros de anima.gd em folhas do jogo. Uso: node monta.js <pasta dos quadros> <prefixo, ex. NCn>
const fs=require('fs'),path=require('path'),{execFileSync:ex}=require('child_process');
// o brilho.gdshader do jogo escurece os mobs: a folha sai mais clara para compensar
const [,,dir,pre]=process.argv,J=path.join(__dirname,'../../godot'),ESC=0.55,PE=[560,990],W=1160,H=1040;
const w=Math.round(W*ESC),h=Math.round(H*ESC),px=PE[0]*ESC,py=Math.round(PE[1]*ESC)+2;
const acoes={};for(const f of fs.readdirSync(dir).filter(f=>f.endsWith('.png')).sort()){const a=f.split('_')[0];(acoes[a]??=[]).push(f)}
let out='extends RefCounted\n## Quadros do personagem esculpido em 3D (tools/personagens3d). Gerado por monta.js: [x, y, largura, altura, âncora x, atlas].\n\nconst QUADROS := {\n';const nomes=[];
for(const [a,fs_] of Object.entries(acoes)){
  const im=fs_.map(f=>ex('ffmpeg',['-v','error','-i',path.join(dir,f),'-vf','scale='+w+':'+h+':flags=area','-pix_fmt','rgba','-f','rawvideo','-'],{maxBuffer:1<<28}));
  const cl=Buffer.from(Array.from({length:256},(_,v)=>Math.round(255*Math.pow(v/255,0.72))));for(const b of im)for(let i=0;i<b.length;i+=4){b[i]=cl[b[i]];b[i+1]=cl[b[i+1]];b[i+2]=cl[b[i+2]]}
  let x0=w,x1=0,y0=h;for(const b of im)for(let y=0;y<py;y++)for(let x=0;x<w;x++)if(b[(y*w+x)*4+3]>8){if(x<x0)x0=x;if(x>x1)x1=x;if(y<y0)y0=y}
  x0=Math.max(0,x0-1);x1=Math.min(w-1,x1+1);y0=Math.max(0,y0-1);const cw=x1-x0+1,ch=py-y0,col=Math.min(im.length,Math.floor(4094/(cw+2))),lin=Math.ceil(im.length/col),AW=col*(cw+2),AH=lin*(ch+2),A=Buffer.alloc(AW*AH*4);
  im.forEach((b,i)=>{const ox=(i%col)*(cw+2),oy=Math.floor(i/col)*(ch+2);for(let y=0;y<ch;y++)b.copy(A,((oy+y)*AW+ox)*4,((y0+y)*w+x0)*4,((y0+y)*w+x0+cw)*4);out+='\t"'+pre+'_'+a+i+'": ['+[ox,oy,cw,ch,(px-x0).toFixed(1)].join(', ')+', "at_'+pre+'_'+a+'"],\n'});
  ex('ffmpeg',['-v','error','-y','-f','rawvideo','-pix_fmt','rgba','-s',AW+'x'+AH,'-i','-','-c:v','libwebp','-quality','92','-pix_fmt','bgra',path.join(J,'assets/inimigos/at_'+pre+'_'+a+'.webp')],{input:A});nomes.push('at_'+pre+'_'+a);console.log(a,im.length,AW+'x'+AH);
}
out+='}\n# ficam na memória: trocar de folha no meio da luta não pode engasgar\nconst FOLHAS := ['+nomes.map(n=>'preload("res://assets/inimigos/'+n+'.webp")').join(', ')+']\n';
fs.writeFileSync(path.join(J,'inimigos/quadros_'+pre.toLowerCase()+'.gd'),out);
