import sys,math,json
A=json.loads(sys.argv[sys.argv.index('--')+1])
import bpy,numpy as np
from mathutils import Vector,Matrix
bpy.ops.wm.open_mainfile(filepath=A['blend']); sc=bpy.context.scene
for o in list(sc.objects):
    if o.type=='CAMERA' or o.type=='LIGHT' and o.data.type!='POINT': bpy.data.objects.remove(o)
for o in sc.objects:
    if o.name in A.get('hide',[]): o.hide_render=True
    if o.type=='MESH' and 'only' in A and o.name not in A['only']: o.hide_render=True
for m,e in A.get('emit',{}).items(): # how strongly a material glows, for files that come from a .glb
    for n in bpy.data.materials[m].node_tree.nodes:
        if n.type=='BSDF_PRINCIPLED': n.inputs['Emission Strength'].default_value=e
def group(n): return 'Head' if n in('Head','Horns','Antlers') else 'Fur' if 'Fur' in n or 'Hair' in n or n in('Mane','Scalp','Trunk') else 'Skin'
if 'tint' in A: # what Looks.wear does in the game: the finished SurfaceAppearance.Color of each part, never above 1. gain: lighter where Blender's lamps show a dark coat darker than the game does
    done={}
    for o in sc.objects:
        if o.type!='MESH': continue
        f=[min(1,v)**2.2*A.get('gain',{}).get(group(o.name),1) for v in A['tint'][group(o.name)]]
        for sl in o.material_slots:
            m=sl.material
            if not m: continue
            key=(m.name,group(o.name)) if (m.name,group(o.name)) in done or m.name not in [x.name for x in done.values()] else None
            if key is None: continue
            if key not in done:
                q=m.copy(); done[key]=q; nt=q.node_tree
                for n in [n for n in nt.nodes if n.type=='BSDF_PRINCIPLED']:
                    i=n.inputs['Base Color']; mx=nt.nodes.new('ShaderNodeVectorMath'); mx.operation='MULTIPLY'; mx.inputs[1].default_value=f
                    if i.is_linked: nt.links.new(i.links[0].from_socket,mx.inputs[0])
                    else: mx.inputs[0].default_value=i.default_value[:3]
                    nt.links.new(mx.outputs[0],i)
            sl.link='OBJECT'; sl.material=done[key]
P=[o for o in sc.objects if o.type=='MESH' and not o.hide_render]
c=np.array([o.matrix_world@Vector(v) for o in P for v in o.bound_box]); lo,hi=c.min(0),c.max(0); print('SIZE',lo.round(2),hi.round(2),[o.name for o in P][:30])
from mathutils import Euler
if 'dup' in A:
    src=P[0]; me=bpy.data.meshes.new_from_object(src.evaluated_get(bpy.context.evaluated_depsgraph_get()))
    for at,rot in A['dup']:
        q=bpy.data.objects.new('d',me); sc.collection.objects.link(q); q.matrix_world=Matrix.Translation(at)@Euler([math.radians(v) for v in rot]).to_matrix().to_4x4()
sc.render.engine='CYCLES'; sc.cycles.samples=A.get('samples',48); sc.cycles.use_denoising=True; sc.cycles.transparent_max_bounces=12; sc.cycles.max_bounces=4; sc.view_settings.view_transform='Standard'
w=sc.world=bpy.data.worlds.new('w'); w.use_nodes=True; bg=next(n for n in w.node_tree.nodes if n.type=='BACKGROUND'); bg.inputs[0].default_value=(*A.get('fill',(.030,.034,.045)),1)
cam=bpy.data.objects.new('Cam',bpy.data.cameras.new('Cam')); sc.collection.objects.link(cam); sc.camera=cam; cam.data.angle=math.radians(A.get('fov',32))
def look(o,at,to): o.location=at; o.rotation_euler=(Vector(to)-Vector(at)).to_track_quat('-Z','Y').to_euler()
to=Vector(A['at']) if 'at' in A else Vector((lo+hi)/2); h=A.get('h') or float((hi-lo)[2])*1.15
far=h/2/math.tan(cam.data.angle/2); R=Matrix.Rotation(math.radians(A.get('yaw',0)),3,'Z'); e=math.radians(A.get('up',2))
look(cam,to+R@Vector((0,-far*math.cos(e),far*math.sin(e))),to)
if A.get('roll'): cam.rotation_euler=(cam.rotation_euler.to_matrix()@Matrix.Rotation(math.radians(A['roll']),3,'Z')).to_euler()
def L(at,en,col,size):
    l=bpy.data.lights.new('l','AREA'); l.energy=en*h*h*A.get('light',1); l.color=col; l.size=size*h; o=bpy.data.objects.new('l',l); sc.collection.objects.link(o); look(o,to+R@(Vector(at)*h),to)
k=A.get('key',1); r=A.get('rim',1)
L((-1.0,-1.5,1.1),46*k,(1,.80,.60),.7); L((1.25,1.0,.9),120*r,A.get('rimcol',(.45,.62,1)),.6); L((-1.2,1.1,.5),60*r,A.get('rimcol',(.45,.62,1)),.5)
sc.render.resolution_x=sc.render.resolution_y=A.get('px',640); sc.render.resolution_percentage=100; sc.render.film_transparent=True; sc.render.image_settings.file_format='PNG'; sc.render.image_settings.color_mode='RGBA'
sc.render.filepath=A['out']; bpy.ops.render.render(write_still=True)
