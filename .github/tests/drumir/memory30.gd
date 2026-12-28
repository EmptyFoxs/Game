extends "souls17.gd"

func charge(f:Dictionary)->float:
	g.hp=g.max_hp*.5
	s.pulses[6]=0
	for j in 2:
		check(is_equal_approx(s.resonate(6,f,100.),104.),"No early damage")
		check(is_equal_approx(g.hp,g.max_hp*.5),"No early healing")
	return s.resonate(6,f,100.)

func run():
	path="user://memory30-%d.cfg"%Time.get_ticks_usec()
	g=load("res://world.tscn").instantiate()
	g.save_path=path
	root.add_child(g)
	g.set_process(false)
	g.set_physics_process(false)
	g.sound.set_enabled(false)
	h=g.hud
	m=g.retinue
	s=g.souls17
	var mem=s.memory
	g.draft.preset()
	g.command("enter")
	g.spawn_stage(1)
	g.panel("")
	g.grace=0.
	var first:=prey("worker",2)
	s.fallen(first)
	var id:int=mem.origin[1]
	check(id>0 and mem.species(s,1)=="Гнол" and s.dry==0,"Remember first capture once")
	var life:String=mem.scene(1)
	prey("guard",12)
	prey("guard",15)
	check(s.sources[1]=="guard" and mem.origin[1]==id and mem.scene(1)==life,"Upgrade keeps first life")
	prey("archer",8)
	prey("shaman",9)
	g.paths.swap_lock=0.
	g.panel("heirs")
	await tap("souls17")
	await tap("souls17:companions")
	await tap("ret15_call")
	g.town.data.silver=72
	g.gear.materials[0]=6
	for piece in 3:await tap("ret15_gear")
	check(m.armor==3 and g.gear.stock(0)==0,"Full forged armour")
	await tap("ret15_back")
	await tap("souls17:1")
	await tap(s.apply_key())
	var f:Dictionary=g.spawn_enemy("knight",0.,5.)
	var money:int=g.town.data.silver
	var dust:int=s.dust
	check(dust==2,"Two replacements fund both later recuts")
	check(s.links[6]==1 and s.cuts[6]==1 and m.active==6,"Bear carries shield")
	check(is_equal_approx(charge(f),104.) and is_equal_approx(g.hp,g.max_hp*.5),"Original pulse")
	await tap("souls17:memory")
	await snap("memory30")
	check(mem.calls==[0,0,0] and not h.zones.has(s.apply_key()),"Reading makes no choice")
	var old_key:String=mem.key(1,2)
	g.paths.swap_lock=1.
	await tap(old_key)
	check(mem.calls[1]==0 and not s.note.is_empty(),"Combat lock")
	g.paths.swap_lock=0.
	s.pulses[6]=2
	await tap(mem.key(1,1))
	s.act(old_key)
	check(mem.calls==[0,1,0] and s.pulses[6]==2,"No stale input or charge reset")
	check(is_equal_approx(charge(f),104.) and is_equal_approx(g.hp,g.max_hp*.505),"Home heals on third hit")
	await tap(mem.key(1,2))
	check(is_equal_approx(charge(f),112.) and is_equal_approx(g.hp,g.max_hp*.5),"Same stone, different response")
	await tap("souls17:close_memory")
	s.act(mem.key(1,0))
	check(mem.calls[1]==2 and s.links[6]==1 and s.cuts[6]==1 and s.dust==dust and g.town.data.silver==money and m.armor==3 and g.gear.stock(0)==0,"No hidden action, recut or payment")
	# The previous tap must have saved this without any explicit test save.
	var cfg:=ConfigFile.new()
	check(cfg.load(path)==OK,"Saved choice")
	var transfer=g.profiles.transfer
	var code:String=transfer.encode(cfg)
	var dec=transfer.decode(code)
	check(code.begins_with("DR28.") and dec!=null,"DR28 transfer")
	s.fresh()
	check(mem.origin==[0,0,0] and mem.calls==[0,0,0] and not mem.opened,"Profile reset")
	if dec!=null:
		m.read_save(dec)
		s.read_save(dec)
		check(mem.scene(1)==life and mem.calls==[0,2,0] and s.links[6]==1 and s.dust==dust,"Restored memory and binding")
		check(m.armor==3 and m.active==6 and m.roster==1<<6,"Armour and unique active bear survive")
		check(is_equal_approx(charge(f),112.),"Restored combat")
		g.panel("")
		m.step(.05)
		f.active=true
		f.hp=9000.
		f.maximum=f.hp
		var hits:=[]
		for j in 3:
			var before:float=f.hp
			check(m._hit(f,Vector2(0,4),100.),"Strike by equipped bear")
			hits.append(before-f.hp)
		check(hits[2]>hits[1] and s.pulses[6]==0,"Real third hit boosted")
		g.panel("souls17")
		g.paths.swap_lock=0.
		await tap("souls17:2")
		await tap(s.apply_key())
		check(s.links[6]==2 and mem.calls==[0,2,0] and s.dust==dust-1,"Only normal recut price")
		check(is_equal_approx(charge(f),104.),"Other stone does not inherit the previous call")
		await tap("souls17:1")
		await tap(s.apply_key())
		check(is_equal_approx(charge(f),112.) and s.dust==dust-2 and m.armor==3,"Relink remembers call and armour")
		await tap("souls17:memory")
		await tap(mem.key(1,0))
		check(is_equal_approx(charge(f),104.) and is_equal_approx(g.hp,g.max_hp*.5),"Silence restores original")
		await tap("souls17:close_memory")
	cfg.set_value("souls17","memory30_origin1",mem.origin[2])
	cfg.set_value("souls17","memory30_call1",2)
	cfg.set_value("souls17","memory30_call2","1")
	s.read_save(cfg)
	check(mem.origin[1]<0 and mem.calls==[0,0,0],"No forged or malformed bonus")
	for k in 3:
		cfg.erase_section_key("souls17","memory30_origin%d"%k)
		cfg.erase_section_key("souls17","memory30_call%d"%k)
	var old=transfer.decode(transfer.encode(cfg))
	check(old!=null,"Legacy DR28")
	if old!=null:
		s.read_save(old)
		check(mem.species(s,1)=="Страж" and mem.origin[1]<0 and mem.calls==[0,0,0] and s.links[6]==1,"Legacy source only, no automatic choice")
		check(is_equal_approx(charge(f),104.),"Legacy combat")
	var lines:={}
	for role in mem.ROLES:
		if role=="":continue
		var k:int=s.family(role)
		mem.fresh()
		mem.capture(k,role)
		check(not lines.has(mem.scene(k)) and mem.scene(k)!="","Unique memory "+role)
		lines[mem.scene(k)]=true
		var text:String="«"+mem.scene(k)+"»"
		check(h.BODY.get_string_size(text,HORIZONTAL_ALIGNMENT_LEFT,-1,26).x<=1650,"Mobile text "+role)
	g.queue_free()
	await process_frame
	for file in [path,path+".profiles"]:DirAccess.remove_absolute(ProjectSettings.globalize_path(file))
	print("MEMORY30 ",checks," checks, ",errors," failures")
	quit(1 if errors>0 else 0)
