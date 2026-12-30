import sys, re

src = open(sys.argv[1], encoding='utf-8').read()
out = src


def rep(a, b, n=1):
    global out
    c = out.count(a)
    if c != n:
        raise SystemExit('Esperava %d ocorrencia de %r, achou %d' % (n, a[:70], c))
    out = out.replace(a, b)


# 1) Modo paisagem somente: esconder botoes e forcar wantLand
rep('let wantLand=false,rot=false,SW=innerWidth,SH=innerHeight;\ntry{wantLand=localStorage.getItem(KEY+\'-land\')===\'1\'}catch(e){}',
    'let wantLand=true,rot=false,SW=innerWidth,SH=innerHeight;\ntry{localStorage.setItem(KEY+\'-land\',\'1\')}catch(e){}')
rep('function setLand(v){wantLand=v;', 'function setLand(v){wantLand=true;v=true;')
rep("$('go').onclick=()=>{audioInit();if(wantLand&&$('help').dataset.seen!=='1')setLand(false);$('help').dataset.seen='1';$('help').style.display='none';};",
    "$('go').onclick=()=>{audioInit();setLand(true);$('help').dataset.seen='1';$('help').style.display='none';};")
rep("$('goL').onclick=()=>{audioInit();$('help').dataset.seen='1';setLand(true);$('help').style.display='none';};",
    "if($('goL'))$('goL').style.display='none';")
rep("$('landB').onclick=()=>setLand(!wantLand);", "if($('landB'))$('landB').style.display='none';")

# 2) Desempenho
rep('const max=chunkBuf.filter(Boolean).length<NC*NC?NC*NC:6;for(const [,k] of todo.slice(0,max))buildChunk(k);grassDirty=true;}',
    'const max=chunkBuf.filter(Boolean).length<NC*NC?NC*NC:3;for(const [,k] of todo.slice(0,max))buildChunk(k);grassDirty=true;}')
rep('if((waterT+=dt)>.1){waterT=0;water();}', 'if((waterT+=dt)>.22){waterT=0;water();}')
rep('terrain(tx,tz);if(grassDirty&&(grassT-=dt)<0){grass();grassT=1.2;}',
    'terrain(tx,tz);if(grassDirty&&(grassT-=dt)<0){grass();grassT=2.5;}')
rep('function tracks(base,v,p,g=1.05){const P=PATHS[p],n=50;', 'function tracks(base,v,p,g=1.05){const P=PATHS[p],n=30;')
rep('if(marks.length>700)marks.splice(0,marks.length-700);', 'if(marks.length>420)marks.splice(0,marks.length-420);')
rep('if(Math.hypot(m.x-(m.mx??1e9),m.z-(m.mz??0))<.42)return;',
    'if(Math.hypot(m.x-(m.mx??1e9),m.z-(m.mz??0))<.6)return;')
rep('function frame(now){const dt=Math.min(.05,(now-last)/1000);last=now;\n if($(\'help\').style.display===\'none\'){update(dt);',
    'let simAcc=0;\nfunction frame(now){const dt=Math.min(.05,(now-last)/1000);last=now;\n if($(\'help\').style.display===\'none\'){simAcc+=dt;let steps=0;while(simAcc>=1/30&&steps<3){update(1/30);simAcc-=1/30;steps++;}if(steps===3)simAcc=0;')
rep('if(slowFrames>90)shadows=0;', 'if(slowFrames>25)shadows=0;')
rep('shadows?1.75:1.25)', 'shadows?1.5:1)')

# 3) Fumaca em todas as maquinas
old = " const v=V[cur],s=Math.sin(v.a),c=Math.cos(v.a),at=(lx,ly,lz)=>[v.x+lx*c+lz*s,height(v.x,v.z)+ly,v.z-lx*s+lz*c];\n if(!foot.on&&(partT-=dt)<0){partT=.07;\n  const pipe=[[.25,3.0,1.35],[.25,2.5,-1.5],[.3,3.3,.9],[.2,.8,-.85],[-.6,.55,-2.3],[.1,2.75,-1.35],[.1,3,.3],[.1,2.9,-2]][cur];\n  const p=at(pipe[0],pipe[1],pipe[2]);if(Math.random()<.35+Math.abs(thr)*.6){const g=.5+Math.abs(thr)*-.15;puff(p[0],p[1],p[2],1.4,.13,1,[g,g,g+.05]);}\n  if(Math.abs(v.v)>1.2&&!(cur===3&&v.y>height(v.x,v.z)+.2)){const q=at((Math.random()-.5)*2*(cur===3?.1:1),.2,-Math.sign(v.v)*(cur===3?.8:1.8)),i=I(Math.round(v.x),Math.round(v.z));\n   puff(q[0],q[1],q[2],wet>.4?1.8:.5,wet>.4?.12:.22,wet>.4?.5:.9,G[i]>.5?[.78,.76,.72]:wet>.4?[.45,.28,.14]:[.82,.66,.42]);}}"
new = " if((partT-=dt)<0){partT=.07;\n  for(let ni=0;ni<V.length;ni++){const v=V[ni],s=Math.sin(v.a),c=Math.cos(v.a),at=(lx,ly,lz)=>[v.x+lx*c+lz*s,height(v.x,v.z)+ly,v.z-lx*s+lz*c];\n   const pipe=[[.26,2.95,.45],[.8,2.3,-1.0],[.25,2.5,-1.5],[.2,.8,-.85],[-.6,.55,-2.3],[.1,2.75,-1.35],[.1,3,.3],[.1,2.9,-1.9]][ni];\n   const p=at(pipe[0],pipe[1],pipe[2]),ld=Math.min(1,Math.abs(ni===cur?thr:0)*.5+Math.abs(v.v)/v.sp*.4);if(Math.random()<.7+ld*.3){const g=.55+ld*-.12;puff(p[0],p[1],p[2],1.6,.18,1.3,[g,g,g+.05]);}\n   if(Math.abs(v.v)>1.2&&!(ni===3&&v.y>height(v.x,v.z)+.2)){const q=at((Math.random()-.5)*2*(ni===3?.1:1),.2,-Math.sign(v.v)*(ni===3?.8:1.8)),i=I(Math.round(v.x),Math.round(v.z));\n    puff(q[0],q[1],q[2],wet>.4?1.8:.5,wet>.4?.12:.22,wet>.4?.5:.9,G[i]>.5?[.78,.76,.72]:wet>.4?[.45,.28,.14]:[.82,.66,.42]);}}}"
rep(old, new)

# 4) Farois
far = """ /* farois: cones de luz (GLOW) a frente da maquina atual */
 {const o=[],v=V[cur],s=Math.sin(v.a),c=Math.cos(v.a),base=height(v.x,v.z)+1.3;
  for(const k of[-1,1]){const ox=k*.6,oz=1.9,X=v.x+ox*c+oz*s,Z=v.z-ox*s+oz*c;
   const A=[X+s*1.0+c*.35,base+.75,Z+c*1.0-s*.35],B=[X+s*9+c*1.6,base+.05,Z+c*9-s*1.6],C=[X+s*9-c*1.6,base+.05,Z+c*9+s*1.6],D=[X+s*1.0-c*.35,base+.75,Z+c*1.0+s*.35];
   for(const [p,q] of[[A,B],[B,C],[C,D]]){const n=norm([0,1,0]);for(const z of[p,q])vert(o,z,n,[1,.95,.72],GLOW);}}
  if(o.length){gl.bindBuffer(gl.ARRAY_BUFFER,dbuf);gl.bufferData(gl.ARRAY_BUFFER,new Float32Array(o),gl.DYNAMIC_DRAW);bind(dbuf);gl.drawArrays(gl.TRIANGLES,0,o.length/10);}}
 if(rain){"""
rep(' if(rain){', far, 1)

# 5) Sons reais opcionais (#snd)
rep("function audioTick(dt){if(!AC)return;const t=AC.currentTime,playing=$('help').style.display==='none'&&!document.hidden;",
"""/* sons reais opcionais: bloco JSON em #snd */
const SAMPLE={};
function sampleInit(){const el=$('snd');if(!el)return;try{const D=JSON.parse(el.textContent);for(const k in D){const a=new Audio('data:audio/mpeg;base64,'+D[k]);a.loop=true;a.volume=.55;SAMPLE[k]=a;}}catch(e){}}
function sampleTick(){const v=V[cur],s=SAMPLE[cur];if(!s)return;const playing=$('help').style.display==='none'&&!document.hidden,on=playing&&!muted&&Math.abs(v.v)>.2;if(on){if(s.paused)s.play();s.playbackRate=Math.max(.7,Math.min(1.8,.8+Math.abs(v.v)/v.sp*.5));}else if(!s.paused)s.pause();}
function audioTick(dt){if(!AC)return;const t=AC.currentTime,playing=$('help').style.display==='none'&&!document.hidden;sampleTick();""")
rep(" volume();AC.resume();}", " sampleInit();volume();AC.resume();}")
rep("$('sndB').textContent=muted?'🔇':'🔊';}", "$('sndB').textContent=muted?'🔇':'🔊';for(const k in SAMPLE)if(SAMPLE[k])SAMPLE[k].muted=muted;}")

open(sys.argv[2], 'w', encoding='utf-8').write(out)
print('patch aplicado', len(src), '->', len(out))

# Execucao manual do workflow Melhorias Terra Bruta (sem alterar o comportamento do patch).

# Nova tentativa de execucao manual do workflow em 30/12/2026.
# disparo manual solicitado em 2026-12-30 apos limpeza da fila
