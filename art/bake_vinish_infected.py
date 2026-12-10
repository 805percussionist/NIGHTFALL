"""Blender 4.3 background: bake four supplied Vinish.dev GLBs into transparent poses."""
import math
from pathlib import Path
import sys
import bpy
from mathutils import Vector
SRC = Path(sys.argv[sys.argv.index("--")+1])
OUT = Path(sys.argv[sys.argv.index("--")+2])
MODELS = ("zombie-woman", "zombie-runner", "blind-stalker", "antler-wraith")
OUT.mkdir(parents=True,exist_ok=True)
for row,name in enumerate(MODELS):
    bpy.ops.wm.read_factory_settings(use_empty=True)
    bpy.ops.import_scene.gltf(filepath=str(SRC/(name+".glb")))
    scene = bpy.context.scene
    rig = next(o for o in bpy.data.objects if o.type=="ARMATURE" and o.animation_data)
    data = rig.animation_data
    clips = {track.name:track.strips[0].action for track in data.nla_tracks if track.strips}
    data.use_nla = False
    meshes = [o for o in bpy.data.objects if o.type == "MESH" and o.active_material]
    for o in bpy.data.objects:
        if o.type == "MESH" and o not in meshes:
            o.hide_render = True
    for o in meshes:
        for mat in o.data.materials:
            if mat is None or not mat.use_nodes: continue
            for node in mat.node_tree.nodes:
                if node.type == 'BSDF_PRINCIPLED':
                    links = node.inputs['Base Color'].links
                    if links and links[0].from_node.type == 'TEX_IMAGE':
                        mat.node_tree.nodes.active = links[0].from_node

    bpy.ops.object.camera_add(location=(-5.8,-5.1,6.4))
    camera = bpy.context.object
    camera.rotation_euler = (Vector((0,0,0.88))-camera.location).to_track_quat('-Z','Y').to_euler()
    camera.data.type = 'ORTHO'
    camera.data.ortho_scale = 3.2
    scene.camera = camera
    scene.render.engine = 'CYCLES'
    scene.cycles.device = 'CPU'
    scene.cycles.samples = 8
    scene.cycles.use_denoising = False
    scene.cycles.max_bounces = 2
    world = bpy.data.worlds.new('Baked ambient')
    world.use_nodes = True
    world.node_tree.nodes.get('Background').inputs['Color'].default_value = (0.42,0.49,0.63,1)
    world.node_tree.nodes.get('Background').inputs['Strength'].default_value = 0.32
    scene.world = world
    for position,color,energy,span in [
        ((-4,-5,6),(1.0,0.80,0.64),800,5.0),
        ((5,4,6),(0.59,0.73,1.0),1100,6.0),
        ((0,1,5),(0.75,0.80,1.0),130,3.0)
    ]:
        bpy.ops.object.light_add(type='AREA', location=position)
        lamp = bpy.context.object
        lamp.rotation_euler = (Vector((0,0,0.80))-lamp.location).to_track_quat('-Z','Y').to_euler()
        lamp.data.energy = energy
        lamp.data.color = color
        lamp.data.shape = 'DISK'
        lamp.data.size = span
    scene.render.resolution_x = 144
    scene.render.resolution_y = 144
    scene.render.resolution_percentage = 100
    scene.render.film_transparent = True
    scene.render.image_settings.file_format = 'PNG'
    scene.render.image_settings.color_mode = 'RGBA'
    scene.view_settings.view_transform = 'Standard'
    clip = "Run" if name=="zombie-runner" else "Walk"
    death = "Death" if "Death" in clips else "Die"
    samples = [("Idle",0.07)] + [(clip,i/6.0) for i in range(6)] + [
        ("Attack",0.22),("Attack",0.49),("Attack",0.72),
        (death,0.20),(death,0.52),(death,0.93)
    ]
    for col,(key,u) in enumerate(samples):
        data.action = clips[key]
        low,high = data.action.frame_range
        frame = low+(high-low)*u
        scene.frame_set(math.floor(frame),subframe=frame%1.0)
        scene.render.filepath = str(OUT/f"{row}-{col}.png")
        bpy.ops.render.render(write_still=True)
