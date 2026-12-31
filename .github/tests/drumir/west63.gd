extends "fromgate34.gd"

const RoadPlan=preload("res://bank34/roads.gd")
const Canyon=preload("res://wild/terrain/relief.gd")
var seen_rocks:={}
var seen_verges:={}

# Check the actual CPU render tiles. Headless has no readable GPU transforms.
func inspect_wash():
	var layer=w.root.get_node_or_null("Understory")
	if not ok(is_instance_valid(layer),"close terrain layer"):return
	layer.update_focus()
	var home:Vector2=w.center(10)
	for items:Array in layer.tiles.values():
		for item in items:
			if item[0]!=layer.STONE:continue
			var at:Vector3=item[1].origin
			var p:=Vector2(at.x,at.z)
			if absf(p.y-home.y)>8. or w.region(p)!=10 or seen_rocks.has(p):continue
			seen_rocks[p]=true
			var k:Vector2i=w.cell(p)
			var roads=w.scenery.roads
			var d:=RoadPlan.distance(p-Vector2(k)*48.,roads.cells.get(k,0),roads.edges(k),k==Vector2i(11,6))
			var r:Vector2=p-home
			if not ok(d>=2.22 and absf(r.y)>=2.22 and absf(r.y-Canyon.channel(r.x))>=2.22,"boulder in wash "+str(p)):return
	var k:Vector2i=w.cell(w.pos())
	if k.x>11 or seen_verges.has(k):return
	var row=w.chunks[k].root.get_node_or_null("Field_yucca")
	if ok(row!=null and row.multimesh.instance_count>1,"yucca along the haul road "+str(k)):
		seen_verges[k]=row.multimesh.instance_count

# Western approach. One spawn on the old ore road, then enter the dungeon
# and district with the on-screen action before walking back over the wash.
func go():
	root.disable_3d=true
	if DisplayServer.get_name()=="headless":root.size=Vector2i(844,390)
	scene=load("res://world.tscn")
	save="user://west63_%d.cfg"%Time.get_ticks_usec()
	await launch()
	for key in ["class0","next","next","enter","pause","settings16","settings16_reset","settings16_auto","quality","quality","shadows","settings16_back","resume","world_open"]:await press(key)
	stick=InputEventScreenTouch.new()
	stick.index=3
	drag=InputEventScreenDrag.new()
	drag.index=3
	w.enter(Vector2(449.,288.))
	await process_frame
	g.update_camera(2.)
	inspect_wash()
	for x in [465,480,495,508]:
		await road(Vector2(x,288.),"west63-"+str(x))
		inspect_wash()
	await road(w.center(10)+l.DEPTH,"west63-depth","depth10")
	if ok(l.active and l.kind=="dungeon" and l.region==10 and l.origin=="world","enter the red rocks"):
		await take("west63-inside")
		var start_pos:Vector2=l._pos()
		await press("pause")
		await press("title")
		await retire()
		await launch()
		await press("continue")
		ok(l.active and l.kind=="dungeon" and l.region==10 and l.origin=="world" and l._pos().distance_to(start_pos)<.1,"saved in the canyon dungeon")
		await venue("exit")
		ok(w.active and w.pos().distance_to(w.center(10)+l.DEPTH)<3.,"back at the grotto")
		await road(w.center(10)+l.DOOR,"west63-town","door10")
		if ok(l.active and l.kind=="city" and l.region==10 and l.origin=="world","enter the district"):
			await venue("exit")
			for x in [565,585,602,616]:
				await road(Vector2(x,288.),"west63-"+str(x))
				inspect_wash()
	ok(w.travel_target==null and length_m>162. and crossings>=4 and worst<.45,"walk between the four seams")
	ok(seen_rocks.size()>20 and seen_verges.size()==3,"sample stones and all western banks")
	print("WEST63 verges ",seen_verges," boulders ",seen_rocks.size())
	print("WEST63 ",count," checks ",taps," taps ",length_m," m ",worst," max ",crossings," seams ",snapshots," frames ",failed.slice(0,5))
	await retire()
	DirAccess.remove_absolute(ProjectSettings.globalize_path(save))
	quit(int(not failed.is_empty()))
