extends SceneTree

const Streets=preload("res://districts/streets.gd")
const Navigation=preload("res://journey/navigation.gd")
const ROOMS=["inn","market","forge","castle","temple","house","cellar"]
const GATES=["exit","portal","board","stable","dungeon","saga","landmark"]
const FOLK=["citizen1","citizen2","merchant1","guard1","guard2"]
var streets:=Streets.new()
var nav:=Navigation.new()
var checks:=0
var failed:=0
var area:=""
var sight_names:={}
var sight_stories:={}
var layout_keys:={}

func _initialize():
	OS.set_environment("ECHO_QA","1")
	call_deferred("_run")

func check(ok:bool,what:String):
	checks+=1
	if not ok:
		failed+=1
		push_error("%s / %s"%[area,what])

func _route(a:Vector2,b:Vector2,key:String):
	var path:=nav.plan(a,b,.35)
	check(not path.is_empty(),key+" unreachable")
	for p in path:
		check(nav.clear(a,p,.35),key+" crosses wall")
		a=p
	check(a.is_equal_approx(b),key+" misses target")

func _sites(data:Dictionary,expected:Array)->Dictionary:
	nav.setup(data)
	check(nav.valid(data.start,.35),"clear starting point")
	var index:={}
	for entry in data.sites:
		check(not index.has(entry.key),"unique "+entry.key)
		check(not entry.title.is_empty(),"label "+entry.key)
		check(nav.valid(entry.pos,.35),"clear "+entry.key)
		_route(data.start,entry.pos,entry.key)
		index[entry.key]=entry
	for key in expected:check(index.has(key),"missing "+key)
	return index

func _flags(place:Node3D,n:int,hall:bool):
	var state:={"owner":n,"emblem":n%8,"color":Color("216581"),"clan":"Моряки","damage":0,"siege":false}
	streets.present(state)
	check(place.has_node("ClanStandard"),"political banner")
	if not place.has_node("ClanStandard"):return
	var batch:MeshInstance3D=place.get_node("ClanStandard")
	var original:=batch.mesh
	var nodes:=place.get_child_count()
	streets.present(state)
	check(batch.mesh==original,"unchanged flag reused")
	state.owner=41
	state.emblem=(n+1)%8
	state.color=Color("894315")
	state.clan="Гвардия"
	state.damage=75
	state.siege=true
	streets.present(state)
	check(batch.mesh!=original and batch.mesh.get_surface_count()==1,"replaced livery")
	check(batch.get_meta("owner")==41 and batch.get_meta("clan")=="Гвардия","new owner")
	if not hall:
		var damaged:int=batch.mesh.surface_get_array_len(0)
		check(damaged>0,"visible defences")
		state.siege=false
		state.damage=0
		streets.present(state)
		check(batch.mesh.surface_get_array_len(0)<damaged,"repair removes rubble")
	check(place.get_child_count()==nodes,"one banner batch")

func _town(n:int)->String:
	area="city "+str(n)
	var place:=Node3D.new()
	root.add_child(place)
	var data:=streets.city(place,n)
	var index:=_sites(data,ROOMS+GATES+FOLK)
	if index.has("landmark"):
		var nameplate:String=index.landmark.title
		var text:String=index.landmark.get("say","")
		check(not sight_names.has(nameplate),"distinct landmark "+nameplate)
		check(not sight_stories.has(text) and text.length()>60,"local story "+nameplate)
		sight_names[nameplate]=true
		sight_stories[text]=true
		check(place.has_node("Landmark"),"visible central landmark")
		var relic:MeshInstance3D=place.get_node("Landmark")
		check(relic.mesh.get_surface_count()==1,"one monument batch")
		check(relic.mesh.get_aabb().size.y>.61,"three-dimensional monument")
		var order:=[]
		for key in ROOMS+GATES:order.append((index[key].pos/3.).round())
		var layout:=str(order)
		check(not layout_keys.has(layout),"district plan")
		layout_keys[layout]=true
		_flags(place,n,false)
		_route(index.landmark.pos,index.castle.pos,"monument to castle")
	var origins:={}
	for key in FOLK:
		if not index.has(key):continue
		var entry:Dictionary=index[key]
		check(entry.node.get_parent()==place,"actor hierarchy")
		check(not entry.say.is_empty(),"local dialogue")
		origins[key]=entry.pos
	# Walk long enough to visit the exits, turn and cross the square.
	for i in 245:
		streets.tick(.2,Vector2(105,105))
		for key in origins:
			var entry:Dictionary=index[key]
			var p:Vector3=entry.node.position
			check(entry.pos.is_equal_approx(Vector2(p.x,p.z)),key+" tracking")
			check(nav.valid(entry.pos,.35),key+" walking through wall")
	for key in origins:
		check(index[key].pos.distance_to(origins[key])>.02,"travelling "+key)
		_route(data.start,index[key].pos,key)
	place.free()
	return data.title

func _room(n:int,kind:String):
	area="%d / %s"%[n,kind]
	var place:=Node3D.new()
	root.add_child(place)
	var data:=streets.interior(place,n,kind)
	var index:=_sites(data,["exit",kind])
	if index.has("exit") and index.has(kind):_route(index[kind].pos,index.exit.pos,"leave")
	check(data.walls.size()>=4,"furniture")
	if kind=="castle":_flags(place,n,true)
	if kind=="house":
		for item in ["HouseTray","HouseStove","HouseRack"]:
			check(place.has_node(item),"missing "+item)
	streets.tick(.2,data.start)
	place.free()

func _run():
	var quarters:={}
	for n in 36:
		var title:=_town(n)
		check(not quarters.has(title),"duplicate district name "+title)
		quarters[title]=true
		for room in ROOMS:_room(n,room)
	print("Districts: 36 streets, 36 landmarks, 252 rooms, ",checks," checks, ",failed," failures")
	quit(1 if failed>0 else 0)
