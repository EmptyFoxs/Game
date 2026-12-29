extends SceneTree

# Fast geometry fixture. entries34 covers streaming, real touch control,
# indoor transitions and saves. Here the three original collision discs
# also constrain the *interior* of every triangle, including wind motion.
const Gates=preload("res://journey/gates.gd")
const Places=preload("res://wild/places.gd")
const Geo=preload("res://wild/geo.gd")
const Locations=preload("res://journey/locations.gd")

class Preset:
	func detail_quality()->int:return 0

var checks:=0
var failures:=[]
var totals:=[0,0,0]
var peaks:=[0,0,0]
var points:=0
var shapes:={}
var summits:={}
var reach:=0.
var wind_reach:=0.
var seam_points:=0

func verify(condition:bool,key:String):
	checks+=1
	if not condition:
		failures.append(key)
		printerr("WATCHGATE34 ",key)

func radius_squared(p:Vector3)->float:
	var dz:=p.z-clampf(roundf(p.z),-1.,1.)
	return p.x*p.x+dz*dz

# Voronoi boundaries between adjacent discs are z = ±.5. Split edges
# there; within each strip the disc is convex. Testing every resulting
# polygon vertex suffices, unlike sampling just a triangle centroid.
func edge(p:Vector3,q:Vector3)->float:
	if minf(p.z,q.z)>=.5 or maxf(p.z,q.z)<=-.5:return 0.
	var r:=0.
	for z in [-.5,.5]:
		if (p.z-z)*(q.z-z)<0.:
			var cut:=p.lerp(q,(z-p.z)/(q.z-p.z))
			r=maxf(r,radius_squared(cut))
			seam_points+=1
	return r

func inspect(id:int,profile:int,node:MeshInstance3D):
	var mesh:=node.mesh
	var label:="%d/q%d"%[id,profile]
	var n:int=mesh.surface_get_array_index_len(0)/3
	totals[profile]+=n
	peaks[profile]=maxi(peaks[profile],n)
	verify(mesh.get_surface_count()==1 and n>500 and n<=[2500,1400,2400][profile],"one bounded surface "+label)
	var data:=mesh.surface_get_arrays(0)
	if profile==0:
		var region:Array=Gates.District.LIST[id]
		var old:=Gates.Front.new()
		old.province=id
		var previous:=old.build(region[1],region[3],"cellar").surface_get_arrays(0)
		for key in [Mesh.ARRAY_VERTEX,Mesh.ARRAY_INDEX,Mesh.ARRAY_NORMAL,Mesh.ARRAY_TEX_UV,Mesh.ARRAY_COLOR]:
			verify(previous[key]==data[key],"unchanged retro "+label+" / "+str(key))
		return
	var source:PackedVector3Array=data[Mesh.ARRAY_VERTEX]
	var vertices:=PackedVector3Array()
	var top:=PackedVector3Array()
	var idx:PackedInt32Array=data[Mesh.ARRAY_INDEX]
	var surfaces:={}
	var valid:=true
	var r:=0.
	var peak_wind:=0.
	var wind:=node.basis*Vector3(.051,0,.039)
	for j in source.size():
		var v:=source[j]
		var p:=node.basis*v
		var material:=roundi(data[Mesh.ARRAY_TEX_UV][j].x)
		surfaces[material]=true
		vertices.append(p)
		if v.y>2.8:top.append(v)
		var normal:Vector3=data[Mesh.ARRAY_NORMAL][j]
		if not p.is_finite() or not normal.is_normalized():valid=false
		r=maxf(r,radius_squared(p))
		if material==6 or material==7:
			var amplitude:=wind*(.6 if material==6 else 1.)
			peak_wind=maxf(peak_wind,maxf(radius_squared(p+amplitude),radius_squared(p-amplitude)))
	for i in range(0,idx.size(),3):
		var a:=idx[i]
		var b:=idx[i+1]
		var c:=idx[i+2]
		var normal:Vector3=data[Mesh.ARRAY_NORMAL][a]
		if (source[c]-source[a]).cross(source[b]-source[a]).dot(normal)<.000001:valid=false
		r=maxf(r,edge(vertices[a],vertices[b]))
		r=maxf(r,edge(vertices[b],vertices[c]))
		r=maxf(r,edge(vertices[c],vertices[a]))
	var shape:=hash(source)
	verify(not shapes.has(shape),"distinct local shape "+label)
	shapes[shape]=true
	if profile==2:
		var signature:=hash(top)
		verify(not top.is_empty() and not summits.has(signature),"distinct skyline "+label)
		summits[signature]=true
	verify(valid,"finite positions, normals, winding and area "+label)
	verify(not surfaces.has(4) and surfaces.size()>=4,"multiple materials, no emissive finish "+label)
	verify(r<1.32*1.32 and peak_wind<1.32*1.32,"inside original solids "+str([label,sqrt(r),sqrt(peak_wind)]))
	points+=source.size()
	reach=maxf(reach,sqrt(r))
	wind_reach=maxf(wind_reach,sqrt(peak_wind))

func _initialize():
	var registry:=Gates.new()
	var w:={"g":Preset.new(),"places":Places.new(),"objs":{}}
	for i in Geo.CELLS.size():
		var at:=Vector2(Geo.CELLS[i])*48.+Locations.DOOR
		var key:="door"+str(i)
		var door:={"kind":"door","key":key,"area":i,"pos":at}
		w.objs={key:door}
		var holder:=Node3D.new()
		var solids:=[]
		registry.build(w,door,holder,solids)
		var node:MeshInstance3D=holder.get_node("Watchgate34")
		var light:OmniLight3D=holder.get_child(1)
		var transform:=node.transform
		verify(solids.size()==3 and registry.meshes.size()==i*3+1,"lazy retro "+key)
		for j in 3:
			var block:Vector3=solids[j]
			var expected:=Vector3(at.x+2.07,at.y-1.42+j-1.,1.32)
			verify(block.is_equal_approx(expected),"unchanged solid "+key)
		var meshes:=[]
		for q in [0,1,2,3,0,3,1]:
			registry.detail(w,q)
			verify(holder.get_child_count()==2 and node.material_override==w.places._material and node.transform==transform,"same pivot and batch "+key)
			verify(not light.shadow_enabled and is_equal_approx(light.light_energy,1.84) and is_equal_approx(light.omni_range,3.36),"lamp budget "+key)
			if meshes.size()<3:
				inspect(i,q,node)
				meshes.append(node.mesh)
			else:verify(node.mesh==meshes[mini(q,2)],"warm profile "+key)
		holder.free()
	verify(shapes.size()==72 and summits.size()==36 and registry.meshes.size()==108 and seam_points>0,"coverage")
	print("WATCHGATE34 checks ",checks," models ",shapes.size()," skyline ",summits.size()," vertices ",points," totals ",totals," peak ",peaks," edges ",seam_points," max radius ",reach," max wind ",wind_reach," failed ",failures)
	quit(int(not failures.is_empty()))
