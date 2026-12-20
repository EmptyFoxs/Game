extends SceneTree

const Scenery=preload("res://wild/scenery.gd")
const Relief=preload("res://wild/terrain/relief.gd")
const SAVE="user://drumir_relief_test.cfg"
# The headless renderer discards MultiMesh transforms. Inspect the source
# instance buffers immediately before upload, in both GL and headless runs.
class TestGround extends Scenery:
	var uploaded:={}
	func _commit(parent:Node3D)->void:
		uploaded=_instances.duplicate()
		super._commit(parent)

var ground:=TestGround.new()
var relief:=ground.relief
var geo:=relief.geo
var checks:=0
var failed:=0
var max_error:=0.
var signatures:={}
var max_rise:=0.
var seam_count:=0
var coastal_samples:=0
var canyon_samples:=0

func _initialize():
	OS.set_environment("ECHO_QA","1")
	call_deferred("_run")

func check(ok:bool,reason:String):
	checks+=1
	if not ok:
		failed+=1
		if failed<=12:push_error(reason)

func _edges(k:Vector2i):
	var tile:=relief.tile(k)
	for step in [Vector2i.RIGHT,Vector2i.DOWN]:
		var next:=relief.tile(k+step)
		for j in 25:
			var a:=25+(j+1)*27 if step==Vector2i.RIGHT else 25*27+j+1
			var b:=1+(j+1)*27 if step==Vector2i.RIGHT else 27+j+1
			check(absf(tile.h[a]-next.h[b])<.00001,"split seam "+str(k))
			check(tile.normal(a).distance_to(next.normal(b))<.00001,"normal seam "+str(k))
			check(tile.land[a]==next.land[b],"inconsistent shoreline")
			var index_a:=j*25+24 if step==Vector2i.RIGHT else 24*25+j
			var index_b:=j*25 if step==Vector2i.RIGHT else j
			for i in 4:
				check(tile.geology[index_a*4+i]==next.geology[index_b*4+i],"material seam "+str(k))
			seam_count+=1
	for z in range(1,26):
		for x in range(1,26):
			var i:=z*27+x
			check(is_finite(tile.h[i]) and tile.h[i]>=0.,"height finite")
			max_rise=maxf(max_rise,tile.h[i])
			if tile.land[i]==0 or tile.land[i-1]*tile.land[i+1]*tile.land[i-27]*tile.land[i+27]==0:
				check(tile.h[i]==0.,"ocean or beach above waterline")
				coastal_samples+=1

func _provinces():
	for n in geo.CELLS.size():
		var k:Vector2i=geo.CELLS[n]
		var centre:=geo.center(n)
		var tile:=relief.tile(k)
		var shape:=PackedFloat32Array()
		for i in tile.h:shape.append(snappedf(i,.01))
		var key:=hash(shape)
		check(not signatures.has(key),"same terrain at "+geo.NAMES[n])
		signatures[key]=n
		for i in 16:
			var p:=centre+Vector2.from_angle(TAU*i/16.)*14.8
			check(is_zero_approx(ground.elevation(p)),"tilted settlement "+str(n))
		_edges(k)
		_edges(k+Vector2i.LEFT)
		_edges(k+Vector2i.UP)
	check(signatures.size()==36,"profile count")
	check(relief._cache.size()<=Relief.MAX_TILES,"bounded height cache")

# Compare the actual rendered triangles, not only their corner heights.
func _mesh(k:Vector2i):
	var parent:=Node3D.new()
	var c:=Vector2(k)*48.
	var n:=geo.region(c)
	parent.position=Vector3(c.x,0,c.y)
	ground.build(geo.BIOMES[n],81736,parent,k==geo.CELLS[n],[],n)
	var mesh:Mesh=parent.get_node("Soil").mesh
	var arrays:=mesh.surface_get_arrays(0)
	var v:PackedVector3Array=arrays[Mesh.ARRAY_VERTEX]
	var idx:PackedInt32Array=arrays[Mesh.ARRAY_INDEX]
	check(v.size()==625 and idx.size()==3456,"mobile ground budget")
	check(mesh.get_surface_count()==1,"single terrain draw")
	for i in range(0,idx.size(),3):
		var a:=v[idx[i]]
		var b:=v[idx[i+1]]
		var d:=v[idx[i+2]]
		if minf(a.y,minf(b.y,d.y))<-.0181:continue # submerged triangles
		var q:=a*.18+b*.49+d*.33
		var p:=c+Vector2(q.x,q.z)
		var diff:=absf(ground.elevation(p)-q.y-.018)
		max_error=maxf(max_error,diff)
		check(diff<.0002,"feet miss triangle "+str(p))
		check(ground.slope(p).is_finite(),"nonfinite slope")
	for key in ground.uploaded:
		if str(key).begins_with("Haul"):continue
		for t:Transform3D in ground.uploaded[key]:
			var q:=t.origin
			var p:=c+Vector2(q.x,q.z)
			check(q.y>=ground.elevation(p)-.25,"buried prop "+str(key))
	parent.free()

func _play():
	DirAccess.remove_absolute(ProjectSettings.globalize_path(SAVE))
	var g=load("res://world.tscn").instantiate()
	g.save_path=SAVE
	root.add_child(g)
	g.set_process(false)
	g.set_physics_process(false)
	g.sound.set_enabled(false)
	g.command("enter")
	var w=g.wild
	var c:Vector2=geo.center(10)
	w.enter(c+Vector2(41,0))
	var ropes:=0
	var ledges:=0
	for cell in w.chunks.values():
		for prop in cell.root.get_children():
			if str(prop.name).begins_with("Haul"):ropes+=1
			if str(prop.name).begins_with("Sandstone"):ledges+=1
	check(ropes>=1 and ledges>=1,"missing freight span or cliff buttresses")
	var last:=Vector2.ZERO
	for i in 130:
		var x:=27.+i*.44
		var p:=c+Vector2(x,Relief.channel(x))
		if i:check(w.clear(last,p,.43),"obstructed canyon at "+str(p))
		check(w.valid(p,.43),"impassable wash")
		check(ground.elevation(p)<.25,"high stone in the wash")
		check(absf(g.floor_pos(p).y-ground.elevation(p))<.001,"hero grounding")
		canyon_samples+=1
		last=p
	check(ground.elevation(c+Vector2(40,-14))>5.,"north rim too low")
	check(ground.elevation(c+Vector2(40,13))>2.,"south rim too low")
	c=geo.center(7)
	w.enter(c+Vector2(46,6))
	check(absf(g.hero.position.y-ground.elevation(w.pos()))<.001,"feet sunk at arrival")
	var minimum:=INF
	var maximum:=-INF
	for i in 71:
		var at:=c+Vector2(41.,i*.52-18.)
		minimum=minf(minimum,ground.elevation(at))
		maximum=maxf(maximum,ground.elevation(at))
	check(maximum-minimum>2.1,"flat desert")
	g.free()
	DirAccess.remove_absolute(ProjectSettings.globalize_path(SAVE))

func _run():
	ground.is_land=geo.land
	ground.biome_at=func(p:Vector2):return geo.BIOMES[geo.region(p)]
	_provinces()
	for n in [0,7,10,11,12,15,21,24,30,35]:
		_mesh(geo.CELLS[n]+Vector2i.RIGHT)
	_play()
	print("TOPOGRAPHY ",signatures.size()," regions / ",seam_count," seam vertices / ",coastal_samples," coastal checks / ",canyon_samples," canyon steps / ",snappedf(max_rise,.01)," m peak / ",snappedf(max_error*1000,.001)," mm maximum grounding error. ",checks," checks, ",failed," failures")
	quit(int(failed>0))
