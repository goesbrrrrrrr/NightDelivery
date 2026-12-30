"""Audit the baked Roblox parts against the Blender export, with no Roblox login.
Run with system Python, e.g. python test/check_cast.py. With --extract PATH
also save the reconstructed part vertices in local joint coordinates.
"""
import json, sys, math
from pathlib import Path
from xml.etree import ElementTree as ET
from collections import defaultdict
base=Path(__file__).resolve().parents[1]
def name(it): return it.findtext("Properties/string[@name='Name']")
def numbers(prop): return [float(el.text) for el in prop]
def sub(a,b):return [x-y for x,y in zip(a,b)]
def dot(u,v):return sum(x*y for x,y in zip(u,v))
def area(a,b,c):
    u,v=sub(a,b),sub(c,b)
    return math.sqrt(max(0,dot(u,u)*dot(v,v)-dot(u,v)**2))*.5
def cmp_geometry():
    doc=ET.parse(base/'NightDelivery.rbxlx')
    src=json.loads((base/'art/Cast.json').read_text())
    assert len(src)==2
    poses=json.loads((base/'art/Poses.json').read_text())
    world=next(i for i in doc.iter('Item') if name(i)=='Seversk')
    actors={}
    for actor,rig in src.items():
        obj=next(i for i in world.findall('Item') if name(i)==actor)
        bones={name(i):i for i in obj.findall("Item")}
        assert len(bones)==(27 if actor=="Visitor" else 14) and set(bones)==set(rig)
        assert all(set(samples)==set(rig) for _,samples in poses[actor])
        output={}
        count=0
        for bone,(pivot,geometry) in rig.items():
            limb=bones[bone]
            bind=numbers(limb.find("Properties/OptionalCoordinateFrame[@name='WorldPivotData']/CFrame"))[:3]
            assert math.dist(bind,sub(pivot,[0,95,0]))<.00002
            expected=defaultdict(float);actual=defaultdict(float)
            boxes=[];surfaces=[]
            for n,col,points,faces,*axes in geometry:
                if axes: boxes.append((n,col[:6],points,faces))
                else:
                    for idx in faces:expected[n,col[:6]]+=area(*[points[i-1] for i in idx])
            for o in limb.findall('Item'):
                assert o.get('class')=='Part'
                assert o.findtext("Properties/bool[@name='Anchored']")=="true"
                for prop in ['CanCollide','CanTouch','CanQuery']:
                    assert o.findtext(f"Properties/bool[@name='{prop}']")=="false"
                n=name(o)
                size=numbers(o.find("Properties/Vector3[@name='size']"))
                vals=numbers(o.find("Properties/CoordinateFrame[@name='CFrame']"))
                offset=sub(vals[:3],bind)
                axes=[vals[j:j+3] for j in (3,6,9)]
                assert all(abs(dot(a,a)-1)<.00001 for a in axes)
                col='%06X'%(int(o.findtext("Properties/Color3uint8[@name='Color3uint8']"))&0xffffff)
                shape=int(o.findtext("Properties/token[@name='shape']"))
                assert shape in (1,3)
                if shape==3:
                    actual[n,col]+=size[1]*size[2]*.5
                    signs=[(x,y,z) for x in (-1,1) for y,z in [(-1,-1),(-1,1),(1,1)]]
                else:
                    ix=next(i for i,q in enumerate(boxes) if q[0]==n and q[1]==col and math.dist(q[2],offset)<.0001 and math.dist(q[3],size)<.0001)
                    boxes.pop(ix)
                    signs=[(x,y,z) for z in (-1,1) for x,y in [(-1,-1),(1,-1),(1,1),(-1,1)]]
                vertices=[]
                for sign in signs:
                    p=[x*y*.5 for x,y in zip(size,sign)]
                    vertices.append([round(f+dot(row,p),5) for f,row in zip(offset,axes)])
                surfaces.append([col,vertices])
                count+=1
            assert not boxes
            assert actual.keys()==expected.keys()
            for k,value in expected.items():assert abs(actual[k]-value)<.00025,(bone,k,value,actual[k])
            output[bone]=surfaces
        actors[actor]=output
        print(actor,len(bones),"joints,",count,"parts;",len(poses[actor]),"animation samples verified")
    return actors
if __name__=="__main__":
    actors=cmp_geometry()
    if len(sys.argv)>2 and sys.argv[1]=='--extract':
        Path(sys.argv[2]).write_text(json.dumps(actors,separators=(',',':')))
