extends "wells34.gd"

const Streets=preload("res://districts/streets.gd")
const Navigation=preload("res://journey/navigation.gd")
const Chronicle=preload("res://districts/chronicle.gd")
const IDS=[1,4,7,10,15]

var failed:=0
var area:=""
var meshes:={}
var nameplates:={}
var rumours:={}
var visited:=0

func check(ok:bool,message:String):
	checks+=1
	if not ok:
		failed+=1
		push_error(area+" "+message)

func _preset(quality:int):
	set_meta(&"sculpt24",quality)
	call_group(&"sculpt24",&"refit_sculpt24")

func _route(nav,points:Array,verts:PackedVector3Array):
	var a:Vector2=points[0]
	for i in range(1,points.size()):
		var b:Vector2=points[i]
		var points_to_goal:PackedVector2Array=nav.plan(a,b,.35)
		check(not points_to_goal.is_empty() and points_to_goal[-1].is_equal_approx(b),"no route to "+str(b))
		for point in points_to_goal:
			check(nav.clear(a,point,.35),"walk through wall")
			a=point
		var clear:=true
		for p in verts:
			if p.y>.10 and p.y<2.1 and b.distance_to(Vector2(p.x,p.z))<.474:
				clear=false
				break
		check(clear,"geometry blocks activation at "+str(b))

func _mesh(layer,indoor:bool)->PackedVector3Array:
	var mesh:Mesh=layer.batch.mesh
	check(mesh.get_surface_count()==1,"one surface")
	var arrays:=mesh.surface_get_arrays(0)
	var vertices:PackedVector3Array=arrays[Mesh.ARRAY_VERTEX]
	var uv:PackedVector2Array=arrays[Mesh.ARRAY_TEX_UV]
	var colors:PackedColorArray=arrays[Mesh.ARRAY_COLOR]
	var indices:PackedInt32Array=arrays[Mesh.ARRAY_INDEX]
	var count:=indices.size()/3
	check(count>500 and count<=7600,"triangle budget")
	var valid:=true
	var bright:=0
	var near:=0
	var high:=0
	for i in vertices.size():
		var p:=vertices[i]
		valid=valid and p.is_finite()
		if roundi(uv[i].x)==4:
			bright+=1
			valid=valid and colors[i].r<.9 and colors[i].g<.9 and colors[i].b<.9
		if indoor:
			if p.z>2.82:near+=1
			if p.z<-.92:high+=1
		elif p.length()<4.2:near+=1
		else:high+=1
	check(valid and bright>8,"bounded illumination and finite vertices")
	check(near>64 and high>64,"both ends furnished")
	print("STREETS34 ",area," siege=",layer.siege," triangles=",count)
	return vertices

func _visit(id:int,inn:bool):
	area=str(id)+("/inn" if inn else "/city")
	_preset(0)
	var streets:=Streets.new()
	var place:=Node3D.new()
	root.add_child(place)
	var data:=streets.interior(place,id,"inn") if inn else streets.city(place,id)
	var sites:={}
	for site in data.sites:sites[site.key]=site
	var layer=place.get_node("Signs34")
	check(layer!=null and not layer.visible and not layer.get_child_count(),"no Retro geometry")
	var state:={"owner":8,"color":Color("359e78"),"siege":false,"damage":0,"emblem":2,"clan":"Дозор"}
	streets.present(state)
	_preset(2)
	check(layer.visible and layer.get_child_count()==1,"one extra batch")
	check(layer.batch.material_override==streets._material._material,"shared cutaway and light")
	check(layer.batch.cast_shadow==GeometryInstance3D.SHADOW_CASTING_SETTING_OFF,"no new shadow pass")
	var vertices:=_mesh(layer,inn)
	check(not meshes.has(hash(vertices)),"duplicate design")
	meshes[hash(vertices)]=area
	var before:Mesh=layer.batch.mesh
	var nav:=Navigation.new()
	nav.setup(data)
	var route_points:=[data.start,sites.inn.pos,sites.exit.pos,data.start]
	var voice:=""
	if inn:
		check(is_instance_valid(data.inn_guest),"guest intact")
		route_points.insert(2,Vector2(-2.39,.68))
	else:
		check(sites.landmark.title==Chronicle.PLACES[id][0] and sites.landmark.say==Chronicle.PLACES[id][1],"landmark interaction intact")
		nameplates[sites.landmark.title]=true
		voice=sites.citizen2.say
		rumours[voice]=true
		route_points=[data.start,sites.landmark.pos,sites.inn.pos,sites.dungeon.pos,sites.exit.pos,data.start]
	_route(nav,route_points,vertices)
	_preset(3)
	check(layer.batch.mesh==before,"quality changes reuse geometry")
	var marker:Vector2=sites.inn.pos
	for i in 90:streets.tick(1./30.,data.start)
	check(layer.batch.mesh==before and marker==sites.inn.pos,"stationary doors")
	state.damage=13
	streets.present(state)
	check(layer.batch.mesh==before,"avoid unnecessary rebuild")
	state.siege=true
	streets.present(state)
	check(layer.batch.mesh!=before,"siege reaction")
	var alarm:Mesh=layer.batch.mesh
	var danger:=_mesh(layer,inn)
	_route(nav,route_points,danger)
	if not inn:
		check(voice!=sites.citizen2.say,"siege testimony")
		rumours[sites.citizen2.say]=true
	streets.present(state)
	check(alarm==layer.batch.mesh,"alarm reused")
	_preset(1)
	check(not layer.visible,"hide on medium")
	state.siege=false
	streets.present(state)
	check(not layer.batch.mesh,"defer work while hidden")
	_preset(3)
	check(vertices==layer.batch.mesh.surface_get_arrays(0)[Mesh.ARRAY_VERTEX],"restored arrangement")
	if not inn:check(voice==sites.citizen2.say,"restored witness")
	_preset(0)
	check(not layer.batch.is_visible_in_tree(),"back to retro")
	place.free()
	visited+=1

func run():
	for id in IDS:
		_visit(id,false)
		_visit(id,true)
	_preset(3)
	for id in [0,1,3,15]:
		var place:=Node3D.new()
		root.add_child(place)
		Streets.new().interior(place,id,"house" if id in IDS else "inn")
		check(not place.has_node("Signs34"),"other rooms unaffected")
		place.free()
	check(visited==10 and meshes.size()==10 and nameplates.size()==5 and rumours.size()==10,"incomplete coverage")
	if not failed:await _live()
	print("STREETS34 visits=",visited," checks=",checks," steps=",steps," taps=",taps," captures=",captured," failed=",failed+failures.size())
	quit(int(failed>0 or not failures.is_empty()))

# Start each independent fixture at the normal city entrance. The rest,
# including the monument, the inn and the return, goes through the HUD.
func _live():
	if DisplayServer.get_name()=="headless":root.size=Vector2i(844,390)
	path="user://streets34_%d.cfg"%Time.get_ticks_usec()
	shots=OS.get_environment("STREETS34_SHOTS")
	root.disable_3d=true
	await start()
	l=g.locals
	for key in ["class1","next","next","enter","pause","settings16","settings16_reset","settings16_auto","quality","quality","shadows","settings16_back","resume"]:
		await button(key)
	for id in IDS:
		if not failures.is_empty():break
		l.enter(id,"city")
		await process_frame
		verify(l.active and l.region==id and l.kind=="city","city fixture")
		await shot("%02d-square"%id)
		await menu("guide_walk:landmark")
		for i in 600:
			if g.page!="":break
			frame()
		verify(l.near("landmark") and g.page=="district" and l.guide=="landmark","landmark activated "+str(id))
		await button("guide_back")
		await visit("inn")
		verify(l.kind=="inn" and l.region==id,"inn activated")
		await shot("%02d-inn"%id)
		await visit("exit")
		verify(l.kind=="city" and l.region==id and l.near("inn"),"return by door")
		await shot("%02d-door"%id)
	await finish()
	DirAccess.remove_absolute(ProjectSettings.globalize_path(path))
