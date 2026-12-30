// In-game stills are captured in Studio. Keep the 3D playhead, lighting,
// audio, zoom and auto-orbit intact until the visitor closes the album.
const album=$('album');
let roll=0, exposure=0, swipeStart=null;
// Preserve the full field of view on wide displays. Portrait screens
// open on the subject and keep a one-tap path to the uncropped frame.
const cropScreen=matchMedia('(max-aspect-ratio:1/1) and (min-height:501px)');
let inspectPhoto=null;
function sizePhoto(){
 const on=inspectPhoto??cropScreen.matches;
 press('detailPhoto',on);
 album.classList.toggle('inspect',on);
 $('detailPhoto').querySelector('span').textContent=on?'Целиком':'Крупнее';
}
$('detailPhoto').onclick=()=>{inspectPhoto=!album.classList.contains('inspect');sizePhoto()};
cropScreen.addEventListener('change',sizePhoto);
sizePhoto();
const albumSelect=(next,step=0)=>{
 const sets=asset.scenes;
 roll=(next+sets.length)%sets.length;
 const scene=sets[roll], frames=scene.panels;
 exposure=(step+frames.length)%frames.length;
 const [jpeg,action,alt,take=scene.shot,pose=scene.index,probe=scene.scene]=frames[exposure];
 const centre=scene.focus?.[exposure]??scene.focus?.[0]??50;
 $('image').style.setProperty('--centre',centre+'%');
 $('image').alt=alt;
 $('image').src='data:image/jpeg;base64,'+jpeg;
 $('photo').setAttribute('aria-label',alt+' '+action);
 $('folioName').textContent=scene.title;
 $('folioCount').textContent='КАДР '+pad(exposure+1)+' / '+pad(frames.length);
 $('folioPlace').textContent=probe?'ПРОБА '+pad(probe):'СЮЖЕТ';
 $('advance').querySelector('span').textContent=action;
 $('matchView').querySelector('span').textContent=labels[take].replace('Скример · ','')+' в 3D';
 $('matchView').setAttribute('aria-label',$('matchView').textContent.trim());
 $('matchView').onclick=()=>{
  const number=takes.findIndex(t=>t.id===take);
  album.close();
  pick(number,false);resetCamera();seek(pose);
  last=0;
 };
 [...$('proofs').children].forEach((btn,i)=>btn.setAttribute('aria-pressed',String(i===roll)));
};
function showAlbum(){
 if(album.open)return;
 silence();
 albumSelect(roll,exposure);
 album.showModal();
}
function moveScene(by){albumSelect(roll+by)}
function moveStill(by){albumSelect(roll,exposure+by)}
for(const [i,scene] of asset.scenes.entries()){
 const btn=document.createElement('button'),pic=new Image(),num=document.createElement('span');
 btn.title=pad(i+1)+'  '+scene.title;
 btn.setAttribute('aria-label',btn.title);
 pic.alt='';pic.draggable=false;
 pic.loading='lazy';
 pic.src='data:image/jpeg;base64,'+scene.panels[0][0];
 num.textContent=pad(i+1);
 btn.append(pic,num);
 btn.onclick=()=>albumSelect(i);
 $('proofs').append(btn);
}
$('albumOpen').onclick=showAlbum;
$('leaveAlbum').onclick=()=>album.close();
album.addEventListener('close',()=>{last=0;dirty=true;cueSound()});
$('prevSet').onclick=()=>moveScene(-1);
$('nextSet').onclick=()=>moveScene(1);
$('advance').onclick=()=>moveStill(1);
$('photo').onpointerdown=e=>{swipeStart=e.clientX};
$('photo').onpointercancel=()=>{swipeStart=null};
$('photo').onclick=e=>{
 const shift=e.detail&&swipeStart!=null?e.clientX-swipeStart:0;
 swipeStart=null;
 if(Math.abs(shift)>40)moveScene(shift>0?-1:1);
 else moveStill(1);
};
function albumKey(event){
 const code=event.code;
 if(code==='Space'&&event.target.matches?.('#proofs button:focus-visible'))return;
 const num=/^(Digit|Numpad)[1-9]$/.test(code)?Number(code.slice(-1)):0;
 const select=num&&num<=asset.scenes.length?()=>albumSelect(num-1):null;
 const action=select||{
  Escape:()=>album.close(),KeyG:()=>album.close(),KeyF:expand,KeyZ:()=>$('detailPhoto').click(),KeyM:()=>$('matchView').click(),
  Space:()=>moveStill(1),ArrowDown:()=>moveStill(1),ArrowUp:()=>moveStill(-1),
  ArrowLeft:()=>moveScene(-1),ArrowRight:()=>moveScene(1)
 }[code];
 if(action){event.preventDefault();if(!event.repeat||code.startsWith('Arrow'))action()}
}
