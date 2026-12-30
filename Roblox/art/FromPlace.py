"""Blender MCP workshop. Check the actual wedge parts extracted from the place.
Run test/check_cast.py --extract Parts.json first and pass the folder as ND_ROOT.
"""
from pathlib import Path
import bpy, json, math, bmesh
from mathutils import Vector,Matrix
root=Path(ND_ROOT)
data=json.loads((root/'Parts.json').read_text())
sc=bpy.context.scene
assert sc.name=="ND | Casting" and sc.frame_end>=518
objs=[]
rot=Matrix.Rotation(math.pi/2,3,"X")
boxfaces=[[0,3,2,1],[4,5,6,7],[0,1,5,4],[1,2,6,5],[2,3,7,6],[3,0,4,7]]
wedgefaces=[[0,1,2],[5,4,3],[0,3,4,1],[1,4,5,2],[2,5,3,0]]
sc.frame_set(21)
hidden={}
materials={m.name[:6]:m for m in bpy.data.materials}
try:
    for actor,bones in data.items():
        rig=sc.objects[actor]
        co=bpy.data.collections[actor]
        hidden[co]=co.hide_render
        co.hide_render=True
        vs=[];faces=[];slots=[];palette=[]
        for joint,parts in bones.items():
            world=rig.matrix_world @ rig.pose.bones[joint].matrix @ rig.data.bones[joint].matrix_local.inverted()
            origin=rig.data.bones[joint].head_local
            for col,points in parts:
                n=len(vs)
                if col not in palette:palette.append(col)
                vs.extend([world@(rot@Vector(v)+origin) for v in points])
                for f in (boxfaces if len(points)==8 else wedgefaces):
                    faces.append([index+n for index in f])
                    slots.append(palette.index(col))
        mesh=bpy.data.meshes.new("Place")
        mesh.from_pydata(vs,[],faces)
        for col in palette:mesh.materials.append(materials[col])
        for f,idx in zip(mesh.polygons,slots):f.material_index=idx
        bm=bmesh.new()
        bm.from_mesh(mesh)
        bmesh.ops.recalc_face_normals(bm,faces=list(bm.faces))
        bm.to_mesh(mesh)
        bm.free()
        obj=bpy.data.objects.new(actor+"Fallback",mesh)
        sc.collection.objects.link(obj)
        objs.append(obj)
    sc.camera=sc.objects['Lineup']
    sc.render.resolution_percentage=73
    sc.cycles.samples=6
    sc.render.image_settings.file_format='PNG'
    sc.render.filepath=str(root/"FromPlace.png")
    bpy.ops.render.render(write_still=True)
    print("Baked parts rendered")
finally:
    for c,flag in hidden.items():c.hide_render=flag
    for o in objs:
        mesh=o.data
        bpy.data.objects.remove(o,do_unlink=True)
        bpy.data.meshes.remove(mesh)
    sc.render.resolution_percentage=65
    sc.render.filepath="//Frames/"
