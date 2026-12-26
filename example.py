# Saves spin.blend: a small animated scene to try render.ps1 on.
#   blender -b -P example.py
import bpy, os, math
from mathutils import Vector
bpy.ops.wm.read_factory_settings(use_empty=True); sc = bpy.context.scene; sc.frame_start, sc.frame_end = 1, 24
m = bpy.data.materials.new('Pink'); m.use_nodes = True; q = next(k for k in m.node_tree.nodes if k.type == 'BSDF_PRINCIPLED').inputs; q['Base Color'].default_value = (.85, .08, .20, 1); q['Roughness'].default_value = .35
bpy.ops.mesh.primitive_torus_add(major_radius=1, minor_radius=.34, major_segments=64, minor_segments=24); o = bpy.context.object; o.data.materials.append(m)
o.rotation_euler = (.6, 0, 0); o.keyframe_insert('rotation_euler', frame=1); o.rotation_euler = (.6, math.pi, 0); o.keyframe_insert('rotation_euler', frame=25)
def aim(o, loc): o.location = loc; o.rotation_euler = (-Vector(loc)).to_track_quat('-Z', 'Y').to_euler(); sc.collection.objects.link(o)
d = bpy.data.lights.new('Key', 'AREA'); d.energy = 500; d.size = 2; aim(bpy.data.objects.new('Key', d), (3, -4, 4))
sc.camera = bpy.data.objects.new('Cam', bpy.data.cameras.new('Cam')); aim(sc.camera, (0, -6, 2))
sc.render.engine = 'BLENDER_EEVEE'; sc.eevee.taa_render_samples = 16; sc.render.resolution_x = sc.render.resolution_y = 540
bpy.ops.wm.save_as_mainfile(filepath=os.path.join(os.path.dirname(os.path.abspath(__file__)), 'spin.blend')); print('SAVED')