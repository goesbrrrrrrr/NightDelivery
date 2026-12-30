"""Audit the rig and the packed vertex contacts of the viewer, Studio and Blender.
Reads only local build inputs. Requires Python 3.10+ and the standard library.
"""
import base64
import hashlib
import json
import math
import struct
import sys
from pathlib import Path

root=Path(__file__).resolve().parents[1]
sys.path.insert(0,str(root))
from art.anatomy import modules,packed


def decode():
    raw=base64.b64decode(packed(),validate=True)
    offset=0
    def read(fmt):
        nonlocal offset
        value=struct.unpack_from("<"+fmt,raw,offset)
        offset+=struct.calcsize("<"+fmt)
        return value
    assert read("3sB")== (b"ND4",27)
    vertices={}
    count=0
    for _ in range(27):
        name=read(str(read("B")[0])+"s")[0].decode()
        assert name not in vertices
        vs=vertices[name]=[]
        for _ in range(read("H")[0]):
            r,g,b,layer,n,f=read("BBBBHH")
            assert 0<=layer<=3 and n>0 and f>0
            vs.extend(tuple(x/8000 for x in read("hhhB")[:3]) for _ in range(n))
            for _ in range(f):
                indices=read("HHH")
                assert max(indices)<n and len(set(indices))==3
            count+=f
    assert count==58746 and offset==len(raw)
    assert all(len(s)<200000 for s in modules().values())
    print(len(vertices),"meshes,",count,"triangles. Packed SHA256",hashlib.sha256(raw).hexdigest())
    return vertices


def contact(vertices, sole_lift=0):
    clips=json.loads((root/"art/VisitorClips.json").read_bytes())
    poses=json.loads((root/"art/Poses.json").read_bytes())["Visitor"]
    assert set(clips["joints"])==set(vertices)
    assert len(clips["clips"])==11 and clips["fps"]==30
    frame=0
    worst=0
    for take in clips["clips"]:
        foot=tip=math.inf
        for row in take["keys"]:
            f,joints=poses[frame]
            frame+=1
            assert f==frame and row==[v for k in clips["joints"] for v in joints[k]]
            t={k:[a*.0001 for a in joint] for k,joint in joints.items()}
            for s in ["1","-1"]:
                for bone,end,length in (("Arm","Wrist",2.55),("Wrist","Claw",3.04)):
                    worst=max(worst,abs(math.dist(t[bone+s][:3],t[end+s][:3])-length))
                for bone,base,dz in zip(("Index","Hook","Ring","Little"),(-.151,-.049,.066,.175),(.021,-.042,.016,.083)):
                    length=math.hypot(base*1.33,.928,.058+dz)
                    worst=max(worst,abs(math.dist(t["Claw"+s][:3],t[bone+s][:3])-length))
                for bone in ("Index","Hook","Ring","Little","Boot","Claw"):
                    key=bone+s
                    x,y,z,rx,ry,rz=t[key]
                    # Row Y of Ry @ Rx @ Rz, the same basis as the game.
                    a,b,c=math.cos(rx)*math.sin(rz),math.cos(rx)*math.cos(rz),-math.sin(rx)
                    low=y+min(a*dx+b*dy+c*dz for dx,dy,dz in vertices[key])
                    if bone=="Boot": foot=min(foot,low+sole_lift)
                    else: tip=min(tip,low)
        print(f"{take['id']:8} {len(take['keys']):3} poses. Lowest toe {foot:.5f}, hand {tip:.5f}")
        assert foot>=-.0003 and tip>=-.0003,take["id"]
    print(f"{frame} poses, maximum change of segment length {worst:.6f} studs")
    assert frame==518==len(poses) and worst<.0004


if __name__=="__main__":
    contact(decode())
    if "--parts" in sys.argv:
        from check_cast import cmp_geometry
        parts=cmp_geometry()["Visitor"]
        vertices={k:[p for _,points in items for p in points] for k,items in parts.items()}
        sole_lift=.0055
        for key in ("Boot-1","Boot1"):
            assert abs(min(p[1] for p in vertices[key])+.42+sole_lift)<.0001
        print("Fallback geometry with the ankle offset used by Motion.foot")
        contact(vertices,sole_lift)
