extends SceneTree

var g
var e
var a
var errors:=[]
var count:=0
var cap:=OS.get_environment("CAPTURE")
var file:="user://forge17_%d.cfg"%Time.get_ticks_usec()

func _initialize():
	OS.set_environment("ECHO_QA","1")
	call_deferred("run")

func check(ok:bool,text:String):
	count+=1
	if not ok:
		if errors.size()<10:push_error(text)
		errors.append(text)

func wait_frame():
	await process_frame
	await process_frame

func snap(name:String):
	if cap=="" or DisplayServer.get_name()=="headless":return
	await wait_frame()
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png(cap+"/"+name+".png")

func tap(id:String):
	await wait_frame()
	var h=g.hud
	check(h.zones.has(id),"Missing %s on %s"%[id,g.page])
	if not h.zones.has(id):return
	for k in h.zones:
		var b:Rect2=h.zones[k]
		check(Rect2(Vector2.ZERO,h.size).encloses(b),"outside "+k)
		for k2 in h.zones:
			if k<k2:check(not b.intersects(h.zones[k2]),"overlap "+k+"/"+k2)
	var at:Vector2=h.zones[id].get_center()
	for down in [true,false]:
		var input=InputEventScreenTouch.new()
		input.index=4
		input.pressed=down
		input.position=at
		h._input(input)
	await wait_frame()

func spawn():
	g=load("res://world.tscn").instantiate()
	g.save_path=file
	root.add_child(g)
	g.set_process(false)
	g.set_physics_process(false)
	g.sound.set_enabled(false)
	e=g.gear
	a=e.temper
	await wait_frame()

func strike(perfect:bool):
	for i in 3:
		a.clock=acos(1.-2.*a.center(e))/2.4 if perfect else 0.
		g.command("gear_hit")

func run():
	await spawn()
	g.command("enter")
	g.command("gear_open")
	await tap("gear_forge")
	check(a.opened and a.bill(e).fail.contains("уровень"),"Cannot forge from starting materials")
	await tap("gear_start")
	check(not a.striking,"Level gate")
	g.town.data.xp=g.town.Growth.threshold(3)
	g.refresh_gear()
	await tap("gear_order")
	check(g.page=="tracker" and g.tracker.pin==g.tracker.Pin.FORGE17,"pinned order")
	var site=g.tracker.point()
	check(site!=null and g.wild.region(site)==1,"Hunt ore at the gnoll hill")
	await tap("track16_read")
	check(g.page=="workshop" and a.opened,"reopen from journal")
	e.materials.fill(1500)
	e.pearls=1200
	g.town.data.silver=9000
	await tap("gear_cut1")
	await tap("gear_part")
	check(g.crafting.selected=="bark","links to selected recipe")
	check(g.crafting.make("bark"),"prepare bark")
	g.crafting.back()
	await snap("forge")
	await tap("gear_start")
	var saved:Array=e.materials.duplicate()
	await tap("gear_hit")
	await tap("gear_back")
	check(saved==e.materials and g.crafting.stock("bark")==1 and g.town.data.silver==9000,"cancel is free")
	await tap("gear_forge")
	await tap("gear_cut1")
	await tap("gear_start")
	a.move(.59)
	await snap("hammer")
	var old_hp:float=g.max_hp
	for i in 3:
		a.clock=acos(1.-2.*a.center(e))/2.4
		await tap("gear_hit")
	check(e.worn[0]==1 and a.best[0] and a.cuts[0]==1 and a.order.is_empty(),"master craft")
	check(g.crafting.stock("bark")==0 and g.town.data.silver==8992 and g.max_hp==old_hp+8,"one payment and correct bonus")
	g.command("gear_hit")
	check(g.town.data.silver==8992,"stale hit costs nothing")
	await snap("blade")
	await tap("gear_grade2")
	await tap("gear_forge")
	check(a.bill(e).fail.contains("18"),"second level gate")
	g.town.data.xp=g.town.Growth.threshold(18)
	check(a.bill(e).fail.contains("Надень"),"practice gate")
	for k in 6:g.emit_event("gather" if k%2 else "kill",0,"1")
	check(a.practice[0]==6 and a.bill(e).fail.contains("заготовка"),"tested in combat and gathering")
	await tap("gear_back")
	await tap("gear_grade1")
	await tap("gear_forge")
	await tap("gear_cut2")
	g.crafting.bag.braid=1
	var before:int=g.town.data.silver
	await tap("gear_start")
	strike(false)
	check(a.cuts[0]==2 and a.best[0] and e.speed()>=.03 and e.health()==2 and g.max_hp==g.build.health()+g.town.bonus_health()+2+g.life.health()+g.wild.trade.health(),"reforge, replace effect and keep mark")
	check(g.town.data.silver==before-4 and a.practice[0]==6,"reforge preserves practice")
	await tap("gear_back")
	g.save_game()
	g.queue_free()
	await wait_frame()
	await spawn()
	check(g.has_save and e.worn[0]==1 and a.best[0] and a.cuts[0]==2,"cold reload")
	var cfg=ConfigFile.new()
	cfg.load(file)
	var codec=g.profiles.transfer
	var result=codec.decode(codec.encode(cfg))
	check(result!=null and result.get_value("forge17","practice")[0]==6,"hero code round trip")
	g.command("continue")
	g.town.data.xp=g.town.Growth.threshold(45)
	g.refresh_gear()
	g.command("gear_open")
	for line in 3:
		for slot in 4:
			g.command("gear_slot"+str(slot))
			g.command("gear_line"+str(line))
			for t in range(1,4):
				g.command("gear_grade"+str(t))
				if t>1:
					for k in a.FIELD[t-1]:a.gain(e,"kill")
				g.command("gear_forge")
				g.command("gear_cut"+str(slot%3))
				var part:String=a.bill(e).part
				check(g.crafting.recipes.has(part),"craftable "+part)
				g.crafting.bag[part]=1
				g.command("gear_start")
				check(a.striking,"Ready "+str([line,slot,t,a.bill(e).fail]))
				strike(true)
				check(e.worn[slot]==line*3+t and a.best[a.index(e)],"correct pattern")
	check(e.made.count(3)==12 and a.best.count(true)==36,"all 36 individual tier upgrades")
	g.command("gear_back")
	g.queue_free()
	await wait_frame()
	DirAccess.remove_absolute(ProjectSettings.globalize_path(file))
	print("FORGE17 ",count," checks, ",errors.size()," errors")
	quit(int(not errors.is_empty()))
