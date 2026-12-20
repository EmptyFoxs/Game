extends SceneTree
var g
var failures:=[]
var checks:=0
var file:="user://bag_user_"+str(Time.get_ticks_usec())+".cfg"
func _initialize():
	OS.set_environment("ECHO_QA","1")
	call_deferred("begin")
func check(ok:bool,what:String):
	checks+=1
	if not ok:
		failures.append(what)
		push_error(what)
func frame():
	await process_frame
	await process_frame
func tap(key:String):
	await frame()
	var h=g.hud
	var areas:Dictionary=h.zones
	check(areas.has(key),"missing "+key+" in "+g.page)
	if not areas.has(key):return
	var region:Rect2=areas[key]
	check(Rect2(Vector2.ZERO,h.size).encloses(region),"outside "+key)
	check(region.size.y>=51 and region.size.x>=64,"small "+key)
	for name in areas:
		if key!=name:check(not region.intersects(areas[name]),"overlap "+name+" and "+key+" in "+g.page)
	for pressed in [true,false]:
		var e=InputEventScreenTouch.new()
		e.pressed=pressed
		e.position=region.get_center()
		e.index=0
		h._input(e)
	await frame()
func begin():
	g=load("res://world.tscn").instantiate()
	g.save_path=file
	root.add_child(g)
	g.set_process(false)
	g.set_physics_process(false)
	g.sound.set_enabled(false)
	g.draft.preset()
	g.command("enter")
	g.hud.touch=true
	var start:int=g.potions
	await tap("bag_open")
	check(g.page=="bag" and paused,"inventory pauses")
	await tap("bag_use")
	check(g.potions==start,"full health no loss")
	g.hp=21.
	await tap("bag_use")
	check(g.potions==start-1 and g.hp==95.,"heal")
	await tap("bag_tab3")
	await tap("bag_equip_empty")
	check(g.page=="workshop","equip shortcut")
	await tap("gear_back")
	g.gear.materials=[14,20,20,6,9,10]
	g.gear.pearls=2
	g.gear.made[1]=2
	await tap("bag_item0")
	await tap("bag_use")
	check(g.gear.worn[0]==5,"wear strongest owned tier")
	await tap("bag_use")
	check(g.gear.worn[0]==0,"remove")
	await tap("bag_craft")
	check(g.page=="crafting","recipe book")
	await tap("craft_make")
	check(g.crafting.stock("tea")==1 and g.gear.stock(1)==19,"crafted from existing inventory")
	await tap("craft_back")
	await tap("bag_tab1")
	await tap("bag_item1")
	await tap("bag_pin")
	check(g.bag.belt=="tea","pinned remedy")
	g.life.relics[0]=1
	g.life.goods=[1,3,7]
	await tap("bag_tab3")
	await tap("bag_item1")
	await tap("bag_use")
	check(g.life.relics[0]==2 and g.weapon_bonus>.05,"relic")
	await tap("bag_tab0")
	await tap("bag_next")
	check(g.bag.selected==12,"page two")
	await tap("bag_prev")
	await tap("bag_back")
	check(g.page=="" and not paused,"back in town")
	var code:String=g.profiles.export_hero(0)
	var cfg=g.profiles.transfer.decode(code)
	check(cfg!=null and cfg.get_value("bag","belt","")=="tea","code stores belt")
	g.load_profile()
	check(g.bag.belt=="tea" and g.crafting.stock("tea")==1,"reload")
	g.hp=50.
	await frame()
	# The gate marker used to intercept belt taps on 16:9 and 4:3 screens.
	var bag_rect:Rect2=g.hud.zones["bag_open"]
	var belt_rect:Rect2=g.hud.zones["belt_use"]
	check(bag_rect.get_center().y==belt_rect.get_center().y and belt_rect.position.x>bag_rect.end.x,"belt next to bag")
	await tap("belt_use")
	check(g.hp>50. and g.crafting.stock("tea")==0 and g.bag.belt=="","one use")
	g.command("belt_use")
	check(g.crafting.stock("tea")==0,"no duplicate")
	g.wild.enter(g.wild.START)
	await tap("bag_open")
	await tap("bag_back")
	g.locals.enter(0,"city")
	await tap("bag_open")
	check(g.locals.kind=="city" and g.page=="bag","district bag")
	await tap("bag_back")
	g.locals.enter(13,"dungeon")
	await tap("bag_open")
	check(g.locals.hostile() and g.page=="bag","dungeon bag")
	await tap("bag_back")
	g.locals.enter(7,"siege")
	await tap("bag_open")
	check(g.siege.active and g.page=="bag","siege bag")
	await tap("bag_back")
	check(g.siege.active and g.page=="","resume siege")
	g.queue_free()
	await frame()
	DirAccess.remove_absolute(ProjectSettings.globalize_path(file))
	print("SATCHEL ",checks," checks, ",failures.size()," failures")
	quit(0 if failures.is_empty() else 1)
