"""Light and photograph the eleven Night Delivery clips in the open Cast scene.
Call start(output_directory) via Blender MCP. Each frame runs on the main
thread between UI redraws and resumes from the first missing JPEG. No external
assets. The temporary glass, rain and road shader are removed on exit.
The rig, camera and preferences are restored after the last frame.
"""
import bpy
import traceback
from math import sin, cos, radians
from mathutils import Vector
from pathlib import Path
from time import monotonic

# start, stop, eye, target, lens. A cut at a clip boundary never interpolates.
takes=[
 (1,61,(10.6,-22,2.4),(4.1,-.28,4.6),39,(4.1,-19,4),(3.1,-.32,4.72),35),
 (62,95,(-3.29,-4.76,.36),(1.54,-.54,1.04),53,(-3.77,-4.88,.46),(1.36,-1.41,1.20),43),
 (96,132,(-2.2,-6.14,8.52),(2.87,-1.23,8.37),48,(-.35,-5.51,8.77),(2.88,-1.36,8.53),46),
 (133,207,(7.7,-8.25,8.34),(2.82,-.91,8.37),57,(4.2,-7.42,8.02),(3,-1.12,8.39),53),
 (208,257,(-6.3,-17,2.38),(3,-.74,4.49),33,(-3.33,-13,4.1),(2.92,-.88,4.87),26),
 (258,300,(8.62,-14.21,3.83),(3.02,-.56,4.28),26,(3.2,-12.1,3.81),(3.07,-.97,4.38),22),
 (301,335,(3.1,-11.1,5.1),(3,-.81,6.12),30,(.5,-11.9,5.55),(3,-1.23,5.62),28),
 (336,379,(2.21,-10.51,5.78),(2.73,-2.16,6.32),30,(2.68,-7.14,5.48),(2.59,-3.15,5.88),35),
 (380,438,(1.2,-9.6,4.41),(2.6,-3.11,4.07),33,(2.59,-8.24,4.2),(2.61,-3.15,4.18),34),
 (439,458,(3.25,-9.31,5.94),(2.58,-2.85,5.46),32,(2.62,-7.87,5.8),(2.6,-3.1,5.61),31),
 (459,478,(-1,-9.68,3.97),(2.57,-2.87,5.72),35,(1.2,-8.88,4.43),(2.73,-3.1,5.63),34),
 (479,498,(5.28,-9.41,4.2),(2.68,-2.61,4.94),29,(4.1,-8.29,4.8),(2.72,-2.52,5.06),26),
 (499,518,(2.24,-8.67,5.47),(2.62,-2.8,5.68),28,(2.48,-6.04,5.6),(2.48,-3.25,5.78),30),
]

def stage(sc,cam,n):
    part=next(t for t in takes if t[0]<=n<=t[1])
    start,end,eye,aim,lens,to,point,far=part
    t=(n-start)/(end-start)
    s=t*t*(3-2*t)
    cam.location=Vector(eye).lerp(Vector(to),s)
    target=Vector(aim).lerp(Vector(point),s)
    if 62<=n<=95:
        catch=max(0,min(1,(n-83)/9))
        target+=Vector((0,-.97,.41))*(catch*catch*(3-2*catch))
    if n>=336:
        head=sc.objects['Visitor']
        jaw=head.matrix_world@head.pose.bones['Jaw'].head
        weight=.48
        if 479<=n<=498:
            # Follow the hands as they close on the missing package, return
            # to the mouth as he stands up at either end of the shot.
            weight=.23+.38*max(0,1-min(n-479,498-n)/5)**2
        target=target.lerp(jaw+Vector((0,.06,.021)),weight)
    cam.rotation_euler=(target-cam.location).to_track_quat('-Z','Y').to_euler()
    cam.data.lens=(1-s)*lens+s*far
    # Hold the silhouette for a beat, let the cold key find the face. One
    # soft light surge lands on the game flashlight response at frame 301.
    key=.84+.47*min(1,n/123)
    if n>=336:key=2.1
    if n>379:key=1.68
    sc.objects['Fog'].data.energy=685*key
    sc.objects['Bounce'].data.energy=46*(3 if 62<=n<=95 else 1.36 if n<336 else 3.9)
    sc.objects['Amber'].data.energy=767*(1 if n<336 else 1.26)
    fade=min(1,n/19,(519-n)/6)
    sc.view_settings.exposure=.235-3.54*(1-fade)+1.55*max(0,1-abs(n-305)/12)

def pavement(sc):
    # Object-space mapping keeps pinprick reflections fixed while the
    # camera goes down to claw height. Do not edit the user's stage material.
    ground=sc.objects["Asphalt"]
    mat=ground.active_material.copy()
    mat.name="Reel | Rain on asphalt"
    tree=mat.node_tree
    def node(name,x,y):
        n=tree.nodes.new("ShaderNode"+name)
        n.location=(x,y)
        return n
    link=tree.links.new
    shader=next(n for n in tree.nodes if n.type=="BSDF_PRINCIPLED")
    shader.inputs["Specular IOR Level"].default_value=.31
    coords=node("TexCoord",-1160,100)
    def noise(scale,x,y,detail,distortion):
        n=node("TexNoise",x,y)
        n.inputs["Scale"].default_value=scale
        n.inputs["Detail"].default_value=detail
        n.inputs["Distortion"].default_value=distortion
        link(coords.outputs["Object"],n.inputs["Vector"])
        return n.outputs["Fac"]
    patch=noise(1.34,-930,340,6,.47)
    grit=noise(34.1,-930,-50,3,.14)
    def ramp(factor,x,y,colors):
        r=node("ValToRGB",x,y)
        for k,(at,tone) in enumerate(colors):
            e=r.color_ramp.elements[k] if k<2 else r.color_ramp.elements.new(at)
            e.position=at
            e.color=(*tone,1.)
        link(factor,r.inputs["Fac"])
        return r.outputs["Color"]
    rough=ramp(patch,-587,350,[(.34,(.20,)*3),(.48,(.49,)*3),(.72,(.75,)*3)])
    color=ramp(grit,-590,110,[(.38,(.006,.012,.014)),(.65,(.039,.054,.056))])
    link(rough,shader.inputs["Roughness"])
    link(color,shader.inputs["Base Color"])
    base=node("Bump",-533,-148)
    base.inputs["Distance"].default_value=.026
    base.inputs["Strength"].default_value=.54
    link(patch,base.inputs["Height"])
    top=node("Bump",-225,-135)
    top.inputs["Distance"].default_value=.008
    top.inputs["Strength"].default_value=.55
    link(grit,top.inputs["Height"])
    link(base.outputs["Normal"],top.inputs["Normal"])
    link(top.outputs["Normal"],shader.inputs["Normal"])
    return mat


class Window:
    """A temporary rear windscreen in the actor's moving frame."""
    def __init__(self, sc):
        from random import Random
        from math import tau,pi
        rng=Random(314)
        self.objects=[]
        self.materials=[]
        def coating(name,colour,alpha,shine):
            mat=bpy.data.materials.new(name)
            mat.use_nodes=True
            self.materials.append(mat)
            nodes=mat.node_tree.nodes
            bsdf=next(n for n in nodes if n.type=="BSDF_PRINCIPLED")
            bsdf.inputs["Base Color"].default_value=(*colour,1)
            bsdf.inputs["Roughness"].default_value=shine
            bsdf.inputs["Alpha"].default_value=alpha
            bsdf.inputs["IOR"].default_value=1.337
            return mat
        pane=coating("Reel | Tint",(.034,.068,.071),.086,.16)
        lines=coating("Reel | Defogger",(.057,.025,.014),.61,.39)
        wet=coating("Reel | Rain",(.014,.02,.025),.72,.062)
        next(n for n in wet.node_tree.nodes if n.type=="BSDF_PRINCIPLED").inputs["Specular IOR Level"].default_value=1.
        def add(material,vs,faces,stream=0):
            mesh=bpy.data.meshes.new("Reel | Rear glass")
            mesh.from_pydata(vs,[],faces)
            obj=bpy.data.objects.new(mesh.name,mesh)
            sc.collection.objects.link(obj)
            self.objects.append((obj,stream))
            mesh.materials.append(material)
            if material==wet:
                for p in mesh.polygons:p.use_smooth=True
            obj.rotation_euler.x=radians(22.345)
            obj.visible_shadow=False
            obj.hide_render=True
        add(pane,[(-5,0,-3),(5,0,-3),(5,0,3),(-5,0,3)],[(0,1,2,3)])
        verts,polys=[],[]
        for n in range(-5,6):
            h=n*.472-.128
            polys.append(tuple(len(verts)+a for a in range(4)))
            verts.extend([(-5,-.001,h),(5,-.001,h),(5,-.001,h+.007),(-5,-.001,h+.007)])
        add(lines,verts,polys)
        # Sparse drops on the outside of the pane. Individual rows of small
        # beads shed together when the second hand hits the glass.
        for stream in range(5):
            verts,polys=[],[]
            for _ in range(686 if not stream else 13):
                x=rng.uniform(-2.87,2.77)
                z=rng.uniform(-1.75,2.36)
                w=.002+.012*rng.random()**3
                if stream:w+=.005
                length=w*rng.uniform(1,1.66)*(1 if not stream else 2.45)
                start=len(verts)
                for r in range(4):
                    phi=pi*(.5-.16*r)
                    for k in range(9):
                        a=tau*k/9
                        verts.append((x+w*cos(a)*sin(phi),.001+w*.69*cos(phi),
                                      z+length*sin(a)*sin(phi)))
                        if r:
                            i=start+9*r+k
                            j=start+9*r+(k+1)%9
                            polys.append((i-9,i,j,j-9))
                polys.append(tuple(range(len(verts)-1,len(verts)-10,-1)))
            add(wet,verts,polys,stream)

    def advance(self,n,cam):
        def slow(t):
            t=max(0.,min(1.,t))
            return t*t*(3-2*t)
        on=380<=n<=438
        for o,_ in self.objects:
            if o.hide_render==on:o.hide_render=not on
        if not on:return
        # Same onset, tilt and forward displacement as Motion.clasp / Dread.
        age=(n-380)/30
        slap=slow((age-35/30-.249)/.111)
        kick=max(0,1-abs(n-426)/5)
        offset=Vector((-.126*sin(age*1.1),.83*slap,0))
        cam.location+=offset+Vector((.008*kick,-.29+.045*kick,.029*kick*sin(n*2)))
        for o,i in self.objects:
            drain=(i*.008*age+.074*i*slow((n-425)/13)) if i else 0
            o.location=offset+Vector((3.06,-6.025+.380157*drain,4.22-.924922*drain))

    def remove(self):
        for o,_ in self.objects:
            mesh=o.data
            bpy.data.objects.remove(o,do_unlink=True)
            bpy.data.meshes.remove(mesh)
        for mat in self.materials:bpy.data.materials.remove(mat)


def start(folder,frames=range(1,519),width=1280,samples=12,gpu=True,denoise='OPTIX'):
    sc=bpy.context.scene
    assert sc.name=="ND | Casting" and sc.frame_end==518
    assert not sc.get("ND_reel")
    target=Path(folder)
    target.mkdir(parents=True,exist_ok=True)
    file=lambda n:target/f"{n:04}.jpg"
    frames=[n for n in frames if not file(n).exists()]
    if not frames:return
    opts=sc.render
    old=[]
    def keep(obj,names):
        for k in names.split():old.append((obj,k,getattr(obj,k)))
    co=bpy.data.collections["Courier"]
    keep(co,"hide_render")
    keep(sc,"camera")
    keep(sc.objects["Asphalt"],"active_material")
    wet=pavement(sc)
    window=Window(sc)
    keep(opts,"resolution_x resolution_y resolution_percentage filepath use_persistent_data threads_mode threads")
    keep(opts.image_settings,"color_mode quality file_format")
    keep(sc.cycles,"device samples max_bounces use_denoising denoiser denoising_prefilter denoising_quality denoising_use_gpu")
    keep(sc.view_settings,"exposure")
    for name in ('Amber','Fog','Bounce'):keep(sc.objects[name].data,'energy')
    prefs=bpy.context.preferences.addons['cycles'].preferences
    sky=next(node for node in sc.world.node_tree.nodes if node.type=="BACKGROUND").inputs[1]
    keep(sky,"default_value")
    if gpu:keep(prefs,'compute_device_type')
    cam=bpy.data.objects.new("Reel",bpy.data.cameras.new("Reel"))
    sc.collection.objects.link(cam)
    cam.data.clip_start=.08
    frame0=sc.frame_current
    def status(text):
        (target/"progress.txt").write_text(str(text),encoding="utf-8")
    def finish(message):
        errors=[]
        for obj,key,value in reversed(old):
            try:setattr(obj,key,value)
            except Exception as e:errors.append(str(e))
        if errors:message+='\n'+'\n'.join(errors)
        window.remove()
        if wet.users==0:bpy.data.materials.remove(wet)
        sc.frame_set(frame0)
        data=cam.data
        bpy.data.objects.remove(cam,do_unlink=True)
        bpy.data.cameras.remove(data)
        if "ND_reel" in sc:del sc["ND_reel"]
        status(message)
    now=monotonic()
    def shoot():
        try:
            if sc.get("ND_reel")!="render":finish("Stopped");return None
            n=frames.pop(0)
            sc.frame_set(n)
            stage(sc,cam,n)
            window.advance(n,cam)
            opts.filepath=str(file(n))
            status(f"Frame {n}, {len(frames)} remaining, {monotonic()-now:.2f} seconds")
            result=bpy.ops.render.render(write_still=True)
            assert 'FINISHED' in result and file(n).stat().st_size>1500
            if not frames:finish(f"Finished in {monotonic()-now:.2f} seconds");return None
            return .09
        except Exception:
            finish(traceback.format_exc())
            return None
    status("Starting")
    try:
        sc.camera=cam
        sc.objects['Asphalt'].active_material=wet
        sky.default_value=.014
        co.hide_render=True
        opts.resolution_percentage=100
        opts.resolution_x=width
        opts.resolution_y=width*9//16
        opts.image_settings.file_format='JPEG'
        opts.image_settings.quality=95
        opts.image_settings.color_mode='RGB'
        opts.threads_mode='FIXED'
        opts.threads=8
        opts.use_persistent_data=True
        sc.cycles.samples=samples
        sc.cycles.use_denoising=True
        sc.cycles.max_bounces=2
        if gpu:
            prefs.compute_device_type='CUDA'
            sc.cycles.denoising_use_gpu=True
            sc.cycles.denoiser=denoise
            sc.cycles.denoising_prefilter='FAST'
            sc.cycles.denoising_quality='BALANCED'
        sc.cycles.device='GPU' if gpu else 'CPU'
        sc["ND_reel"]="render"
        bpy.app.timers.register(shoot,first_interval=.18)
        print("Reel",len(frames),target)
    except Exception:
        finish(traceback.format_exc())
        raise
