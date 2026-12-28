extends "memory30.gd"

func strikes(foe:Dictionary)->float:
	s.pulses[6]=0
	var once:=0.
	for j in 3:
		var before:float=foe.hp
		foe.breach=0.
		g.counter_time=0.
		check(m._hit(foe,Vector2(0,4),100.),"equipped bear lands a strike")
		once=before-foe.hp
	return once

func run():
	root.size=Vector2i(640,360)
	path="user://awakening30-%d.cfg"%Time.get_ticks_usec()
	g=load("res://world.tscn").instantiate()
	g.save_path=path
	root.add_child(g)
	g.set_process(false)
	g.set_physics_process(false)
	g.sound.set_enabled(false)
	h=g.hud
	m=g.retinue
	s=g.souls17
	var memory=s.memory
	g.draft.preset()
	g.command("enter")
	g.spawn_stage(1)
	g.panel("")
	g.grace=0.
	s.fallen(prey("worker",2))
	var first:String=memory.scene(1)
	s.levels[1]=15
	s.links[6]=1
	s.cuts[6]=1
	m.roster=1<<6
	m.active=6
	m.step(.05)
	var foe:Dictionary=g.spawn_enemy("knight",0.,5.)
	g.paths.swap_lock=0.
	foe.active=true
	foe.hp=9000.
	foe.maximum=foe.hp
	g.panel("souls17")
	s.view=1
	await tap("souls17:memory")
	check(memory.capture_memory(1).contains("двух"),"capture withheld until two replies")
	await tap(memory.key(1,1))
	await tap("souls17:close_memory")
	g.panel("")
	var home:float=g.max_hp*.5
	for i in range(1,memory.GROWTH+1):
		g.hp=home
		strikes(foe)
		check(memory.shelter[1]==i and memory.pursuit[1]==0 and memory.ward==0.,"one distinct reply on every third strike")
	check(memory.capture_memory(1)==memory.CAPTURE[1],"known capture after spending time with soul")
	g.hp=home
	strikes(foe)
	check(memory.ward>0. and memory.ward_time==5. and g.hp>home,"mature shelter")
	var hp:float=g.max_hp
	g.hp=hp
	g.invulnerable=0.
	g.take_hit(26.,foe)
	var guarded:float=hp-g.hp
	g.hp=hp
	g.invulnerable=0.
	g.take_hit(26.,foe)
	check(hp-g.hp>guarded and memory.ward==0.,"shelter absorbs only the next real hit")
	g.hp=home
	strikes(foe)
	memory.advance(5.)
	check(memory.ward==0.,"ward expires if no strike lands")
	g.panel("souls17")
	g.paths.swap_lock=0.
	await tap("souls17:memory")
	await tap(memory.key(1,2))
	await tap("souls17:close_memory")
	g.panel("")
	for i in range(1,memory.GROWTH+1):
		strikes(foe)
		check(memory.pursuit[1]==i and memory.shelter[1]==4,"independent calling")
	foe.wind=.6
	var damage:=strikes(foe)
	check(damage>100. and foe.wind==0. and foe.stun>0.,"mature lead breaks a normal attack")
	var cfg:=ConfigFile.new()
	check(cfg.load(path)==OK,"bond saves immediately")
	var tr=g.profiles.transfer
	var copied=tr.decode(tr.encode(cfg))
	check(copied!=null,"bond travels inside DR28")
	if copied!=null:
		s.read_save(copied)
		check(memory.calls[1]==2 and memory.shelter[1]==4 and memory.pursuit[1]==4 and memory.scene(1)==first,"bond and first soul retained")
		check(memory.ward==0. and s.links[6]==1 and s.cuts[6]==1,"no temporary shield or free recut on reload")
		var origin:int=memory.origin[1]
		copied.set_value("souls17","memory30_origin1",-origin)
		s.read_save(copied)
		check(memory.capture_memory(1).contains("за пределами"),"legacy capture stays unknown")
		copied.set_value("souls17","memory30_shelter1",5)
		copied.set_value("souls17","memory30_pursuit1",true)
		s.read_save(copied)
		check(memory.shelter[1]==0 and memory.pursuit[1]==0,"broken relationship counters ignored")
	g.queue_free()
	await process_frame
	for file in [path,path+".profiles"]:DirAccess.remove_absolute(ProjectSettings.globalize_path(file))
	print("AWAKENING30 ",checks," checks, ",errors," failures")
	quit(int(errors>0))
