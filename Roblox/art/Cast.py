"""Night Delivery | procedural character workshop. Run in an empty Blender 5.3 file.
Use ND_ROOT in the Blender MCP namespace to set the workshop export folder.
Roblox bind space is right-handed Y-up, +Z forward. All dimensions in studs.
"""
import bpy, bmesh, json, math, sys
from pathlib import Path
from mathutils import Vector as V, Matrix as M, Euler
from math import sin, cos, pi, radians
out=Path(ND_ROOT if "ND_ROOT" in globals() else __file__).resolve()
if out.is_file(): out=out.parent
sc=bpy.context.scene
assert (bpy.app.background and sc.name in ("Scene","ND | Casting")) or (
    globals().get("ND_MCP") and sc.get("ND_EDIT")=="NightDelivery/Visitor" and sc.name=="ND | Casting"), "Use a fresh character workshop"
sc.name="ND | Casting"
for ob in list(sc.objects):
    bpy.data.objects.remove(ob,do_unlink=True)
for old in list(sc.collection.children):
    bpy.data.collections.remove(old)
bpy.data.orphans_purge(do_recursive=True)
sc.render.resolution_percentage=100
sc.render.resolution_x=1440
sc.render.resolution_y=1080
sc.render.fps=30
sc.frame_start=1
sc.frame_end=181
sc.frame_set(1)
def collection(n):
    c=bpy.data.collections.new(n);sc.collection.children.link(c);return c
def item(n,data=None):
    ob=bpy.data.objects.new(n,data);collection_now.objects.link(ob);return ob
def enumval(obj,prop,want):
    return next(v.identifier for v in obj.bl_rna.properties[prop].enum_items if v.identifier==want)
def torgb(hex):
    rgb=[int(hex[i:i+2],16)/255 for i in [0,2,4]]
    return tuple(c/12.92 if c<=.04045 else ((c+.055)/1.055)**2.4 for c in rgb)+(1.,)
mats={}
def mt(code):
    if code in mats:return mats[code]
    mat=bpy.data.materials.new(code)
    mat.diffuse_color=torgb(code)
    mat.use_nodes=True
    shader=next(n for n in mat.node_tree.nodes if n.type=="BSDF_PRINCIPLED")
    shader.inputs['Base Color'].default_value=torgb(code)
    shader.inputs['Roughness'].default_value=.31 if code.endswith('m') else .54 if code.endswith('f') else .39
    if code.endswith('m'):shader.inputs['Metallic'].default_value=.68
    if code.endswith('*'):
        shader.inputs['Emission Color'].default_value=torgb(code)
        shader.inputs['Emission Strength'].default_value=2.2
    if code[-1] in ('s','t','w'):
        nodes=mat.node_tree.nodes
        connect=mat.node_tree.links.new
        # Generated or world-space noise slides as a rigid pose bone moves.
        # The sculpt stores the local coordinates from before the armature.
        tex=nodes.new("ShaderNodeAttribute")
        tex.attribute_name="RestSurface"
        tex.location=(-1020,30)
        pores=nodes.new("ShaderNodeTexNoise")
        pores.location=(-780,40)
        pores.inputs['Scale'].default_value=63 if code.endswith('s') else 110
        pores.inputs['Detail'].default_value=4.8
        pores.inputs['Roughness'].default_value=.67
        connect(tex.outputs['Vector'],pores.inputs['Vector'])
        bump=nodes.new("ShaderNodeBump")
        bump.location=(-370,-210)
        bump.inputs['Strength'].default_value=.47 if code.endswith('s') else .24
        bump.inputs['Distance'].default_value=.009 if code.endswith('s') else .003
        connect(pores.outputs['Fac'],bump.inputs['Height'])
        connect(bump.outputs['Normal'],shader.inputs['Normal'])
        grain=nodes.new("ShaderNodeTexNoise")
        grain.location=(-780,427)
        grain.inputs['Scale'].default_value=8.2
        grain.inputs['Detail'].default_value=5.4
        grain.inputs['Distortion'].default_value=.36
        connect(tex.outputs['Vector'],grain.inputs['Vector'])
        ramp=nodes.new("ShaderNodeValToRGB")
        ramp.location=(-505,310)
        a,b2=ramp.color_ramp.elements
        a.position=.29
        a.color=tuple(x*.29 for x in torgb(code)[:3])+(1.,)
        b2.position=.72
        b2.color=tuple(x*1.52 for x in torgb(code)[:3])+(1.,)
        connect(grain.outputs['Fac'],ramp.inputs['Fac'])
        connect(ramp.outputs['Color'],shader.inputs['Base Color'])
        gloss=nodes.new("ShaderNodeValToRGB")
        gloss.location=(-485,54)
        mid=.494 if code.endswith('s') else .291 if code.endswith('t') else .156
        for sign,e in zip((-1,1),gloss.color_ramp.elements):
            e.position=.5+sign*.17
            e.color=(mid+sign*.105,)*3+(1.,)
        connect(pores.outputs['Fac'],gloss.inputs['Fac'])
        connect(gloss.outputs['Color'],shader.inputs['Roughness'])
    mats[code]=mat
    return mat
T=M.Rotation(pi/2,3,'X') # Roblox to Blender
def b(v):return T@V(v)
def xyz(v):return [round(float(f),5) for f in v]
def rotation(rx=0,ry=0,rz=0):
    return Euler(tuple(map(radians,(rx,ry,rz)))).to_matrix()
def form(n,vertices,faces,col,solid=False):
    mesh=bpy.data.meshes.new(n)
    mesh.from_pydata([b(p) for p in vertices],[],faces)
    mesh.materials.append(mt(col))
    bm=bmesh.new();bm.from_mesh(mesh)
    bmesh.ops.recalc_face_normals(bm,faces=list(bm.faces))
    bm.to_mesh(mesh);bm.free()
    mesh.update()
    obj=item(n,mesh)
    obj['joint']=joint
    obj['surface']=n
    obj['primitive']=solid
    return obj
quads=[(0,1,2,3),(4,7,6,5),(0,4,5,1),(3,2,6,7),(1,5,6,2),(0,3,7,4)]
def box(n,p,size,col,angles=(0,0,0),rot=None):
    if rot==None: rot=rotation(*angles)
    u,v,w=[V(axis)*dim*.5 for axis,dim in zip(rot.col,size)]
    points=[V(p)+x*u+y*v+z*w for z in (-1,1) for x,y in [(-1,-1),(1,-1),(1,1),(-1,1)]]
    return form(n,points,quads,col,True)
def rod(n,a,b_,d,col,h=None):
    a=V(a);v=V(b_)-a
    return box(n,a+.5*v,(d,h or d,v.length+.009),col,rot=v.to_track_quat('Z','Y').to_matrix())
def strip(n,pts,d,col,h=None):
    for a,c in zip(pts,pts[1:]):rod(n,a,c,d,col,h)
def tri(n,a,c,d,col):return form(n,[a,c,d],[(0,1,2)],col)
def skin(n,rings,col,cap=(True,True)):
    # Quads alternate their diagonal in the creases. The same triangles go into the place.
    count=len(rings[0]);f=[]
    for j in range(len(rings)-1):
        for i in range(count):
            a=j*count+i;c=j*count+(i+1)%count
            f+= [(a,c,c+count),(a,c+count,a+count)] if (i+j)%2==0 else [(a,c,a+count),(c,c+count,a+count)]
    if cap[0]: f.append(tuple(range(count-1,-1,-1)))
    if cap[1]: f.append(tuple(range(len(rings)*count-count,len(rings)*count)))
    return form(n,sum(rings,[]),f,col)
def ring(y,rx,rz,x=0,z=0,count=8,tilt=0,twist=0,power=.72):
    def curve(q):return math.copysign(abs(q)**power,q)
    def pt(i):
        a=(i+.5)*2*pi/count+twist
        return (x+rx*curve(sin(a)),y+tilt*cos(a),z+rz*curve(cos(a)))
    return [pt(i) for i in range(count)]
def loft(n,rows,col,count=8,power=.72,cap=(True,True)):
    return skin(n,[ring(*list(row[:5]),count,*row[5:],power=power) for row in rows],col,cap)
def square(n,rows,col):
    return skin(n,[[(x+dx*rx,y,z+dz*rz) for dx,dz in ((1,1),(1,-1),(-1,-1),(-1,1))] for y,rx,rz,x,z in rows],col)
def band(n,y,rx,rz,x,z,h,col,count=8,tilt=0):
    r=ring(y,rx,rz,x,z,count,tilt)
    for i,p in enumerate(r): rod(n,p,r[i-1],.031,col,h)
def panel(n,center,size,cut,col):
    x,y,z=center;w,h,d=[q/2 for q in size];k=cut
    return skin(n,[[(x+a,y+c,depth) for a,c in [(w-k,h),(w,h-k),(w,-h+k),(w-k,-h),(-w+k,-h),(-w,-h+k),(-w,h-k),(-w+k,h)]] for depth in (z-d,z+d)],col)
def start(n,p,parent='Spine'):
    global joint
    joint=n
    bind[n]=[list(p),parent]
ink='121C23f';rubber='14191D';web='263138f';edge='435056f';steel='96A6A1m'
ochre='E89A20';sun='FFB52E';rust='A75419';cream='FFE1A0';paper='F0D8AD'
void='090E14';oil='202C33';slick='2C3940';rot='553D28';wax='9C7746';bone='ADAD9A'
def buckle(x,y,z,w,h,col=steel):
    for s in (-1,1):
        box('Buckle',(x+s*(w-.027)/2,y,z),(.028,h,.045),col)
        box('Buckle',(x,y+s*(h-.028)/2,z),(w,.028,.045),col)
    box('Tongue',(x,y-.012,z),(w-.02,.027,.05),col)
def barcode(x,y,z,w,col):
    for i,t in enumerate((.05,.11,.056,.062,.1,.036,.092,.052,.11)):
        box('Barcode',(x+(i-4)*w*.11,y,z),(t*w,.104,.012),col)
def emblem(x,y,z,s,col,side):
    # Split arrow insignia with a long upper trail.
    for j in range(2):
        xx=x+(j-.5)*.177*s
        for sign in (-1,1):
            rod('Dispatch',(xx-.059*s*side,y+.113*sign*s,z),(xx+.068*s*side,y,z),.055*s,col,.055*s)
    for sign in (-1,1):
        box('Speed line',(x-.244*side*s,y+sign*.087*s,z),(.127*s,.046*s,.047*s),col)

def hood(dark):
    start("Hood",(0,5.19,.04))
    cloth=oil if dark else ochre
    # Deep storm hood, a continuous lip recedes around the face.
    def oval(z,x,y,w,h,lean=0,tilt=0):
        return [(x+dx*w,y+dy*h+dx*tilt,z+dy*lean) for dx,dy in [(0,1),(.62,.89),(.94,.56),(1,-.02),(.88,-.7),(.50,-.95),(0,-1),(-.54,-.93),(-.91,-.61),(-1,.03),(-.9,.61),(-.56,.91)]]
    back=oval(-.709,-.044,.57,.53,.52,.025)
    ridge=oval(-.33,.012,.62,.788,.794,.02,.025)
    front=oval(.328,.012,.65,.825,.863,.13,-.04)
    mouth=oval(.823,-.033,.657,.724,.792,.262,-.026)
    lip=oval(.81,-.028,.642,.602,.672,.24,-.03)
    skin("Storm hood",[back,ridge,front,mouth],cloth,(True,False))
    skin("Bound edge",[mouth,lip],slick if dark else sun,(False,False))
    skin("Lining",[lip,oval(.45,0,.62,.564,.633,.1)],void if dark else '693815',(False,True))
    for k in (3,9):
        strip('Hood welt',[p[k] for p in (back,ridge,front,mouth)],.024,void if dark else rust)
    strip('Crown stitch',[(0,.573,-.728),back[0],ridge[0],front[0],mouth[0]],.022,slick if dark else 'D38214')
    for s in (-1,1):
        rod("Toggle",(s*.54,.47,.763),(s*.514,.347,.738),.061,ink)
        strip("Drawstring",[(s*.52,.399,.742),(s*.424,.158,.76),(s*.415,-.16+s*.056,.724)],.03,edge if dark else cream)
        box("Ferrule",(s*.415,-.146+s*.056,.726),(.059,.131,.055),steel if not dark else rot)
    if not dark:
        # Flat planes in the shadow of a cap. A ribbed scarf rises over the chin.
        loft("Face",[(.16,.33,.138,0,.526),(.54,.518,.214,0,.53),(1,.474,.176,0,.538)],"975B3F")
        loft("Cap",[(.874,.568,.335,0,.54),(1.2,.444,.353,0,.39)],ink)
        panel("Visor",(0,.897,.803),(1.077,.091,.54),.041,web).name='Night shift'
        for s in (-1,1):
            box('Brow',(s*.232,.791,.756),(.232,.052,.059),'32231D',(0,s*7,s*8))
            box('Eye shadow',(s*.204,.697,.751),(.146,.063,.05),'382524')
            box("Catchlight",(s*.184,.7,.783),(.031,.029,.012),'DAB588')
        tri('Bridge',(-.064,.509,.799),(.078,.505,.811),(0,.788,.747),'B67855')
        loft('Buff',[(.053,.485,.201,0,.529),(.374,.574,.225,0,.607),(.571,.558,.222,0,.605)],web)
        strip('Scarf seam',[(-.5,.361,.776),(-.11,.422,.833),(.15,.428,.827),(.54,.512,.728)],.025,edge)

def back_and_box():
    start("Pack",(0,4.87,-.66))
    panel('Messenger bag',(0,-.856,-.387),(1.812,2.126,.918),.181,ink)
    panel('Cargo pocket',(0,-1.13,-.907),(1.576,1.287,.351),.13,web)
    square('Rain flap',[(-.831,.874,.128,0,-1.019),(-.55,.936,.154,0,-.981),(.122,.869,.174,0,-.812)],'344148f')
    rod('Binding',(-.872,-.805,-1.155),(.872,-.805,-1.155),.052,ink)
    for s in (-1,1):
        x=s*.581
        strip('Webbing',[(x,-1.851,-.889),(x,-1.67,-1.109),(x,-.816,-1.13),(x,-.36,-1.167),(x,.086,-1.014),(x,.18,-.591),(x,.131,-.027)],.148,ink,.05)
        buckle(x,-1.008,-1.171,.211,.218)
        box('Tail',(x,-1.281,-1.145),(.134,.358,.053),ink,(6,0,-6*s))
        box('Reflector',(x,-1.429,-1.181),(.133,.059,.02),'D1B778')
        box('Side pocket',(s*.92,-1.378,-.481),(.221,.865,.62),web)
        box('Elastic',(s*.929,-1.017,-.481),(.231,.127,.65),edge)
        rod("Seam",(s*.768,-1.641,-1.092),(s*.766,-.822,-1.092),.03,edge)
    strip("Handle",[(-.248,.101,-.623),(-.18,.366,-.549),(.18,.366,-.549),(.248,.101,-.623)],.086,web)
    box('Patch',(0,-.429,-1.112),(.859,.464,.071),ink,(-13,0,0))
    emblem(0,-.421,-1.159,1.35,sun,-1)
    box('Pocket zip',(0,-1.306,-1.099),(.807,.045,.03),ink)
    box('Zip tab',(.341,-1.395,-1.126),(.058,.171,.033),steel,(4,2,-14))
    for x in [-.29,-.19,-.09,.01]:
        box('Bartack',(x,-1.575,-1.106),(.052,.085,.023),wax,(0,0,-19))
    box("Thermos",(.93,-.886,-.477),(.237,.319,.433),steel)
    box("Stopper",(.93,-.681,-.477),(.215,.12,.325),ink)
    start("Case",(1.49,3.012,.107),"Wrist1")
    box("Kraft",(0,0,0),(1.24,1.22,1.52),'B78251')
    box("Tape",(.045,0,0),(.262,1.242,1.54),'D7AA76')
    box("Tape seam",(.02,.622,0),(.015,.01,1.538),'986338')
    box("Overwrap",(0,.007,.28),(1.259,1.237,.125),'A96F3A')
    box("Postage",(-.229,.633,.28),(.385,.017,.683),paper)
    box("Waybill",(.374,.109,-.771),(.397,.449,.018),paper,(0,0,-4))
    barcode(.376,.144,-.787,.345,ink)
    box("Fragile",(.36,.03,-.787),(.249,.037,.017),'AD4132')
    for x in (-.503,-.357):
        box("This side up",(x,-.317,-.774),(.028,.174,.022),rot)
        tri("Arrow",(x-.053,-.248,-.788),(x+.053,-.248,-.788),(x,-.144,-.788),rot)
    box("Seal",(-.429,-.44,-.774),(.276,.034,.023),rot)

def trunk(dark):
    start("Spine",(0,3.06,0),None)
    base=oil if dark else ochre
    accent=slick if dark else sun
    welt=rot if dark else rust
    loft('Shell',[(-.235,.997,.676,0,-.021),(.239,.915,.64,.027,.02,.025,.085),(.702,.888,.61,-.041,0,-.041,-.052),(1.536,1.04,.697,0,.026),(1.825,1.12,.654,-.02,0),(2.106,.738,.533,0,.02)],base)
    loft('Raised collar',[(1.788,.983,.697,0,0,.013,.126),(2.083,.886,.735,-.021,.014,-.046),(2.322,.76,.657,.041,0,-.11,.124)],accent)
    band("Collar seam",2.32,.78,.681,.041,0,.043,welt,tilt=-.11)
    band("Lower seam",-.177,1.01,.687,0,-.021,.089,welt)
    strip("Waterproof zip",[(0,-.208,.644),(0,.386,.632),(0,.889,.622),(.012,1.656,.698),(.043,2.14,.704)],.061,void)
    for k in range(5):box("Snap",(-.087,.041+k*.384,.673 if k>=3 else .634),(.036,.039,.037),steel)
    box('Zip tag',(.044,1.76,.731),(.064,.221,.044),steel,(1,0,8))
    for s in (-1,1):
        # Curved shoulder harness wrapping from the pack into the hip seams
        pts=[(s*.919,.27,-.286),(s*.93,.6,.23),(s*.692,.839,.567),(s*.704,1.371,.617),(s*.817,1.879,.558),(s*.717,2.108,.249),(s*.691,2.118,-.27),(s*.578,1.811,-.83)]
        if not dark:
            strip("Shoulder harness",pts,.191,ink,.081)
            buckle(s*.706,1.176,.677,.229,.197)
            rod('Reflective piping',(s*.813,1.677,.61),(s*.86,1.87,.56),.03,cream)
        else:
            strip('Harness remnants',pts[4:],.157,void,.054)
            strip('Harness remnants',[pts[4],(s*.721,1.694,.662),(s*.64,1.459+s*.094,.747)],.162,rot,.064)
        rod('Slanted pocket',(s*.451,.176,.657),(s*.803,.563,.485),.094,welt)
        rod('Zip teeth',(s*.458,.195,.682),(s*.804,.592,.51),.031,ink)
        tri('Crease',(s*.928,.789,.119),(s*.836,.664,.499),(s*.51,.69,.604),welt)
        tri('Fold',(s*.22,.849,.639),(s*.91,1.315,.443),(s*.708,1.041,.549),accent)
    box('Service badge',(-.357,1.402,.708),(.451,.246,.05),ink,(0,-5,0))
    emblem(-.356,1.406,.747,.759,wax if dark else sun,1)
    if dark:
        # Split tails and unraveled cloth, the same broken-chevron mark as the courier.
        for s in (-1,1):
            tri('Tail',(s*.91,.15,.348),(s*.324,.071,.641),(s*1.011,-.825,.523),oil)
            tri('Tail',(s*.74,.1,.24),(s*.72,.045,-.325),(s*1.22,-.947,-.623),slick)
            tri('Tail',(s*.974,.052,-.38),(s*.061,.024,-.67),(s*.545,-1.152,-.96),oil)
            tri('Tail',(s*.979,.043,-.402),(s*.665,.025,-.59),(s*1.079,-1.298,-.84),oil)
            for i in range(3):
                x=.565+.113*i
                rod("Torn cord",(s*x*.839,.171,-.334),(s*(x+.11),-.639-.175*i,-.782-i*.087),.033,rot)
        for k in range(4):
            rod("Staple",(-.069,.466+k*.108,.665),(.076,.48+k*.105,.663),.018,steel)
def sleeve(s,dark):
    start('Arm'+str(s),(s*1.13,4.84,0))
    coat=oil if dark else ochre
    c=slick if dark else sun
    trim=rot if dark else rust
    loft("Sleeve",[(-1.377,.288,.356,0,0),(-1.05,.354,.402,.018*s,0,.029,.141),(-.755,.395,.439,0,-.026),(-.056,.415,.491,0,0),(.235,.303,.361,-.042*s,-.035)],coat,6)
    band("Visibility tape",-.767,.414,.451,0,-.017,.092,wax if dark else cream,6)
    band("Tape binding",-.855,.406,.449,0,-.016,.046,trim,6)
    tri("Cuff fold",(.389*s,-.501,-.122),(.202*s,-.657,-.371),(.379*s,-.238,-.25),c)
    box("Sleeve patch",(.406*s,-.33,0),(.062,.39,.36),web if not dark else void)
    for i in range(3):
        box("Patch detail",(.445*s,-.35+.078*i,-.039),(.021,.044,.111+.043*i),wax if dark else sun)
    start("Wrist"+str(s),(s*1.13,3.57,0),"Arm"+str(s))
    h=1.55 if dark else .948
    loft("Sleeve lower",[(-h,.263,.302,0,0),(-h+.251,.342,.379,0,.022,.035,.16),(-.306,.362,.411,-.03*s,-.012,-.056,-.108),(.132,.297,.335,0,0)],coat,6)
    band("Cuff",-h+.107,.312,.345,0,0,.133,trim,6)
    box('Tab',(s*.299,-h+.141,.048),(.068,.135,.271),web)
    box('Tab rivet',(s*.339,-h+.133,.109),(.029,.059,.062),steel)
    if dark:
        for i in range(3):
            tri("Rag",(-.194,-1.162,-.284+i*.269),(.195,-1.163,-.311+i*.277),(.093,-1.847-i*.079,-.44+i*.39),oil)
        square("Gauntlet",[(-1.913,.167,.198,0,0),(-1.395,.235,.281,0,0)],void)
        start("Claw"+str(s),(s*1.13,1.84,0),"Wrist"+str(s))
    else:
        square("Glove",[(-1.362,.148,.256,0,0),(-1.136,.186,.261,0,.019),(-.89,.209,.204,0,0)],web)
        for i in range(4):
            z=-.174+.12*i
            box("Finger",(0,-1.419+.03*abs(i-2),z),(.272,.265,.107),ink,(0,0,-9*s))
            box("Knuckle",(s*.171,-1.268,z),(.041,.1,.087),edge)
        rod("Thumb",(0,-1.118,.16),(-.15*s,-1.309,.329),.155,ink)

def legs(s,dark):
    trouser='192129f' if dark else '333C41f'
    start("Thigh"+str(s),(.49*s,3.06,0))
    loft("Cargo pants",[(-1.459,.31,.371,0,.011),(-1.064,.361,.422,0,-.041,-.021,.17),(-.346,.465,.514,0,0),(.125,.411,.489,0,0)],trouser,6)
    box('Thigh pocket',(.415*s,-.69,-.046),(.158,.582,.617),ink,(0,1,-5*s))
    box('Flap',(.477*s,-.537,-.049),(.113,.198,.653),web,(0,0,-7*s))
    for i in [-1,1]:box('Snap',(.541*s,-.581,.198*i-.042),(.021,.051,.056),steel)
    start("Shin"+str(s),(.49*s,1.72,0),"Thigh"+str(s))
    loft("Leg",[(-1.318,.298,.314,0,0),(-.734,.321,.383,0,-.054,-.057,.135),(-.16,.362,.405,.016*s,0),(.14,.28,.315,0,0)],trouser,6)
    square("Knee reinforcement",[(-.431,.219,.078,0,.312),(-.091,.262,.111,0,.326),(.119,.186,.06,0,.254)],ink)
    band("Gaiter",-.907,.339,.376,0,-.034,.112,ink,6)
    start("Boot"+str(s),(.49*s,.42,0),"Shin"+str(s))
    box('Sole',(0,-.304,.193),(.682,.172,1.292),rubber)
    for i in range(6):box("Tread",(0,-.387,-.344+.215*i),(.696,.066,.147),void)
    square("Leather upper",[(-.247,.348,.653,0,.194),(-.043,.319,.571,0,.138),(.127,.313,.375,0,-.041),(.323,.325,.335,0,-.044)],'282725' if not dark else ink)
    box("Toe cap",(0,-.141,.694),(.627,.206,.318),ink,(9,0,0))
    box("Heel loop",(0,.166,-.398),(.127,.31,.046),rot if dark else rust)
    for i in range(3):
        rod("Lace",(-.21,.044+.081*i,.539-.08*i),(.21,.081+.08*i,.485-.08*i),.03,edge if dark else '947352')
# Visitor uses its own anatomical profiles, independent of the courier's clothes.
sculpt=Path(__file__).with_name('Visitor.py')
exec(compile(sculpt.read_text(encoding="utf-8"),str(sculpt),"exec"),globals())

def rig_actor():
    # Bind the actual game segments rigidly to editable bones and bake poses sampled in Studio.
    items=list(collection_now.objects)
    arm=bpy.data.armatures.new(actor)
    obj=item(actor,arm)
    obj.location=(3.06 if dark else -2.72,0,0)
    obj.rotation_euler[2]=radians(-10 if dark else -22)
    bpy.context.view_layer.objects.active=obj
    obj.select_set(True)
    def mode(value):
        choices=bpy.ops.object.mode_set.get_rna_type().properties["mode"].enum_items
        bpy.ops.object.mode_set(mode=next(x.identifier for x in choices if x.identifier==value))
    mode("EDIT")
    for n,(p,parent) in bind.items():
        eb=arm.edit_bones.new(n)
        eb.head=b(p)
        length={"Spine":2.09,"Hood":1.4,"Pack":-1.6,"Case":.61}.get(n,-1.34 if n.startswith('Thigh') else -1.27)
        if n.startswith('Claw'):length=-.928
        if n.startswith(('Index','Hook','Ring','Little')):length=-.909
        if n.startswith('Lid'):length=.118
        if n=='Jaw':length=-.481
        if n=='Gaze':length=.135
        if n=='Nape':length=.51
        if dark:
            for startName,size in [('Arm',-2.55),('Wrist',-3.04),('Claw',-.928),('Spine',2.93),('Thigh',-2.44),('Shin',-2.34)]:
                if n.startswith(startName):length=size
        eb.tail=eb.head+(b((0,.01,.81)) if n.startswith("Boot") else b((0,length,0)))
    for n,(p,parent) in bind.items():
        if parent:arm.edit_bones[n].parent=arm.edit_bones[parent]
    mode("OBJECT")
    obj.select_set(False)
    for o in items:
        n=o['joint']
        if dark:
            rest=o.data.attributes.new("RestSurface",'FLOAT_VECTOR','POINT')
            for v,attr in zip(o.data.vertices,rest.data):
                attr.vector=v.co
        for v in o.data.vertices:v.co+=b(bind[n][0])
        o.location=(0,0,0)
        o.parent=obj
        grp=o.vertex_groups.new(name=n)
        grp.add(list(range(len(o.data.vertices))),1.,next(e.identifier for e in bpy.types.VertexGroup.bl_rna.functions['add'].parameters['type'].enum_items if e.identifier=='REPLACE'))
        mod=o.modifiers.new(name="Character",type=next(e.identifier for e in bpy.types.Modifier.bl_rna.properties['type'].enum_items if e.identifier=='ARMATURE'))
        mod.object=obj
    prev={}
    for frame,pose in json.loads((out/'Poses.json').read_text(encoding="utf-8"))[actor]:
        ds={}
        for n,v in pose.items():
            x,y,z,rx,ry,rz=[k/10000 for k in v]
            orient=M.Rotation(ry,3,'Y')@M.Rotation(rx,3,'X')@M.Rotation(rz,3,'Z')
            ds[n]=M.Translation(b((x,y,z)))@(T@orient@T.transposed()).to_4x4()@M.Translation(-b(bind[n][0]))
        assert set(ds)==set(bind), (actor,frame,"incomplete pose")
        for n,d in ds.items():
            parent=bind[n][1]
            L=arm.bones[n].matrix_local
            pb=obj.pose.bones[n]
            transform=L.inverted()@(ds[parent].inverted()@d if parent else d)@L
            pb.location=transform.translation
            q=transform.to_quaternion()
            if n in prev and q.dot(prev[n])<0:q.negate()
            pb.rotation_quaternion=q
            prev[n]=q
            for key in ('location','rotation_quaternion'):
                pb.keyframe_insert(data_path=key,frame=frame,group=n)
    obj.animation_data.action.name=actor+(' | listen - break - hunt - seize' if dark else ' | night shift')
    return obj

def relief(data):
    """Short-range occlusion in bind coordinates, shared by both game renderers.
    Only trace the same rigid group. A moving jaw never bakes a false shadow
    into the upper teeth, and closed lids never paint a dark spot on the eye.
    """
    from mathutils.bvhtree import BVHTree
    from math import tau, sqrt
    samples=23
    disk=[]
    for i in range(samples):
        r=sqrt((i+.5)/samples)
        phi=tau*.61803398875*i
        disk.append(V((r*cos(phi),r*sin(phi),sqrt(1-r*r))))
    for joint,(_,pieces) in data.items():
        vs=[];fs=[]
        for _,_,points,faces in pieces:
            off=len(vs)
            vs.extend(V(p) for p in points)
            fs.extend(tuple(off+i-1 for i in tri) for tri in faces)
        tree=BVHTree.FromPolygons(vs,fs,all_triangles=True)
        normals=[V() for p in vs]
        for i,j,k in fs:
            n=(vs[j]-vs[i]).cross(vs[k]-vs[i])
            for q in (i,j,k):normals[q]+=n
        at=0
        reach=.145 if joint in ("Hood","Jaw") else .224
        for piece in pieces:
            name,col,points,faces=piece
            tones=[]
            for idx,p in enumerate(points):
                n=normals[at].normalized()
                start=vs[at]+.0017*n
                at+=1
                occlusion=0
                if n.length_squared>.1:
                    tr=n.to_track_quat('Z','Y')
                    for d in disk:
                        hit=tree.ray_cast(start,tr@d,reach)[3]
                        if hit is not None:occlusion+=1-hit/reach
                gain=1.095-.785*occlusion/samples
                if name in ('Incisor','Fang','Second row','Nail','Thumb talon'):
                    # The root is darker than the polished tip.
                    gain*=.71+.411*(idx/max(1,len(points)-1))**.63
                if joint=="Gaze" or name in ('Globe','Socket','Naris','Pharynx'):
                    gain=1.
                tones.append(round(200*gain))
            piece.append(tones)
        assert at==len(vs)

all_parts={}
def extract():
    # Read geometry from Blender in its bind pose, before rigging.
    result={name:[p,[]] for name,(p,_) in bind.items()}
    for obj in tuple(collection_now.objects):
        mesh=obj.data
        col=mesh.materials[0].name
        v=[T.transposed()@pt.co for pt in mesh.vertices]
        name=obj['surface']
        parts=result[obj['joint']][1]
        if obj['primitive']:
            u,w,d=v[1]-v[0],v[3]-v[0],v[4]-v[0]
            parts.append([name,col,xyz((v[0]+v[6])*.5),xyz((u.length,w.length,d.length)),xyz(u.normalized())+xyz(w.normalized())])
        else:
            mesh.calc_loop_triangles()
            parts.append([name,col,[xyz(p) for p in v],[[i+1 for i in f.vertices] for f in mesh.loop_triangles]])
    return result
for dark in (False,True):
    actor="Visitor" if dark else "Courier"
    collection_now=collection(actor)
    bind={}
    if dark:
        build_visitor(False)
        all_parts[actor]=extract()
        for old in list(collection_now.objects):bpy.data.objects.remove(old,do_unlink=True)
        bind={}
        build_visitor(True)
        sculpture=extract()
        relief(sculpture)
        (out/'Sculpt.json').write_text(json.dumps(sculpture,separators=(',',':')),encoding='utf8')
        print('Tris', {key:sum(len(el[3]) for el in pieces) for key,(_,pieces) in sculpture.items()})
    else:
        trunk(False);hood(False);back_and_box()
        for s in (-1,1):
            sleeve(s,False);legs(s,False)
        all_parts[actor]=extract()
    print(actor,len(bind),len(collection_now.objects),sum(len(o.data.polygons) for o in collection_now.objects))
    for ob in collection_now.objects:ob.location=b(bind[ob['joint']][0])+V((2.3 if dark else -2.3,0,0))
    rig_actor()
(out/'Cast.json').write_text(json.dumps(all_parts,separators=(',',':')),encoding='utf8')
collection_now=collection("Studio")
takes=json.loads((out/'VisitorClips.json').read_text(encoding="utf-8"))
sc.render.fps=takes['fps']
sc.timeline_markers.clear()
cursor=1
for clip in takes["clips"]:
    sc.timeline_markers.new(clip["id"].title(),frame=cursor)
    cursor+=len(clip["keys"])
sc.frame_end=cursor-1
assert sc.frame_end==len(json.loads((out/'Poses.json').read_text(encoding="utf-8"))['Visitor'])
sc.frame_set(21)
sceneWorld=bpy.data.worlds.new("Night")
sc.world=sceneWorld
sceneWorld.use_nodes=True
sky=next(n for n in sceneWorld.node_tree.nodes if n.type=="BACKGROUND")
sky.inputs[0].default_value=torgb("516576")
sky.inputs[1].default_value=.41
try:sc.render.engine="CYCLES"
except TypeError:print(sc.render.engine)
sc.cycles.samples=6
sc.cycles.max_bounces=3
sc.cycles.use_denoising=True
sc.render.resolution_percentage=65
def lookAt(o,p):
    o.rotation_euler=(V(p)-o.location).to_track_quat('-Z','Y').to_euler()
def source(n,p,target,power,size,col):
    light=bpy.data.lights.new(n,next(e.identifier for e in bpy.types.Light.bl_rna.properties["type"].enum_items if e.identifier=="AREA"))
    ob=item(n,light);ob.location=p;light.energy=power
    light.color=torgb(col)[:3];light.size=size
    lookAt(ob,target)
def camera(n,p,target,ortho):
    cam=bpy.data.cameras.new(n)
    ob=item(n,cam);ob.location=p;lookAt(ob,target)
    cam.type=enumval(cam,'type','ORTHO')
    cam.ortho_scale=ortho
    return ob
sc.camera=camera("Lineup",(0,-25,8.34),(0,0,4.59),14.4)
camera("Street",(-6.48,18,6.52),(-.21,0,4.59),15.15)
camera("Portrait",(2.21,-13,9.39),(3.04,-1.32,8.6),3.17)
camera("Threat",(-6.3,-16.2,6.54),(2.73,-1.12,4.22),12.65)
camera("Body",(1.71,-18,6.94),(3.03,-.74,4.73),13.91)
camera("JawDetail",(-.31,-13.1,7.63),(2.51,-3.04,6.205),4.6)
source('Amber',(-6,-5,9),(-2,0,4),1250,5,'FFD39B')
source('Fog',(6,-4,9),(3,0,3),1460,4,'BDDFFF')
source('Sodium',(1.5,4,7),(1,0,4),2200,3,'FF9346')
source('Rain',(-3,4,10),(0,0,3),1630,4,'66DBFF')
source('Bounce',(1,-6,2),(1,0,3),272,5,'A7BAC8')
def weather(sc):
    # Larger scars break up cold rim light, tiny pores stay in the highlights.
    from mathutils import Vector
    for mat in bpy.data.materials:
        if mat.name[-1] != 's' or not mat.use_nodes:continue
        nodes=mat.node_tree.nodes
        shader=next(n for n in nodes if n.type=='BSDF_PRINCIPLED')
        shader.inputs['Specular IOR Level'].default_value=.265
        grain,pores=sorted([n for n in nodes if n.type=='TEX_NOISE'],key=lambda n:n.inputs['Scale'].default_value)
        pores.inputs['Scale'].default_value=46.
        grain.inputs['Scale'].default_value=7.6
        grain.inputs['Distortion'].default_value=.84
        bump=shader.inputs['Normal'].links[0].from_node
        bump.inputs['Strength'].default_value=.65
        bump.inputs['Distance'].default_value=.022
        scars=nodes.get('Scars') or nodes.new('ShaderNodeBump')
        scars.name='Scars'
        scars.location=(-675,-288)
        scars.inputs['Strength'].default_value=.72
        scars.inputs['Distance'].default_value=.058
        mat.node_tree.links.new(grain.outputs['Fac'],scars.inputs['Height'])
        mat.node_tree.links.new(scars.outputs['Normal'],bump.inputs['Normal'])
        wet=shader.inputs['Roughness'].links[0].from_node
        mat.node_tree.links.new(grain.outputs['Fac'],wet.inputs['Fac'])
        for sign,e in zip((-1,1),wet.color_ramp.elements):
            e.position=.5+sign*.136
            e.color=(.525+sign*.197,)*3+(1.,)
        dye=shader.inputs['Base Color'].links[0].from_node
        for sign,e in zip((-1,1),dye.color_ramp.elements):
            e.position=.5+sign*.155
            e.color=tuple(x*(.166 if sign<0 else 1.53) for x in mat.diffuse_color[:3])+(1.,)
    # A lamp at the side of the eye line. Avoid flat fill on the teeth.
    for name,power in {'Amber':767,'Fog':685,'Sodium':980,'Rain':990,'Bounce':46}.items():
        sc.objects[name].data.energy=power
    fog=sc.objects["Fog"]
    fog.location=(6.71,-3.18,10.82)
    fog.rotation_euler=(Vector((2.69,-.88,5.7))-fog.location).to_track_quat('-Z','Y').to_euler()
    fog.data.size=2.61
    fog.data.color=(.63,.808,.85)
    sc.objects['Rain'].data.color=(.287,.534,.67)
    sc.objects['Sodium'].data.color=(.81,.299,.14)
    next(n for n in sc.world.node_tree.nodes if n.type=="BACKGROUND").inputs[1].default_value=.12
    sc.view_settings.look="AgX - Medium High Contrast"
weather(bpy.context.scene)
joint='Stage'
box("Asphalt",(0,-.076,0),(620,.152,620),'203234')
for screen in bpy.data.screens:
    for area in screen.areas:
        if area.type=='VIEW_3D':
            sp=area.spaces.active
            sp.shading.color_type=enumval(sp.shading,'color_type','MATERIAL')
            sp.overlay.show_overlays=False
            sp.region_3d.view_perspective=enumval(sp.region_3d,'view_perspective','CAMERA')
bpy.context.view_layer.update()
def render(name='Cast',frame=21,cam='Lineup',resolution=65,samples=6):
    sc.camera=sc.objects[cam]
    sc.frame_set(frame)
    sc.cycles.samples=samples
    sc.render.resolution_percentage=resolution
    sc.render.filepath=str(out/(name+'.png'))
    bpy.ops.render.render(write_still=True)
sc.render.filepath='//Frames/'
if bpy.app.background or not globals().get("ND_MCP"):
    bpy.ops.wm.save_as_mainfile(filepath=str(out/"Cast.blend"),compress=True)
else:
    sc.render.threads_mode=enumval(sc.render,'threads_mode','FIXED')
    sc.render.threads=4
print("Actors",[(ob.name,len(ob.pose.bones)) for ob in sc.objects if ob.type=='ARMATURE'])
if "--preview" in sys.argv:
    render("Face",51,"Portrait",87,21)
    render("Cast",21,"Lineup",78,13)
    bpy.data.collections["Courier"].hide_render=True
    render("Hunt",sc.timeline_markers["Run"].frame+14,"Threat",78,13)
    render("Onrush",449,"JawDetail",78,13)
    bpy.data.collections["Courier"].hide_render=False
