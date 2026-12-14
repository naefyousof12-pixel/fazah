<!DOCTYPE html>
<html lang="ar" dir="rtl">
<head>
<meta charset="utf-8">
<title>فزعة الحارة 🥊</title>
<meta name="viewport" content="width=device-width,initial-scale=1,maximum-scale=1,user-scalable=no">
<style>
*{box-sizing:border-box;-webkit-user-select:none;user-select:none;-webkit-tap-highlight-color:transparent}
html,body{margin:0;height:100%;background:#120d1d;color:#fff4dc;font-family:system-ui,-apple-system,sans-serif;overflow:hidden;overscroll-behavior:none}
[hidden]{display:none!important}

/* شاشة البداية واختيار المقاتل */
.screen{height:100dvh;max-width:900px;margin:auto;padding:16px;display:flex;flex-direction:column;justify-content:center;align-items:center;gap:14px;text-align:center}
h1{margin:0;font-size:2.2rem;background:linear-gradient(180deg,#ffe066,#ff7b00);-webkit-background-clip:text;-webkit-text-fill-color:transparent;filter:drop-shadow(0 4px 10px rgba(0,0,0,.6))}
.sub{margin:0;font-size:.95rem;opacity:.85;color:#a3e8dc}

.roster{display:grid;grid-template-columns:repeat(2,1fr);gap:10px;width:100%;max-width:520px}
@media(min-width:650px){.roster{grid-template-columns:repeat(4,1fr);max-width:760px}}
.card{background:linear-gradient(180deg,#2a1f3d,#1a1228);border:2px solid rgba(255,255,255,.12);border-radius:16px;padding:10px 8px;cursor:pointer;transition:transform .1s,border-color .15s;display:flex;flex-direction:column;align-items:center;gap:4px}
.card.active{border-color:#ffd94a;background:linear-gradient(180deg,#432d63,#251838);box-shadow:0 0 18px rgba(255,217,74,.35);transform:scale(1.03)}
.card canvas{width:84px;height:84px;background:rgba(0,0,0,.25);border-radius:12px}
.card b{font-size:.95rem;color:#fff}
.card small{font-size:.72rem;color:#ffd94a;line-height:1.2}

.diff-row{display:flex;gap:8px;width:100%;max-width:420px}
.diff-btn{flex:1;padding:10px;border-radius:12px;border:2px solid rgba(255,255,255,.15);background:#231934;color:#fff;font:700 .9rem system-ui;cursor:pointer}
.diff-btn.active{border-color:#6bc2b4;background:#2d4a47;color:#a3e8dc}

.start-btn{width:100%;max-width:420px;padding:16px;border:0;border-radius:16px;font:900 1.3rem system-ui;background:linear-gradient(180deg,#ffd94a,#f39c2b);color:#241332;box-shadow:0 5px 0 #a86208;cursor:pointer}
.start-btn:active{transform:translateY(3px);box-shadow:0 2px 0 #a86208}

/* ساحة القتال */
#game{height:100dvh;max-width:960px;margin:auto;display:flex;flex-direction:column;padding:8px;gap:8px}
.top-bar{display:flex;justify-content:space-between;align-items:center;gap:8px;flex:none}
.mini-btn{padding:6px 12px;border-radius:10px;border:0;background:rgba(255,255,255,.12);color:#fff;font:700 .85rem system-ui;cursor:pointer}
#arena{flex:1;width:100%;min-height:220px;border-radius:18px;border:2px solid rgba(255,217,74,.25);box-shadow:0 12px 30px rgba(0,0,0,.6);display:block;touch-action:none}

/* أزرار التحكم للجوال والكمبيوتر */
.controls{display:flex;justify-content:space-between;align-items:stretch;gap:10px;height:112px;flex:none;direction:ltr}
.pad-left,.pad-right{display:flex;gap:8px;flex:1}
.pad-left{max-width:260px}
.pad-right{max-width:340px}
.cbtn{flex:1;border:0;border-radius:16px;font:800 1.05rem system-ui;color:#fff;display:flex;flex-direction:column;align-items:center;justify-content:center;gap:2px;touch-action:none;cursor:pointer;box-shadow:0 4px 0 rgba(0,0,0,.45);transition:transform .05s}
.cbtn:active,.cbtn.pressed{transform:translateY(3px);filter:brightness(1.2)}
.cbtn span{font-size:.7rem;opacity:.85;font-weight:600}

.move-btn{background:linear-gradient(180deg,#3b4259,#252a3a);border:1px solid rgba(255,255,255,.15)}
.jump-btn{background:linear-gradient(180deg,#3b82f6,#1d4ed8)}
.punch-btn{background:linear-gradient(180deg,#f59e0b,#b45309)}
.kick-btn{background:linear-gradient(180deg,#ef4444,#991b1b)}
.super-btn{background:linear-gradient(180deg,#4b5563,#1f2937);opacity:.55}
.super-btn.ready{opacity:1;background:linear-gradient(180deg,#fde047,#ea580c);color:#1e102c;box-shadow:0 0 16px #f59e0b,0 4px 0 #9a3412;animation:pulse 1s infinite}
@keyframes pulse{0%,100%{transform:scale(1)}50%{transform:scale(1.04)}}
</style>
</head>
<body>

<!-- شاشة اختيار المقاتل -->
<div class="screen" id="menu">
  <h1>🥊 فزعة الحارة</h1>
  <p class="sub">اختر مقاتلك وادخل الحلبة (نظام جولتين من 3)</p>

  <div class="roster" id="roster"></div>

  <div class="diff-row" id="diffs">
    <button class="diff-btn" data-d="easy">سهل 🐣</button>
    <button class="diff-btn active" data-d="normal">متوسط 🔥</button>
    <button class="diff-btn" data-d="hard">جلاد 💀</button>
  </div>

  <button class="start-btn" id="startBtn">⚔️ ابدأ المضاربة!</button>
</div>

<!-- شاشة القتال -->
<div id="game" hidden>
  <div class="top-bar">
    <button class="mini-btn" id="exitBtn">🏠 القائمة</button>
    <div style="font-weight:800;font-size:.9rem;color:#ffd94a" id="matchLabel">الجولة 1</div>
    <button class="mini-btn" id="muteBtn">🔊</button>
  </div>
  <canvas id="arena"></canvas>
  <div class="controls">
    <div class="pad-left">
      <button class="cbtn move-btn" id="btnLeft">◀<span>يسار</span></button>
      <button class="cbtn jump-btn" id="btnJump">▲<span>نط</span></button>
      <button class="cbtn move-btn" id="btnRight">▶<span>يمين</span></button>
    </div>
    <div class="pad-right">
      <button class="cbtn punch-btn" id="btnPunch">👊<span>لكمة</span></button>
      <button class="cbtn kick-btn" id="btnKick">🦶<span>رفسة</span></button>
      <button class="cbtn super-btn" id="btnSuper">🔥<span>قاضية</span></button>
    </div>
  </div>
</div>

<script>
const $=id=>document.getElementById(id);
const cv=$('arena'),ctx=cv.getContext('2d');
const W=800,H=420,GROUND=345;

function resize(){
 const r=cv.getBoundingClientRect(),d=devicePixelRatio||1;
 if(!r.width)return;
 cv.width=r.width*d;cv.height=r.height*d;
 ctx.setTransform(cv.width/W,0,0,cv.height/H,0,0);
}
addEventListener('resize',resize);

// المؤثرات الصوتية
let AC=null,muted=false;
function sfx(type){
 if(muted)return;
 try{
  if(!AC)AC=new(window.AudioContext||window.webkitAudioContext)();
  if(AC.state==='suspended')AC.resume();
  const o=AC.createOscillator(),g=AC.createGain(),now=AC.currentTime;
  o.connect(g);g.connect(AC.destination);
  if(type==='swing'){o.type='sine';o.frequency.setValueAtTime(320,now);o.frequency.exponentialRampToValueAtTime(110,now+.09);g.gain.setValueAtTime(.12,now);g.gain.exponentialRampToValueAtTime(.001,now+.1);o.start(now);o.stop(now+.1)}
  else if(type==='hit'){o.type='sawtooth';o.frequency.setValueAtTime(160,now);o.frequency.exponentialRampToValueAtTime(45,now+.14);g.gain.setValueAtTime(.22,now);g.gain.exponentialRampToValueAtTime(.001,now+.15);o.start(now);o.stop(now+.15)}
  else if(type==='heavy'){o.type='square';o.frequency.setValueAtTime(120,now);o.frequency.exponentialRampToValueAtTime(35,now+.25);g.gain.setValueAtTime(.26,now);g.gain.exponentialRampToValueAtTime(.001,now+.26);o.start(now);o.stop(now+.26)}
  else if(type==='block'){o.type='triangle';o.frequency.setValueAtTime(600,now);o.frequency.exponentialRampToValueAtTime(280,now+.08);g.gain.setValueAtTime(.15,now);g.gain.exponentialRampToValueAtTime(.001,now+.09);o.start(now);o.stop(now+.09)}
  else if(type==='super'){o.type='sawtooth';o.frequency.setValueAtTime(220,now);o.frequency.exponentialRampToValueAtTime(880,now+.35);g.gain.setValueAtTime(.24,now);g.gain.exponentialRampToValueAtTime(.001,now+.36);o.start(now);o.stop(now+.36)}
  else if(type==='ko'){o.type='sawtooth';o.frequency.setValueAtTime(190,now);o.frequency.linearRampToValueAtTime(40,now+.65);g.gain.setValueAtTime(.3,now);g.gain.exponentialRampToValueAtTime(.001,now+.66);o.start(now);o.stop(now+.66)}
 }catch(e){}
}
$('muteBtn').onclick=()=>{muted=!muted;$('muteBtn').textContent=muted?'🔇':'🔊'};

// بيانات المقاتلين
const FIGHTERS={
 atab:{
  name:'ابو عتب',
  title:'قاضية: نعال نارية 🩴',
  hp:100,speed:290,jump:660,pwr:1.0,
  skin:'#e3b488',shirt:'#f8fafc',pants:'#1e293b',hair:'#111',headgear:'shemagh',
  superType:'slipper',superColor:'#ff5500'
 },
 aziz:{
  name:'الدافور (عزيز)',
  title:'قاضية: موجة كتب 📚',
  hp:95,speed:335,jump:700,pwr:0.95,
  skin:'#e5ba92',shirt:'#2ec4b6',pants:'#2b2d42',hair:'#1f2937',headgear:'glasses',
  superType:'books',superColor:'#38bdf8'
 },
 shawli:{
  name:'أستاذ شاولي',
  title:'قاضية: صاعقة تيكن ⚡',
  hp:110,speed:305,jump:680,pwr:1.12,
  skin:'#e5b88f',shirt:'#1f2937',pants:'#0f172a',hair:'#111',headgear:'shades',
  superType:'lightning',superColor:'#facc15'
 },
 potato:{
  name:'راس البطاط',
  title:'قاضية: زلزال الأرض 💥',
  hp:125,speed:245,jump:610,pwr:1.2,
  skin:'#e8be96',shirt:'#e07a5f',pants:'#3d405b',hair:'none',headgear:'potato',
  superType:'quake',superColor:'#ef4444'
 }
};

let selectedHero='atab',difficulty='normal';

// رسم شخصية مقاتل على الكانفاس
function drawFighter(c,f,x,y,dir,state,frameT,isBlocking){
 c.save();
 c.translate(x,y);
 c.scale(dir,1);

 // ظل على الأرض
 c.fillStyle='rgba(0,0,0,0.35)';
 c.beginPath();c.ellipse(0,0,28,8,0,0,Math.PI*2);c.fill();

 const isPotato=f.headgear==='potato';
 const bob=state==='idle'?Math.sin(frameT*7)*3:state==='walk'?Math.abs(Math.sin(frameT*14))*5:0;
 const hurtShake=state==='hurt'?Math.sin(frameT*45)*5:0;
 c.translate(hurtShake,-bob);

 // الأرجل
 const legSwing=state==='walk'?Math.sin(frameT*14)*14:0;
 const kickExt=state==='kick'?38:0;
 c.strokeStyle=f.pants;c.lineWidth=isPotato?11:9;c.lineCap='round';
 // رجل خلفية
 c.beginPath();c.moveTo(-6,-38);c.lineTo(-10-legSwing,-4);c.stroke();
 // رجل أمامية (أو رفسة)
 c.beginPath();c.moveTo(6,-38);
 if(kickExt>0){c.lineTo(24+kickExt,-46)}
 else{c.lineTo(10+legSwing,-4)}
 c.stroke();

 // الحذاء
 c.fillStyle='#111';
 if(kickExt>0){c.beginPath();c.ellipse(28+kickExt,-46,10,6,0,0,Math.PI*2);c.fill()}
 else{c.beginPath();c.ellipse(12+legSwing,-3,9,5,0,0,Math.PI*2);c.fill()}

 // الجسم (الجذع)
 c.fillStyle=f.shirt;
 c.beginPath();
 c.roundRect(isPotato?-22:-16,-78,isPotato?44:32,44,10);
 c.fill();

 // كرفتة أستاذ شاولي
 if(f.headgear==='shades'){
  c.fillStyle='#fff';c.beginPath();c.moveTo(-4,-78);c.lineTo(8,-78);c.lineTo(2,-56);c.fill();
  c.fillStyle='#dc2626';c.beginPath();c.moveTo(0,-76);c.lineTo(4,-76);c.lineTo(2,-52);c.fill();
 }

 // الرأس
 const headY=-95;
 if(isPotato){
  c.fillStyle='#d4a373';
  c.beginPath();c.ellipse(0,headY,18,22,0,0,Math.PI*2);c.fill();
  c.fillStyle='#9c6644';
  c.beginPath();c.arc(-7,headY-6,2.2,0,7);c.arc(8,headY+4,2.5,0,7);c.fill();
 }else{
  c.fillStyle=f.skin;
  c.beginPath();c.arc(0,headY,16,0,Math.PI*2);c.fill();
 }

 // تفاصيل الوجه والقبعات
 if(f.headgear==='shemagh'){
  c.fillStyle='#f8fafc';
  c.beginPath();c.moveTo(-17,headY-12);c.lineTo(17,headY-12);c.lineTo(20,headY+14);c.lineTo(-22,headY+16);c.fill();
  c.fillStyle='#dc2626';
  for(let i=-12;i<=12;i+=6)c.fillRect(i,headY-11,2.5,8);
  c.fillStyle='#111';c.fillRect(-15,headY-14,30,4.5);
 }else if(f.headgear==='glasses'){
  c.fillStyle='#1f2937';c.beginPath();c.arc(-1,headY-9,15,Math.PI,0);c.fill();
  c.fillStyle='#e0f2fe';c.beginPath();c.arc(7,headY-2,6,0,Math.PI*2);c.fill();
  c.strokeStyle='#111';c.lineWidth=2.5;c.stroke();
 }else if(f.headgear==='shades'){
  c.fillStyle='#111';c.beginPath();c.arc(-1,headY-9,15,Math.PI,0);c.fill();
  c.fillRect(-3,headY+6,14,4); // شنب
  c.fillStyle='#111';c.fillRect(2,headY-6,12,6);
  c.strokeStyle='#ffd94a';c.lineWidth=1.5;c.strokeRect(2,headY-6,12,6);
 }

 // العين
 if(f.headgear!=='shades'&&f.headgear!=='glasses'){
  c.fillStyle='#111';c.beginPath();c.arc(7,headY-2,2.8,0,Math.PI*2);c.fill();
 }

 // الذراع واللكمة أو الصد
 const punchExt=state==='punch'?34:state==='super'?40:0;
 c.strokeStyle=f.skin;c.lineWidth=isPotato?10:8;c.lineCap='round';
 c.beginPath();
 if(isBlocking){
  c.moveTo(4,-68);c.lineTo(18,-86);c.lineTo(14,-104);
 }else if(punchExt>0){
  c.moveTo(4,-68);c.lineTo(22+punchExt,-68);
 }else{
  const guard=Math.sin(frameT*8)*3;
  c.moveTo(4,-68);c.lineTo(16,-56+guard);c.lineTo(22,-68+guard);
 }
 c.stroke();

 // قبضة اليد
 c.fillStyle=state==='super'?f.superColor:'#ef4444';
 c.beginPath();
 if(isBlocking)c.arc(14,-104,8,0,Math.PI*2);
 else if(punchExt>0)c.arc(24+punchExt,-68,9,0,Math.PI*2);
 else c.arc(22,-68,7,0,Math.PI*2);
 c.fill();

 // درع الصد البصري
 if(isBlocking){
  c.strokeStyle='#38bdf8';c.lineWidth=3;
  c.beginPath();c.arc(16,-70,36,-0.9,0.9);c.stroke();
 }

 c.restore();
}

// بناء قائمة اختيار الشخصيات
const rosterEl=$('roster');
Object.entries(FIGHTERS).forEach(([key,f])=>{
 const card=document.createElement('div');
 card.className='card'+(key===selectedHero?' active':'');
 const cvs=document.createElement('canvas');cvs.width=140;cvs.height=140;
 const pctx=cvs.getContext('2d');
 drawFighter(pctx,f,65,126,1,'idle',0,false);
 const b=document.createElement('b');b.textContent=f.name;
 const sm=document.createElement('small');sm.textContent=f.title;
 card.append(cvs,b,sm);
 card.onclick=()=>{
  selectedHero=key;
  document.querySelectorAll('.card').forEach(c=>c.classList.remove('active'));
  card.classList.add('active');
 };
 rosterEl.append(card);
});

document.querySelectorAll('.diff-btn').forEach(btn=>{
 btn.onclick=()=>{
  difficulty=btn.dataset.d;
  document.querySelectorAll('.diff-btn').forEach(b=>b.classList.remove('active'));
  btn.classList.add('active');
 };
});

// محرك القتال
let p1,p2,projectiles=[],particles=[],round=1,p1Wins=0,p2Wins=0,roundState='intro',stateTimer=0,shake=0,slowMo=1,gameTime=0;
const keys={left:false,right:false};

function createPlayer(key,x,dir,isAI){
 const base=FIGHTERS[key];
 return{
  key,base,x,y:GROUND,vx:0,vy:0,dir,isAI,
  hp:base.hp,maxHp:base.hp,superMeter:0,
  state:'idle',stateT:0,combo:0,comboWindow:0,hitDone:false,aiTimer:0
 };
}

function startMatch(){
 const keysList=Object.keys(FIGHTERS).filter(k=>k!==selectedHero);
 const enemyKey=keysList[Math.floor(Math.random()*keysList.length)];
 p1=createPlayer(selectedHero,200,1,false);
 p2=createPlayer(enemyKey,600,-1,true);
 round=1;p1Wins=0;p2Wins=0;
 resetRound();
 $('menu').hidden=true;
 $('game').hidden=false;
 resize();
}

function resetRound(){
 p1.x=210;p1.y=GROUND;p1.vx=0;p1.vy=0;p1.hp=p1.maxHp;p1.state='idle';p1.combo=0;
 p2.x=590;p2.y=GROUND;p2.vx=0;p2.vy=0;p2.hp=p2.maxHp;p2.state='idle';p2.combo=0;
 projectiles=[];particles=[];
 roundState='intro';stateTimer=1.4;
 $('matchLabel').textContent=`الجولة ${round} · (${p1Wins} - ${p2Wins})`;
}

$('startBtn').onclick=startMatch;
$('exitBtn').onclick=()=>{$('game').hidden=true;$('menu').hidden=false;roundState='stop'};

function spawnParticles(x,y,col,count=12){
 for(let i=0;i<count;i++){
  const a=Math.random()*Math.PI*2,sp=80+Math.random()*220;
  particles.push({x,y,vx:Math.cos(a)*sp,vy:Math.sin(a)*sp-60,col,life:0.35+Math.random()*0.25,r:3+Math.random()*4});
 }
}

function triggerAttack(attacker,type){
 if(roundState!=='fight')return;
 if(attacker.state==='hurt'||attacker.state==='super'||attacker.state==='ko')return;
 if(attacker.state==='punch'||attacker.state==='kick')return;

 if(type==='super'){
  if(attacker.superMeter<100)return;
  attacker.superMeter=0;
  attacker.state='super';attacker.stateT=0.55;attacker.hitDone=false;
  sfx('super');shake=0.25;
  spawnParticles(attacker.x,attacker.y-60,attacker.base.superColor,20);
  // إطلاق قذيفة القاضية
  projectiles.push({
   owner:attacker,x:attacker.x+attacker.dir*45,y:attacker.y-62,
   vx:attacker.dir*540,type:attacker.base.superType,col:attacker.base.superColor,life:1.5
  });
  return;
 }

 attacker.state=type;
 attacker.hitDone=false;
 if(type==='punch'){
  attacker.combo=(attacker.comboWindow>0)?attacker.combo+1:1;
  if(attacker.combo>3)attacker.combo=1;
  attacker.stateT=attacker.combo===3?0.34:0.22;
  attacker.comboWindow=0.65;
  attacker.vx=attacker.dir*(attacker.combo===3?160:70);
 }else{
  attacker.combo=0;
  attacker.stateT=0.34;
  attacker.vx=attacker.dir*110;
 }
 sfx('swing');
}

function jumpFighter(f){
 if(roundState!=='fight')return;
 if(f.y>=GROUND&&f.state!=='hurt'&&f.state!=='super'){
  f.vy=-f.base.jump;
  spawnParticles(f.x,GROUND,'#d99a6c',6);
 }
}

// ربط الأزرار ولوحة المفاتيح
function bindHold(el,onDown,onUp){
 el.addEventListener('pointerdown',e=>{e.preventDefault();el.classList.add('pressed');onDown()});
 ['pointerup','pointercancel','pointerleave'].forEach(ev=>el.addEventListener(ev,()=>{el.classList.remove('pressed');if(onUp)onUp()}));
}
bindHold($('btnLeft'),()=>keys.left=true,()=>keys.left=false);
bindHold($('btnRight'),()=>keys.right=true,()=>keys.right=false);
bindHold($('btnJump'),()=>jumpFighter(p1));
bindHold($('btnPunch'),()=>triggerAttack(p1,'punch'));
bindHold($('btnKick'),()=>triggerAttack(p1,'kick'));
bindHold($('btnSuper'),()=>triggerAttack(p1,'super'));

addEventListener('keydown',e=>{
 if($('game').hidden)return;
 if(e.code==='ArrowLeft'||e.code==='KeyA')keys.left=true;
 if(e.code==='ArrowRight'||e.code==='KeyD')keys.right=true;
 if(e.code==='ArrowUp'||e.code==='KeyW')jumpFighter(p1);
 if(e.code==='KeyZ'||e.code==='KeyJ')triggerAttack(p1,'punch');
 if(e.code==='KeyX'||e.code==='KeyK')triggerAttack(p1,'kick');
 if(e.code==='KeyC'||e.code==='KeyL'||e.code==='Space')triggerAttack(p1,'super');
});
addEventListener('keyup',e=>{
 if(e.code==='ArrowLeft'||e.code==='KeyA')keys.left=false;
 if(e.code==='ArrowRight'||e.code==='KeyD')keys.right=false;
});

function isBlocking(f){
 if(f.state!=='idle'&&f.state!=='walk')return false;
 if(f.isAI)return f.aiBlock;
 return (f.dir===1&&keys.left)||(f.dir===-1&&keys.right);
}

function applyDamage(target,attacker,dmg,knockX,knockY,isHeavy){
 const blocked=isBlocking(target);
 const finalDmg=blocked?Math.ceil(dmg*0.25):dmg;
 target.hp=Math.max(0,target.hp-finalDmg);
 attacker.superMeter=Math.min(100,attacker.superMeter+dmg*1.3);
 target.superMeter=Math.min(100,target.superMeter+dmg*0.9);

 if(blocked){
  sfx('block');
  target.vx=attacker.dir*(knockX*0.5);
  spawnParticles(target.x+target.dir*15,target.y-65,'#38bdf8',8);
 }else{
  sfx(isHeavy?'heavy':'hit');
  target.state='hurt';
  target.stateT=isHeavy?0.36:0.2;
  target.vx=attacker.dir*knockX;
  if(knockY)target.vy=knockY;
  shake=isHeavy?0.24:0.12;
  spawnParticles(target.x,target.y-60,isHeavy?'#ffd94a':'#ff4d6d',isHeavy?18:10);
 }

 if(target.hp<=0){
  target.state='ko';
  target.vy=-380;
  target.vx=attacker.dir*260;
  roundState='over';
  stateTimer=2.2;
  slowMo=0.35;
  sfx('ko');
  if(target===p2)p1Wins++;else p2Wins++;
 }
}

function updateAI(dt){
 if(roundState!=='fight'||p2.state==='hurt'||p2.state==='ko')return;
 p2.aiTimer-=dt;
 const dist=Math.abs(p1.x-p2.x);
 const rate=difficulty==='easy'?0.55:difficulty==='hard'?0.18:0.32;

 if(p2.aiTimer<=0){
  p2.aiTimer=rate+Math.random()*0.15;
  p2.aiBlock=false;
  if(p2.superMeter>=100&&dist<380&&Math.random()<(difficulty==='easy'?0.3:0.75)){
   triggerAttack(p2,'super');return;
  }
  if(dist<88){
   if((p1.state==='punch'||p1.state==='kick')&&Math.random()<(difficulty==='hard'?0.65:0.3)){
    p2.aiBlock=true;
   }else{
    triggerAttack(p2,Math.random()<0.6?'punch':'kick');
   }
  }else if(dist<240&&Math.random()<0.15){
   jumpFighter(p2);
  }
 }

 if(p2.state==='idle'||p2.state==='walk'){
  if(!p2.aiBlock&&dist>76){
   p2.vx=p2.dir*p2.base.speed*(difficulty==='easy'?0.7:1);
   p2.state='walk';
  }else if(p2.state==='walk'){
   p2.state='idle';
  }
 }
}

function updateFighter(f,dt){
 f.comboWindow=Math.max(0,f.comboWindow-dt);
 if(f.stateT>0){
  f.stateT-=dt;
  if(f.stateT<=0&&f.state!=='ko'){
   f.state='idle';
  }
 }

 // حركة اللاعب البشري
 if(!f.isAI&&roundState==='fight'&&(f.state==='idle'||f.state==='walk')){
  if(keys.left){f.vx=-f.base.speed;f.state='walk'}
  else if(keys.right){f.vx=f.base.speed;f.state='walk'}
  else{f.state='idle'}
 }

 // فيزياء الحركة والجاذبية
 f.x+=f.vx*dt;
 f.vx*=Math.pow(0.001,dt);
 if(f.y<GROUND||f.vy<0){
  f.vy+=1650*dt;
  f.y+=f.vy*dt;
  if(f.y>=GROUND){f.y=GROUND;f.vy=0}
 }
 f.x=Math.max(55,Math.min(W-55,f.x));

 // التحقق من إصابة الضربات القريبة
 const target=f===p1?p2:p1;
 if((f.state==='punch'||f.state==='kick')&&!f.hitDone&&f.stateT<0.14){
  const reach=f.state==='kick'?96:82;
  const dx=(target.x-f.x)*f.dir;
  if(dx>0&&dx<reach&&Math.abs(target.y-f.y)<65){
   f.hitDone=true;
   const isFinisher=f.state==='punch'&&f.combo===3;
   const isKick=f.state==='kick';
   const dmg=Math.round((isFinisher?14:isKick?11:6)*f.base.pwr);
   applyDamage(target,f,dmg,isFinisher||isKick?260:110,isFinisher?-240:0,isFinisher||isKick);
  }
 }
}

function drawArena(){
 // سماء غروب حماسية (حارة سعودية)
 const sky=ctx.createLinearGradient(0,0,0,GROUND);
 sky.addColorStop(0,'#1e1b4b');sky.addColorStop(0.55,'#7c2d12');sky.addColorStop(1,'#f59e0b');
 ctx.fillStyle=sky;ctx.fillRect(0,0,W,H);

 // شمس كبيرة
 ctx.fillStyle='rgba(254,240,138,0.85)';
 ctx.beginPath();ctx.arc(400,150,52,0,Math.PI*2);ctx.fill();

 // مباني الحارة في الخلفية
 ctx.fillStyle='#271c3a';
 [[20,170,110,175],[140,130,95,215],[250,190,120,155],[440,145,105,200],[560,180,115,165],[685,140,95,205]].forEach(([bx,by,bw,bh])=>{
  ctx.fillRect(bx,by,bw,bh);
  ctx.fillStyle='#fbbf24';
  for(let wy=by+18;wy<GROUND-30;wy+=32){
   for(let wx=bx+16;wx<bx+bw-20;wx+=28){
    if((wx+wy)%3===0)ctx.fillRect(wx,wy,12,16);
   }
  }
  ctx.fillStyle='#271c3a';
 });

 // الأرضية الإسفلتية
 ctx.fillStyle='#1f2937';ctx.fillRect(0,GROUND,W,H-GROUND);
 ctx.fillStyle='#fbbf24';ctx.fillRect(0,GROUND,W,5);
 ctx.fillStyle='rgba(255,255,255,0.18)';
 for(let i=30;i<W;i+=90)ctx.fillRect(i,GROUND+34,48,6);
}

function drawHUD(){
 // شريط دم اللاعب 1 (يمين) و اللاعب 2 (يسار)
 const drawBar=(f,x,isRight)=>{
  const w=310,h=22;
  ctx.fillStyle='rgba(0,0,0,0.6)';
  ctx.beginPath();ctx.roundRect(x-3,16,w+6,h+6,8);ctx.fill();

  const ratio=f.hp/f.maxHp;
  ctx.fillStyle=ratio>0.5?'#22c55e':ratio>0.25?'#eab308':'#ef4444';
  const fillW=w*ratio;
  ctx.beginPath();
  ctx.roundRect(isRight?x+(w-fillW):x,19,fillW,h,6);
  ctx.fill();

  // عداد القاضية تحت الدم
  ctx.fillStyle='rgba(0,0,0,0.6)';
  ctx.fillRect(x,46,w,8);
  ctx.fillStyle=f.superMeter>=100?'#fde047':'#38bdf8';
  const sW=w*(f.superMeter/100);
  ctx.fillRect(isRight?x+(w-sW):x,46,sW,8);

  // الاسم ونقاط الجولات
  ctx.fillStyle='#fff';ctx.font='800 15px system-ui';
  ctx.textAlign=isRight?'right':'left';
  ctx.fillText(f.base.name,isRight?x+w:x,72);

  // دوائر الفوز بالجولات
  const wins=f===p1?p1Wins:p2Wins;
  for(let i=0;i<2;i++){
   ctx.fillStyle=i<wins?'#ffd94a':'rgba(255,255,255,0.2)';
   ctx.beginPath();
   ctx.arc(isRight?x+12+i*22:x+w-12-i*22,67,7,0,Math.PI*2);
   ctx.fill();
  }
 };

 drawBar(p1,W-335,true);
 drawBar(p2,25,false);

 // علامة VS في المنتصف
 ctx.fillStyle='#ffd94a';ctx.font='900 22px system-ui';ctx.textAlign='center';
 ctx.fillText('VS',W/2,38);

 // تحديث زر القاضية
 $('btnSuper').classList.toggle('ready',p1.superMeter>=100);

 // نصوص بداية ونهاية الجولة
 if(roundState==='intro'||roundState==='over'){
  ctx.fillStyle='rgba(15,10,25,0.72)';
  ctx.beginPath();ctx.roundRect(W/2-190,H/2-55,380,105,18);ctx.fill();
  ctx.strokeStyle='#ffd94a';ctx.lineWidth=2;ctx.stroke();

  ctx.fillStyle='#ffd94a';ctx.font='900 32px system-ui';ctx.textAlign='center';
  if(roundState==='intro'){
   ctx.fillText(stateTimer>0.5?`الجولة ${round}`:'تـضـاربـوا! 🔥',W/2,H/2+8);
  }else{
   const matchEnd=p1Wins>=2||p2Wins>=2;
   const title=matchEnd?(p1Wins>=2?'🏆 مبروك الفوز يا بطل!':'💀 هاردلك.. الخصم جلدك!'):'ضربة قاضية! K.O';
   ctx.fillText(title,W/2,H/2-5);
   ctx.fillStyle='#fff';ctx.font='700 16px system-ui';
   ctx.fillText(matchEnd?'اضغط هنا للعب مرة ثانية':'استعد للجولة التالية...',W/2,H/2+30);
  }
 }
}

cv.addEventListener('pointerdown',()=>{
 if(roundState==='over'&&(p1Wins>=2||p2Wins>=2))startMatch();
});

let last=performance.now();
function loop(now){
 const rawDt=Math.min(0.033,(now-last)/1000);last=now;
 if(roundState!=='stop'){
  const dt=rawDt*slowMo;
  gameTime+=dt;
  if(slowMo<1)slowMo=Math.min(1,slowMo+rawDt*0.8);

  if(roundState==='intro'){
   stateTimer-=rawDt;
   if(stateTimer<=0)roundState='fight';
  }else if(roundState==='over'){
   stateTimer-=rawDt;
   if(stateTimer<=0&&p1Wins<2&&p2Wins<2){
    round++;resetRound();
   }
  }

  // توجيه اللاعبين تلقائياً نحو بعض
  if(roundState==='fight'){
   if(p1.y>=GROUND)p1.dir=p2.x>=p1.x?1:-1;
   if(p2.y>=GROUND)p2.dir=p1.x>=p2.x?1:-1;
  }

  updateAI(dt);
  updateFighter(p1,dt);
  updateFighter(p2,dt);

  // تحديث القذائف (القاضيات)
  projectiles.forEach(pr=>{
   pr.x+=pr.vx*dt;pr.life-=dt;
   const target=pr.owner===p1?p2:p1;
   if(Math.abs(pr.x-target.x)<42&&Math.abs(pr.y-(target.y-55))<55){
    pr.life=0;
    applyDamage(target,pr.owner,Math.round(28*pr.owner.base.pwr),340,-300,true);
   }
  });
  projectiles=projectiles.filter(pr=>pr.life>0&&pr.x>0&&pr.x<W);

  // الرسم
  ctx.save();
  if(shake>0){
   shake=Math.max(0,shake-rawDt);
   ctx.translate((Math.random()-0.5)*16*shake*4,(Math.random()-0.5)*16*shake*4);
  }
  drawArena();
  drawFighter(ctx,p2.base,p2.x,p2.y,p2.dir,p2.state,gameTime,isBlocking(p2));
  drawFighter(ctx,p1.base,p1.x,p1.y,p1.dir,p1.state,gameTime,isBlocking(p1));

  // رسم القذائف الخاصة
  projectiles.forEach(pr=>{
   ctx.fillStyle=pr.col;
   ctx.beginPath();ctx.arc(pr.x,pr.y,18,0,Math.PI*2);ctx.fill();
   ctx.font='22px system-ui';ctx.textAlign='center';
   const icon=pr.type==='slipper'?'🩴':pr.type==='books'?'📚':pr.type==='lightning'?'⚡':'💥';
   ctx.fillText(icon,pr.x,pr.y+8);
  });

  // رسم الشرارات
  particles.forEach(pt=>{
   pt.x+=pt.vx*dt;pt.y+=pt.vy*dt;pt.life-=dt;
   ctx.globalAlpha=Math.max(0,pt.life*2);
   ctx.fillStyle=pt.col;
   ctx.beginPath();ctx.arc(pt.x,pt.y,pt.r,0,Math.PI*2);ctx.fill();
  });
  ctx.globalAlpha=1;
  particles=particles.filter(pt=>pt.life>0);
  ctx.restore();

  drawHUD();
 }
 requestAnimationFrame(loop);
}
requestAnimationFrame(loop);
</script>
</body>
</html>
