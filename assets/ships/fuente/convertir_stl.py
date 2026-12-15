# Convierte el STL de la Mula en assets/ships/nave_transporte.glb (materiales, orientación, 10 m).
# Uso: blender -b --factory-startup -P convertir_stl.py -- <nave.stl> <salida.glb> <carpeta para el .blend>
import bpy, sys, math, bmesh
from mathutils import Vector
args = sys.argv[sys.argv.index("--")+1:]
path, out_glb, out_dir = args
LENGTH = 10.0
bpy.ops.wm.read_factory_settings(use_empty=True)
bpy.ops.wm.stl_import(filepath=path)
o = bpy.context.selected_objects[0]
o.name = "NaveTransporte"; o.data.name = "NaveTransporte"
bpy.context.view_layer.objects.active = o
# materials
def mat(name, col, metal, rough, emit=None, strength=0.0):
    m = bpy.data.materials.new(name); m.use_nodes = True
    b = next(n for n in m.node_tree.nodes if n.type == "BSDF_PRINCIPLED")
    b.inputs["Base Color"].default_value = (*col, 1)
    b.inputs["Metallic"].default_value = metal
    b.inputs["Roughness"].default_value = rough
    if emit:
        b.inputs["Emission Color"].default_value = (*emit, 1)
        b.inputs["Emission Strength"].default_value = strength
    m.diffuse_color = (*col, 1)
    o.data.materials.append(m)
# linear-ish colours matching player.tscn
mat("Casco", (0.58, 0.6, 0.68), 0.7, 0.35)
mat("Oscuro", (0.03, 0.035, 0.05), 0.8, 0.45)
mat("Acento", (1.0, 0.2, 0.01), 0.3, 0.4, (1.0, 0.12, 0.004), 0.6)
mat("Brillo", (0.13, 0.8, 1.0), 0.0, 0.3, (0.13, 0.8, 1.0), 6.0)
me = o.data
counts=[0,0,0,0]
for p in me.polygons:
    n = p.normal; c = p.center
    idx = 0
    if n.z < -0.35: idx = 1
    if n.y > 0.8 and c.y > 60: idx = 1
    pod_rear = c.y > 95 and abs(c.x) > 25
    pod_mid = -40 < c.y < 45 and abs(c.x) > 48
    if (pod_rear or pod_mid) and abs(n.x) > 0.85 and n.z > -0.2 and abs(c.x) > 55: idx = 2
    if n.y > 0.8 and ((c.y > 120 and abs(c.x) > 25) or (pod_mid and c.y > 20)): idx = 3
    p.material_index = idx; counts[idx]+=1
print("COUNTS", counts)
# orient: nose from -Y to +Y (glTF/Godot forward = -Z)
o.rotation_euler = (0, 0, math.pi)
bpy.ops.object.transform_apply(rotation=True)
bpy.ops.object.origin_set(type='ORIGIN_GEOMETRY', center='BOUNDS'); o.location = (0,0,0)
s = LENGTH / o.dimensions.y
o.scale = (s, s, s); bpy.ops.object.transform_apply(scale=True)
# lighten


bpy.ops.object.shade_smooth_by_angle(angle=math.radians(35))
print("FACES", len(o.data.polygons), "DIMS", tuple(round(v,2) for v in o.dimensions))
bpy.ops.export_scene.gltf(filepath=out_glb, export_format='GLB', use_selection=False, export_apply=True)
bpy.ops.wm.save_as_mainfile(filepath=out_dir + "/nave_transporte.blend")
