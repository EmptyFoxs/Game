extends SceneTree
# Measure the shaft relative to the moving vambrace in bind space. The
# same nonuniform race scale is applied to both in world space. Use the
# actual indexed sleeve vertices, not the whole uncut import or a torso box.
const Actor=preload("res://actors/actor.gd")
var hero:Actor
var court=preload("res://light22/hero.gd").new()
var checks:=0
var samples:=0
var misses:=0
var gap:=INF
var displacement:=0.

func _initialize():run.call_deferred()

func check(ok:bool,where:String):
	checks+=1
	if not ok:
		misses+=1
		if misses<=5:printerr("FAIL ",where)

func cuff(tag:String)->PackedVector3Array:
	var points:=PackedVector3Array()
	for item:MeshInstance3D in hero._parts:
		if not item.skin:continue
		for surface in item.mesh.get_surface_count():
			var arrays:=item.mesh.surface_get_arrays(surface)
			var used:=PackedByteArray()
			used.resize(arrays[0].size())
			for idx in arrays[Mesh.ARRAY_INDEX]:
				if used[idx]:continue
				used[idx]=1
				var k:int=arrays[Mesh.ARRAY_BONES][4*idx]
				if item.skin.get_bind_name(k)!="lowerarm"+tag:continue
				points.append(item.skin.get_bind_pose(k)*arrays[0][idx])
	return points

func measure(tag:String):
	var rig:=hero._rig
	var elbow:=rig.find_bone("lowerarm"+tag)
	var socket:=hero._sword if tag==".r" else hero._shield
	var points:=cuff(tag)
	var mage:=hero._job==1
	var a:float=[-.201,-.85,-.174][hero._job]
	var b:float=[1.049,1.27,1.17][hero._job] if tag==".r" else .55
	var radius:=.030 if mage else .024
	check(points.size()>100,"empty forearm")
	for state in ["idle","run","attack","block","hit","dodge","dead"]:
		for chain in (3 if state=="attack" else 1):
			for i in 12:hero.pose(.016,"idle",0.)
			var last:=Vector3.ZERO
			var clear:=INF
			for frame in 41:
				if state=="run":hero.position.z-=.052
				hero.pose(.016,state,frame/40.,chain,mage)
				var local:=rig.get_bone_global_pose(elbow).affine_inverse()*rig.get_bone_global_pose(socket)
				if state=="attack" and frame>0:displacement=maxf(displacement,local.origin.distance_to(last))
				last=local.origin
				var axis:=local.basis.y.normalized()
				for p in points:
					var rel:=p-local.origin
					var t:=clampf(rel.dot(axis),a,b)
					clear=minf(clear,rel.distance_squared_to(axis*t))
				samples+=points.size()
			var margin:=sqrt(clear)-radius
			check(margin>=0.,"%s %s %s chain %d sleeve gap %.6f"%[hero._loadout,tag,state,chain,margin])
			gap=minf(gap,margin)

func run():
	hero=Actor.new()
	root.add_child(hero)
	hero.setup("hero")
	for job in 3:
		hero.outfit(0,job,0)
		court.apply(self,true)
		for tier in [2,3]:
			set_meta(&"sculpt24",tier)
			hero.refit_sculpt24()
			measure(".r")
			if job==2:measure(".l")
	check(displacement<.055,"jump on swing")
	hero.free()
	print("FITTING28 ",checks," checks, ",samples," samples, shaft margin ",gap," m, wrist travel ",displacement," failures ",misses)
	quit(int(misses!=0))
