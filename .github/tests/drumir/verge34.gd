extends SceneTree
const Trail=preload("res://bank34/trail.gd")
var errors:=[]
func check(ok:bool,label:String):
	if not ok:errors.append(label)

func _initialize():run.call_deferred()

func inspect(anchors:PackedVector2Array):
	# Each 2 m section is sampled independently on both banks. The base
	# cover must work even with the Ultra-only seed heads and flowers hidden.
	for p in anchors:
		if absf(p.y)<6.5 or Trail.distance_m(p)<1.049:
			check(false,"inside tread or deck "+str(p))
			break
	for bank in [1,-1]:
		for side in [-1,1]:
			var counts:=[]
			var empty:=false
			for section in (7 if bank==1 else 9):
				var n:=0
				var z:=6.5+2.*section
				for p in anchors:
					if p.y*bank<z or p.y*bank>=z+2.:continue
					var dx:float=(p.x-Trail.center_x(p.y))*side
					# Past the southern starting point this is a meadow, with
					# no longitudinal tread. Still require grass on both flanks.
					if dx>0. and dx<4.2 and (p.y>Trail.SOUTH.y or Trail.distance_m(p)<3.25):n+=1
				counts.append(n)
				check(not (empty and n==0),"consecutive gaps %s/%s at %s"%[bank,side,z])
				empty=n==0
			check(counts.count(0)<=1,"sparse bank %s/%s"%[bank,side])
			print("VERGE bank=",bank," side=",side," anchors/2m=",counts)
	for z in range(-23,15):
		if abs(z)<=6:continue
		var p:=Vector2(Trail.center_x(z),z)
		check(Trail.distance_m(p)<.001,"guide off track "+str(z))
	# Avoid a radial dirt clearing at the camp and keep the side entrance.
	for side in [-1,1]:
		check(Trail.distance_m(Vector2(.48+side*2.1,-19.65))>1.6,"camp clearing")
	check(Trail.distance_m(Trail.SIDE[-1])<.001,"south gate")
	check(Trail.distance_m(Trail.DEN)<.001,"north gate")

func run():
	var g=load("res://preview34/bridge.tscn").instantiate()
	root.add_child(g)
	g.set_process(false)
	g.set_physics_process(false)
	g.sound.set_enabled(false)
	await process_frame
	var bank=g.abbey.get_node("Riverbank34")
	inspect(bank.verge_points)
	var tris:=0
	var cache:={}
	for name in ["MeadowSouth","MeadowNorth","UltraSouth","UltraNorth"]:
		var batch=bank.get_node(name)
		cache[name]=batch.mesh
		tris+=int(batch.mesh.surface_get_array_index_len(0)/3.)
		check(batch.cast_shadow==GeometryInstance3D.SHADOW_CASTING_SETTING_OFF,"grass shadow "+name)
	check(tris>0 and tris<=90000,"verge budget "+str(tris))
	for name in ["Meadow","HuntingGrounds"]:
		var mesh=g.abbey.get_node("GnollHill/"+name).mesh
		var arrays=mesh.surface_get_arrays(0)
		var good:=true
		for i in arrays[Mesh.ARRAY_VERTEX].size():
			var p:Vector3=arrays[Mesh.ARRAY_VERTEX][i]
			if absf(p.x)>11. or absf(p.z)>24.:continue
			if absf(Trail.distance_m(Vector2(p.x,p.z))-arrays[Mesh.ARRAY_TEX_UV2][i].x)>.01:
				good=false
				break
		check(good,"terrain distance "+name)
	for q in [3,2,1,0,3]:
		if q!=3 or g.detail_quality()!=3:g.command("grade34")
		check(g.detail_quality()==q,"quality "+str(q))
		for name in cache:
			var batch=bank.get_node(name)
			check(batch.mesh==cache[name],"batch reuse "+name)
			check(batch.is_visible_in_tree()==(q>=(3 if name.begins_with("Ultra") else 2)),"visibility "+name+str(q))
		g.command("layers1")
		for name in cache:check(not bank.get_node(name).is_visible_in_tree(),"layer off "+name)
		g.command("layers1")
	print("VERGE34 anchors=",bank.verge_points.size()," triangles=",tris," failures=",errors)
	g.queue_free()
	await process_frame
	quit(int(not errors.is_empty()))
