#!/usr/bin/env bash
set -euo pipefail

PROJECT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
cd "$PROJECT_DIR"
PORT="${PORT:-3000}"
: "${OPENCODE_WEB_DIR:?OPENCODE_WEB_DIR must point to worker metadata storage}"
[[ "$PORT" =~ ^[0-9]+$ ]] || { echo "PORT must be numeric: $PORT" >&2; exit 1; }
BUILT_DIR="$PROJECT_DIR/dist"

if [[ ! -s "$BUILT_DIR/index.html" || "$PROJECT_DIR/start.sh" -nt "$BUILT_DIR/index.html" ]]; then
  /usr/bin/time -p mkdir -p "$BUILT_DIR"
  /usr/bin/time -p tee "$BUILT_DIR/index.html" >/dev/null <<'HTML'
<!doctype html>
<html lang="en">
<head>
<meta charset="utf-8"><meta name="viewport" content="width=device-width,initial-scale=1,maximum-scale=1,user-scalable=no">
<meta name="theme-color" content="#101611"><title>RICK DANGEROUS 3D — The Lost Temple</title>
<style>
:root{color-scheme:dark;font-family:Inter,ui-sans-serif,system-ui,-apple-system,"Segoe UI",sans-serif;--gold:#f3bd62;--ink:#131713}*{box-sizing:border-box}html,body{margin:0;width:100%;height:100%;overflow:hidden;background:#101611;color:#f8ecd5}body{display:grid;place-items:center}.game{position:relative;width:min(100vw,calc(100vh * 1.7778));height:min(100vh,calc(100vw * .5625));min-height:320px;overflow:hidden;background:#101611;box-shadow:0 24px 100px #000b}.game:after{position:absolute;inset:0;content:"";pointer-events:none;background:linear-gradient(180deg,#07100b55,transparent 23%,transparent 73%,#080d0bd9);z-index:2}canvas{display:block;width:100%;height:100%;touch-action:none}.brand{position:absolute;left:4%;top:5%;z-index:4;font-size:clamp(11px,1vw,15px);letter-spacing:.28em;color:#d7c7a6}.brand b{color:var(--gold);font-weight:800}.hud{position:absolute;z-index:4;right:4%;top:4%;display:flex;gap:12px;align-items:center;font-size:clamp(10px,1.05vw,14px);letter-spacing:.11em;text-transform:uppercase}.chip{padding:9px 13px;border:1px solid #e8cf9b46;background:#111a14a8;border-radius:4px;backdrop-filter:blur(8px)}.chip strong{color:var(--gold)}.hearts{color:#e77b52;letter-spacing:.12em}.help{position:absolute;z-index:4;left:4%;bottom:4%;font-size:clamp(10px,.95vw,13px);color:#e4ddceaa;letter-spacing:.09em}.help kbd{color:#f3bd62;border:1px solid #e0b56d66;border-radius:3px;padding:3px 6px;margin:0 2px}.toast{position:absolute;z-index:4;left:50%;top:15%;transform:translateX(-50%);font-size:clamp(13px,1.2vw,17px);letter-spacing:.2em;color:#f5d991;text-shadow:0 2px 14px #f4a93a;white-space:nowrap;opacity:0;transition:opacity .25s}.toast.show{opacity:1}.overlay{position:absolute;z-index:5;inset:0;display:grid;place-items:center;background:linear-gradient(90deg,#090f0db8,#09110c74,#090f0dd1);text-align:center;transition:opacity .3s}.overlay.hidden{opacity:0;pointer-events:none}.card{width:min(640px,88%);padding:clamp(20px,4vw,48px);border:1px solid #eac57b55;background:linear-gradient(145deg,#17211bdd,#101611e8);box-shadow:0 20px 70px #0008;backdrop-filter:blur(8px)}.eyebrow{font-size:11px;letter-spacing:.38em;color:#d0aa67}.card h1{margin:12px 0 8px;font-size:clamp(34px,6.6vw,78px);line-height:.95;letter-spacing:-.055em;text-transform:uppercase;text-shadow:0 6px 25px #000}.card h1 span{display:block;color:var(--gold);font-size:.57em;letter-spacing:.16em;margin-top:13px}.card p{margin:18px auto 24px;max-width:440px;color:#d9d4c8;line-height:1.55;font-size:clamp(12px,1.25vw,16px)}button{font:inherit}.start{border:0;border-radius:3px;background:var(--gold);color:#25190c;padding:14px 28px;font-size:13px;font-weight:900;letter-spacing:.18em;text-transform:uppercase;cursor:pointer;box-shadow:0 6px 24px #d5934045;transition:transform .18s,filter .18s}.start:hover{transform:translateY(-2px);filter:brightness(1.12)}.mobile-controls{display:none;position:absolute;z-index:4;bottom:12%;left:5%;right:5%;justify-content:space-between;align-items:end;pointer-events:none}.pad,.actions{display:grid;gap:7px;pointer-events:auto}.pad{grid-template-columns:repeat(3,46px);grid-template-rows:repeat(2,42px)}.pad button,.actions button{color:#fff;background:#132019a8;border:1px solid #d5bd8777;border-radius:6px;backdrop-filter:blur(5px);touch-action:none;user-select:none}.pad button{font-size:18px}.pad .up{grid-column:2}.pad .left{grid-column:1;grid-row:2}.pad .down{grid-column:2;grid-row:2}.pad .right{grid-column:3;grid-row:2}.actions button{width:72px;height:60px;font-size:10px;font-weight:800;letter-spacing:.1em;color:var(--gold)}@media(max-width:700px){.brand{top:3%;left:4%}.hud{top:3%;right:3%;gap:5px}.chip{padding:7px 8px}.help{display:none}.mobile-controls{display:flex}.game:after{background:linear-gradient(180deg,#07100b55,transparent 18%,transparent 65%,#080d0bd9)}}
</style>
</head>
<body>
<main class="game" id="game" data-game-ready="true">
<canvas id="scene" aria-label="3D jungle temple adventure"></canvas>
<div class="brand"><b>RICK</b> DANGEROUS <span style="color:#ddbb78">/</span> FIELD NOTES 09</div>
<div class="hud"><div class="chip">Relics <strong id="relics">0 / 3</strong></div><div class="chip hearts" id="hearts">♥ ♥ ♥</div><div class="chip">Score <strong id="score">0000</strong></div></div>
<div class="toast" id="toast">ANCIENT RELIC FOUND</div>
<div class="help"><kbd>WASD</kbd> MOVE &nbsp; <kbd>SPACE</kbd> JUMP &nbsp; AVOID THE TRAPS</div>
<div class="mobile-controls" aria-label="Touch controls">
<div class="pad"><button class="up" data-key="ArrowUp" aria-label="Move forward">▲</button><button class="left" data-key="ArrowLeft" aria-label="Move left">◀</button><button class="down" data-key="ArrowDown" aria-label="Move back">▼</button><button class="right" data-key="ArrowRight" aria-label="Move right">▶</button></div>
<div class="actions"><button data-key="Space" aria-label="Jump">JUMP</button></div></div>
<div class="overlay" id="overlay"><section class="card"><div class="eyebrow">EXPEDITION 09 &nbsp;·&nbsp; UNCHARTED AMAZON</div><h1>THE LOST<span> TEMPLE</span></h1><p>Three relics. One way out. Run, leap and dodge your way through the forgotten ruins before they become your tomb.</p><button class="start" id="start-game">ENTER THE RUINS &nbsp; →</button></section></div>
</main>
<script>
const canvas=document.querySelector('#scene'),ctx=canvas.getContext('2d',{alpha:false}),ui={relics:document.querySelector('#relics'),hearts:document.querySelector('#hearts'),score:document.querySelector('#score'),toast:document.querySelector('#toast'),overlay:document.querySelector('#overlay'),button:document.querySelector('#start-game')};
const keys=new Set(), W=()=>canvas.width,H=()=>canvas.height, hazards=[{z:-10,x:0,type:'spikes'},{z:-17,x:0,type:'boulder'},{z:-28,x:0,type:'spikes'},{z:-37,x:0,type:'boulder'}],gems=[{x:-2.3,z:-5,got:false},{x:2.3,z:-22,got:false},{x:0,z:-34,got:false}];
let active=false,won=false,lost=false,last=0,toastUntil=0,score=0,shake=0;
const player={x:0,z:2,y:0,vy:0,hearts:3,relics:0,invuln:0};
const clamp=(v,a,b)=>Math.max(a,Math.min(b,v)),norm=v=>{const n=Math.hypot(...v)||1;return v.map(x=>x/n)},dot=(a,b)=>a[0]*b[0]+a[1]*b[1]+a[2]*b[2],sub=(a,b)=>a.map((v,i)=>v-b[i]),cross=(a,b)=>[a[1]*b[2]-a[2]*b[1],a[2]*b[0]-a[0]*b[2],a[0]*b[1]-a[1]*b[0]];
function resize(){const r=canvas.getBoundingClientRect(),d=Math.min(devicePixelRatio||1,1.6);canvas.width=Math.max(1,Math.round(r.width*d));canvas.height=Math.max(1,Math.round(r.height*d))}new ResizeObserver(resize).observe(canvas);resize();
function camera(){const pos=[player.x*.43,5.25+player.y*.12,player.z+10],target=[player.x*.32,1.05,player.z-5],forward=norm(sub(target,pos)),right=norm(cross(forward,[0,1,0])),up=norm(cross(right,forward));return {pos,forward,right,up,f: H()*.83,cx:W()/2,cy:H()*.51}}
let cam;function project(p){const d=sub(p,cam.pos),z=dot(d,cam.forward);if(z<.18)return null;return {x:cam.cx+dot(d,cam.right)*cam.f/z,y:cam.cy-dot(d,cam.up)*cam.f/z,z,s:cam.f/z}}
const faces=[[0,1,2,3],[4,7,6,5],[0,4,5,1],[3,2,6,7],[0,3,7,4],[1,5,6,2]];
function cubeFaces(list,x,y,z,sx,sy,sz,color){const pts=[[x-sx/2,y-sy/2,z-sz/2],[x+sx/2,y-sy/2,z-sz/2],[x+sx/2,y+sy/2,z-sz/2],[x-sx/2,y+sy/2,z-sz/2],[x-sx/2,y-sy/2,z+sz/2],[x+sx/2,y-sy/2,z+sz/2],[x+sx/2,y+sy/2,z+sz/2],[x-sx/2,y+sy/2,z+sz/2]];for(let fi=0;fi<faces.length;fi++){const ids=faces[fi],a=pts[ids[0]],b=pts[ids[1]],c=pts[ids[2]],normal=cross(sub(b,a),sub(c,a)),center=ids.reduce((q,i)=>q.map((v,j)=>v+pts[i][j]/4),[0,0,0]);if(dot(normal,sub(cam.pos,center))<=0)continue;const projected=ids.map(i=>project(pts[i]));if(projected.some(p=>!p))continue;list.push({p:projected,d:projected.reduce((n,p)=>n+p.z/4,0),color:shade(color,[.72,.56,.81,.62,.48,.92][fi])})}}
function shade(c,m){const n=parseInt(c.slice(1),16),r=(n>>16)&255,g=(n>>8)&255,b=n&255;return '#'+[r,g,b].map(v=>Math.round(v*m).toString(16).padStart(2,'0')).join('')}
function drawFaces(list){list.sort((a,b)=>b.d-a.d);for(const f of list){ctx.beginPath();ctx.moveTo(f.p[0].x,f.p[0].y);for(let i=1;i<f.p.length;i++)ctx.lineTo(f.p[i].x,f.p[i].y);ctx.closePath();ctx.fillStyle=f.color;ctx.fill();ctx.strokeStyle='#120f0a33';ctx.lineWidth=Math.max(1,cam.f/1600);ctx.stroke()}}
function pyramid(list,x,y,z,w,h,color){const p=[[x-w/2,y,z-w/2],[x+w/2,y,z-w/2],[x+w/2,y,z+w/2],[x-w/2,y,z+w/2],[x,y+h,z]],tri=[[0,1,4],[1,2,4],[2,3,4],[3,0,4],[0,3,2,1]];for(let j=0;j<tri.length;j++){const q=tri[j].map(i=>project(p[i]));if(q.some(v=>!v))continue;list.push({p:q,d:q.reduce((a,b)=>a+b.z/q.length,0),color:shade(color,[.78,.65,.9,.72,.56][j])})}}
function background(){const g=ctx.createLinearGradient(0,0,0,H());g.addColorStop(0,'#14231e');g.addColorStop(.48,'#4a5542');g.addColorStop(1,'#29271d');ctx.fillStyle=g;ctx.fillRect(0,0,W(),H());const haze=ctx.createRadialGradient(W()*.5,H()*.42,0,W()*.5,H()*.42,H()*.65);haze.addColorStop(0,'#d7a86635');haze.addColorStop(1,'#08100d00');ctx.fillStyle=haze;ctx.fillRect(0,0,W(),H())}
function render(t){const dt=Math.min(.04,(t-last)/1000||0);last=t;if(active&&!won&&!lost)update(dt,t/1000);cam=camera();background();const list=[];
// Ancient tiled causeway and moss-dark cavern walls.
for(let z=9;z>-48;z-=2.7){if(Math.abs(z-player.z)>60)continue;for(let x=-4.5;x<=4.5;x+=1.5){const jitter=Math.sin(z*12+x*8)*.055,c=['#555543','#605b48','#4d5140','#68604a'][Math.abs(Math.floor(z*3+x*5))%4];cubeFaces(list,x, -.34+jitter,z,1.46,.7,2.64,c)}
for(const side of [-1,1]){cubeFaces(list,side*5.2,1.65,z,1.15,3.8,2.8,Math.sin(z*2+side)*.5>.2?'#38453a':'#414637');if(Math.abs(z%8)<2.8){cubeFaces(list,side*4.05,1.6,z,1,.45,1.3,'#837555');cubeFaces(list,side*4.05,3.35,z,1.45,.5,1.6,'#746547')}}
if(Math.abs(Math.round(z/8)*8-z)<1.2){for(const side of [-1,1]){cubeFaces(list,side*3.85,1.55,z,1.05,3.1,1.1,'#766c50');cubeFaces(list,side*3.85,3.25,z,1.55,.45,1.4,'#a18b5c');cubeFaces(list,side*3.85,.3,z,1.4,.4,1.4,'#a18b5c')}}}
// Trap beds, sculpted spike rows, and animated stone rollers.
for(const h of hazards){if(Math.abs(h.z-player.z)>32)continue;if(h.type==='spikes'){cubeFaces(list,0,.03,h.z,3.45,.35,1.5,'#473e30');for(let x=-1.35;x<=1.36;x+=.68)pyramid(list,x,.2,h.z,.56,1.12,'#b4a57b')}else{const rx=Math.sin(t/680+h.z)*2.1;cubeFaces(list,rx,.98,h.z,.0+1.75,1.75,1.75,'#72694f');cubeFaces(list,rx,.98,h.z-0.9,.45,.45,.15,'#413d31');cubeFaces(list,rx,.98,h.z+.9,.45,.45,.15,'#413d31')}}
// Glimmering relics and the sealed exit arch.
for(const g of gems)if(!g.got){const bob=Math.sin(t/280+g.z)*.18;pyramid(list,g.x,1.15+bob,g.z,.7,.95,'#f1bd61');pyramid(list,g.x,1.15+bob,g.z,.42,.64,'#69cbb1')}
for(const x of [-1.7,-.85,0,.85,1.7])cubeFaces(list,x,.08,-43, .52,.65,.7,'#a88a54');for(const x of [-2.8,2.8]){cubeFaces(list,x,2.2,-44,.8,4.4,1.3,'#8e7750');cubeFaces(list,x,4.45,-44,1.5,.65,1.5,'#bf9659')}cubeFaces(list,0,4.45,-44,5.8,.65,1.5,'#bf9659');cubeFaces(list,0,2.05,-44,3.15,3.65,.32,'#172a21');cubeFaces(list,0,2.05,-44.22,2.8,3.3,.12,'#55b98a');
// Tiny adventurer, complete with explorer's hat, jacket, pack and boots.
const px=player.x,py=player.y,pz=player.z;cubeFaces(list,px,py+.72,pz,.78,.9,.48,'#9b6239');cubeFaces(list,px,py+1.28,pz,.57,.45,.51,'#d7a16b');cubeFaces(list,px,py+1.53,pz,.78,.12,.66,'#4f3625');cubeFaces(list,px,py+1.67,pz,.58,.2,.48,'#75502c');cubeFaces(list,px,py+.73,pz+.31,.34,.82,.22,'#61513a');cubeFaces(list,px-.24,py+.12,pz,.3,.28,.52,'#2c3029');cubeFaces(list,px+.24,py+.12,pz,.3,.28,.52,'#2c3029');cubeFaces(list,px-.49,py+.72,pz,.24,.68,.26,'#bd8653');cubeFaces(list,px+.49,py+.72,pz,.24,.68,.26,'#bd8653');
drawFaces(list);
// Torch halos, relic glints, and atmospheric depth.
for(const side of [-1,1])for(let z=-5;z>-47;z-=8){const p=project([side*4.02,2.8,z]);if(!p)continue;const r=Math.max(2,cam.f/p.z*.36),glow=ctx.createRadialGradient(p.x,p.y,0,p.x,p.y,r*5);glow.addColorStop(0,'#ffb34a9a');glow.addColorStop(1,'#ff9b2700');ctx.fillStyle=glow;ctx.beginPath();ctx.arc(p.x,p.y,r*5,0,Math.PI*2);ctx.fill();ctx.fillStyle='#ffcb69';ctx.beginPath();ctx.ellipse(p.x,p.y,r*.7,r*1.35,0,0,Math.PI*2);ctx.fill()}
const vignette=ctx.createRadialGradient(W()/2,H()/2,H()*.22,W()/2,H()/2,H()*.78);vignette.addColorStop(0,'#00000000');vignette.addColorStop(1,'#050a08a6');ctx.fillStyle=vignette;ctx.fillRect(0,0,W(),H());if(toastUntil>t)ui.toast.classList.add('show');else ui.toast.classList.remove('show');requestAnimationFrame(render)}
function update(dt,t){if(player.invuln>0)player.invuln-=dt;const speed=3.25;if(keys.has('ArrowLeft')||keys.has('KeyA'))player.x-=speed*dt;if(keys.has('ArrowRight')||keys.has('KeyD'))player.x+=speed*dt;if(keys.has('ArrowUp')||keys.has('KeyW'))player.z-=speed*dt;if(keys.has('ArrowDown')||keys.has('KeyS'))player.z+=speed*dt;player.x=clamp(player.x,-3.7,3.7);player.z=clamp(player.z,-42,3);
if((keys.has('Space')||keys.has('Jump'))&&player.y===0)player.vy=6.1;player.vy-=14.5*dt;player.y+=player.vy*dt;if(player.y<0){player.y=0;player.vy=0}
for(const g of gems)if(!g.got&&Math.hypot(player.x-g.x,player.z-g.z)<1.05&&player.y<1.8){g.got=true;player.relics++;score+=500;toastUntil=performance.now()+1800}
for(const h of hazards){const near=Math.abs(player.z-h.z)<1.15;if(h.type==='boulder'){const rx=Math.sin(t*.29+h.z)*2.1;if(near&&Math.abs(player.x-rx)<1.1&&player.invuln<=0)hit()}else if(near&&Math.abs(player.x)<1.65&&player.y<.75&&player.invuln<=0)hit()}
if(player.z<-41.7){won=true;score+=player.relics*1000;setTimeout(()=>showEnd(true),450)}ui.relics.textContent=`${player.relics} / 3`;ui.hearts.textContent='♥ '.repeat(player.hearts).trim();ui.score.textContent=String(score).padStart(4,'0')}
function hit(){player.hearts--;player.invuln=1.8;player.z+=2;score=Math.max(0,score-100);if(player.hearts<=0){lost=true;setTimeout(()=>showEnd(false),350)}}
function showEnd(success){ui.overlay.classList.remove('hidden');ui.overlay.innerHTML=`<section class="card"><div class="eyebrow">EXPEDITION 09 &nbsp;·&nbsp; ${success?'MISSION COMPLETE':'EXPEDITION LOST'}</div><h1>${success?'YOU ESCAPED':'THE TEMPLE WINS'}<span>${success?'THE LOST TEMPLE':'TRY AGAIN'}</span></h1><p>${success?`Relics recovered: ${player.relics}/3 · Score: ${score}`:'The ruins claimed another explorer. Recover the relics and watch your step.'}</p><button class="start" id="again">${success?'EXPLORE AGAIN':'RETURN TO THE TEMPLE'} &nbsp; →</button></section>`;document.querySelector('#again').addEventListener('click',reset)}
function reset(){Object.assign(player,{x:0,z:2,y:0,vy:0,hearts:3,relics:0,invuln:0});gems.forEach(g=>g.got=false);score=0;won=false;lost=false;active=true;ui.overlay.classList.add('hidden');keys.clear();ui.relics.textContent='0 / 3';ui.hearts.textContent='♥ ♥ ♥';ui.score.textContent='0000'}
addEventListener('keydown',e=>{if(['ArrowLeft','ArrowRight','ArrowUp','ArrowDown','Space'].includes(e.code))e.preventDefault();keys.add(e.code);});
addEventListener('keyup',e=>keys.delete(e.code));
for(const b of document.querySelectorAll('[data-key]')){const key=b.dataset.key;const down=e=>{e.preventDefault();keys.add(key==='Space'?'Jump':key)};b.addEventListener('pointerdown',down);b.addEventListener('pointerup',()=>keys.delete(key==='Space'?'Jump':key));b.addEventListener('pointerleave',()=>keys.delete(key==='Space'?'Jump':key));b.addEventListener('pointercancel',()=>keys.delete(key==='Space'?'Jump':key))}
ui.button.addEventListener('click',()=>{active=true;ui.overlay.classList.add('hidden');last=performance.now();});
requestAnimationFrame(render);

</script>
</body>
</html>
HTML
fi

/usr/bin/time -p mkdir -p "$OPENCODE_WEB_DIR"
/usr/bin/time -p env PROJECT_DIR="$PROJECT_DIR" BUILT_DIR="$BUILT_DIR" node -e 'const fs=require("node:fs");fs.writeFileSync(process.env.OPENCODE_WEB_DIR+"/deployment-output.json",JSON.stringify({project:process.env.PROJECT_DIR,directory:process.env.BUILT_DIR}))'

/usr/bin/time -p node - "$PORT" "$BUILT_DIR" <<'NODE'
const http = require('node:http');
const fs = require('node:fs');
const path = require('node:path');
const root = path.resolve(process.argv[3]);
const types = {'.html':'text/html; charset=utf-8','.css':'text/css; charset=utf-8','.js':'application/javascript; charset=utf-8','.svg':'image/svg+xml','.png':'image/png'};
const server = http.createServer((req, res) => {
  let pathname;
  try { pathname = decodeURIComponent(new URL(req.url, 'http://localhost').pathname); }
  catch { res.writeHead(400); return res.end('Bad request'); }
  let file = path.resolve(root, '.' + pathname);
  if (!file.startsWith(root + path.sep) && file !== root) { res.writeHead(403); return res.end('Forbidden'); }
  try { if (fs.statSync(file).isDirectory()) file = path.join(file, 'index.html'); }
  catch { file = path.join(root, 'index.html'); }
  fs.readFile(file, (error, data) => {
    if (error) { res.writeHead(404); return res.end('Not found'); }
    res.writeHead(200, {'Content-Type':types[path.extname(file)] || 'application/octet-stream','Cache-Control':'no-cache','X-Content-Type-Options':'nosniff'});
    res.end(data);
  });
});
server.listen(Number(process.argv[2]), '0.0.0.0', () => console.log(`Rick's Ruins 3D serving ${root} on port ${process.argv[2]}`));
for (const signal of ['SIGINT','SIGTERM']) process.on(signal, () => server.close(() => process.exit(0)));
NODE
