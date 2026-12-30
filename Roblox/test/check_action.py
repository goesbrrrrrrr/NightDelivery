"""Check the evaluated Blender action against all exported Studio poses.

Load Cast.blend and execute via Blender MCP with __file__ set to this file.
The test does not write files, install anything or change the current frame.
"""
import bpy
from pathlib import Path
import json
from math import *
from mathutils import Vector as V, Matrix as M
sc=bpy.context.scene
assert sc.name=="ND | Casting" and not sc.get("ND_reel")
root=Path(__file__).resolve().parents[1]/'art'
T=M.Rotation(pi/2,3,'X')
actor=sc.objects["Visitor"]
poses=json.loads((root/"Poses.json").read_bytes())['Visitor']
bind=json.loads((root/"Sculpt.json").read_bytes())
err=ang=0
n=0
assert len(actor.pose.bones)==27
assert len(poses)==sc.frame_end==518
frame0=sc.frame_current
try:
    for frame,pose in poses:
        sc.frame_set(frame)
        for k,data in pose.items():
            bone=actor.pose.bones[k]
            deformed=bone.matrix@actor.data.bones[k].matrix_local.inverted()
            x,y,z,rx,ry,rz=[a/1e4 for a in data]
            R=T@M.Rotation(ry,3,'Y')@M.Rotation(rx,3,'X')@M.Rotation(rz,3,'Z')@T.transposed()
            err=max(err,(deformed@(T@V(bind[k][0]))-T@V((x,y,z))).length)
            ang=max(ang,max((r-s).length for r,s in zip(deformed.to_3x3(),R)))
            n+=1
    print("Bone frames", n, "maximum pivot error",err,"rotation error",ang)
    assert n==27*518 and err<.00003 and ang<.00003
    mesh_objects=[o for o in bpy.data.collections['Visitor'].objects if o.type=='MESH']
    assert all(o.data.attributes.get("RestSurface") for o in mesh_objects)
    skin=next(o for o in mesh_objects if o.get('surface')=='Withered face')
    def sample(f):
        sc.frame_set(f)
        ev=skin.evaluated_get(bpy.context.evaluated_depsgraph_get())
        return [(v.co.copy(),p.vector.copy()) for v,p in zip(ev.data.vertices,ev.data.attributes['RestSurface'].data)]
    ca,cb=sample(51),sample(359)
    drift=max((a[1]-b[1]).length for a,b in zip(ca,cb))
    motion=max((a[0]-b[0]).length for a,b in zip(ca,cb))
    print("Surface vertices",len(ca),"texture drift",drift,"displacement",motion)
    assert drift<.00001 and motion>1
finally:
    sc.frame_set(frame0)
