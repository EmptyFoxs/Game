extends "halls34.gd"

const PASSES=[11,12,13,14,16,17]

# Keep W2's checks on geometry, routes, mobile budget and all quality levels.
# The right-hand guest now has a paired vignette, while House without an
# Address can still place its own guest on the opposite side of the aisle.
func _voices(id:int):
	var room:=Node3D.new()
	root.add_child(room)
	var data:=Streets.new().interior(room,id,"inn")
	var sites:={}
	for entry in data.sites:
		verify(not sites.has(entry.key),"duplicate interaction "+entry.key)
		sites[entry.key]=entry
	verify(sites.size()==3 and sites.has("citizen_tale"),"teller in inn")
	if sites.has("citizen_tale"):
		var reply:Dictionary=sites.citizen_tale
		verify(reply.node!=data.inn_guest and reply.node.position.distance_to(data.inn_guest.position)>4.,"guest reserved")
		verify(reply.pos==Vector2(reply.node.position.x,reply.node.position.z),"teller attached")
		verify(reply.say==Hall.REPLY[id][1] and reply.title==Hall.REPLY[id][0],"answer to street story")
		var nav:=Nav.new()
		nav.setup(data)
		var vertices:PackedVector3Array=room.get_node("Halls34/Carving").mesh.surface_get_arrays(0)[Mesh.ARRAY_VERTEX]
		_plan(nav,{"tale":reply.pos,"bar":sites.inn.pos,"exit":sites.exit.pos},["tale","bar","exit"],data.start,vertices)
		for q in [1,0,3]:
			_switch(q)
			verify(reply.node.is_visible_in_tree() and reply.node.get_parent()==room,"teller visible in low profile")
	room.free()

func _dialogue(line:String):
	var view:Dictionary=g.life.pages.make(g.life)
	verify(view.text=="«"+line+"»","spoken text in the main panel")
	var lines:Array=g.life.panel._wrapped(g.hud.BODY,view.text,21,676)
	verify(lines.size()<=4,"fits the mobile dialogue panel")
	await button("life_row1")
	verify(g.life.selected==1,"other local topics")
	await button("life_row0")
	verify(g.life.pages.make(g.life).text==view.text,"return to the story")

func _passages(group:Array,suite:String):
	if DisplayServer.get_name()=="headless":root.size=Vector2i(844,390)
	path="user://%s_%d.cfg"%[suite,Time.get_ticks_usec()]
	shots=OS.get_environment(suite+"_SHOTS")
	root.disable_3d=true
	await start()
	l=g.locals
	for key in ["class1","next","next","enter","pause","settings16","settings16_reset","settings16_auto","quality","quality","shadows","settings16_back","resume"]:
		await button(key)
	for id in group:
		if not failures.is_empty():break
		# Independent arrival fixtures, with actual touch input afterwards.
		l.enter(id,"city")
		await process_frame
		verify(l.kind=="city" and l.region==id and l.root.has_node("Halls34/Carving"),"square active")
		await _interact("landmark","district")
		verify(l.guide=="landmark","read the local chronicle")
		await button("guide_back")
		await shot("%02d-square"%id)
		await _interact("citizen2","life")
		verify(g.life.greeting==Hall.SAY[id],"street story")
		await _dialogue(Hall.SAY[id])
		await button("life_back")
		await visit("inn")
		verify(l.kind=="inn" and l.region==id and l.data.title==Hall.NAMES[id],"named inn active")
		await shot("%02d-hall"%id)
		await _interact("citizen_tale","life")
		verify(g.life.city==id and g.life.page=="citizen","actual guest dialogue")
		verify(g.life.speaker==Hall.REPLY[id][0] and g.life.greeting==Hall.REPLY[id][1],"guest's reply")
		await _dialogue(Hall.REPLY[id][1])
		await button("life_back")
		await _interact("inn","life")
		verify(g.life.city==id and g.life.page=="inn","keeper still reachable")
		await button("life_back")
		await shot("%02d-counter"%id)
		await visit("exit")
		verify(l.kind=="city" and l.region==id and l.near("inn"),"return to square "+str(id))
		await shot("%02d-door"%id)
	await finish()
	DirAccess.remove_absolute(ProjectSettings.globalize_path(path))

func _suite(group:Array,suite:String):
	_switch(3)
	for id in group:
		_fixture(id,false)
		_fixture(id,true)
		_voices(id)
	verify(outlines.size()==6 and completed==12,"all twelve scenes")
	if failures.is_empty():await _passages(group,suite)
	verify(panels==24,"all HUD activations")
	if not shots.is_empty() and DisplayServer.get_name()!="headless":verify(captured==24,"all requested views")
	print(suite," areas ",completed," peak ",peak," checks ",checks," steps ",steps," taps ",taps," captures ",captured," failures ",failures)
	quit(int(not failures.is_empty()))

func run():
	await _suite(PASSES,"PASSES34")
