"""The shift worker. Executed by Cast.py in the character workshop.
Coordinates are local to the anatomical pivots used by Motion.luau. Generate
the editable surface and an independent reduced mesh from the same sections.
"""
from math import exp, atan2

coal='191819s'
dermis='232022s'
stain='302522s'
cord='252122s'
deep='0C0D10s'
pit='030405s'
gum='3B1A19w'
recess='140B0Cw'
spit='563634w'
ivory=('AB9065t','8D7756t','C4AC7Ct','A58763t','786244t')
keratin='574333t'
lid='281D1Cw'

def gaussian(x,width):
    return exp(-(x/width)**2)

def soften(rows,steps):
    if steps<2:return rows
    out=[]
    for i in range(len(rows)-1):
        a,b,c,d=rows[max(0,i-1)],rows[i],rows[i+1],rows[min(i+2,len(rows)-1)]
        for k in range(steps):
            t=k/steps
            out.append([q+.5*t*((r-p)+t*((2*p-5*q+4*r-s)+t*(3*q-3*r+s-p))) for p,q,r,s in zip(a,b,c,d)])
    return out+[rows[-1]]

def sample_rows(rows,n):
    if detail or not n or n>=len(rows):return rows
    return [rows[round(i*(len(rows)-1)/(n-1))] for i in range(n)]

def body_part(name,rings,col):
    ob=skin(name,rings,col)
    if detail:ob.data.polygons.foreach_set('use_smooth',[True]*len(ob.data.polygons))
    return ob

def sweep(name,rows,col=coal,n=16,sub=2,low=(6,6),warp=None):
    """Transverse sections (Y, X radius, depth, X shift, Z shift)."""
    rings=[]
    count=n if detail else low[0]
    for y,rx,rz,x,z in soften(sample_rows(rows,low[1]),sub if detail else 1):
        pts=[]
        for i in range(count):
            a=2*pi*i/count
            u,v=sin(a),cos(a)
            p=(x+rx*u,y,z+rz*v)
            pts.append(warp(*p,u,v,a) if warp else p)
        rings.append(pts)
    return body_part(name,rings,col)

def tendon(name,rows,col=cord,n=7,sub=2,low=None):
    """Tapered bent vessel with parallel transported sections, including hooked claws."""
    if not detail and low is None:return
    steps=soften(sample_rows(rows,low[1] if low else 0),sub if detail else 1)
    count=n if detail else low[0]
    pts=[V(row[:3]) for row in steps]
    rings=[];last=None
    for i,p in enumerate(pts):
        tangent=(pts[min(i+1,len(pts)-1)]-pts[max(i-1,0)]).normalized()
        if last is None:
            last=V((1,0,0)) if abs(tangent.x)<.8 else V((0,0,1))
        x=(last-tangent*last.dot(tangent)).normalized()
        z=x.cross(tangent)
        last=x
        rad=max(.0008,steps[i][3])
        rings.append([p+rad*(x*sin(2*pi*j/count)+z*cos(2*pi*j/count)) for j in range(count)])
    return body_part(name,rings,col)

def node(name,p,scale,col=coal,n=10,m=6,low=None,angle=None):
    if not detail and low is None:return
    if not detail:n,m=low
    rings=[]
    rot=rotation(*angle) if angle else M.Identity(3)
    for j in range(m):
        a=pi*((j+.13)/(m-.74)-.5)
        rings.append([V(p)+rot@V((scale[0]*sin(2*pi*i/n)*cos(a),scale[1]*sin(a),
                      scale[2]*cos(2*pi*i/n)*cos(a))) for i in range(n)])
    return body_part(name,rings,col)

def torso():
    start('Spine',(0,5.2,0),None)
    def anatomy(x,y,z,u,v,a):
        # The lower ribs are part of the continuous skin. Break their spacing
        # and tip them down toward the sternum to avoid a mechanical ladder.
        dx=abs(x)
        back=max(0,-v)
        front=max(0,v)
        height=y-.184*abs(u)+.14*v+.029*sin(x*5+.6)
        ribs=(.47+.53*cos(32*height+.54*sin(6*height)+.67*abs(u)))**2
        ribs*=gaussian(height-1.54,.695)*(1-.9*gaussian(x,.124))
        relief=.069*ribs+.015*sin(5*a+.6*y)+.011*sin(9*a+3*y)
        relief+=.061*gaussian(y-.33-.23*dx,.157)*abs(u)
        relief-=.052*gaussian(y-.97-.28*dx,.129)*front
        relief+=.046*gaussian(y-2.03-.127*abs(u),.067)*front
        relief+=.056*gaussian(dx-.46,.14)*gaussian(y-2.08,.46)*back
        relief-=.048*gaussian(x,.076)*front
        relief+=.071*gaussian(x,.09)*back
        relief+=.013*sin(11*a+8*y)*sin(5*a-11*y)
        return x+u*relief,y+.015*sin(3*a+1.6*y),z+v*relief
    sweep('Thorax',[
        (-.326,.149,.143,0,-.041),(-.222,.395,.25,0,-.058),(.015,.515,.338,0,-.04),
        (.276,.466,.303,-.012,-.056),(.59,.343,.239,-.026,-.074),(.91,.329,.26,.004,-.096),
        (1.14,.47,.338,.013,-.092),(1.39,.606,.427,.025,-.042),(1.76,.694,.481,.025,.002),
        (2.03,.754,.472,.014,.026),(2.21,.838,.392,0,.043),(2.34,.739,.331,0,.038),
        (2.45,.491,.275,0,.026),(2.56,.228,.204,0,.008)],coal,34,5,(8,9),anatomy)
    for s in (-1,1):
        tendon('Clavicle',[(.047*s,2.053,.445,.022),(.19*s,2.108,.458,.046),(.53*s,2.247,.356,.049),(.768*s,2.303,.225,.064),(.974*s,2.321,.08,.019)],dermis,8,2,(3,4))
        tendon('Trapezius',[(s*.89,2.266,-.12,.166),(s*.578,2.365,-.111,.174),(s*.249,2.443,-.066,.165),(s*.08,2.55,-.03,.092)],coal,9,2,(4,3))
        tendon('Costal margin',[(s*.103,1.31,.353,.018),(s*.281,1.252,.31,.033),(s*.48,1.153,.086,.038),(s*.536,1.265,-.163,.015)])
        tendon('Oblique',[(s*.516,1.317,.124,.026),(s*.338,.962,.101,.047),(s*.309,.624,.027,.039),(s*.406,.222,.08,.015)])
        tendon('Pelvic crest',[(s*.21,.074,.248,.01),(s*.399,.193,.18,.042),(s*.48,.316,.012,.054),(s*.431,.404,-.172,.019)],dermis)
        tendon('Scapula',[(s*.811,2.358,-.083,.125),(s*.62,2.227,-.316,.133),(s*.491,1.902,-.506,.071),(s*.32,1.628,-.456,.023)],dermis)
        for k in range(3):
            tendon('Scapular tendon',[(s*(.48+k*.084),2.245,-.274,.019),(s*(.342+k*.093),2.091,-.444,.039),(s*(.178+k*.097),1.85,-.469,.013)],coal,5)
    for k in range(12):
        y=.361+.175*k
        nearest=.31+.246*gaussian(y-1.731,.684)+.068*gaussian(y-.37,.21)
        node('Spinous process',(.025*sin(k*.65),y,-nearest),(.077,.094,.081),dermis,8,5)
    start('Nape',(0,7.62,-.01))
    def neck(x,y,z,u,v,a):
        r=.014*sin(a*8+y*2)+.012*cos(32*y+.7*u)*max(0,v)
        return x+r*u,y,z+r*v
    sweep('Gullet',[(-.252,.26,.239,0,-.016),(-.058,.29,.26,0,-.021),(.187,.207,.19,0,.021),(.391,.176,.188,0,.075),(.654,.224,.198,0,.117),(.923,.211,.214,0,.148)],coal,18,3,(6,4),neck)
    for s in (-1,1):
        tendon('Throat cords',[(s*.103,-.164,.175,.038),(s*.065,.096,.204,.031),(s*.142,.38,.204,.029),(s*.24,.692,.216,.054),(s*.21,.835,.227,.018)],dermis,7,3)
        tendon('Cervical tendon',[(s*.138,-.1,-.162,.073),(s*.104,.24,-.104,.082),(s*.152,.588,-.019,.05),(s*.214,.832,.083,.045)],coal)
    for i in range(4):node('Nuchal spine',(0,.028+.162*i,-.202+.05*i),(.062,.092,.084),dermis,7,5)


def maw():
    start("Hood",(0,8.13,.105),"Nape")
    def features(x,y,z,u,v,a):
        f=max(0,v)
        h=abs(x)
        dy=y-.856-.063*x
        sockets=gaussian(h-.21,.151)*gaussian(dy,.107)
        brow=gaussian(h-.203,.189)*gaussian(dy-.129-.134*h,.061)
        temples=gaussian(y-.947,.22)*gaussian(v,.56)
        relief= .058*brow-.219*sockets
        relief+=.097*gaussian(x,.069)*gaussian(y-.765,.163)
        relief+=.041*gaussian(h-.077,.034)*gaussian(y-.656,.099)
        relief-=.076*gaussian(h-.18,.095)*gaussian(y-.58,.119)
        relief+=.092*gaussian(h-.331,.099)*gaussian(y-.728-.063*x,.113)
        relief-=.043*gaussian(h-.328,.081)*gaussian(y-.592,.067)
        relief+=.026*gaussian(h-.225+.456*(y-.52),.029)*gaussian(y-.57,.156)
        relief+=.017*sin(45*x+4*sin(6*y))*gaussian(y-1.11,.22)
        relief-=.026*gaussian(x+.052*sin(6*y)-.076,.016)*gaussian(y-1.291,.181)
        rough=(.008*sin(19*x+9*y)+.005*sin(15*a-29*y)+.004*sin(43*x-38*y))
        return x+u*(rough-.047*temples),y+.008*sin(6*a+4*y)+.031*x-.024*u*gaussian(y-.84,.117),z+f*relief+v*rough
    sweep('Cranium',[
        (.245,.148,.207,.005,.052),(.333,.281,.264,-.002,.097),(.416,.321,.396,-.006,.257),
        (.496,.372,.563,0,.222),(.58,.387,.58,.008,.214),(.697,.43,.587,.008,.186),
        (.829,.454,.617,.008,.144),(.94,.489,.658,0,.152),(1.077,.511,.643,-.016,.134),
        (1.22,.482,.58,-.026,.08),(1.368,.398,.479,-.031,.053),(1.465,.258,.348,-.036,.022),
        (1.517,.121,.189,-.04,.012),(1.534,.029,.052,-.038,.013)],dermis,46,4,(10,9),features)
    # From behind the mouth, the throat plugs the negative space when the jaw drops.
    sweep('Pharynx',[(-.21,.176,.107,.005,.16),(-.082,.253,.168,0,.198),(.14,.279,.199,0,.213),
        (.33,.295,.221,0,.253),(.452,.296,.183,0,.315),(.573,.183,.183,0,.367)],pit,16,2,(6,3))
    tendon('Uvula',[(0,.435,.521,.048),(-.011,.318,.491,.021),(.005,.243,.458,.035),(.009,.202,.443,.008)],recess,7)
    for s in (-1,1):
        skew=s*.017
        # Sunken, nearly blind orbits. A pin of reflected light goes with the moving pupil.
        node('Socket',(s*.213,.858+skew,.573),(.181,.133,.119),pit,17,9,(6,4),(-5,21*s,8*s))
        node('Globe',(s*.211,.853+skew,.615),(.098,.088,.093),'0A0807w',15,9,None,(0,0,9*s))
        tendon('Upper eyelid',[(s*.066,.837+skew,.733,.008),(s*.149,.91+skew,.701,.015),(s*.229,.929+skew,.654,.022),
            (s*.329,.937+skew,.588,.019),(s*.382,.912+skew,.511,.007)],lid,8,2)
        tendon('Lower eyelid',[(.071*s,.819+skew,.732,.012),(.136*s,.796+skew,.695,.018),
            (.217*s,.787+skew,.67,.023),(.295*s,.812+skew,.622,.022),(.366*s,.874+skew,.527,.008)],stain,8,2)
        tendon('Brow',[(.041*s,.919,.779,.012),(.105*s,.991+skew,.794,.032),(.21*s,1.019+skew,.763,.035),(.33*s,.996+skew,.656,.033),(.435*s,.934+skew,.442,.011)],coal,10,3,(4,4))
        for j in range(3):
            tendon('Worry line',[(s*(.092+.021*j),.94+j*.033,.827-j*.008,.003),(s*(.172+.018*j),1.032+j*.033,.794-.014*j,.009),(.286*s,1.069+j*.034,.706-.016*j,.008),(.42*s,1.041+j*.03,.523-.011*j,.003)],stain,5,3)
            tendon('Canthus',[(s*.291,.816-j*.012+skew,.655,.003),(s*.341,.833-j*.021+skew,.631,.009),
                (s*.384,.867-j*.027+skew,.546,.011),(.445*s,.918-j*.042,.372,.002)],dermis,6,2)
        tendon('Frontal cleft',[(.043*s,.806,.872,.005),(.053*s,.905,.842,.011),(.063*s,.988,.812,.012),(.101*s,1.081,.755,.005)],stain,6,3)
        tendon('Zygomatic arch',[(s*.42,.778+skew,.342,.071),(s*.39,.69+skew,.508,.074),(s*.311,.64+skew,.646,.062),
            (s*.29,.507+skew,.639,.024)],dermis,10,2,(4,3))
        tendon('Masseter',[(s*.387,.795,.211,.101),(s*.351,.545,.24,.122),(s*.324,.244,.24,.089),
            (s*.262,.049,.18,.059),(s*.197,-.107,.145,.039)],coal,9,3,(4,4))
        tendon('Temporalis',[(s*.394,1.236,.221,.044),(s*.448,1.071,.243,.041),(s*.447,.858,.203,.024),
            (s*.433,.754,.215,.038),(s*.361,.538,.282,.024)],coal,8,2)
        tendon('Recurved ear slit',[(s*.418,.984,.019,.016),(s*.487,.942,.027,.039),(s*.458,.801,.047,.03),
            (s*.389,.661,.08,.019),(s*.351,.533,.121,.014)],stain,8,3)
        node('Auditory pit',(s*.435,.835,.082),(.024,.093,.042),deep,8,5)
        for k in range(4):
            q=.031*k
            tendon('Mandibular web',[(s*(.297+q*.5),.633-q,.578-q,.026),(s*(.291+.28*q),.435,.515-.99*q,.031),
               (s*(.281+.12*q),.231-q,.429-q,.014),(s*.24,.021-.45*q,.377-q,.009)],stain if k%2 else lid,6,3)
        # Compressed nose and the sharp crease where it pulls at the upper jaw.
        node('Naris',(.067*s,.641+skew*.5,.809),(.035,.075,.035),pit,10,6,(4,3),(-16,0,19*s))
        tendon('Nasal ridge',[(s*.039,.756,.862,.014),(s*.084,.693,.833,.022),
             (s*.123,.642+skew,.811,.027),(s*.109,.581+skew,.79,.013)],dermis,7,3)
        for j in range(3):
            tendon('Tear furrow',[(s*(.12+.016*j),.719-.02*j,.763,.005),(s*(.168+.019*j),.642-.018*j,.715,.011),
             (s*(.217+.016*j),.569-.016*j,.692,.017),(s*(.262+.009*j),.469-.022*j,.649,.008)],stain,6)
        for j in range(3):
            h=.06*j
            tendon('Temporal vein',[(s*(.237+h*.4),1.406,.374-h,.003),(s*(.327+h*.5),1.273,.371-h,.013),
             (s*(.361+h*.52),1.226,.381-h,.009),(s*(.404+h*.52),1.154,.329-h,.014),
             (s*(.447+h*.24),1.044,.264-h,.008),(s*.424,.922,.27-h,.003)],cord,6,3)
    # The rim is concave in plan. Teeth differ in wear, slant, pitch and root diameter.
    def arc(u,upper):
        x=(.297 if upper else .247)*u
        z=(.796 if upper else .193)-(.265 if upper else .244)*u*u
        y=(.452 if upper else -.459)+(.025 if upper else -.022)*u+(-.042 if upper else .052)*u*u+.011*sin(11*u)
        return x,y,z
    def teeth(upper):
        sign=-1 if upper else 1
        rim=[(*arc(i/10,upper),.032+.009*sin(1.7*i)) for i in range(-10,11)]
        tendon('Receding gum',rim,gum,10,2,(4,7))
        lip=[(x,y-.043*sign,z+.004,r+.007) for x,y,z,r in rim]
        tendon('Labial ridge',lip,stain,9,2,(4,6))
        count=19 if upper else 17
        for i in range(count):
            if (i==6 and upper) or (i==12 and not upper):continue
            u=-.99+1.98*(i+(0 if upper else .32))/(count-1)
            x,y,z=arc(u,upper)
            r=.0134+.0071*(.5+.5*cos(i*4.77))
            length=.095+.068*(.5+.5*cos(i*2.39+u))
            if i in (3,count-4):length+=.106;r+=.005
            if (i==10 and upper) or i==1:length*=.52
            if not upper:length*=.89
            dx=.027*sin(13*i)-.026*u
            c=ivory[(i*3+int(upper))%len(ivory)]
            tendon('Incisor' if abs(u)<.57 else 'Fang',[
                (x,y-.015*sign,z,r*.77),(x+.003*u,y+.031*sign,z+.018,r),
                (x+dx*.44+.014*u,y+.58*length*sign,z+.031,r*.65),
                (x+dx,y+length*sign,z+.003-.027*abs(u),.0014)],c,7,2,(3,3) if i%2==0 or abs(u)<.71 else None)
            if detail:
                tendon('Root',[(x,y-sign*.092,z-.007,.014),(x,y-sign*.045,z+.035,.018),(x,y+sign*.024,z+.023,.009)],gum,6)
                if i%3==1:
                    tendon('Second row',[(x,y,z-.076,.016),(x-.013*u,y+.062*sign,z-.074,.013),
                       (x-.028*u,y+length*.87*sign,z-.086,.0017)],ivory[-1],5)
    teeth(True)
    # A thin upper lid rolls around the centre of each eye. Its lip sits
    # just in front of the catch light at full closure, even at a sidelong glance.
    for s in (-1,1):
        start("Lid"+str(s),(s*.211,8.983+s*.017,.72),"Hood")
        rings=[]
        edge=[]
        num=15 if detail else 5
        for i in range(num):
            a=2*i/(num-1)-1
            r=.139-.057*a*a
            x=.142*a
            line=-.609-.094*s*a-.17*a*a
            rim=.68-.28*a*a
            def globe(q,rad):
                return (x,-sin(q)*rad,cos(q)*rad)
            # Round the margin to avoid a paper-thin edge when backlit.
            rings.append([globe(line+t*rim,r+d) for t,d in
                ((0,-.004),(-.19,.001),(-.56,.002),(-1,-.005),(-1,-.016),(-.48,-.012),(-.05,-.012))])
            edge.append((*globe(line,r-.002),.0085-.005*a*a))
        body_part("Retracted lid",rings,'211B1Cs')
        tendon("Wet rim",edge,'301F1Bw',6,1)
    start("Gaze",(0,8.99,.81),"Hood")
    for s in (-1,1):
        x=s*.207
        y=.017*s
        r=.024 if s==-1 else .019
        node('Clouded cornea',(x,y,.001),(r*1.14,r*.91,.013),'78725Et',10,5,(5,3))
        node('Pupil',(x+.003*s,y,.012),(.019,.023,.005),pit,9,4)
        if detail:
            node('Pin light',(x-.008,y+.008,.018),(.0071,.0087,.004),'FFF4D1*',7,4)
            # Secondary glints stay dim, the main glint is the only luminous point.
            node('Corneal reflection',(x+.016,y-.008,.013),(.0032,.0041,.0024),'987B56w',6,4)
        else:
            box('Pin light',(x-.008,y+.008,.018),(.012,.014,.008),'FFF4D1*')
    start("Jaw",(0,8.663,.688),"Hood")
    def jawshape(x,y,z,u,v,a):
        return x+.008*sin(a*7+y*12),y+.009*cos(3*a+5*y),z+.016*cos(8*a)*gaussian(y+.464,.153)
    sweep('Mandible',[(-.742,.058,.081,-.019,.063),(-.632,.151,.173,-.014,.042),(-.557,.224,.255,0,0),
         (-.489,.278,.301,.009,-.071),(-.433,.302,.272,.004,-.114),(-.394,.273,.23,0,-.139)],coal,22,3,(8,4),jawshape)
    node('Tongue',(0,-.383,-.064),(.209,.069,.214),'311819w',14,7,None,(-9,6,3))
    for s in (-1,1):
        tendon('Jaw hinge',[(.297*s,.061,-.341,.069),(.311*s,-.108,-.347,.088),
          (.28*s,-.306,-.287,.073),(.244*s,-.471,-.198,.099),(.105*s,-.538,.112,.059)],coal,10,3,(5,4))
        tendon('Inner lip',[(.276*s,.043,-.195,.021),(.299*s,-.126,-.229,.028),(.29*s,-.31,-.183,.037),
          (.26*s,-.412,-.061,.029)],gum,7)
        for k in range(3):
            x=.065+k*.038
            tendon('Chin cords',[(s*x,-.458,.194-k*.036,.015),(s*(x-.017),-.536,.239-k*.038,.016),
            (s*(x-.028),-.611,.175-k*.022,.006)],stain,5)
        # Damp folds behind the outer teeth run back up the inside of the
        # lower jaw. At full gape the broken filaments stand off the gum.
        for j in range(3 if s==-1 else 2):
            q=j*.023
            tendon('Frenulum',[(s*(.226+q),-.44,-.086-q,.014),
                (s*(.237+q),-.379,-.095-q,.015),(s*(.239+q),-.278,-.119-q,.005),
                (s*(.264+q*.5),-.176+q,-.176-q,.018),(s*.274,-.126,-.238,.01)],'421F1Cw',7,3)
        if detail:
            tendon('Salivary film',[(s*.226,-.436,.015,.0044),(s*.231,-.392,.004,.0052),
                (s*.236,-.348,-.036,.0024),(s*.226,-.329-s*.022,-.075,.0013),
                (s*.198,-.353,-.098,.0041)],'8A6353w',6,3)
    teeth(False)


def limbs(s):
    global joint
    k=str(s)
    def fibers(x,y,z,u,v,a):
        r=.007*sin(a*5+2.6*y)+.009*cos(a*3-y)+.0034*sin(a*11+y*15)
        return x+r*u,y,z+r*v
    def strand(name,rows,col=cord,n=7,sub=2,low=None):
        return tendon(name,[(s*x,y,z,r) for x,y,z,r in rows],col,n,sub,low)
    start('Arm'+k,(s*.89,7.47,0))
    sweep('Humerus',[(-2.681,.089,.092,0,-.013),(-2.58,.148,.154,0,-.03),
        (-2.47,.139,.161,s*.005,-.032),(-2.27,.12,.128,s*.016,.007),(-1.91,.121,.137,s*.031,.028),
        (-1.52,.144,.171,s*.047,.044),(-1.19,.166,.193,s*.065,.028),(-.86,.159,.178,s*.082,.011),
        (-.568,.163,.203,s*.086,0),(-.344,.229,.235,s*.047,.017),(-.107,.249,.277,s*.017,.024),
        (.107,.231,.225,-s*.041,.016),(.223,.144,.202,-s*.068,-.01),(.261,.056,.072,-s*.104,0)],coal,16,2,(6,7),fibers)
    strand('Anterior deltoid',[(.026,.155,.091,.077),(.118,-.031,.163,.102),(.132,-.279,.169,.074),
            (.142,-.617,.079,.033),(.128,-.957,.082,.022)],dermis,8)
    strand('Triceps tendon',[(.021,-.08,-.133,.096),(.141,-.433,-.11,.083),(.181,-.861,-.071,.041),
        (.154,-1.364,-.079,.044),(.109,-1.926,-.086,.034),(.068,-2.46,-.146,.018)],coal)
    strand('Distal biceps',[(.094,-.61,.156,.013),(.108,-.99,.179,.037),(.095,-1.536,.206,.023),
        (.031,-1.857,.158,.018),(-.034,-2.301,.101,.012)])
    strand('Brachial vein',[(-.112,-.071,.114,.019),(-.087,-.512,.086,.013),(.012,-.754,.161,.014),(-.017,-1.05,.166,.009),
            (.022,-1.364,.217,.015),(-.023,-1.531,.189,.009),(-.047,-1.831,.156,.004)],stain,6,3)
    start('Wrist'+k,(s*.89,4.92,0),'Arm'+k)
    sweep('Radius and ulna',[(-3.17,.064,.071,0,.026),(-3.067,.103,.112,0,.005),(-2.908,.099,.098,-s*.007,.017),
        (-2.656,.076,.085,-s*.022,.026),(-2.186,.079,.097,-s*.031,.029),(-1.688,.087,.108,-s*.037,.011),
        (-1.263,.123,.119,-s*.012,0),(-.931,.156,.153,s*.019,.016),(-.55,.175,.176,s*.029,.01),
        (-.282,.157,.148,s*.025,-.008),(-.092,.131,.171,0,-.027),(.077,.125,.129,0,-.024),(.146,.051,.056,0,-.036)],coal,15,2,(6,7),fibers)
    strand('Olecranon',[(0,.098,-.059,.086),(.012,0,-.148,.094),(.016,-.155,-.138,.061),
      (.02,-.426,-.127,.059),(.023,-.876,-.124,.037),(.014,-1.482,-.085,.024),(.013,-2.254,-.051,.009)],dermis,8,2,(3,4))
    for j in range(3):
        q=(j-1)*.067
        strand('Forearm extensor',[(.106+q,-.297,.071,.036),(.121+q,-.68,.112-q,.041-.16*q),
            (.022+q,-1.239,.108,.021),(-.011+.68*q,-1.836,.103,.018),(-.033+.62*q,-2.407,.113,.013),
            (.01+.79*q,-3.04,.086,.007)],dermis if j!=2 else coal,6,2)
    strand('Taut fascia',[(.087,-1.08,-.067,.032),(.089,-1.514,-.009,.019),
           (.071,-2.137,.034,.014),(.069,-2.762,.018,.009),(.094,-3.001,.039,.005)],dermis)
    start('Claw'+k,(s*.89,1.88,0),'Wrist'+k)
    sweep('Palm',[(-.824,.156,.068,s*.024,0),(-.719,.237,.087,s*.017,0),(-.626,.246,.111,s*.008,.002),
        (-.467,.213,.096,0,.006),(-.228,.145,.108,0,.001),(-.034,.105,.099,0,0),(.116,.073,.065,0,0)],coal,14,2,(6,5),fibers)
    strand('Thumb', [(-.047,-.217,.028,.083),(-.203,-.389,.027,.093),(-.319,-.486,.109,.066),
        (-.396,-.655,.156,.054),(-.417,-.755,.214,.057),(-.388,-.894,.246,.042),(-.333,-.982,.265,.022)],dermis,8,2,(4,4))
    strand('Thumb talon',[(-.407,-.826,.253,.044),(-.367,-.957,.274,.037),(-.292,-1.069,.26,.023),
        (-.207,-1.163,.223,.002)],keratin,7,2,(3,3))
    for i,base in enumerate((-.151,-.049,.066,.175)):
        length=(.944,1.163,1.028,.831)[i]+.014*s
        width=base*1.65+.043*(i-1)
        tip=base*1.91+.042*(i-1)-.127
        phase=(.021,-.042,.016,.083)[i]
        joint='Claw'+k
        strand('Metacarpal',[(base*.21,-.104,.082,.012),(base*.57,-.357,.099,.023),
            (base*.95,-.624,.086,.031),(base,-.704,.051,.046)],dermis,6,2)
        strand('Knuckle',[(base*.83,-.567,-.004,.059),(base,-.697,.002,.071),
         (base*1.22,-.826,.022+phase*.47,.056),(base*1.33,-.946,.058+phase,.049),
         (base*1.39,-.994,.076+phase,.039)],coal,8,2,(4,3))
        # Preserve the knuckle pivots in both exports. Each finger has its own
        # local frame so it can coil without sweeping across its neighbours.
        prefix=('Index','Hook','Ring','Little')[i]
        x0=base*1.33
        start(prefix+k,(s*(.89+x0),.952,.058+phase),'Claw'+k)
        def finger(name,points,*args):
            return strand(name,[(x-x0,y,z-phase,d) for x,y,z,d in points],*args)
        finger('Finger',[(base*1.27,.063,phase-.008,.048),(base*1.36,-.021,phase,.056),(width,-.233*length,phase+.058,.043),
            (width+.025,-.358*length,phase+.073,.055),(width+.024,-.419*length,phase+.081,.044),
            (width+.009,-.569*length,phase+.113,.032),(width-.016,-.684*length,phase+.134,.044),
            (width-.038,-.743*length,phase+.137,.029),(tip+.029,-.841*length,phase+.126,.023)],dermis,8,2,(4,5))
        finger('Nail',[(width-.017,-.681*length,phase+.162,.027),(tip+.049,-.813*length,phase+.178,.032),
            (tip-.007,-.925*length,phase+.141,.021),(tip-.087,-length,phase+.047,.002)],keratin,8,3,(3,3))
    start('Thigh'+k,(s*.385,5.2,0))
    sweep('Femur',[(-2.556,.082,.112,0,0),(-2.439,.169,.174,0,.028),(-2.295,.176,.173,.005*s,.03),
       (-2.154,.145,.152,-.011*s,.018),(-1.79,.138,.169,-.022*s,.021),(-1.414,.161,.185,-.029*s,.034),
       (-1.07,.189,.233,-.03*s,.031),(-.735,.214,.269,-.033*s,.019),(-.439,.24,.286,-.053*s,-.013),
       (-.201,.267,.321,-.084*s,-.032),(.01,.236,.297,-.093*s,-.015),(.179,.171,.199,-.126*s,-.011)],coal,16,2,(6,6),fibers)
    strand('Quadriceps tendon',[(.114,-.143,.136,.047),(.089,-.567,.208,.052),(.074,-.936,.205,.048),
        (.049,-1.274,.18,.062),(-.056,-1.944,.153,.041),(0,-2.346,.146,.069)],dermis,9)
    strand('Patellar ligament',[(-.244,-.423,.07,.029),(-.192,-.821,.153,.028),
        (-.134,-1.28,.177,.019),(-.055,-1.751,.189,.021),(-.047,-2.24,.151,.02)],dermis,6)
    strand('Biceps femoris',[(.027,-.17,-.261,.047),(.083,-.629,-.181,.065),(.126,-1.132,-.126,.04),
          (.099,-1.774,-.062,.032),(.093,-2.334,-.099,.02)],dermis)
    start('Shin'+k,(s*.385,2.76,0),'Thigh'+k)
    sweep('Tibia',[(-2.443,.076,.066,0,-.013),(-2.328,.109,.121,0,.013),(-2.141,.089,.098,s*.018,.028),
        (-1.817,.079,.112,s*.021,.021),(-1.48,.093,.132,s*.021,-.005),(-1.15,.122,.153,s*.031,-.017),
        (-.815,.171,.197,s*.047,-.041),(-.516,.185,.217,s*.048,-.047),(-.257,.152,.168,s*.029,.006),
        (-.048,.164,.174,0,.02),(.091,.157,.182,0,0),(.156,.068,.09,0,0)],coal,14,2,(6,7),fibers)
    node('Patella',(0,.017,.148),(.146,.183,.081),dermis,11,7,(5,3))
    strand('Tibial crest',[(0,-.031,.171,.041),(.025,-.421,.156,.033),(.051,-.766,.164,.031),
        (.039,-1.237,.123,.024),(.011,-1.944,.107,.019),(.014,-2.349,.115,.011)])
    strand('Achilles',[(.027,-.632,-.203,.053),(.033,-1.167,-.136,.056),(.016,-1.663,-.125,.03),
        (.006,-2.22,-.112,.044),(0,-2.406,-.144,.049)],dermis,8)
    start('Boot'+k,(s*.385,.42,0),'Shin'+k)
    # First profile is level with the floor at y = -.42. Bare walking pads.
    sweep('Heel',[(-.42,.155,.342,0,.123),(-.377,.19,.433,0,.166),(-.307,.188,.456,0,.191),
        (-.214,.159,.361,0,.112),(-.131,.133,.216,0,.071),(.024,.121,.146,0,.018),(.097,.089,.103,0,0)],
        coal,12,2,(6,4))
    for j in range(4):
        base=(j-1.42)*.089
        z=.836-j*.035
        strand('Toe',[(base*.4,-.203,.212,.047),(base,-.283,.461,.068),(base*1.25,-.284,.603,.062),
         (base*1.49,-.339,z-.086,.055),(base*1.56,-.366,z,.035)],dermis,7,2,(3,3) if j!=2 else None)
        strand('Toe claw',[(base*1.53,-.346,z-.036,.035),(base*1.63,-.349,z+.029,.023),
           (base*1.73,-.404,z+.092,.002)],keratin,6,2)


def remesh_form(bone,title,voxel,limit,material,cycles,exclude=()):
    """Fuse muscles and sculpt the larger folds into a common dermis. Leave
    cartilage, teeth and the optical surfaces separate. One closed surface per
    segment allows the same normals to be used on both game renderers.
    """
    import mathutils.noise as noise
    global joint
    joint=bone
    pts,faces=[],[]
    objects=[o for o in collection_now.objects if o['joint']==bone and
             o.data.materials[0].name.endswith('s') and o['surface'] not in exclude]
    for o in objects:
        i=len(pts)
        pts.extend(T.transposed()@pt.co for pt in o.data.vertices)
        faces.extend(tuple(i+j for j in p.vertices) for p in o.data.polygons)
    obj=form(title,pts,faces,material)
    for o in objects:bpy.data.objects.remove(o,do_unlink=True)
    bpy.context.view_layer.objects.active=obj
    obj.select_set(True)
    def mod(name,kind):
        options=bpy.types.Modifier.bl_rna.properties['type'].enum_items
        return obj.modifiers.new(name,next(e.identifier for e in options if e.identifier==kind))
    union=mod('Dermis','REMESH')
    union.mode=enumval(union,'mode','VOXEL')
    union.voxel_size=voxel
    union.use_smooth_shade=True
    relax=mod('Blend','SMOOTH')
    relax.factor=.82
    relax.iterations=cycles
    bpy.context.view_layer.update()
    deps=bpy.context.evaluated_depsgraph_get()
    baked=bpy.data.meshes.new_from_object(obj.evaluated_get(deps))
    obj.modifiers.clear()
    obj.data=baked
    count=sum(len(f.vertices)-2 for f in baked.polygons)
    assert count>100, bone
    if count>limit:
        lod=mod('Game','DECIMATE')
        lod.ratio=limit/count
        lod.use_collapse_triangulate=True
        bpy.context.view_layer.update()
        baked=bpy.data.meshes.new_from_object(obj.evaluated_get(deps))
        obj.modifiers.clear()
        obj.data=baked
    baked.materials.clear()
    baked.materials.append(mt(material))
    baked.update()
    normals=[v.normal.copy() for v in baked.vertices]
    for v,n in zip(baked.vertices,normals):
        p=v.co
        x,y,z=T.transposed()@p
        d=.53*noise.noise(p*13.7)+.28*noise.noise(p*32.1)+.17*noise.noise(p*58.2)
        lift=.021*d
        if bone=='Hood':
            # Small creases are concentrated in the temples, below the eyes
            # and in the tissue stretched from the corners of the mouth.
            u=abs(x)
            face=max(0,min(1,z*1.6))
            wrinkles=.009*sin(115*y+12*u+2.7*sin(x*12+y*9))
            lift+=wrinkles*gaussian(y-1.153,.171)*face
            lift+=.013*sin(105*(u+.19*y)+1.4*sin(y*20))*gaussian(y-.59,.137)*face
            lift+=.009*sin(127*(y-.52*u)+1.19*cos(11*x))*gaussian(y-.72,.172)*face
            lift-=.027*gaussian(y-1.119-.543*x-.024*sin(17*x),.014)*face
            lift-=.014*gaussian(y-1.053-.481*x-.024*sin(21*x),.008)*face
            lift+=.012*noise.noise(p*17.6)*gaussian(y-.84,.41)
            # One recognisable seam running from the temple past the left
            # orbit. Slightly offset ridges catch grazing light in the hall.
            seam=x+.264+.106*sin(6.7*y+.47)+.031*sin(18.9*y)+.011*sin(43*y)
            dimple=gaussian(seam,.018)-.54*gaussian(seam+.027,.02)-.42*gaussian(seam-.034,.023)
            lift-=.037*dimple*gaussian(y-1.11,.284)*face
            lift-=.013*gaussian(seam-.083,.012)*gaussian(y-1.26,.14)*face
            # Thin, compressed wrinkles under the right orbit and across the bridge.
            lift+=.011*sin(y*173+24*x+1.6*cos(29*x))*gaussian(y-.758-.12*x,.07)*gaussian(x-.211,.138)*face
        if bone=='Spine':
            lift+=.027*noise.noise(p*4.4)
        v.co+=n*lift
    baked.update()
    baked.polygons.foreach_set('use_smooth',[True]*len(baked.polygons))
    obj.select_set(False)

def build_visitor(high):
    global detail
    detail=high
    torso()
    maw()
    for side in (-1,1):limbs(side)
    if high:
        remesh_form('Hood','Withered face',.011,12800,dermis,6,('Socket','Naris','Pharynx','Auditory pit'))
        remesh_form('Jaw','Lower mandible',.011,2650,coal,6)
        remesh_form('Spine','Rib cage',.024,7200,coal,6)
        remesh_form('Nape','Stretched throat',.016,1820,coal,4)
        for side in (-1,1):
            for name,budget in [('Arm',1680),('Wrist',1640),('Thigh',1630),('Shin',1510)]:
                remesh_form(name+str(side),name+' sinews',.019,budget,coal,5)
