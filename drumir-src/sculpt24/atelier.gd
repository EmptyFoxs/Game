extends "res://actors/insignia.gd"
## Modelling tools in the rig's rest frames, scaled in millimetres. Keep one
## surface and the original bind table, even on a dismounted mage or a scout.
const SKIN:=0
const HAIR:=1
const METAL24:=2
const SUEDE:=3
const WEAVE:=4
const EYE:=5
const DYE:=6
const STEEL24:=7
const BRASS:=Color("d6a154")
const IRON:=Color("45526a")
const SHADOW:=Color("211b22")
const BELT:=Color("683822")
const TRIM24:=Color("f4cd82")
var fine:=false
var seed24:=0
var scale24:=Vector3.ONE
var offset24:=Vector3.ZERO

func _v(p:Vector3,n:Vector3,col:Color,slot:int,uv:Vector2):
	pos.append(bind*((p*scale24+offset24)*.001))
	normal.append((bind.basis*(n/scale24)).normalized())
	colors.append(col.srgb_to_linear())
	finish.append(uv)
	bones.append_array(PackedInt32Array([joint,0,0,0]))
	weights.append_array(PackedFloat32Array([1.,0.,0.,0.]))
	aux.append(Vector2(slot,seed24))

var aux:=PackedVector2Array()
func final_mesh()->ArrayMesh:
	var a:=[]
	a.resize(Mesh.ARRAY_MAX)
	a[Mesh.ARRAY_VERTEX]=pos
	a[Mesh.ARRAY_NORMAL]=normal
	a[Mesh.ARRAY_COLOR]=colors
	a[Mesh.ARRAY_TEX_UV]=finish
	a[Mesh.ARRAY_TEX_UV2]=aux
	a[Mesh.ARRAY_INDEX]=index
	a[Mesh.ARRAY_BONES]=bones
	a[Mesh.ARRAY_WEIGHTS]=weights
	var mesh:=ArrayMesh.new()
	mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,a)
	mesh.surface_set_name(0,"Silhouette")
	return mesh

func stitch(width:int,reversed:=true):
	var a:=pos.size()-2*width
	for i in width-1:
		var l:=a+i
		var r:=l+width
		if reversed:index.append_array(PackedInt32Array([l,r,l+1,r,r+1,l+1]))
		else:index.append_array(PackedInt32Array([l,l+1,r,r,l+1,r+1]))

# Smooth sections with a varying centre and elliptical cross-section, along Y.
# Row values are (height, half width, half depth, depth offset).
func lathe(o:Vector3,rows:Array,color:Color,slot:int,steps:=16,facial:=false):
	var n:=steps if fine else maxi(6,int(steps*.66))
	for k in rows.size():
		var row:Vector4=rows[k]
		var d:Vector4=rows[mini(k+1,rows.size()-1)]-rows[maxi(0,k-1)]
		for j in n+1:
			var a:=TAU*j/n
			var c:=cos(a)
			var s:=sin(a)
			var p:=Vector3(s*row.y,row.x,c*row.z+row.w)
			var shade:=color
			var normal24:=Vector3(c*row.y,0.,-s*row.z).cross(Vector3(d.y*s,d.x,d.z*c+d.w)).normalized()
			if facial:
				var side:=absf(p.x)
				var socket:=(1.-smoothstep(5.,34.,absf(side-41.)))*(1.-smoothstep(5.,31.,absf(p.y-117.)))*smoothstep(.33,.72,c)
				var cheek:=(1.-smoothstep(10.,57.,absf(side-60.)))*(1.-smoothstep(5.,46.,absf(p.y-82.)))*smoothstep(.22,.8,c)
				p.z+=cheek*4.-socket*8.
				shade=shade.lerp(Color("bf5950"),.23*cheek).darkened(.32*socket)
			_v(p+o,normal24,shade.darkened(.13*maxf(0.,-normal24.y)),slot,Vector2(float(j)/n,float(k)/(rows.size()-1)))
		if k:stitch(n+1)

func oval(p:Vector3,r:Vector3,color:Color,slot:int,steps:=12,angle:=0.):
	var n:=steps if fine else maxi(6,int(steps*.68))
	var rows:=maxi(4,n/2)
	var b:=Basis(Z,angle)
	for k in rows+1:
		var t:=k*PI/rows-PI*.5
		for j in n+1:
			var a:=TAU*j/n
			var q:=Vector3(sin(a)*cos(t),sin(t),cos(a)*cos(t))
			_v(p+b*(r*q),b*(q/r).normalized(),color.darkened(.14*maxf(0.,-q.y)),slot,Vector2(float(j)/n,float(k)/rows))
		if k:stitch(n+1)

# Sweep a quadratic curve with a transported frame. Last row tapers under
# its neighbour. Used for fingers, locks, twisted edging and rolled hems.
func tube(p:Vector3,q:Vector3,r:Vector3,x:float,y:float,col:Color,slot:int,sections:=6,flat:=1.):
	var n:=8 if fine and x>=7. else 5
	var steps:=sections if fine else maxi(3,sections-2)
	var axis:=p.direction_to(q)
	var u:Vector3=axis.cross(Z if absf(axis.z)<.89 else Y).normalized()
	for k in steps+1:
		var t:=float(k)/steps
		var center:=p.lerp(q,t).lerp(q.lerp(r,t),t)
		axis=(q-p).lerp(r-q,t).normalized()
		u=u.slide(axis).normalized()
		var v:=u.cross(axis)
		var radius:=lerpf(x,y,t)
		for j in n+1:
			var a:=TAU*j/n
			var normal24:Vector3=u*cos(a)+v*sin(a)/flat
			var at:=center+radius*(u*cos(a)+v*sin(a)*flat)
			_v(at,normal24.normalized(),col.darkened(.095+.09*cos(3.*a)),slot,Vector2(float(j)/n,t))
		if k:stitch(n+1,false)

func strap(a:Vector3,b:Vector3,r:float,c:Color,slot:int):
	tube(a,a.lerp(b,.5),b,r,r,c,slot,3)
