extends SceneTree

var g
var h
var checks:=0
var failed:=[]
var save:="user://assist16-%d.cfg"%Time.get_ticks_usec()
var cap:=OS.get_environment("CAPTURE")

func _initialize():
	OS.set_environment("ECHO_QA","1")
	call_deferred("begin")

func check(value:bool,label:String):
	checks+=1
	if not value:
		push_error(label)
		failed.append(label)

func frames():
	h.queue_redraw()
	await process_frame
	await process_frame

func snap(label:String):
	if cap=="" or DisplayServer.get_name()=="headless":return
	await frames()
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png(cap+"/"+label+".png")

func touch(pos:Vector2):
	for down in [true,false]:
		var event:=InputEventScreenTouch.new()
		event.index=4
		event.position=pos
		event.pressed=down
		h._input(event)

func press(key:String):
	await frames()
	check(h.zones.has(key),"missing "+key)
	if not h.zones.has(key):return
	var rect:Rect2=h.zones[key]
	for other in h.zones:
		if key!=other:check(not rect.intersects(h.zones[other]),key+" overlaps "+other)
	touch(rect.get_center())

func lock_on():
	g.quest_taken=true
	g.build.job=1
	g.build.preset()
	g.town.data.xp=4400
	g.spawn_stage(1)
	g.panel("")
	g.paths.selected=0
	g.hero.position=Vector3(0,0,10)
	g.mana=g.max_mana
	g.hp=g.max_hp
	g.state="idle"
	for i in g.foes.size():
		var foe=g.foes[i]
		foe.node.position=g.hero.position+[Vector3.LEFT*1.5,Vector3.RIGHT*3.,Vector3.FORWARD*3.,Vector3.BACK*5.][i]
		foe.hp=5000
		foe.maximum=5000
	g.update_camera(1.)
	await frames()
	var a=g.assist
	var near=g.foes[0]
	var far=g.foes[1]
	var point:Vector2=g.camera.unproject_position(far.node.position+Vector3.UP)
	touch(point)
	check(is_same(a.current(),far) and g.look_dir()==Vector2.RIGHT,"tap selects the intended opponent")
	await snap("assist-target")
	# The far-left enemy may overlap the floating stick origin. A drag must
	# move the character without selecting whoever happens to be under it.
	var left:Vector2=g.camera.unproject_position(g.foes[3].node.position+Vector3.UP)
	if left.x<minf(h.size.x*.42,540.) and left.y>h.size.y*.4:
		h.press(4,left)
		h.drag(4,left+Vector2(52,20))
		h.lift(4)
		check(is_same(a.current(),far),"drag on an enemy keeps the previous lock")
		touch(left)
		check(is_same(a.current(),g.foes[3]),"a short tap in the stick region selects")
		touch(point)
		check(is_same(a.current(),far),"switch targets by tapping")
	g.move_dir=Vector2.LEFT
	g.action(0)
	check(g.buffer_dir==Vector2.RIGHT and g.look_dir(Vector2.UP)==Vector2.UP,"explicit aim overrides locked attacks when steering")
	g.action(2)
	check(g.face==Vector2.LEFT,"can dodge away from a lock")
	g.state="idle"
	g.move_dir=Vector2.ZERO
	var p=g.paths
	p.arts.conductors[near.node.get_instance_id()]=true
	p.arts.charge_time=3.
	check(not p.empowered_ray(),"a different foe's charge cannot light the locked shot")
	check(p.cast(1) and far.hp<5000 and near.hp==5000,"lock overrides charged priority")
	check(p.arts.aim_targets(g,15,Vector2.LEFT)[0].node==near.node,"drag overrides lock")
	check(p.cast(0),"lightning cast")
	var effects:Array=g.effects.filter(func(e):return e.type=="lightning")
	check(effects.size()>=2 and effects[0].target==far.node,"first chain hop locks but retains neighbours")
	touch(point)
	check(a.current().is_empty(),"tap again releases")
	g.tap(point)
	far.node.position=Vector3(0,0,18.1)
	var mana:float=g.mana
	p.cd[1]=0.
	check(not p.cast(1) and g.mana==mana,"out-of-range selection cannot spend mana on another enemy")
	far.node.position=Vector3(0,0,-4.)
	a.step(.1)
	check(a.current().is_empty(),"distant target released")
	far.node.position=g.hero.position+Vector3.RIGHT*3.
	g.tap(point)
	far.veiled=true
	check(a.current().is_empty(),"veiled target released")
	far.veiled=false
	g.tap(point)
	far.dead=true
	check(a.current().is_empty(),"dead target released")
	far.dead=false
	g.tap(point)
	g.hero.position=Vector3(0,0,5.65)
	far.node.position=Vector3(4.,0,6.26)
	check(a.current().is_empty(),"bridge rail prevents lock")
	g.hero.position=Vector3(0,0,10)
	far.node.position=g.hero.position+Vector3.RIGHT*3.
	g.tap(point)
	g.reset_combat()
	check(a.current().is_empty(),"no lock after reset")

func travel():
	var w=g.wild
	var s=g.stable
	w.enter(w.START)
	await frames()
	check(not h.zones.has("assist_ride"),"no shortcut for an unowned mount")
	s.levels[1]=0
	s.levels[2]=0
	s.saddle=1
	s.tick(0.)
	var balance:int=g.town.data.silver
	await press("assist_ride")
	check(s.saddle==0 and not s.is_mounted(),"dismount in one press")
	var cfg:=ConfigFile.new()
	s.write(cfg)
	s.read_save(cfg)
	await press("assist_ride")
	check(s.saddle==1 and s.is_mounted() and g.town.data.silver==balance,"favourite survives reload without another purchase")
	await snap("assist-ride")
	var foe=g.spawn_enemy("knight",3.,6.)
	foe.active=true
	g.command("assist_ride")
	check(s.saddle==1,"no instant transport during an attack")
	w.navigate(w.center(1),true)
	w.follow(w.pos(),.016)
	check(w.travel_target==null and g.destination==null,"aggro interrupts quest navigation")
	foe.active=false
	w.navigate(w.center(1),true)
	w.follow(w.pos(),.016)
	check(w.travel_target!=null and g.destination!=null,"resume to the objective")
	g.move_dir=Vector2.LEFT
	w.follow(w.pos(),.016)
	check(w.travel_target==null and g.destination==null,"steering cancels navigation")
	g.move_dir=Vector2.ZERO
	var chest:={}
	for i in range(-18,19):
		chest=w.salvage_site(Vector2i(i,-8))
		if not chest.is_empty() and chest.pearls==1:break
	if chest.is_empty() or chest.pearls!=1:
		check(false,"missing common flotsam")
		return
	w.enter(chest.pos)
	var stock:int=g.gear.pearls
	w.navigate(chest.pos+Vector2(0,5),true)
	g.state="run"
	w.since_scan=0.
	w.tick(1./60.)
	check(w.sail() and g.gear.pearls==stock+1 and w.travel_target!=null,"collect a passing pearl without interrupting the voyage")
	w.use(chest.key)
	check(g.gear.pearls==stock+1,"double claim rejected")
	await frames()
	check(not h.zones.has("assist_ride"),"mount unavailable at sea")

func gear():
	var e=g.gear
	var b=g.bag
	for slot in 4:
		e.made[e.design(slot,2)]=3
		e.worn[slot]=9
	e.made[e.design(0,0)]=3
	e._stats=e.bonuses(e.worn)
	g.command("bag_open")
	g.command("bag_tab3")
	var before:Array=e.worn.duplicate()
	var selected:Dictionary=b.list_items()[0]
	var preview:Dictionary=b.compare(selected)
	check(before==e.worn and preview.changed==-1 and preview.line==2,"preview detects loss of full set without mutating equipment")
	check(preview.before[4]==20 and preview.after[4]==10,"sailing set bonuses previewed")
	await snap("assist-bag")
	await press("bag_use")
	check(e.worn[0]==selected.id and e.bonuses(e.worn)==preview.after.slice(0,4),"real outfit matches preview")
	var return_piece:Dictionary=b._piece(0,9)
	check(b.compare(return_piece).changed==1,"restoring a set previews the unlock")
	g.command("bag_back")

func begin():
	g=load("res://world.tscn").instantiate()
	g.save_path=save
	root.add_child(g)
	g.set_process(false)
	g.set_physics_process(false)
	g.sound.set_enabled(false)
	g.draft.preset()
	g.command("enter")
	h=g.hud
	h.touch=true
	await lock_on()
	await travel()
	await gear()
	g.queue_free()
	await process_frame
	for path in [save,save+".profiles"]:
		DirAccess.remove_absolute(ProjectSettings.globalize_path(path))
	print("ASSIST16 ",checks," checks, ",failed.size()," failures")
	quit(int(not failed.is_empty()))
