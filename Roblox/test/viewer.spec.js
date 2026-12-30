const check=(condition,issue)=>{if(!condition)throw Error(issue)};
const pushKey=code=>document.dispatchEvent(new KeyboardEvent('keydown',{code,bubbles:true,cancelable:true}));
function overlap(ids){
 const bounds=ids.map(id=>[id,$(id).getBoundingClientRect()]).filter(([,r])=>r.width>0);
 for(const [i,[name,r]] of bounds.entries()){
  check(r.left>=-.5&&r.right<=innerWidth+.5&&r.top>=-.5&&r.bottom<=innerHeight+.5,'bounds '+name+' '+JSON.stringify(r));
  for(const [m,z] of bounds.slice(i+1)){
   check(Math.min(r.right,z.right)-Math.max(r.left,z.left)<.5||Math.min(r.bottom,z.bottom)-Math.max(r.top,z.top)<.5,'overlap '+name+' / '+m);
  }
 }
}
async function checkViewer(){
 check(takes.length===11&&frameIndex===518&&offsets.length===11,'tracks');
 check(!movie.src,'eager movie');
 overlap(['studio','hall','cinemaOpen','albumOpen','sound','fullscreen']);
 let images=0;
 for(const [s,scene] of asset.scenes.entries()){
  for(const [j,panel] of scene.panels.entries()){
   const [,,,take=scene.shot,pose=scene.index]=panel;
   showAlbum();albumSelect(s,j);pushKey('KeyM');
   check(!album.open&&!playing&&takes[selection].id===take&&frame===pose,'album '+s+'/'+j);
   images++;
  }
 }
 check(images===33&&asset.scenes.length===9,'album length');
 showAlbum();
 for(const key of ['Digit9','Numpad9']){
  pushKey('Digit1');check(roll===0,'first case');
  pushKey(key);check(roll===8&&exposure===0,'wrong floor');
 }
 check($('proofs').children.length===9,'chapter buttons');
 for(const [i,panel] of asset.scenes[8].panels.entries()){
  check($('image').alt===panel[2],'floor photo '+i);
  if(innerWidth>=375)overlap(['leaveAlbum','detailPhoto','matchView','advance','folioName']);
  pushKey('Space');
 }
 check(exposure===0,'case wraps');
 pushKey('ArrowRight');check(roll===0,'chapter wraps');
 pushKey('KeyG');check(!album.open,'album closed');
 pick(6,false);seek(41);pushKey('KeyB');
 check(cinema.open&&movie.paused&&moviePosition===420,'open current pose');
 check(movie.muted,'default mute');pushKey('KeyS');check(!movie.muted&&audible,'film sound');pushKey('KeyS');check(movie.muted&&!audible,'return to mute');
 const controls=['movieSound','movieFull','leaveCinema','cutNumber','cutTitle','movieFrame','inspectFrame','moviePrev','movieToggle','movieNext','movieNow','movieSeek','movieEnd','movieRate'];
 for(const n of [0,61,95,132,207,257,300,335,379,438,458,478,498,517]){
  movieAt(n);overlap(controls);
 }
 let seen=0;
 for(const [i,take] of takes.entries()){
  for(let j=0;j<take.frames.length;j++){
   movieAt(seen);
   check(movieShot===i&&moviePosition===seen&&+movieSeek.value===seen&&$('cutTitle').textContent===labels[take.id],'frame '+seen);
   seen++;
  }
 }
 pushKey('End');pushKey('ArrowRight');check(moviePosition===517,'end');
 pushKey('Home');pushKey('ArrowLeft');check(moviePosition===0,'home');
 pushKey('ArrowDown');check(moviePosition===132,'next scene');
 pushKey('ArrowUp');check(moviePosition===0,'prev scene');
 $('movieRate').click();check(movie.playbackRate===.5,'half speed');
 for(let i=0;i<4;i++)$('movieRate').click();
 check(movie.playbackRate===1,'normal speed');
 pushKey('Escape');check(!cinema.open&&frame===41&&!playing,'cancel');
 playAll();seek(378);pushKey('KeyB');pushKey('ArrowRight');pushKey('KeyM');
 check(sequence&&selection===6&&frame===0&&cursor()===379&&!playing,'shared timeline');
 pushKey('KeyK');check(!sequence,'single clip');
 resetCamera(false,1);yaw=1.03;pushKey('KeyB');pushKey('ArrowRight');pushKey('KeyM');
 check(hand===1&&yaw===1.03&&frame===1,'keep hand and yaw');resetCamera();
 for(let i=0;i<takes.length;i++){
  const n=takes[i].frames.length-1;
  pick(i,false);seek(n);$('cinemaOpen').click();
  check(moviePosition===offsets[i]+n&&movieShot===i&&movie.paused,'last pose '+i);
  $('moviePrev').click();$('inspectFrame').click();
  check(!playing&&selection===i&&frame===n-1&&!cinema.open,'back to 3D '+i);
 }
 pick(6,false);seek(41);$('cinemaOpen').click();
 check(moviePosition===420,'re-open');
 const inspect=()=>{
  check(movie.videoWidth>0&&Math.abs(movie.duration-frameIndex/asset.fps)<.004,'source '+movie.duration);
  check(Math.abs(movie.currentTime*asset.fps-420.5)<.05,'seek '+movie.currentTime);
  check(movie.readyState>=2&&!movie.seeking&&$('movieError').hidden,'decode');
  const layer=document.createElement('canvas');layer.width=100;layer.height=50;
  const g=layer.getContext('2d');g.drawImage(movie,0,0,100,50);
  const rgba=g.getImageData(0,0,100,50).data;
  check(rgba.filter((c,i)=>i%4!==3&&c>50).length>20,'black sample');
  check(!issues.length,issues.join('/'));
  return 'OK '+canvas.dataset.renderer+' '+innerWidth+'x'+innerHeight+' '+movie.videoWidth+'x'+movie.videoHeight+' '+seen+' frames, '+images+' photos, 11 cuts, frame 421 decoded';
 };
 return new Promise((resolve,reject)=>{
  function done(){
   if(movie.seeking||movie.readyState<2)return;
   try{resolve(inspect())}catch(e){reject(e)}
  }
  movie.addEventListener('seeked',done);
  movie.addEventListener('loadeddata',done);
  movie.addEventListener('error',()=>reject(Error(movie.error?.message||'media error')));
  done();
 });
}
