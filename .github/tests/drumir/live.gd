extends "res://world.gd"

# A disposable character in a separate Web memory filesystem.
func _ready():
	save_path="user://light22-sandbox.cfg"
	super()
	var settings=JavaScriptBridge.get_interface("window").lightPreview
	draft.job=clampi(int(settings.job),0,2)
	draft.preset()
	command("enter")
	var zone:=str(settings.zone)
	if zone=="bridge":
		quest_taken=true
		spawn_stage(1)
		panel("")
	elif zone=="forest":wild.enter(wild.center(4)+Vector2(34.,-23.))
	elif zone.begins_with("land"):
		var id:=clampi(int(zone.substr(4)),0,wild.count()-1)
		wild.enter(wild.center(id)+Vector2(3.,9.))
	elif zone.begins_with("city"):
		locals.enter(clampi(int(zone.substr(4)),0,wild.count()-1),"city")
	elif zone.begins_with("dungeon"):
		locals.enter(clampi(int(zone.substr(7)),0,wild.count()-1),"dungeon")
	quality=clampi(int(settings.quality),0,2)
	display16.shadow_mode=clampi(int(settings.shadows),0,2)
	display16.adaptive=bool(settings.automatic)
	display16.rate=30
	display16.reset()
	watch.elapsed=fposmod(int(settings.hour)*20.-192.-wild.travel_time,480.)
	tune_rendering()
	watch.tick(.01)
	if wild.active:wild.climate._forecast(.016,true)
	update_camera(1.)
	grace=5.
	print("LIGHT22 ",zone," ",quality," ",display16.shadow_mode," ",build.job," ",watch.clock())
