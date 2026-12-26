extends "res://wild/places/atelier.gd"
# Shared indexed rings. Radial tangents stay continuous at the seam and are
# reprojected for tapered sections and elliptical cross-sections.
const U=Vector3.UP
const X=Vector3.RIGHT
const Z=Vector3.BACK
var rich:=false

func vertex(p:Vector3,n:Vector3,col:Color,mark:Vector2):
	_vert.push_back(frame*p)
	_norm.push_back((frame.basis*n).normalized())
	_tint.push_back(col)
	_uv.push_back(mark)

func join_row(k:int,count:int):
	for i in count:
		var a:=k+i
		var b:=k+(i+1)%count
		_idx.append_array(PackedInt32Array([a,a+count,b,b,a+count,b+count]))

func stem(path:PackedVector3Array,radii:PackedFloat32Array,c:Color,slot:int,n:int,flute:=.0):
	var ref:=X if absf(path[0].direction_to(path[1]).x)<.89 else Z
	for j in path.size():
		var prev:=maxi(0,j-1)
		var next:=mini(j+1,path.size()-1)
		var axis:=path[next]-path[prev]
		var slope:=(radii[prev]-radii[next])/maxf(.0001,axis.length())
		axis=axis.normalized()
		var side:=axis.cross(ref).normalized()
		ref=side.cross(axis).normalized()
		var row:=_vert.size()
		for i in n:
			var angle:=TAU*i/n
			var dir:=ref*cos(angle)+side*sin(angle)
			var groove:=flute if i%2 else .0
			var normal:=(dir+axis*slope).normalized()
			vertex(path[j]+dir*radii[j]*(1.-groove),normal,c.darkened(groove*1.65),Vector2(slot,1. if slot==7 else 0.))
		if j:join_row(row-n,n)

func stone(at:Vector3,scale_v:Vector3,c:Color,slot:int,n:int,ragged:=.1):
	var phase:=rng.randf_range(0.,TAU)
	var tilt:=rng.randf_range(-.24,.23)
	var q:=6 if rich else 4
	for j in q+1:
		var h:=-1.+2.*j/q
		var radius:=pow(maxf(.0000001,1.-h*h),.37)
		var row:=_vert.size()
		for i in n:
			var a:=i*TAU/n
			var d:=Vector3(sin(a),0.,cos(a))
			var rr:=radius*(1.+ragged*(sin(a*3.+phase)+.37*sin(a*5.-h)))
			var p:=d*rr+U*(h+tilt*rr*sin(a))
			var dir:=((d*radius+U*(h*.76)-X*(h*tilt))/scale_v).normalized()
			vertex(at+p*scale_v,dir,c.darkened(.37*(1.-j/float(q))),Vector2(slot,1. if slot==7 else 0.))
		if j:join_row(row-n,n)
	var top:=_vert.size()-n
	for j in range(1,n-1):_idx.append_array(PackedInt32Array([top,top+j+1,top+j]))

func ashlar(at:Vector3,half:Vector3,bevel:float,c:Color,slot:int):
	var row:=_vert.size()
	var r:=minf(bevel,minf(half.x,half.z)*.48)
	for h in 3:
		var height:float=[-half.y,half.y-r,half.y][h]
		var k:=_vert.size()
		for corner in 4:
			var a:=corner*TAU/4.
			var side:=Vector3(sin(a),0,cos(a))
			var axis:=Vector3(cos(a),0,-sin(a))
			var p:=(side+axis)*(half-Vector3.ONE*r*1.37)
			for i in 3:
				var n:=side.rotated(U,i*PI*.25)
				var v:=at+p+U*height+n*r*(.37 if h==2 else 1.37)
				vertex(v,(n+U*(3.6 if h==2 else (.36 if h==1 else 0.))).normalized(),c.darkened(.33 if not h else 0.),Vector2(slot,1. if slot==7 else 0.))
		if h:join_row(k-12,12)
	for i in range(1,11):_idx.append_array(PackedInt32Array([row+24,row+25+i,row+24+i]))

# Far meshes use separate indices on the same surface, preserving the single
# instanced draw, wind shader and transforms of the original collection.
func with_lod(base:Mesh,threshold:float)->ArrayMesh:
	var a:=[]
	a.resize(Mesh.ARRAY_MAX)
	var old:=base.surface_get_arrays(0)
	var distant:PackedInt32Array=old[Mesh.ARRAY_INDEX] if old[Mesh.ARRAY_INDEX]!=null else PackedInt32Array()
	var start_at:=_vert.size()
	if distant.is_empty():
		for i in old[Mesh.ARRAY_VERTEX].size():distant.append(i)
	for i in distant.size():distant[i]+=start_at
	_vert.append_array(old[Mesh.ARRAY_VERTEX])
	_norm.append_array(old[Mesh.ARRAY_NORMAL])
	_tint.append_array(old[Mesh.ARRAY_COLOR])
	_uv.append_array(old[Mesh.ARRAY_TEX_UV])
	a[Mesh.ARRAY_VERTEX]=_vert
	a[Mesh.ARRAY_NORMAL]=_norm
	a[Mesh.ARRAY_COLOR]=_tint
	a[Mesh.ARRAY_TEX_UV]=_uv
	a[Mesh.ARRAY_INDEX]=_idx
	var out:=ArrayMesh.new()
	var lods:={}
	if distant.size()<_idx.size():lods[threshold]=distant
	out.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,a,[],lods)
	out.set_meta("detail24",3 if rich else 2)
	out.set_meta("far24",mini(distant.size(),_idx.size())/3)
	return out
