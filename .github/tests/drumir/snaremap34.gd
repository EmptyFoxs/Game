extends SceneTree

# Conservative preflight, not a playthrough. Block every possible pedestal
# at once and keep the hall gate shut. The in-game route is snares34.gd.
const Hollows=preload("res://delves/hollows.gd")
const Plan=preload("res://delves/strata.gd")
const Nav=preload("res://journey/navigation.gd")
const Keeper=preload("res://delves/guardian.gd")
const Plate=preload("res://delves/snares34.gd")
const Art=preload("res://delves/catches34.gd")

var scene_count:=0
var built_traps:=0
var h=Hollows.new()
var counts:=[0,0,0,0,0]
var kinds:={}
var faults:=[]
var inspected:=0
var wedge:=0
var empty:=0
var tested:=0
var triangles:=0

func verify(condition:bool,what):
	if not condition:faults.append(what)

func route(id:int,level:int,layout:int):
	var plan=Plan.new(id,level,layout)
	var data:Dictionary=plan.result
	var school:int=Keeper.new(plan.theme,id).school
	inspected+=1
	if data.mode==2:
		wedge+=1
		return
	if data.traps.is_empty():
		empty+=1
		return
	if not kinds.has(plan.theme):
		kinds[plan.theme]=school
		for tier in [1,2,3]:
			var m:ArrayMesh=Art.new().rack(school,plan.theme,tier)
			verify(m.get_surface_count()==1,"single surface")
			var arrays:=m.surface_get_arrays(0)
			var verts:PackedVector3Array=arrays[Mesh.ARRAY_VERTEX]
			var faces:PackedInt32Array=arrays[Mesh.ARRAY_INDEX]
			verify(faces.size()>0 and faces.size()%3==0,"indices")
			triangles=maxi(triangles,faces.size()/3)
			for v in verts:
				verify(v.is_finite() and Vector2(v.x,v.z).length()<.91 and v.y<.7,"contact shape "+plan.theme+" "+str(v))
	var avoid:Array[Vector2]=[]
	for site in data.sites:avoid.append(site.pos)
	for x in data.traps+data.enemies:avoid.append(x)
	for key in plan.halls:
		var center:=Vector2(plan.halls[key])
		for delta in [Vector2(2,-2),Vector2(-2,-2),Vector2(2,2),Vector2(-2,2)]:
			var at:Vector2=center+delta
			if not plan.open(Vector2i(at)):continue
			var valid:=true
			for other in avoid:
				if at.distance_squared_to(other)<3.05:valid=false
			if valid:data.walls.append(Rect2(at-.5*Vector2.ONE,Vector2.ONE))
	var nav=Nav.new()
	nav.setup(data)
	nav.walls.append(data.gate)
	counts[school]+=1
	for pos in data.traps:
		var path:PackedVector2Array=nav.plan(data.start,pos)
		var safe:PackedVector2Array=Plate.braking(nav,data.start,pos,path)
		tested+=1
		var info:=[id,level,layout,pos]
		if safe.is_empty():
			faults.append(["braking",info])
			continue
		var at:Vector2=safe[-1]
		var d:=at.distance_squared_to(pos)
		verify(d>Plate.RADIUS2 and d<=Plate.REACH2 and nav.clear(at,pos,.085) and nav.valid(at,.345),["clear",info,at])
		var prev:Vector2=data.start
		for v in safe:
			verify(Geometry2D.get_closest_point_to_segment(pos,prev,v).distance_squared_to(pos)>Plate.RADIUS2,["armed",info,v])
			prev=v

# The conservative grid above covers all randomisations. This second sweep
# uses the actual gallery, material, props and contacts for all original
# floors and vaults. Seven vault wardens live behind the grille.
func built(id:int,level:int,layout:int):
	var room:=Node3D.new()
	var data:Dictionary=h.build(room,id,level,layout)
	var nav=Nav.new()
	nav.setup(data)
	nav.walls.append(data.gate)
	var sites:={}
	var tag:=[id,level,layout]
	var warden:=layout==Plan.Vault.ID and Plan.Vault.rule(id)==Plan.Vault.WARDEN
	for site in data.sites:
		sites[site.key]=site.pos
		verify(nav.plan(data.start,site.pos).is_empty()==(site.key=="relic" or (site.key=="boss" and warden)),["before",tag,site.key])
	h.sluice_detail(3)
	var mesh:Mesh=h._traps[0].mesh
	verify(mesh!=h._retro_spikes and h._traps.size()==data.traps.size(),["appearance",tag])
	for i in data.traps.size():
		var node:MeshInstance3D=h._traps[i]
		var pos:Vector2=data.traps[i]
		var safe:PackedVector2Array=Plate.braking(nav,data.start,pos,nav.plan(data.start,pos))
		verify(not safe.is_empty() and nav.valid(safe[-1],.345),["assembled",tag,i])
		verify(node.visible and node.mesh==mesh and not node.cast_shadow and Vector2(node.position.x,node.position.z)==pos,["shared plate",tag,i])
		built_traps+=1
	h.disarm(0)
	h.sluice_detail(0)
	verify(h._traps[0].mesh==h._retro_spikes and not h._traps[0].visible,["retro",tag])
	h.unlock()
	nav.walls.erase(data.gate)
	nav.grids.clear()
	verify(not h._portcullis.visible and h._relic.visible and not nav.plan(sites.secret,sites.relic).is_empty(),["lever",tag])
	if warden:verify(not nav.plan(sites.secret,sites.boss).is_empty(),["warden",tag])
	verify(not nav.plan(sites.relic,sites.exit).is_empty(),["return",tag])
	room.free()
	scene_count+=1

func solutions():
	for school in 5:
		for variation in 6:
			var plate=Plate.new()
			plate.school=school
			plate.seed_key=variation
			plate.index=0
			var keys:=[]
			match school:
				Keeper.STONE:keys=[plate.flip(),plate.flip(),plate.flip()]
				Keeper.FORGE:keys=[[1,2],[0,1,2],[0,2]][plate.salt()]
				Keeper.BRIAR:keys=[plate.root_id(0),plate.root_id(1),plate.root_id(2)]
				Keeper.TIDE:keys=[0,1,2,1,0,1]
				Keeper.ECHO:keys=[plate.echo_id(3),plate.echo_id(2),plate.echo_id(1),plate.echo_id(0)]
			for j in keys.size():
				verify(plate._change(keys[j])==(j==keys.size()-1),["order",school,variation,j])
func _initialize():
	solutions()
	for id in Plan.BOOK.size():
		built(id,0,Plan.Vault.ID)
		route(id,0,Plan.Vault.ID)
		for floor_i in Plan.BOOK[id][1].split("|").size():
			built(id,floor_i,0)
			for variant in (Plan.LAYOUTS+1):route(id,floor_i,variant)
	verify(inspected==1141 and scene_count==121 and counts==[214,186,78,143,180] and tested==2349 and triangles<650,"coverage")
	print("SNAREMAP34 assembled ",scene_count," with ",built_traps," plates | plans ",inspected," wedge ",wedge," empty ",empty," per school ",counts," physical plates ",tested," themes ",kinds.size()," peak tris ",triangles," faults ",faults.size()," ",faults.slice(0,10))
	quit(int(not faults.is_empty()))
