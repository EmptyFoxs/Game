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

# Pull the folded leaves out of the actual high-detail draw. The two
# southern lanes share a narrow wedge, so a density count alone can
# mistake planting on the fork for improved ground cover.
func inspect_blossoms(bank,south:bool):
	var name:="MeadowSouth" if south else "MeadowNorth"
	var arrays:Array=bank.get_node(name).mesh.surface_get_arrays(0)
	var xyz:PackedVector3Array=arrays[Mesh.ARRAY_VERTEX]
	var flex:PackedVector2Array=arrays[Mesh.ARRAY_TEX_UV]
	var patches:Array=bank.ORCHARD if south else bank.CAMP
	var sides:=[0,0]
	var roots:={}
	var tips:=0
	var clearance:=INF
	var flowering:=false
	var petals:=0
	var colours:PackedColorArray=arrays[Mesh.ARRAY_COLOR]
	for j in xyz.size():
		# The outer hedge also has folded leaves, but those grow on twigs.
		# Our flowers form the last strip and have folded leaves at soil level.
		var blade:=absf(flex[j].x-.25)<.001
		var ground:=blade and xyz[j].y<0. and flex[j].y<.06
		if ground:flowering=true
		if not flowering:continue
		var p:=Vector2(xyz[j].x,xyz[j].z)
		# The shader's maximum displacement is .054 * length(vec2(1,.45)).
		var gust:=.06*flex[j].y
		clearance=minf(clearance,Trail.distance_m(p)-gust)
		check(p.distance_to(Vector2(bank.Border.PIT.x,bank.Border.PIT.z))-gust>.84,"leaves through coals")
		check(xyz[j].y<.68,"low foliage")
		if xyz[j].y>.31 and colours[j].r>colours[j].g*1.2 and absf(flex[j].y-.34)<.001:
			petals+=1
		if flex[j].y>.5:tips+=1
		if ground:roots[p]=true
	for patch:Vector2 in patches:
		var near:=0
		for p:Vector2 in roots:
			if p.distance_to(patch)<.4:near+=1
		check(near>=3,"missing blossom cluster "+str(patch))
		sides[int(patch.x>Trail.center_x(patch.y))]+=1
	check(petals>=roots.size()*5,"coloured petals "+name)
	check(sides.min()>=2 and tips>=roots.size()*5,"responsive leaves on both shoulders "+name)
	check(clearance>1.04,"blossoms across the trail "+name)
	print("BLOSSOMS ",name," stems ",roots.size()," tips ",tips," petals ",petals," clear ",clearance)

# Inspect the actual bent ribbons from each mesh builder in isolation.
# Check both shoulder profiles against the full gust and the fork, not
# just the distance from their roots to the main route.
func inspect_runners(layer,bank:int,rich:bool):
	var border=preload("res://bank34/brink34.gd")
	var mesh=layer.new()
	border._runners(mesh,bank,rich)
	var leaves:int=mesh.runners.size()*(2 if rich else 1)
	check(mesh.point.size()==leaves*5 and mesh.index.size()==leaves*9,"runner budget")
	var wide:=[0,0]
	var short:=[0,0]
	var clear:=INF
	for i in leaves:
		var k:int=i*5
		var p:Vector2=mesh.runners[i/2 if rich else i]
		var side:=int(p.x>Trail.center_x(p.y))
		var width:float=mesh.point[k+2].distance_to(mesh.point[k+3])
		if width>.165 and mesh.point[k+4].y>.13:wide[side]+=1
		if width<.11:short[side]+=1
		check(mesh.style[k].y==0. and mesh.style[k+4].y>mesh.style[k+2].y,"fixed roots and moving tips")
		for j in range(k,k+5):
			var q:=Vector2(mesh.point[j].x,mesh.point[j].z)
			var gust:float=.06*mesh.style[j].y
			clear=minf(clear,Trail.distance_m(q)-gust)
			check(absf(q.y)-gust>6.45 and q.distance_to(Vector2(border.PIT.x,border.PIT.z))-gust>.83,"deck and embers")
	check(clear>.86 and wide.min()>=3 and short.min()>=3,"leaf groups on both sides of the clear path")
	print("RUNNERS ",bank," rich=",rich," wide=",wide," short=",short," clear=",clear)
	mesh.free()

func run():
	for side in [-1,1]:
		inspect_runners(preload("res://bank34/brink34.gd"),side,false)
		inspect_runners(preload("res://bank34/bank.gd"),side,true)
	var g=load("res://preview34/bridge.tscn").instantiate()
	root.add_child(g)
	g.set_process(false)
	g.set_physics_process(false)
	g.sound.set_enabled(false)
	await process_frame
	var bank=g.abbey.get_node("Riverbank34")
	inspect(bank.verge_points)
	for south in [true,false]:inspect_blossoms(bank,south)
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
