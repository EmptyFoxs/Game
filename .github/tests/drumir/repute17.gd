extends SceneTree

var g
var r
var n
var checks:=0
var errors:=[]
var file:="user://repute17_%d.cfg"%Time.get_ticks_usec()
var cap:=OS.get_environment("CAPTURE")

func _initialize():
	OS.set_environment("ECHO_QA","1")
	call_deferred("run")

func check(ok:bool,label:String):
	checks+=1
	if ok:return
	if errors.size()<8:push_error(label)
	errors.append(label)

func frames():
	g.hud.queue_redraw()
	await process_frame
	await process_frame

func snap(label:String):
	if cap.is_empty() or DisplayServer.get_name()=="headless":return
	await frames()
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png(cap+"/repute17_"+label+".png")

func tap(key:String):
	await frames()
	var h=g.hud
	check(h.zones.has(key),"Missing "+key+" on "+g.page)
	if not h.zones.has(key):return
	for k in h.zones:
		var rect:Rect2=h.zones[k]
		check(Rect2(Vector2.ZERO,h.size).encloses(rect),"Outside "+k)
		for other in h.zones:
			if k<other:check(not rect.intersects(h.zones[other]),"Overlap "+k+" "+other)
	var pos:Vector2=h.zones[key].get_center()
	for down in [true,false]:
		var event:=InputEventScreenTouch.new()
		event.pressed=down
		event.position=pos
		event.index=1
		h._input(event)
	await frames()

func walk():
	for k in 870:
		g.step(1./60.)
		if g.page!="":break
	check(g.page=="residents" and n._near(n.current),"Walk to live artisan")

func spawn():
	g=load("res://world.tscn").instantiate()
	g.save_path=file
	root.add_child(g)
	g.set_process(false)
	g.set_physics_process(false)
	g.sound.set_enabled(false)
	g.hud.touch=true
	n=g.residents
	r=g.repute17
	await frames()

func migration():
	var c:=ConfigFile.new()
	var all_jobs:={}
	for i in g.wild.count():
		for stage in 4:
			g.life.reputation[i]=g.life.RENOWN[stage]
			check(r.rank(i)==stage and r.pending(i)==(stage>0),"Renown threshold "+str(stage))
		var offers:={}
		for j in 4:
			var id:int=i*4+j
			offers[r.stock_ids[id]]=true
			all_jobs[r.People.job(id)]=true
			check(r.voice(id)!="" and r.gift(id)!="" and r.amount(id)>0,"Local artisan "+str(id))
		check(offers.size()==4,"Distinct gifts per city")
	check(all_jobs.size()==12,"All professions")
	r.read_save(c)
	check(g.life.reputation[0]==16 and r.pending(0) and r.claimed.count(0)==36,"Old saves retain standing")
	c.set_value("repute17","area",100)
	c.set_value("repute17","slot","other")
	c.set_value("repute17","claimed",[100,"yes",1,2,3,-1])
	c.set_value("repute17","memory",[100,{"id":1},-3])
	c.set_value("repute17","debt",[3,1,0,"no"])
	r.read_save(c)
	check(r.area==0 and r.slot==0 and r.claimed.slice(0,6)==[0,0,1,2,3,0],"Bad ranks ignored")
	check(r.memory.count(0)==36 and r.debt.count(0)==35 and r.debt[1]==1,"Malformed reactions ignored")
	r.fresh()
	g.life.reputation.fill(0)
	check(r.claimed.count(0)==36 and r.debt.count(0)==36 and not r.pending(0),"New hero")


func smith():
	var t=g.town
	var x=t.data
	g.hero.position=g.floor_pos(t.SPOTS.smith)
	t.talk("smith")
	check(g.page=="talk" and t.speaker=="smith","Real smith")
	var start:Array=g.gear.materials.duplicate()
	await tap("buy_armor")
	check(x.silver==2 and x.armor==1 and x.weapon==0 and g.gear.materials==start,"One introductory lining costs ten")
	x.silver=500
	await tap("buy_weapon")
	check(x.silver==500 and x.weapon==0 and t.smith_order=="" and t.smith_level("weapon")==4,"No second early upgrade")
	x.xp=t.Growth.threshold(4)
	var old_job:int=g.build.job
	for role in 3:
		g.build.job=role
		check(t.smith_parts("weapon").values().reduce(func(a,b):return a+b)==6,"Six raw materials per class")
	g.build.job=old_job
	g.gear.materials.fill(9)
	var recipe:Dictionary=t.smith_parts("weapon")
	var id:int=recipe.keys()[0]
	await tap("buy_weapon")
	check(t.smith_order=="weapon" and x.silver==500,"Confirm job before spending")
	g.gear.materials[id]=0
	await tap("buy_weapon")
	check(x.weapon==0 and x.silver==500 and t.smith_order=="","Stock rechecked on confirm")
	g.gear.materials.fill(9)
	await tap("buy_weapon")
	await tap("buy_weapon")
	check(x.weapon==1 and x.silver==482 and g.gear.materials[id]==9-recipe[id],"Rank I atomic debit")
	x.xp=t.Growth.threshold(16)
	g.life.goods=[2,1,0]
	await tap("buy_weapon")
	await tap("buy_weapon")
	check(g.life.goods==[0,0,0] and x.weapon==2 and x.silver==434,"Forged ingots and cloth paid for II")
	g.life.goods=[4,2,2]
	g.command("buy_weapon")
	check(t.smith_order=="" and t.smith_level("weapon")==36,"III requires level 36")
	x.xp=t.Growth.threshold(36)
	t.talk("smith")
	await snap("forge")
	await tap("buy_weapon")
	await tap("buy_weapon")
	g.command("buy_weapon")
	check(x.weapon==3 and g.life.goods==[0,0,0] and x.silver==338,"III, no duplicate")
	g.life.goods=[1,2,0]
	g.command("buy_armor")
	g.command("buy_armor")
	check(x.armor==2 and g.life.goods==[0,0,0],"Armor II uses extra cloth")
	g.life.goods=[2,4,2]
	g.command("buy_armor")
	g.command("buy_armor")
	check(x.armor==3 and g.life.goods==[0,0,0] and x.silver==194,"Armor III")
	var saved:=ConfigFile.new()
	check(saved.load(file)==OK and saved.get_value("city","armor",0)==3 and saved.get_value("city","weapon",0)==3,"Tempering saved")
	g.command("resume")

func run():
	await spawn()
	g.draft.preset()
	g.command("enter")
	migration()
	await smith()
	g.life.reputation[0]=16
	g.emit_event("siege",0,"defend")
	check(r.memory[0]==r.Memory.DEFEND and r.voice(2).contains("ворота"),"Siege witnesses")
	g.command("heirs")
	await tap("repute17")
	await tap("repute17:prev")
	check(r.area==g.wild.count()-1 and not g.hud.zones.has("repute17:meet"),"No remote route")
	g.command("repute17:meet")
	check(g.page=="repute17","Remote command rejected")
	await tap("repute17:here")
	await tap("repute17:select2")
	check(r.selected()==2,"Choose herb gatherer")
	await snap("reputation")
	await tap("repute17:pin")
	check(g.page=="tracker" and g.tracker.pin==g.tracker.Pin.REPUTE17,"Tracker pin")
	check(g.tracker.point()==g.wild.center(0)+g.locals.DOOR,"Shared map and journal marker")
	g.command("repute17")
	await tap("repute17:meet")
	walk()
	check(n.current==2 and n.subject==3 and n.street.walkers[2].actor.standing==3,"Hero receives a bow and an offer")
	await snap("gift")
	var before:int=g.gear.stock(3)
	g.command("people_pledge_0_1")
	check(r.claimed[0]==0,"Wrong resident rejected")
	await tap("people_pledge_2_1")
	g.command("people_pledge_2_1")
	check(r.claimed[0]==1 and g.gear.stock(3)==before+2,"Grant paid exactly once")
	await tap("people_trust")
	g.command("people_pledge_2_1")
	check(r.claimed[0]==1,"Stale rank rejected")
	g.politics.damage[0]=27
	var old:int=g.realm.stores[0]
	await tap("people_stock_2_2")
	g.command("people_stock_2_2")
	check(r.claimed[0]==2 and g.gear.stock(3)==before+2,"No personal supply for repair")
	check(g.politics.damage[0]==17 and g.realm.stores[0]==old+2,"Actual city repair and stock")
	g.command("people_trust")
	n.remote=true
	g.command("people_pledge_2_3")
	n.remote=false
	check(r.claimed[0]==2,"Remote visit cannot collect")
	g.emit_event("caravan",0,"raid")
	g.command("people_pledge_2_3")
	check(r.claimed[0]==2 and r.debt[0]==2 and r.mood(0)<0 and r.debt[1]==0,"Robbery closes only local gifts")
	g.emit_event("friend",1,"6")
	check(r.debt[0]==2,"Cannot repay out of region")
	g.emit_event("contract",0,"gather")
	check(r.debt[0]==1,"A contract helps")
	g.command("people_back")
	g.step(.03)
	check(n.street.walkers[2].actor.standing<0,"Hostile gesture")
	g.save_game()
	var cfg:=ConfigFile.new()
	check(cfg.load(file)==OK,"Save")
	var transfer=preload("res://profiles/transfer.gd").new()
	var imported=transfer.decode(transfer.encode(cfg))
	check(imported!=null and imported.has_section("repute17"),"Transfer retains standing")
	g.queue_free()
	await process_frame
	await process_frame
	await spawn()
	g.command("continue")
	check(r.claimed[0]==2 and r.debt[0]==1 and r.slot==2 and r.area==0,"Per-hero memory and marker")
	g.emit_event("friend",0,"1")
	check(r.debt[0]==0 and r.memory[0]==r.Memory.FORGIVEN,"Redeemed by two deeds")
	g.emit_event("caravan",0,"raid")
	g.emit_event("caravan",0,"rescue")
	check(r.debt[0]==0,"Escort forgives a raid")
	g.domain.heat[0]=30.
	check(not r.pending(0),"Warrant still blocks rewards")
	g.domain.heat[0]=0.
	g.life.reputation[0]=8
	check(not r.pending(0),"Rank loss cannot replay gifts")
	g.life.reputation[0]=16
	g.command("repute17")
	g.command("repute17:select1")
	g.command("repute17:meet")
	walk()
	check(n.current==1 and r.pending(0),"Switch supplier at third tier")
	var leather:int=g.gear.stock(2)
	await tap("people_pledge_1_3")
	check(g.gear.stock(2)==leather+4 and r.claimed[0]==3,"Max reward paid once")
	check(r.objective().done and r.objective().point==null and not r.pending(0),"Completed journal route")
	g.emit_event("watch17",0,"defeat")
	check(r.memory[0]==r.Memory.DEFEAT and r.claimed[0]==3,"Defeat changes speech only")
	g.queue_free()
	await process_frame
	await process_frame
	DirAccess.remove_absolute(ProjectSettings.globalize_path(file))
	print("REPUTE17  %d checks   %d failures"%[checks,errors.size()])
	quit(1 if not errors.is_empty() else 0)
