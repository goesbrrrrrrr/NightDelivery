const $=id=>document.getElementById(id);
const labels={
 watch:'Наблюдение',window:'У окна',lunge:'Выпад',run:'Погоня',flash:'Вспышка',grab:'Захват',glass:'За стеклом',
 lift:'Скример · Лифт',stairs:'Скример · Лестница',parcel:'Скример · Посылка',paper:'Скример · Записка'
};
const framing={
 watch:[4.84,.6,10.55],window:[4.84,.62,10.8],lunge:[4.67,1.1,10.82],run:[4.4,1.22,10.45],
 flash:[4.4,1.22,10.45],grab:[4.14,1.8,10.1],glass:[3.18,1.78,8.35]
};
const reduced=matchMedia('(prefers-reduced-motion: reduce)').matches;
const compact=matchMedia('(max-width:760px),(max-height:432px)');
const clockTime=t=>t.toFixed(2).replace('.',',');
const pad=n=>String(n).padStart(2,'0');
let canvas=$('view'),render,software=false,selection=0,frame=0,playing=!reduced,speed=1,loop=true,sequence=false;
let face=false,auto=false,dark=false,hand=0;
let yaw=-.235,pitch=.076,zoom=1,panX=0,panY=0,distance=0,aim=null;
let width,height,center,areaHeight,areaWidth,beam=null,dirty=true,last=0;
const pointers=new Map();
function makeRenderer(){
 let gl=canvas.getContext('webgl',{antialias:true,alpha:true,powerPreference:'low-power'});
 if(gl){
  try{render=createScene(gl);software=false;canvas.dataset.renderer='webgl';return}
  catch(error){
   console.warn(error);
   const other=canvas.cloneNode(false);canvas.replaceWith(other);canvas=other;
  }
 }
 render=softwareScene(canvas);software=true;canvas.dataset.renderer='software';
}
makeRenderer();
canvas.addEventListener('webglcontextlost',event=>event.preventDefault());
canvas.addEventListener('webglcontextrestored',()=>{makeRenderer();layout()});
function grain(){
 const surface=document.createElement('canvas');surface.width=surface.height=384;
 const g=surface.getContext('2d'),im=g.createImageData(384,384);
 let state=13457;
 const rnd=()=>{state=state*16807%2147483647;return state/2147483647};
 for(let i=0;i<im.data.length;i+=4){
  const n=104+rnd()*72+(rnd()-.5)*68;
  im.data[i]=im.data[i+1]=im.data[i+2]=n;im.data[i+3]=255;
 }
 g.putImageData(im,0,0);
 for(let i=0;i<66;i++){
  const x=rnd()*384,y=rnd()*384;
  g.beginPath();g.strokeStyle='rgba(204,207,199,'+(rnd()*.45)+')';g.lineWidth=rnd();
  g.moveTo(x,y);g.lineTo(x+2*rnd(),y+rnd()**3*47);g.stroke();
 }
 const texture='url('+surface.toDataURL()+')';
 document.querySelector('.grain').style.backgroundImage=texture;
 document.documentElement.style.setProperty('--specks',texture);
}
grain();
function layout(){
 width=canvas.clientWidth;height=canvas.clientHeight;
 const scale=Math.min(devicePixelRatio||1,software?1.4:2,Math.sqrt((software?1350000:3200000)/Math.max(width*height,1)));
 canvas.width=Math.max(1,Math.round(width*scale));canvas.height=Math.max(1,Math.round(height*scale));
 const mobile=compact.matches;
 const left=mobile?0:$('catalog').getBoundingClientRect().right;
 const right=mobile?width-22:$('tools').getBoundingClientRect().left;
 const head=document.querySelector('header').clientHeight;
 const top=mobile?head:head*.83, bottom=height-(mobile?9:Math.min(height*.065,64));
 areaWidth=Math.max(right-left-12,80);areaHeight=Math.max(bottom-top,60);
 center=[(left+right)*.5,(bottom+top)*.5];
 beam=null;dirty=true;
}
window.addEventListener('resize',layout);
new ResizeObserver(layout).observe($('stage'));
layout();
function tick(time){
 if(cinema.open){readMovie();last=0;requestAnimationFrame(tick);return}
 if(album.open||document.hidden){last=0;requestAnimationFrame(tick);return}
 const elapsed=Math.max(0,Math.min(.125,(time-(last||time))/1000));
 if(software&&last&&time-last<31&&!dirty){requestAnimationFrame(tick);return}
 last=time;
 if(playing){
  const total=durationFrames(),next=playhead(elapsed);
  if(next<total)setFrame(next);
  else if(loop){setFrame(next%total);cueSound()}
  else{setFrame(total-1);play(false)}
  dirty=true;
 }
 if(auto){yaw+=elapsed*.54;dirty=true}
 if(dirty&&width>0&&height>0){
  const take=takes[selection],pose=sample(take,frame);
  const [y,z,size]=framing[take.id]||[4.08,1.8,9.85],head=pose[indexOfJoint('Hood')];
  let target=face?add(head.p,rotate(head.q,[0,.585,.364])):[0,y,z];
  if(hand){
   const palm=pose[indexOfJoint('Claw'+hand)];
   const mid=pose[indexOfJoint('Hook'+hand)];
   target=mix(add(palm.p,rotate(palm.q,[0,-.55,.026])),add(mid.p,rotate(mid.q,[0,-.28,.108])),.69);
  }
  const focal=height*1.84;
  const span=hand?3.53:face?2.75:size;
  const breadth=hand?3.03:face?2.38:take.id==='watch'||take.id==='window'?5.66:take.id==='glass'?8.1:8.6;
  const range=Math.max(1.9,Math.max(span/areaHeight,breadth/areaWidth)*focal/zoom);
  const alpha=!aim||reduced||pointers.size?1:1-Math.exp(-elapsed*18);
  distance=distance?distance+(range-distance)*alpha:range;
  aim=aim?mix(aim,target,(face||hand)&&playing&&Math.abs(distance-range)<.04?1:alpha):target;
  dirty=Math.abs(range-distance)>.0005||Math.hypot(...sub(aim,target))>.0005;
  if(!dirty){distance=range;aim=target}
  const camera=getCamera(aim,yaw,pitch,distance,{center:[center[0]+panX,center[1]+panY],focal});
  const light=beam||[center[0],center[1]-(face||hand?0:areaHeight*.264)];
  render(pose,camera,dark?1:0,light,width,height);
  updateTime();
 }
 requestAnimationFrame(tick);
}
function press(id,state){$(id).setAttribute('aria-pressed',String(state))}
function icon(id,name){$(id).querySelector('use').setAttribute('href','#'+name)}
// The audio file follows the Blender markers exactly at 30 fps. Decode on
// the first gesture only. A sequence shares one voice across every cut.
let audible=false,context=null,recording=null,voice=null;
const offsets=[];
let frameIndex=0;
for(const take of takes){offsets.push(frameIndex);frameIndex+=take.frames.length}
// Audio continues through a slow software-rendered frame. Use its clock
// until the next seek, even if the buffer ended before the last repaint.
let soundOrigin=null;
function playhead(elapsed){
 if(soundOrigin&&context.state==='running'){
  const seconds=Math.max(0,context.currentTime-soundOrigin.time);
  return soundOrigin.at+seconds*speed*asset.fps;
 }
 return cursor()+elapsed*speed*asset.fps;
}
function silence(){
 soundOrigin=null;
 if(!voice)return;
 const {source,gain}=voice,t=context.currentTime;
 if(gain.gain.cancelAndHoldAtTime)gain.gain.cancelAndHoldAtTime(t);
 else{const v=gain.gain.value;gain.gain.cancelScheduledValues(t);gain.gain.setValueAtTime(v,t)}
 gain.gain.linearRampToValueAtTime(0,t+.017);
 source.stop(t+.02);voice=null;
}
function cueSound(){
 silence();
 if(!audible||!recording||!playing||album.open||cinema.open||document.hidden)return;
 const offset=(offsets[selection]+frame)/asset.fps;
 const duration=(durationFrames()-cursor())/asset.fps;
 if(duration<.008||offset>=recording.duration)return;
 const source=context.createBufferSource(),gain=context.createGain();
 const now=context.currentTime,length=duration/speed;
 source.buffer=recording;source.playbackRate.value=speed;
 const edge=Math.min(.019,length*.32);
 gain.gain.setValueAtTime(0,now);
 gain.gain.linearRampToValueAtTime(.72,now+edge);
 gain.gain.setValueAtTime(.72,now+length-edge);
 gain.gain.linearRampToValueAtTime(0,now+length);
 source.connect(gain);gain.connect(context.destination);
 source.onended=()=>{
  source.disconnect();gain.disconnect();
  if(voice&&voice.source===source)voice=null;
 };
 source.start(now,offset,duration);voice={source,gain};
 soundOrigin={at:cursor(),time:now};
}
function soundState(){
 const label=audible?'Выключить звук':'Включить звук';
 press('sound',audible);icon('sound',audible?'waves':'quiet');
 $('sound').title=label+' (S)';
 $('sound').setAttribute('aria-label',label);
}
let loading;
async function toggleSound(){
 audible=!audible;soundState();
 if(!audible){silence();return}
 try{
  context??=new (window.AudioContext||window.webkitAudioContext)();
  await context.resume();
  loading??=context.decodeAudioData(Uint8Array.from(atob(asset.foley),c=>c.charCodeAt(0)).buffer);
  recording=await loading;
  cueSound();
 }catch{
  audible=false;soundState();loading=null;
  $('sound').title='Браузер не смог воспроизвести звук';
 }
}
$('sound').onclick=toggleSound;
function play(value){
 playing=value;
 if(playing&&cursor()>=durationFrames()-1)setFrame(0);
 cueSound();
 icon('toggle',playing?'pause':'play');
 const label=playing?'Пауза':'Воспроизвести';
 $('toggle').setAttribute('aria-label',label);$('toggle').title=label+' (пробел)';
 document.body.classList.toggle('paused',!playing);dirty=true;
}
function updateTime(){
 const n=durationFrames(),pos=cursor();
 const at=clamp(pos,0,n-1),index=Math.floor(at)+1;
 const info='Кадр '+index+' из '+n;
 $('now').value=clockTime((pos>=n-1?n:pos)/asset.fps);
 $('now').title=info;
 if(!playing)$('frameReadout').textContent='←   '+info+'   →';
 $('seek').value=at;$('seek').style.setProperty('--p',100*at/(n-1)+'%');
 $('seek').setAttribute('aria-valuetext',info);$('seek').title=info;
}
// One timeline for a clip or the complete performance. Frame zero of
// each take is a cut. The sound can pass the cut without a fresh attack.
function durationFrames(){return sequence?frameIndex:takes[selection].frames.length}
function cursor(){return frame+(sequence?offsets[selection]:0)}
function setFrame(next){
 if(sequence){
  let index=selection;
  while(index>0&&next<offsets[index])index--;
  while(index+1<takes.length&&next>=offsets[index+1])index++;
  if(index!==selection){
   selection=index;highlight();aim=null;
  }
  frame=next-offsets[selection];
 }else frame=next;
}
function highlight(){
 const t=takes[selection];
 [...$('list').children].forEach((el,i)=>{
  el.classList.toggle('selected',i===selection);
  el.setAttribute('aria-pressed',String(i===selection));
 });
 $('mobileSelect').selectedIndex=sequence?takes.length:selection;
 $('mobile-title').textContent=(sequence?'Все · ':pad(selection+1)+'   ')+labels[t.id];
 press('playAll',sequence);
 $('playAll').title=sequence?'Оставить текущую анимацию (K)':'Смотреть все анимации подряд (K)';
 $('seek').max=durationFrames()-1;
 $('end').textContent=clockTime(durationFrames()/asset.fps);
 $('repeat').title=sequence?'Повтор всей серии':'Повтор анимации';
}
function pick(index,start=true){
 sequence=false;
 selection=(index+takes.length)%takes.length;frame=0;
 highlight();play(start);updateTime();
}
function playAll(){
 if(sequence){
  sequence=false;highlight();updateTime();cueSound();return;
 }
 selection=0;frame=0;sequence=true;
 highlight();play(true);updateTime();
}
function seek(value){
 play(false);setFrame(clamp(value,0,durationFrames()-1));aim=null;updateTime();dirty=true;
}
function step(n){seek(Math.floor(cursor())+n)}
function light(value){
 dark=value;press('studio',!dark);press('hall',dark);
 document.body.classList.toggle('dark',dark);beam=null;dirty=true;
 $('gesture').innerHTML=dark?'<svg><use href="#drag"/></svg> Ведите курсором, чтобы светить':'<svg><use href="#drag"/></svg> Вращайте мышью <b>·</b> Колесо для масштаба';
}
function rotateAuto(value){auto=value;press('auto',auto);dirty=true}
function magnify(factor){zoom=clamp(zoom*factor,.48,(face||hand)?2.4:5);dirty=true}
function nextHand(){resetCamera(false,hand===-1?1:hand===1?0:-1)}
function resetCamera(close=false,side=0){
 hand=side;
 const tip=hand===-1?'Левая кисть':hand===1?'В полный рост':'Правая кисть';
 press('hands',!!hand);
 $('hands').dataset.tip=tip+' · H';
 $('hands').setAttribute('aria-label',hand===-1?'Рассмотреть левую кисть':hand===1?tip:'Рассмотреть правую кисть');
 $('hands').querySelector('svg').style.transform=hand===1?'scaleX(-1)':'';
 face=close;press('face',face);$('face').dataset.tip=face?'В полный рост · M':'Лицо · M';
 $('face').setAttribute('aria-label',face?'В полный рост':'Рассмотреть лицо');
 yaw=hand?hand*.69:face?0:-.235;pitch=hand ? .154:face?0:.076;zoom=1;panX=panY=0;beam=null;
 rotateAuto(false);dirty=true;
}
async function expand(){
 try{
  if(document.fullscreenElement)await document.exitFullscreen();
  else if(document.documentElement.requestFullscreen)await document.documentElement.requestFullscreen();
 }catch(e){console.warn(e)}
}
if(!document.fullscreenEnabled)$('fullscreen').hidden=true;
document.addEventListener('fullscreenchange',()=>{
 const full=!!document.fullscreenElement;icon('fullscreen',full?'small':'full');
 $('fullscreen').title=(full?'Выйти из полноэкранного режима':'На весь экран')+' (F)';
 $('fullscreen').setAttribute('aria-label',$('fullscreen').title);layout();
});
$('count').textContent=pad(takes.length);
takes.forEach(({id,frames},i)=>{
 const btn=document.createElement('button');btn.className='take';btn.dataset.id=id;
 btn.innerHTML='<span class="num">'+pad(i+1)+'</span><span>'+labels[id]+'</span><span class="duration">'+clockTime(frames.length/asset.fps)+' с</span>';
 btn.onclick=()=>pick(i);$('list').appendChild(btn);
 $('mobileSelect').add(new Option(pad(i+1)+'  '+labels[id],i));
});
$('studio').onclick=()=>light(false);$('hall').onclick=()=>light(true);
$('hands').onclick=nextHand;
$('fullscreen').onclick=expand;$('auto').onclick=()=>rotateAuto(!auto);$('face').onclick=()=>resetCamera(!face);
$('closer').onclick=()=>magnify(1.25);$('farther').onclick=()=>magnify(.8);$('resetCam').onclick=()=>resetCamera();
$('nextFrame').onclick=()=>step(1);$('prevFrame').onclick=()=>step(-1);
$('toggle').onclick=()=>play(!playing);
$('repeat').onclick=()=>{loop=!loop;press('repeat',loop)};
$('speedSelect').onchange=e=>{speed=+e.target.value;cueSound();$('rate').textContent=e.target.selectedOptions[0].text};
$('playAll').onclick=playAll;
$('mobileSelect').add(new Option('Все подряд · '+takes.length,'all'));
$('mobileSelect').onchange=e=>e.target.value==='all'?playAll():pick(+e.target.value);
$('prevTake').onclick=()=>pick(selection-1);$('nextTake').onclick=()=>pick(selection+1);
$('seek').onpointerdown=()=>play(false);
$('seek').oninput=e=>seek(Math.round(+e.target.value));
$('seek').onkeydown=event=>{
 if(event.key==='Home'||event.key==='End'){event.preventDefault();seek(event.key==='Home'?0:durationFrames()-1)}
};
canvas.oncontextmenu=e=>e.preventDefault();
canvas.onwheel=e=>{
 e.preventDefault();magnify(Math.exp(-clamp(e.deltaY*(e.deltaMode===1?20:1),-300,300)*.00155));
};
canvas.ondblclick=()=>resetCamera(!face);
canvas.onpointerdown=e=>{
 if(e.button!==0&&e.button!==2&&e.button!==1)return;
 canvas.setPointerCapture(e.pointerId);
 pointers.set(e.pointerId,[e.clientX,e.clientY]);rotateAuto(false);
};
function pan(dx,dy){
 panX=clamp(panX+dx,-areaWidth*.65,areaWidth*.65);
 panY=clamp(panY+dy,-areaHeight*1.6,areaHeight*1.6);
}
canvas.onpointermove=e=>{
 const current=[e.clientX,e.clientY];
 const last=pointers.get(e.pointerId);
 if(!last){if(dark){beam=current;dirty=true}return}
 const [dx,dy]=sub(current,last);
 if(pointers.size>1){
  const other=[...pointers].find(([id])=>id!==e.pointerId)[1];
  const d=Math.hypot(...sub(last,other));
  if(d>2)magnify(Math.hypot(...sub(current,other))/d);
  pan(dx*.5,dy*.5);
 }else if(e.buttons===2||e.buttons===4||e.shiftKey){pan(dx,dy)}
 else{yaw-=dx*.009;pitch=clamp(pitch+dy*.007,-1.24,1.42)}
 pointers.set(e.pointerId,current);dirty=true;
};
canvas.onlostpointercapture=canvas.onpointercancel=canvas.onpointerup=e=>pointers.delete(e.pointerId);
canvas.onpointerleave=()=>{beam=null;dirty=true};
document.addEventListener('keydown',e=>{
 if(e.ctrlKey||e.altKey||e.metaKey||e.target.tagName==='SELECT')return;
 if(cinema.open){cinemaKey(e);return}
 if(album.open){albumKey(e);return}
 if(e.code==='Space'&&e.target.matches?.('button:focus-visible:not(.take)')&&e.target.id!=='toggle')return;
 const handler={
  Space:()=>play(!playing),ArrowLeft:()=>step(-1),ArrowRight:()=>step(1),
  ArrowDown:()=>pick(selection+1),ArrowUp:()=>pick(selection-1),
  Equal:()=>magnify(1.18),Minus:()=>magnify(1/1.18),KeyR:()=>resetCamera(),
  KeyB:showMovie,KeyG:showAlbum,KeyK:playAll,KeyS:toggleSound,KeyH:nextHand,KeyA:()=>rotateAuto(!auto),KeyF:expand,KeyL:()=>light(!dark),KeyM:()=>resetCamera(!face)
 }[e.code];
 if(handler){e.preventDefault();if(!e.repeat||e.code.startsWith('Arrow')||['Equal','Minus'].includes(e.code))handler()}
});
document.addEventListener('visibilitychange',()=>{last=0;cueSound()});
/*ALBUM*/
/*CINEMA*/
pick(0,!reduced);requestAnimationFrame(tick);
