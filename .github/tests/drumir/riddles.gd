extends SceneTree

var Lock = preload("res://riddles/lock.gd")
var total := 0
var runs := 0
var invalid := false

func check(condition:bool,where:String):
	if not condition:
		push_error(where)
		invalid = true

func validate():
	seed(198119)
	check(Lock.DATA.size()==48,"Expected all campaign and expedition seals")
	check(Lock.STORY.JOURNEYS.size()==Lock.DATA.size(),"Quest and seal counts differ")
	check(Lock.STORY.REGIONS.size()*4==Lock.DATA.size(),"Region and seal counts differ")
	check(Lock.SIDE_TITLES.size()==Lock.DATA.size()-Lock.MAIN_SEALS,"Missing expedition titles")
	var costs := []
	var seal = Lock.new()
	for i in Lock.DATA.size():
		seal.start(i)
		check(seal.index==i,"Unexpected seal index")
		check(not seal.press("lock_confirm"),"Unconfirmed bypass")
		check(not seal.press("lock_skip"),"Bypass without confirmation")
		check(seal.press("lock_confirm") and seal.skipped,"Bad skip")
		for test in 51:
			seal.start(i)
			var original:Array = seal.solution_commands()
			if test==0:
				costs.append(original.size())
				total += original.size()
				seal.press(original[0])
				seal.press("lock_undo")
				check(original==seal.solution_commands(),"Undo")
			else:
				for k in randi_range(0,35):
					if seal.press("lock_"+str(randi_range(-1,seal.count))):
						break
				if seal.done:
					continue
				if test%7==1:
					seal.press("lock_skip")
			var route:Array = seal.solution_commands()
			check(route.size()>0,"Empty route")
			for cmd in route:
				seal.press(cmd)
			check(seal.done and not seal.skipped,"Bad route %d, trial %d"%[i,test])
			runs += 1
	print("Solved ",runs,". Total guided taps ",total,". Per puzzle ",costs)


class TouchProbe:
	extends "res://hud.gd"

	class TestGame:
		extends Node
		var page := "trail_lock"
		var arena14:={"active":false}
		var legacy20=preload("res://legacy20/book.gd").new()
		var heirs=preload("res://heirs/hub.gd").new()
		var trail = preload("res://chronicle/trail.gd").new()
		var latest := ""
		var saves := 0
		func command(cmd:String):
			latest = cmd
			trail.command(cmd)
		func panel(key:String):
			page = key
		func save_game():
			saves += 1

	func _ready():
		game=TestGame.new()
		game.trail.g=game
		add_child(game)
		super._ready()

	func _input(_event):
		pass

	func push(p:Vector2):
		var event := InputEventScreenTouch.new()
		event.index = 0
		event.position = p
		event.pressed = true
		super._input(event)
		event.pressed = false
		super._input(event)

var inputs := 0
var min_size := INF

func _initialize():
	call_deferred("begin")

func begin():
	validate()
	root.disable_3d=true
	var h=TouchProbe.new()
	root.add_child(h)
	var demo=h.game.trail.lock
	for viewport in [Vector2(1280,720),Vector2(1280,960),Vector2(1600,720)]:
		h.size = viewport
		for i in Lock.DATA.size():
			h.game.trail.index=i
			# In 0.23, only two of the first twelve seals are on the new
			# path. A legacy save can still open any of the original 48.
			var wants_lock:bool=i in [0,7] or i>=12
			h.game.trail.living.legacy=-1
			check(h.game.trail.has_seal()==wants_lock,"New seal schedule %d"%i)
			if not wants_lock:
				var checkpoint:=ConfigFile.new()
				checkpoint.set_value("path","quest",i)
				checkpoint.set_value("path","part",6)
				h.game.trail.read_save(checkpoint)
				check(h.game.trail.has_seal() and h.game.trail.step==6,"Legacy seal %d"%i)
			h.game.trail.seal()
			var old_saves:int=h.game.saves
			var commands := ["lock_hint","lock_skip","lock_cancel","lock_reset","lock_hint"]
			commands.append_array(demo.solution_commands())
			for cmd in commands:
				await process_frame
				if not cmd in h.zones:
					push_error("Missing command %d %s"%[i,cmd])
					quit(1)
					return
				var bounds = Rect2(Vector2.ZERO,viewport)
				for key in h.zones:
					var b:Rect2 = h.zones[key]
					min_size = minf(min_size,minf(b.size.x,b.size.y))
					if not bounds.encloses(b):
						push_error("Zone %s outside bounds"%key)
						quit(2)
						return
				h.push(h.zones[cmd].get_center())
				inputs += 1
				if h.game.latest!=cmd:
					push_error("Hit %s instead of %s"%[h.game.latest,cmd])
					quit(3)
					return
			if not demo.done or demo.skipped or h.game.page!="trail_reward" or h.game.saves!=old_saves+1:
				push_error("Not solved %d"%i)
				quit(4)
				return
		print("Passed ",viewport," ",Lock.DATA.size()," seals, min zone ", min_size)
	h.hide()
	print("Complete ",inputs," touch presses including hints, reset and skip cancellation")
	quit(1 if invalid else 0)
