extends SceneTree

var g
var c
var failed:=0

func _initialize():
	OS.set_environment("ECHO_QA","1")
	call_deferred("begin")

func check(ok:bool,label:String):
	if not ok:
		failed+=1
		push_error("Crafting: "+label)

func tap(key:String):
	for i in 2:await process_frame
	if not g.hud.zones.has(key):
		check(false,"missing button "+key+" in "+g.page)
		return
	var box:Rect2=g.hud.zones[key]
	var view:=Rect2(Vector2.ZERO,g.hud.size)
	check(view.encloses(box),"off screen "+key)
	for other in g.hud.zones:
		if other!=key:check(not box.intersects(g.hud.zones[other]),key+" overlaps "+other)
	for down in [true,false]:
		var touch:=InputEventScreenTouch.new()
		touch.index=0
		touch.position=box.get_center()
		touch.pressed=down
		g.hud._input(touch)

func supplies():
	g.gear.materials.fill(500)
	g.life.goods.fill(500)
	g.gear.pearls=500

func begin():
	g=load("res://world.tscn").instantiate()
	g.save_path="user://craft_test_%d.cfg"%Time.get_ticks_usec()
	root.add_child(g)
	g.set_process(false)
	g.set_physics_process(false)
	g.sound.set_enabled(false)
	g.draft.preset()
	g.command("enter")
	g.command("bag_open")
	g.command("bag_craft")
	c=g.crafting
	check(g.page=="crafting" and c.recipes.size()==36,"entry from bag and recipe count")
	for key in c.P.RAW+c.P.GOODS:
		check(c.source(key)!="","source for "+key)
	await tap("craft_filter")
	await process_frame
	await process_frame
	check(not g.hud.zones.has("craft_row:dew") and c.only_ready,"availability filter")
	await tap("craft_filter")
	await tap("craft_row:tea")
	await tap("craft_make")
	check(c.stock("tea")==1,"first item available to a fresh character")
	var before=g.gear.materials.duplicate()
	check(not c.make("thunder") and not c.make("unknown") and not c.make("tea",-1),"invalid requests")
	check(before==g.gear.materials,"failed transaction preserves inventory")
	g.hp=g.max_hp
	c.use("tea")
	check(c.stock("tea")==1,"no waste when healthy")
	g.hp=10.
	g.bag.belt="tea"
	await tap("craft_use")
	check(g.bag.lock==2. and g.bag.belt=="","shared belt lock")
	check(c.stock("tea")==0 and g.hp>10. and c.medicine==5.,"healing")
	c.tick(8.)
	check(c.medicine==5.,"paused in menu")
	supplies()
	await tap("craft_group:1")
	await tap("craft_row:thunder")
	var p=c.plan("thunder",1,true)
	check(p.cost=={"ore":1,"wood":3,"crystal":1,"essence":1,"ingot":1},"shared ingredient costs")
	check(p.extra.get("base")==1 and p.extra.get("coal")==1 and p.extra.get("aether")==1,"intermediate surplus")
	await tap("craft_qty:5")
	await tap("craft_chain")
	check(not c.make("thunder",5,false),"manual mode requires actual parts")
	await tap("craft_need:ember")
	check(c.selected=="ember","ingredient link")
	await tap("craft_back")
	check(c.selected=="thunder" and c.batch==5 and not c.chain,"recipe navigation")
	await tap("craft_chain")
	await tap("craft_make")
	check(c.stock("thunder")==5 and c.stock("ore")==495 and c.stock("ingot")==495,"batch and local goods")
	await tap("craft_back")
	check(g.page=="bag","back to bag")
	c.open()
	c.fresh()
	c.make("stone")
	g.bag.belt="stone"
	c.make("ember")
	check(g.bag.belt=="","unpin spent ingredient")
	c.fresh()
	for id in c.recipes:
		var old:int=c.stock(id)
		var count:int=c.output(id)
		check(c.make(id) and c.stock(id)==old+count,"recipe "+id)
		if c.group[id]==4:check(not c.make(id),"unique "+id)
		check(c.title(id)!="" and c.description(id)!="","description "+id)
	check(c.unlocked.size()==36,"discovery")
	check(c.output("bandage")==2 and c.output("dust")==3 and c.output("aether")==3,"permanent yields")
	check(c.duration("thunder")==270 and c.duration("spring")==120,"permanent duration boosts")
	for item in c.items():
		check(item.count>0 and item.usable==(c.group[item.id]<4),"bag visibility "+item.id)
	for id in ["stone","thunder","wall","sail","harvester","balm","spring","prism","mist","tea"]:
		check(c.make(id,2),"restock "+id)
		c.use(id)
		check(not c.bad,"first use "+id)
	check(is_equal_approx(c.power(),.2) and is_equal_approx(c.armor(),.2) and is_equal_approx(c.speed(),.2) and c.harvest_bonus()==2,"distinct bonuses")
	check(not c.buffs.has("stone") and c.medicine==3.,"upgraded damage and flask bag")
	var held=c.bag.duplicate()
	for id in ["stone","thunder","mist","tea","mortar","aether"]:c.use(id)
	check(held==c.bag,"no stacking or duplicate use")
	var cfg:=ConfigFile.new()
	c.write(cfg)
	c.fresh()
	c.read_save(cfg)
	check(c.unlocked.size()==36 and c.bag==held and c.shield==60. and c.medicine==3. and c.buffs.get("thunder")==270.,"save roundtrip")
	g.panel("")
	g.hp=10.
	g.mana=2.
	g.powder_cd=10.
	g.cooldown.fill(10.)
	c.tick(2.)
	check(g.hp==14. and g.mana==8. and g.invulnerable>0. and is_equal_approx(g.powder_cd,9.4),"regen, veil and haste")
	c.tick(4.)
	c.use("mist")
	check(c.bad and c.shield==54.,"veil cooldown")
	c.tick(300.)
	check(c.effects().is_empty() and c.power()==0. and c.harvest_bonus()==0,"expiration")
	g.panel("crafting")
	for id in ["surge","flash","echo","reserve","ambrosia"]:
		check(c.make(id),"craft instant "+id)
	g.panel("")
	g.powder_cd=10.
	g.cooldown.fill(6.)
	c.use("flash")
	check(g.powder_cd==0. and g.cooldown[3]==6.,"powder only")
	c.use("echo")
	check(g.cooldown[3]==0. and g.cooldown[0]==6.,"shadow only")
	c.use("surge")
	check(g.cooldown.max()==0.,"reset all skills")
	g.potions=0
	c.use("reserve")
	check(g.potions==3+g.town.data.bag,"refill flasks")
	g.hp=5.
	g.mana=2.
	c.use("ambrosia")
	check(g.hp==g.max_hp and g.mana==g.max_mana,"restore both")
	c.read_save(ConfigFile.new())
	check(c.items().is_empty() and c.unlocked.is_empty(),"old saves")
	cfg.set_value("crafting","bag",{"mist":-3,"needle":33,"unknown":9})
	cfg.set_value("crafting","buffs",{"thunder":99999,"abc":"bad","tea":999})
	c.read_save(cfg)
	check(c.bag=={"needle":1} and c.buffs=={"thunder":240.},"invalid save normalization")
	DirAccess.remove_absolute(ProjectSettings.globalize_path(g.save_path))
	g.queue_free()
	await process_frame
	print("CRAFTING failures=",failed)
	quit(0 if failed==0 else 1)
