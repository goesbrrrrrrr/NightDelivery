"""Blender MCP regression for claw contact with the body in the game clips.

Read-only. Uses the quantized vertices of the Studio mesh, in Y-up actor
space. Each transformed AABB rejects separated groups before exact
triangle overlap. Set ND_KEYS to a different local capture to diagnose it.
"""
import json
from itertools import product
from pathlib import Path
from mathutils import Vector, Matrix
from mathutils.bvhtree import BVHTree

art=Path(__file__).resolve().parents[1]/"art"
data=json.loads(Path(globals().get("ND_KEYS",art/"VisitorClips.json")).read_bytes())
rig=json.loads((art/"Sculpt.json").read_bytes())
assert set(data["joints"])==set(rig)
points={}
bounds={}
triangles={}
for joint,(_,groups) in rig.items():
    vertices=points[joint]=[]
    faces=triangles[joint]=[]
    for _,_,vs,fs,_ in groups:
        base=len(vertices)-1
        vertices.extend(Vector(tuple(round(x*8000)/8000 for x in v)) for v in vs)
        faces.extend(tuple(base+i for i in f) for f in fs)
    bounds[joint]=[Vector(p) for p in product(*[(min(xs),max(xs)) for xs in zip(*vertices)])]


def transform(t):
    x,y,z,rx,ry,rz=[v*.0001 for v in t]
    return (Matrix.Translation((x,y,z)) @ Matrix.Rotation(ry,4,"Y") @
            Matrix.Rotation(rx,4,"X") @ Matrix.Rotation(rz,4,"Z"))


def hand(s):
    return [k+s for k in ("Claw","Index","Hook","Ring","Little")]


body=["Hood","Jaw","Gaze","Lid1","Lid-1","Nape","Spine"]
for s in ("-1","1"):
    body.extend(k+s for k in ("Thigh","Shin","Boot"))
pairs=list(product(hand("1")+hand("-1"),body))
pairs.extend(product(hand("1"),hand("-1")))
for s,other in (("1","-1"),("-1","1")):
    pairs.extend(product(hand(s),["Wrist"+other,"Arm"+other]))
    pairs.extend(product(["Wrist"+s],body))
pairs.append(("Wrist-1","Wrist1"))


def check(row):
    boxes={}
    trees={}
    frames={}
    def tree(k):
        if k not in trees:
            v=[frames[k]@p for p in points[k]]
            trees[k]=BVHTree.FromPolygons(v,triangles[k],all_triangles=True)
        return trees[k]
    for i,k in enumerate(data["joints"]):
        matrix=frames[k]=transform(row[i*6:i*6+6])
        boxes[k]=[(min(a),max(a)) for a in zip(*(matrix@p for p in bounds[k]))]
    for a,b in pairs:
        if any(v<w or z<u for (u,v),(w,z) in zip(boxes[a],boxes[b])):
            continue
        overlap=tree(a).overlap(tree(b))
        if overlap:
            yield a,b,len(overlap)


number=0
fail=0
examples=[]
for clip in data["clips"]:
    hits={}
    for i,row in enumerate(clip["keys"],1):
        number+=1
        for a,b,count in check(row):
            hits.setdefault((a,b),[]).append((i,count))
    for (a,b),samples in hits.items():
        worst=max(samples,key=lambda item:item[1])
        fail+=len(samples)
        examples.append((worst[1],clip["id"],a,b,len(samples),worst[0]))
print("Tested",number,"poses,",len(pairs)*number,"pairs. Clipping:",fail)
for result in sorted(examples,reverse=True)[:29]:
    print("%d pairs of triangles, %s %s/%s in %d poses, peak at %d"%result)
assert fail==0,"Resolve self-intersections before export"
