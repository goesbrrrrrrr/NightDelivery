// The film and the model share frame numbers. Keep the 3D selection alive
// behind the screen so cancelling a preview never moves the user's camera.
const cinema=$('cinema'),movie=$('movie'),movieSeek=$('movieSeek');
const rates=[1,.5,.25,1.5,2];
let moviePosition=0,movieShot=0,resumeMovie=false;
movie.volume=.72;
movieSeek.max=frameIndex-1;
$('movieEnd').textContent=clockTime(frameIndex/asset.fps);
for(const start of offsets.slice(1)){
 const mark=document.createElement('i');
 mark.style.left=100*start/(frameIndex-1)+'%';$('cuts').append(mark);
}
function movieAt(n){
 n=clamp(Math.floor(n),0,frameIndex-1);
 moviePosition=n;
 while(movieShot>0&&n<offsets[movieShot])movieShot--;
 while(movieShot+1<takes.length&&n>=offsets[movieShot+1])movieShot++;
 const title=labels[takes[movieShot].id];
 const info='Кадр '+(n+1)+' из '+frameIndex;
 $('cutNumber').textContent=pad(movieShot+1)+' / '+pad(takes.length);
 $('cutTitle').textContent=title;
 $('longMovieFrame').textContent=info;
 $('shortMovieFrame').textContent=(n+1)+'/'+frameIndex;
 $('movieNow').value=clockTime((n===frameIndex-1?frameIndex:n)/asset.fps);
 movieSeek.value=n;movieSeek.style.setProperty('--p',100*n/(frameIndex-1)+'%');
 movieSeek.setAttribute('aria-valuetext',info+' · '+title);
}
function readMovie(){
 if(!cinema.open||movie.paused||movie.seeking)return;
 const n=Math.floor(movie.currentTime*asset.fps+.00001);
 if(moviePosition!==n)movieAt(n);
}
function setMovieFrame(n){
 movie.pause();
 movieAt(n);
 // Seek into the middle of the sample. At a GOP boundary an exact start
 // time can otherwise land on the previous image after timebase rounding.
 movie.currentTime=(moviePosition+.5)/asset.fps;
}
function movieIcon(){
 const label=movie.paused?'Воспроизвести':'Пауза';
 icon('movieToggle',movie.paused?'play':'pause');
 $('movieToggle').setAttribute('aria-label',label);
 $('movieToggle').title=label+' (пробел)';
}
async function startMovie(){
 if(movie.ended||moviePosition===frameIndex-1)setMovieFrame(0);
 try{await movie.play()}catch(e){
  if(e.name!=='AbortError'&&e.name!=='NotAllowedError')$('movieError').hidden=false;
 }
}
function toggleMovie(){
 if(movie.paused)startMovie();
 else{readMovie();setMovieFrame(moviePosition)}
}
function movieAudio(enabled){
 movie.muted=!enabled;
 const label=enabled?'Выключить звук':'Включить звук';
 press('movieSound',enabled);icon('movieSound',enabled?'waves':'quiet');
 $('movieSound').title=label+' (S)';
 $('movieSound').setAttribute('aria-label',label);
}
function toggleMovieAudio(){
 movieAudio(movie.muted);
 if(audible===movie.muted)toggleSound();
}
function showMovie(){
 if(cinema.open||album.open)return;
 silence();
 if(!movie.src){
  // Decode the embedded MP4 only on demand. A Blob URL allows random
  // access when the whole HTML file was copied to an offline computer.
  const raw=atob(asset.film),bytes=new Uint8Array(raw.length);
  for(let i=0;i<raw.length;i++)bytes[i]=raw.charCodeAt(i);
  movie.src=URL.createObjectURL(new Blob([bytes],{type:'video/mp4'}));
  $('saveFilm').href=movie.src;
 }
 movieAudio(audible);
 cinema.showModal();
 setMovieFrame(playing?0:offsets[selection]+frame);
 if(playing)startMovie();
}
function inspectMovie(){
 readMovie();
 const shot=movieShot,n=moviePosition;
 const keepView=!playing&&selection===shot;
 movie.pause();cinema.close();
 if(!sequence)pick(shot,false);
 if(!keepView)resetCamera();
 seek(sequence?n:n-offsets[shot]);last=0;
}
function cinemaKey(e){
 const action={
  Escape:()=>cinema.close(),KeyB:()=>cinema.close(),KeyM:inspectMovie,KeyS:toggleMovieAudio,KeyF:expand,
  Space:toggleMovie,ArrowLeft:()=>setMovieFrame(moviePosition-1),ArrowRight:()=>setMovieFrame(moviePosition+1),
  ArrowUp:()=>setMovieFrame(offsets[Math.max(0,movieShot-1)]),
  ArrowDown:()=>setMovieFrame(offsets[Math.min(takes.length-1,movieShot+1)]),
  Home:()=>setMovieFrame(0),End:()=>setMovieFrame(frameIndex-1)
 }[e.code];
 if(action){e.preventDefault();if(!e.repeat||e.code.startsWith('Arrow'))action()}
}
$('cinemaOpen').onclick=showMovie;
$('leaveCinema').onclick=()=>cinema.close();
$('movieToggle').onclick=$('curtain').onclick=toggleMovie;
$('moviePrev').onclick=()=>setMovieFrame(moviePosition-1);
$('movieNext').onclick=()=>setMovieFrame(moviePosition+1);
$('inspectFrame').onclick=inspectMovie;
$('movieSound').onclick=toggleMovieAudio;
$('movieRate').onclick=()=>{
 const next=rates[(rates.indexOf(movie.playbackRate)+1)%rates.length];
 movie.playbackRate=next;
 $('movieRate').textContent=String(next).replace('.',',')+'×';
};
movieSeek.onpointerdown=()=>movie.pause();
movieSeek.oninput=()=>setMovieFrame(+movieSeek.value);
movie.onpause=movie.onplay=movieIcon;
movie.onended=()=>movieAt(frameIndex-1);
movie.onerror=()=>{$('movieError').hidden=false};
$('movieFull').onclick=expand;
$('movieFull').hidden=!document.fullscreenEnabled;
document.addEventListener('fullscreenchange',()=>{
 const full=!!document.fullscreenElement;
 icon('movieFull',full?'small':'full');
 $('movieFull').setAttribute('aria-label',$('fullscreen').getAttribute('aria-label'));
 $('movieFull').title=$('fullscreen').title;
});
document.addEventListener('visibilitychange',()=>{
 if(!cinema.open)return;
 if(document.hidden){resumeMovie=!movie.paused;movie.pause()}
 else if(resumeMovie){resumeMovie=false;startMovie()}
});
cinema.addEventListener('close',()=>{
 if(cinema.open)return;
 movie.pause();resumeMovie=false;last=0;dirty=true;cueSound();
});
