extends SceneTree

var game
const PATH="user://drumir_salvage.cfg"
var checks:=0
var failures:=0
func _initialize():
	OS.set_environment("ECHO_QA","1")
	call_deferred("start")

func check(ok:bool,label:String):
	checks+=1
	if not ok:
		push_error(label)
		failures+=1

func load_game():
	game=load("res://world.tscn").instantiate()
	game.save_path=PATH
	root.add_child(game)
	game.sound.set_enabled(false)
	game.set_process(false)
	game.set_physics_process(false)
	await process_frame

func start():
	DirAccess.remove_absolute(ProjectSettings.globalize_path(PATH))
	await load_game()
	game.command("enter")
	var w=game.wild
	var nearest:={}
	var dist:=INF
	var found:=0
	for x in range(-19,21):
		for z in range(-12,14):
			var k:=Vector2i(x,z)
			var c:Dictionary=w.salvage_site(k)
			if c.is_empty():continue
			found+=1
			check(w.cell(c.pos)==k and w.inside(c.pos) and not w.data.land(c.pos),"floating "+c.key)
			check(c.pearls in [1,2,3] and w.salvage_site(k)==c,"stable cargo "+c.key)
			var d:float=c.pos.distance_to(w.center(21))
			if d<dist:
				dist=d
				nearest=c
	if nearest.is_empty():
		push_error("No salvage in open water")
		quit(1)
		return
	w.enter(nearest.pos+Vector2(3.9,0))
	check(w.sail() and w.objs.has(nearest.key),"chest streamed at sea")
	w.use(nearest.key)
	check(game.gear.pearls==0,"cannot claim out of range")
	game.command("site:"+nearest.key)
	for i in 90:
		game.step(1./60.)
		if w.depleted.has(nearest.key):break
	check(w.depleted.has(nearest.key) and game.gear.pearls==nearest.pearls,"sail to claim")
	check(not w.objs[nearest.key].node.visible,"hide on collection")
	w.use(nearest.key)
	check(game.gear.pearls==nearest.pearls,"double tap rejected")
	game.queue_free()
	await process_frame
	await load_game()
	game.command("continue")
	w=game.wild
	check(w.sail() and game.gear.pearls==nearest.pearls,"load boat and inventory")
	check(w.objs.has(nearest.key) and not w.objs[nearest.key].node.visible,"reload cooldown")
	w.travel_time+=w.SALVAGE_TIME+1.
	w.refresh()
	check(w.objs[nearest.key].node.visible,"respawn by world clock")
	w.use(nearest.key)
	check(game.gear.pearls==nearest.pearls*2,"collect after renewal")
	print("SALVAGE ",found," sites, ",checks," checks, ",failures," failures")
	game.queue_free()
	await process_frame
	quit(1 if failures else 0)
