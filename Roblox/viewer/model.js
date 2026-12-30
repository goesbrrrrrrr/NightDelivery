// Rigid group transforms exported from the running game. Coordinates are Y-up, +Z faces the viewer.
const clamp=(n,lo,hi)=>Math.max(lo,Math.min(hi,n));
const mul=(a,t)=>a.map(v=>v*t), add=(a,b)=>a.map((v,i)=>v+b[i]), sub=(a,b)=>a.map((v,i)=>v-b[i]);
const cross=(a,b)=>[a[1]*b[2]-a[2]*b[1],a[2]*b[0]-a[0]*b[2],a[0]*b[1]-a[1]*b[0]];
const dot=(a,b)=>a.reduce((s,n,i)=>s+n*b[i],0), unit=a=>mul(a,1/(Math.hypot(...a)||1));
const mix=(a,b,t)=>a.map((v,i)=>v+(b[i]-v)*t);
const indexOfJoint=joint=>asset.joints.indexOf(joint);
const rotate=(q,p)=>{
 const x=cross(q,p);
 return add(p,mul(add(mul(x,q[3]),cross(q,x)),2));
};
function orientation(x,y,z){
 // CFrame:ToOrientation is Y-X-Z.
 const [sx,sy,sz]=[x,y,z].map(v=>Math.sin(v*.5)), [cx,cy,cz]=[x,y,z].map(v=>Math.cos(v*.5));
 return [cy*sx*cz+sy*cx*sz,sy*cx*cz-cy*sx*sz,cy*cx*sz-sy*sx*cz,cy*cx*cz+sy*sx*sz];
}
const takes=asset.clips.map(take=>({
 id:take.id,
 frames:take.keys.map(frame=>asset.joints.map((_,i)=>{
   const [x,y,z,rx,ry,rz]=frame.slice(i*6,i*6+6).map(v=>v*.0001);
   return {p:[x,y,z],q:orientation(rx,ry,rz)};
 }))
}));
function sample(take,frame){
 const i=clamp(Math.floor(frame),0,take.frames.length-1), t=clamp(frame-i,0,1);
 const first=take.frames[i], next=take.frames[Math.min(i+1,take.frames.length-1)];
 if(!t)return first;
 return first.map(({p,q},j)=>{
   const b=next[j], destination=dot(q,b.q)<0?mul(b.q,-1):b.q;
   return {p:mix(p,b.p,t),q:unit(mix(q,destination,t))};
 });
}
// Read the same quantized Blender geometry as the game's client. All vertices
// of one continuous surface share area-weighted normals, including the eyelids.
function surfaces(encoded){
 const raw=Uint8Array.from(atob(encoded),c=>c.charCodeAt(0)),data=new DataView(raw.buffer);
 let cursor=0;
 const byte=()=>raw[cursor++],word=()=>{cursor+=2;return data.getUint16(cursor-2,true)};
 const coord=()=>{cursor+=2;return data.getInt16(cursor-2,true)/8000};
 if(String.fromCharCode(byte(),byte(),byte())!=='ND4')throw Error('Missing geometry');
 const groups=byte(),all=new Map();
 for(let group=0;group<groups;group++){
  let name='';
  for(let n=byte();n>0;n--)name+=String.fromCharCode(byte());
  const count=word(),vertices=[];
  for(let part=0;part<count;part++){
   const rgb=[byte()/255,byte()/255,byte()/255],flag=byte(),num=word(),triangles=word();
   const pos=[],tints=[];
   for(let j=0;j<num;j++){
    pos.push([coord(),coord(),coord()]);
    tints.push(mul(rgb,byte()/200));
   }
   const normals=Array.from({length:num},()=>[0,0,0]),order=[];
   for(let i=0;i<triangles;i++){
    const a=word(),b=word(),c=word(),normal=cross(sub(pos[b],pos[a]),sub(pos[c],pos[a]));
    order.push(a,b,c);
    for(const j of [a,b,c])normals[j]=add(normals[j],normal);
   }
   const smooth=normals.map(unit);
   for(const j of order)vertices.push(...pos[j],...smooth[j],...tints[j],flag);
  }
  all.set(name,new Float32Array(vertices));
 }
 if(cursor!==raw.length||all.size!==asset.joints.length)throw Error('Incomplete rig');
 return asset.joints.map(key=>all.get(key));
}
const mesh=surfaces(asset.surface);
function getCamera(target,yaw,pitch,distance,framing){
 const c=Math.cos(pitch),z=[Math.sin(yaw)*c,Math.sin(pitch),Math.cos(yaw)*c];
 const x=[Math.cos(yaw),0,-Math.sin(yaw)],y=cross(z,x);
 return {eye:add(target,mul(z,distance)),x,y,z,center:framing.center,focal:framing.focal};
}

// The light pass uses packed depth in a color texture to also work on WebGL 1.
function createScene(gl){
 const header='precision highp float;\n';
 function program(vertex,fragment){
  const p=gl.createProgram();
  function stage(type,code){
   const s=gl.createShader(type);gl.shaderSource(s,header+code);gl.compileShader(s);
   if(!gl.getShaderParameter(s,gl.COMPILE_STATUS))throw new Error(gl.getShaderInfoLog(s));
   gl.attachShader(p,s);gl.deleteShader(s);
  }
  stage(gl.VERTEX_SHADER,vertex);stage(gl.FRAGMENT_SHADER,fragment);
  for(const [i,name] of ['pos','normal','tint','material'].entries())gl.bindAttribLocation(p,i,name);
  gl.linkProgram(p);
  if(!gl.getProgramParameter(p,gl.LINK_STATUS))throw new Error(gl.getProgramInfoLog(p));
  const locations={};
  for(let i=0;i<gl.getProgramParameter(p,gl.ACTIVE_UNIFORMS);i++){
   const name=gl.getActiveUniform(p,i).name;
   locations[name]=gl.getUniformLocation(p,name);
  }
  return {p,u:locations};
 }
 const size=1024;
 const bone=`
  attribute vec3 pos;
  uniform vec3 pivot;
  uniform vec4 joint;
  vec3 spin(vec3 p){return p+2.*cross(joint.xyz,cross(joint.xyz,p)+joint.w*p);}
 `;
 const lamp=`
  const vec3 key=vec3(-.56443,.70554,.428);
  vec3 lampCoords(vec3 p){
   vec3 side=normalize(cross(vec3(0.,1.,0.),key));
   vec3 up=cross(key,side);
   vec3 r=p-vec3(0.,4.7,1.);
   return vec3(dot(r,side)/8.,dot(r,up)/8.,-dot(r,key)/15.);
  }
 `;
 const shadowCode=lamp+`
  uniform sampler2D shadows;
  float visible(vec3 p,float bias){
   vec3 light=lampCoords(p)*.5+.5;
   if(min(light.x,light.y)<.005||max(light.x,light.y)>.995)return 1.;
   float v=0.;
   for(int a=-1;a<=1;a++)for(int b=-1;b<=1;b++){
    vec2 sampleDepth=texture2D(shadows,light.xy+vec2(float(a),float(b))/1024.).rg;
    v+=step(light.z-bias,dot(sampleDepth,vec2(1.,1./255.)));
   }
   return v/9.;
  }
 `;
 const shadow=program(bone+lamp+'void main(){gl_Position=vec4(lampCoords(spin(pos)+pivot),1.);}',`
  void main(){float d=gl_FragCoord.z*255.;gl_FragColor=vec4(floor(d)/255.,fract(d),0.,1.);}
 `);
 const camera=`
  uniform vec3 eye,right,up,back;
  uniform vec2 center,scale;
  vec4 project(vec3 p){
   vec3 delta=p-eye;float d=-dot(delta,back);
   return vec4(vec2(dot(delta,right),dot(delta,up))*scale+center*d,d*1.001-.10005,d);
  }
 `;
 const noise=`
  float hash(vec2 p){
   vec3 p3=fract(vec3(p.xyx)*.1031);
   p3+=dot(p3,p3.yzx+33.33);
   return fract((p3.x+p3.y)*p3.z);
  }
  float noise(vec2 p){
   vec2 i=floor(p),f=fract(p); f=f*f*(3.-2.*f);
   return mix(mix(hash(i),hash(i+vec2(1.,0.)),f.x),mix(hash(i+vec2(0.,1.)),hash(i+1.),f.x),f.y);
  }
 `;
 const vary='varying vec3 world,norm,albedo,local;varying float kind;\n';
 const actor=program(bone+camera+vary+`
  attribute vec3 normal,tint;
  attribute float material;
  void main(){
   world=spin(pos)+pivot;norm=spin(normal);albedo=tint;local=pos;kind=material;
   gl_Position=project(world);
  }
 `,vary+shadowCode+noise+`
  uniform vec3 eye;
  uniform vec2 beam,resolution;
  uniform float dark;
  void main(){
   vec3 n=normalize(norm),v=normalize(eye-world);
   if(dot(v,n)<0.)n=-n;
   float facing=max(0.,dot(n,v));
   vec2 skin=vec2(local.x+.58*local.z,local.y+.42*local.z);
   float micro=noise(skin*117.);
   float grain=noise(skin*63.);
   float ridges=noise(skin*vec2(23.,68.)+.49*noise(skin*11.));
   float stain=noise(skin*9.8)+.39*noise(skin*27.);
   float satin=1.-step(.5,kind);
   float mouth=step(1.5,kind)*(1.-step(2.5,kind));
   float tooth=step(2.5,kind);
   vec3 base=albedo*(.46+.47*grain+.39*stain);
   base*=1.-.26*smoothstep(.57,.84,ridges);
   base=mix(base,base*vec3(1.18,.87,.82),satin*smoothstep(.64,1.02,stain));
   vec3 pits=vec3(micro-.5,grain-.5,ridges-.5);
   vec3 bump=normalize(n+(pits-n*dot(n,pits))*(.36*satin+.105));
   float lum=dot(base,vec3(.3,.57,.13));
   float fres=pow(max(0.,1.-facing),3.7);
   vec3 rim=normalize(vec3(.92,.34,-.67));
   float keyDot=max(0.,dot(bump,key));
   float lit=visible(world,.00034+.00153*(1.-keyDot));
   float damp=clamp(.17+.5*mouth+.45*ridges+.41*stain-.23*grain,0.,1.);
   vec3 cool=vec3(.41,.66,.72);
   vec3 warm=vec3(.98,.75,.53);
   vec3 fill=vec3(.324,.38,.43)+.12*n.y;
   float gloss=22.+damp*38.+43.*mouth;
   vec3 color=base*(fill+vec3(1.41,1.37,1.29)*keyDot*lit);
   float spec=pow(max(0.,dot(bump,normalize(key+v))),gloss);
   color+=vec3(.89,.84,.76)*spec*lit*(.092+.18*damp+.22*mouth);
   color+=cool*(.072+.86*lum+.21*damp)*pow(max(0.,dot(bump,rim)),3.);
   color+=cool*(.18+.46*damp)*pow(max(0.,dot(bump,normalize(rim+v))),42.);
   color+=vec3(.18,.242,.28)*fres*(.22+lum);
   color+=warm*(.079+.096*grain)*pow(max(0.,dot(bump,normalize(vec3(-.98,.12,-.36)))),4.);
   color+=base*.146*max(0.,dot(n,v));
   color+=vec3(.20,.29,.34)*pow(max(0.,dot(bump,normalize(vec3(.71,.64,.27)))),3.)*(.13+.37*damp);
   color+=cool*fres*(.055+.16*max(0.,n.y)+.08*max(0.,n.x));
   color*=.72+.28*smoothstep(-.1,1.4,world.y);
   vec2 d=(gl_FragCoord.xy-beam)/resolution.y;
   float cone=1.-smoothstep(.078,.325,length(d));
   float torch=cone*(.86+.14*noise(d*28.));
   vec3 dim=base*(vec3(.115,.13,.166)+vec3(1.49,1.29,.926)*torch*(.38+.72*facing));
   dim+=vec3(.29,.156,.07)*pow(max(0.,dot(bump,normalize(vec3(-.42,.97,-.55)))),2.)*(.25+lum);
   dim+=vec3(.068,.102,.127)*fres+vec3(.32,.276,.218)*damp*torch*pow(max(0.,dot(bump,v)),19.);
   color=mix(color,dim,dark);
   if(kind>.5&&kind<1.5)color=vec3(1.,.952,.75);
   gl_FragColor=vec4(color,1.);
  }
 `);
 const floor=program(camera+`
  attribute vec3 pos;varying vec3 floorP;
  void main(){floorP=pos;gl_Position=project(pos);}
 `,shadowCode+noise+`
  varying vec3 floorP;
  uniform float dark;
  uniform vec3 footL,footR,eye;
  float contact(vec3 b){
   vec2 d=(floorP.xz-b.xz-vec2(0.,.11))*vec2(2.45,1.62);
   return exp(-dot(d,d)*.64)*clamp(1.52-1.32*b.y,0.,1.);
  }
  void main(){
   vec2 p=floorP.xz;
   float radius=length(p);
   float haze=exp(-radius*radius*.011);
   float stain=noise(p*2.6)*.46+noise(p*10.4)*.26+noise(p*vec2(23.,114.))*.28;
   float circle=abs(radius-3.68+.021*noise(p*8.));
   float chalk=(1.-smoothstep(.0,.046,circle))*smoothstep(.39,.66,stain);
   float ring=abs(radius-3.78+.015*noise(p*6.));
   chalk+=.48*(1.-smoothstep(.0,.02,ring))*smoothstep(.34,.62,stain);
   vec3 color=mix(vec3(.029,.044,.048),vec3(.166,.21,.205),haze)*(.47+.79*stain);
   color+=vec3(.045,.037,.023)*haze*clamp(-p.x*.5,0.,1.);
   color+=chalk*vec3(.31,.28,.21);
   float sunlight=visible(floorP,.0015);
   color*=.31+.69*sunlight;
   color*=1.-.86*max(contact(footL),contact(footR));
   color*=1.-.54*exp(-radius*radius*.165);
   color*=1.-.75*dark;
   float alpha=smoothstep(.02,.85,haze)*smoothstep(0.,.2,eye.y);
   gl_FragColor=vec4(color,alpha);
  }
 `);
 function buffer(data){
  const b=gl.createBuffer();gl.bindBuffer(gl.ARRAY_BUFFER,b);gl.bufferData(gl.ARRAY_BUFFER,data,gl.STATIC_DRAW);return b;
 }
 const meshes=mesh.map(buffer), ground=buffer(new Float32Array([-28,-.015,-28,-28,-.015,28,28,-.015,-28,28,-.015,28]));
 const map=gl.createTexture();gl.bindTexture(gl.TEXTURE_2D,map);
 gl.texImage2D(gl.TEXTURE_2D,0,gl.RGBA,size,size,0,gl.RGBA,gl.UNSIGNED_BYTE,null);
 for(const key of [gl.TEXTURE_MIN_FILTER,gl.TEXTURE_MAG_FILTER])gl.texParameteri(gl.TEXTURE_2D,key,gl.NEAREST);
 for(const key of [gl.TEXTURE_WRAP_S,gl.TEXTURE_WRAP_T])gl.texParameteri(gl.TEXTURE_2D,key,gl.CLAMP_TO_EDGE);
 const depth=gl.createRenderbuffer();gl.bindRenderbuffer(gl.RENDERBUFFER,depth);
 gl.renderbufferStorage(gl.RENDERBUFFER,gl.DEPTH_COMPONENT16,size,size);
 const fb=gl.createFramebuffer();gl.bindFramebuffer(gl.FRAMEBUFFER,fb);
 gl.framebufferRenderbuffer(gl.FRAMEBUFFER,gl.DEPTH_ATTACHMENT,gl.RENDERBUFFER,depth);
 gl.framebufferTexture2D(gl.FRAMEBUFFER,gl.COLOR_ATTACHMENT0,gl.TEXTURE_2D,map,0);
 if(gl.checkFramebufferStatus(gl.FRAMEBUFFER)!==gl.FRAMEBUFFER_COMPLETE)throw Error('Shadow map unavailable');
 gl.enable(gl.DEPTH_TEST);gl.disable(gl.DITHER);
 gl.blendFuncSeparate(gl.SRC_ALPHA,gl.ONE_MINUS_SRC_ALPHA,gl.ONE,gl.ONE_MINUS_SRC_ALPHA);
 function draw(program,pose,lit){
  const u=program.u;
  gl.useProgram(program.p);gl.enableVertexAttribArray(0);
  for(let i=1;i<4;i++){if(lit)gl.enableVertexAttribArray(i);else gl.disableVertexAttribArray(i)}
  for(const [i,b] of meshes.entries()){
   gl.bindBuffer(gl.ARRAY_BUFFER,b);
   gl.vertexAttribPointer(0,3,gl.FLOAT,false,40,0);
   if(lit){
    gl.vertexAttribPointer(1,3,gl.FLOAT,false,40,12);gl.vertexAttribPointer(2,3,gl.FLOAT,false,40,24);gl.vertexAttribPointer(3,1,gl.FLOAT,false,40,36);
   }
   gl.uniform3fv(u.pivot,pose[i].p);gl.uniform4fv(u.joint,pose[i].q);
   gl.drawArrays(gl.TRIANGLES,0,mesh[i].length/10);
  }
 }
 return function render(pose,cam,dark,beam,w,h){
  gl.bindTexture(gl.TEXTURE_2D,null);gl.bindFramebuffer(gl.FRAMEBUFFER,fb);
  gl.viewport(0,0,size,size);gl.clearColor(1,1,1,1);gl.clear(gl.COLOR_BUFFER_BIT|gl.DEPTH_BUFFER_BIT);
  draw(shadow,pose,false);
  gl.bindFramebuffer(gl.FRAMEBUFFER,null);gl.bindTexture(gl.TEXTURE_2D,map);
  const W=gl.drawingBufferWidth,H=gl.drawingBufferHeight;
  gl.viewport(0,0,W,H);gl.clearColor(0,0,0,0);gl.clear(gl.COLOR_BUFFER_BIT|gl.DEPTH_BUFFER_BIT);
  function set(program){
   const u=program.u;gl.useProgram(program.p);
   gl.uniform3fv(u.eye,cam.eye);gl.uniform3fv(u.right,cam.x);gl.uniform3fv(u.up,cam.y);gl.uniform3fv(u.back,cam.z);
   gl.uniform2f(u.scale,2*cam.focal/w,2*cam.focal/h);
   gl.uniform2f(u.center,2*cam.center[0]/w-1,1-2*cam.center[1]/h);
   gl.uniform1i(u.shadows,0);gl.uniform1f(u.dark,dark);
  }
  set(floor);
  gl.uniform3fv(floor.u.footL,pose[indexOfJoint('Boot-1')].p);
  gl.uniform3fv(floor.u.footR,pose[indexOfJoint('Boot1')].p);
  gl.bindBuffer(gl.ARRAY_BUFFER,ground);gl.vertexAttribPointer(0,3,gl.FLOAT,false,0,0);
  gl.enable(gl.BLEND);gl.drawArrays(gl.TRIANGLE_STRIP,0,4);gl.disable(gl.BLEND);
  set(actor);
  gl.uniform2f(actor.u.resolution,W,H);gl.uniform2f(actor.u.beam,beam[0]*W/w,H-beam[1]*H/h);
  draw(actor,pose,true);
 };
}

// Software depth buffer for browsers without accelerated graphics.
function softwareScene(canvas){
 const ctx=canvas.getContext('2d',{alpha:true});
 let pixels,z;
 return function render(pose,cam,dark,beam,w,h){
  const W=canvas.width,H=canvas.height,s=W/w,f=cam.focal*s,cx=cam.center[0]*s,cy=cam.center[1]*s;
  if(!pixels||pixels.width!==W||pixels.height!==H){
   pixels=ctx.createImageData(W,H);z=new Float32Array(W*H);
  }
  z.fill(0);const color=pixels.data;color.fill(0);
  const x=cam.x,y=cam.y,back=cam.z;
  for(let i=0;i<mesh.length;i++){
   const {q,p}=pose[i],a=rotate(q,[1,0,0]),b=rotate(q,[0,1,0]),c=rotate(q,[0,0,1]),off=sub(p,cam.eye);
   const v=mesh[i];
   const xx=[0,0,0],yy=[0,0,0],dd=[0,0,0];
   for(let j=0;j<v.length;j+=30){
    let skip=false;
    for(let k=0;k<3;k++){
     const l=j+k*10,X=v[l],Y=v[l+1],Z=v[l+2];
     const u=a[0]*X+b[0]*Y+c[0]*Z+off[0],r=a[1]*X+b[1]*Y+c[1]*Z+off[1],t=a[2]*X+b[2]*Y+c[2]*Z+off[2];
     const d=-(back[0]*u+back[1]*r+back[2]*t);
     if(d<.05){skip=true;break}
     dd[k]=1/d;xx[k]=cx+(x[0]*u+x[2]*t)*f/d;yy[k]=cy-(y[0]*u+y[1]*r+y[2]*t)*f/d;
    }
    if(skip)continue;
    const minX=Math.max(0,Math.floor(Math.min(...xx))),maxX=Math.min(W-1,Math.ceil(Math.max(...xx)));
    const minY=Math.max(0,Math.floor(Math.min(...yy))),maxY=Math.min(H-1,Math.ceil(Math.max(...yy)));
    if(minX>maxX||minY>maxY)continue;
    const Ax=xx[0]-xx[2],Ay=yy[0]-yy[2],Bx=xx[1]-xx[2],By=yy[1]-yy[2],det=Ax*By-Bx*Ay;
    if(Math.abs(det)<.01)continue;
    const nx=v[j+3],ny=v[j+4],nz=v[j+5];
    const n=[a[0]*nx+b[0]*ny+c[0]*nz,a[1]*nx+b[1]*ny+c[1]*nz,a[2]*nx+b[2]*ny+c[2]*nz];
    const sign=n[0]*back[0]+n[1]*back[1]+n[2]*back[2]<0?-1:1;
    const light=Math.max(0,(-n[0]*.56+n[1]*.7+n[2]*.43)*sign);
    const rim=Math.max(0,(n[0]*.65+n[1]*.42-n[2]*.63)*sign)**2*34;
    const lit=.43+.119*n[1]*sign+light*1.14;
    const glow=v[j+9]===1;
    const R=glow?255:v[j+6]*255*(dark?1:lit)+rim;
    const G=glow?242:v[j+7]*255*(dark?.95:lit+.075)+rim*1.35;
    const B=glow?184:v[j+8]*255*(dark?.79:lit+.115)+rim*1.64;
    for(let row=minY;row<=maxY;row++){
     for(let col=minX;col<=maxX;col++){
      const u=col+.5-xx[2],r=row+.5-yy[2],ta=(u*By-r*Bx)/det,tb=(Ax*r-Ay*u)/det,tc=1-ta-tb;
      if(ta<0||tb<0||tc<0)continue;
      const at=row*W+col,d=ta*dd[0]+tb*dd[1]+tc*dd[2];
      if(d<z[at])continue;
      z[at]=d;
      const factor=dark&&!glow?.23+clamp(1.25-Math.hypot(col-beam[0]*s,row-beam[1]*s)*4/H,0,.98):1;
      const ptr=at*4;color[ptr]=R*factor;color[ptr+1]=G*factor;color[ptr+2]=B*factor;color[ptr+3]=255;
     }
    }
   }
  }
  ctx.putImageData(pixels,0,0);
  ctx.globalCompositeOperation='destination-over';
  const foot=sub([0,0,.1],cam.eye),dist=-dot(back,foot);
  if(dist>1){
   ctx.save();ctx.translate(cx+dot(foot,x)*f/dist,cy-dot(foot,y)*f/dist);ctx.scale(1,.17);
   const r=3.4*f/dist,gr=ctx.createRadialGradient(0,0,0,0,0,r);
   gr.addColorStop(0,'#000d');gr.addColorStop(1,'#0000');ctx.fillStyle=gr;ctx.fillRect(-r,-r,r*2,r*2);ctx.restore();
  }
  ctx.globalCompositeOperation='source-over';
 };
}
