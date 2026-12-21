extends SceneTree
# Godot 4.8. Run from repository root on the 0.13.0 release.
# The active skills use p.cast. The combat layers, animation contacts, bolts,
# mana, guard breach and rounding use the actual game implementation.
# Targets have infinite effective health. Disable travel and combat hit stop.
var g
var p
var job:=0
var runs:=0
var part:=0
var limit:=10
var hz:=30
var began:=0
var location:String
var path:String
var out:FileAccess
var ghost_actor
var baseline:=false
const HEALTH=1000000
const SEC=20
const CLUSTER=[Vector3(0,0,-1.37),Vector3(-.88,0,-1.48),Vector3(.88,0,-1.54)]
var extract:=[]
var shoot:=true
var powder:=true
var shadow:=true
var cast_gap:=8
var alt_traits:=[]
var use_actor_pool:=true
var spread:=false
var extended:=false
var passive_test:=false
var winners:=[]
func _initialize():
	OS.set_environment("ECHO_QA","1")
	var args=OS.get_cmdline_user_args()
	job=int(args[0])
	location=args[1]
	part=int(args[2]) if args.size()>2 else 0
	limit=int(args[3]) if args.size()>3 else 10
	hz=int(args[4]) if args.size()>4 else 30
	if args.size()>5:use_actor_pool=not args[5].contains("real")
	if args.size()>5 and args[5].contains("raw"):
		powder=false
		shadow=false
		shoot=false
	if args.size()>5 and args[5].contains("notraits"):alt_traits=[-1,-1]
	if args.size()>5:
		extended=args[5].contains("long")
		passive_test=args[5].contains("passive")
		spread=args[5].contains("spread")
	if passive_test:
		var selector:="/optimal" if args[5].contains("winning") else "/winners"
		winners=JSON.parse_string(FileAccess.get_file_as_string(location.get_base_dir()+selector+str(job)+".json"))
	cast_gap=ceili(hz*.25)
	path="user://duels_"+str(OS.get_process_id())+".cfg"
	call_deferred("go")
func setup():
	g=load("res://world.tscn").instantiate()
	g.save_path=path
	root.add_child(g)
	g.set_process(false)
	g.set_physics_process(false)
	g.sound.set_enabled(false)
	p=g.paths
	g.build.job=job
	g.build.race=1
	g.build.preset()
	g.town.data.xp=2490
	g.quest_taken=true
	g.spawn_stage(1,false,false,true)
	g.panel("")
	g.gift=-1
	g.hero.position=Vector3.ZERO
	g.aim(g.hero,Vector2.UP)
	ghost_actor=g.make_actor("hero",Vector2.ZERO)
	ghost_actor.outfit(g.build.race,g.build.job,g.build.dye)
	ghost_actor.hide()
	assert(g.town.level()==22)
	assert(is_equal_approx(g.weapon_bonus,.067*21))
	print("job ",job," stats ",g.build.stats," level ",g.town.level()," hp ",g.max_hp," mana ",g.max_mana," weapon ",g.weapon_bonus," power ",g.crafting.power())
	await process_frame
func layout(mode:int):
	for f in g.foes:
		f.node.queue_free()
	g.foes.clear()
	if mode==1:
		var positions:Array=[CLUSTER[0],Vector3(-2.3,0,-3.2),Vector3(2.3,0,-3.2)] if spread else CLUSTER
		for y in positions:g.spawn_enemy("knight",y.x,y.z)
	else:g.spawn_enemy("boss",0,-1.37)
func rewind(branch:int,a:int,b:int,mode:int,traits:Array):
	g.reset_combat()
	p.fresh()
	p.selected=branch
	p.points[branch]=[5,5,5]
	p.loadout[branch]=[a,b]
	p.traits[branch]=traits.duplicate()
	g.hp=g.max_hp
	g.mana=g.max_mana
	g.hero.position=Vector3.ZERO
	g.face=Vector2.UP
	g.aim(g.hero,g.face)
	g.cooldown.fill(0.)
	g.elapsed=0.
	g.combo=0
	g.last_hit=-8.
	g.state="idle"
	g.impact_time=0.
	g.ghost=null
	g.ghost_frames.clear()
	g.echo_time=0.
	g.history.clear()
	g.bolts.clear()
	g.phase=0.
	g.attack_held=shoot
	# A fresh clip state prevents crossfades and random breathing phases
	# from influencing a glancing blow at the edge of the second target.
	for actor in [g.hero,ghost_actor]:
		actor._anim.stop()
		actor._clip=""
		actor._state=""
		actor._progress=0.
		actor._time=0.
		actor._last_pos=actor.position
		actor._last_yaw=0.
		actor._speed=0.
		actor._turn=0.
		actor._gait_weight=0.
		actor._stop=0.
		actor._taking_step=false
		actor.pose(.01,"idle",0)
	g.effects.clear()
	g.floating.clear()
	for f in g.foes:
		f.dead=false
		f.wind=0.
		f.shove=Vector2.ZERO
		f.active=true
		f.hp=HEALTH if mode!=2 else int(HEALTH*.35)
		f.maximum=HEALTH
		for k in ["recover","pressure","breach","brace","stun"]:f[k]=0.
func sumhp()->int:
	var v:=0
	for f in g.foes:v+=int(f.hp)
	return v
func echo():
	if not use_actor_pool:
		g.action(3,Vector2.UP)
		return
	# Pool the graphic. No rotation because the full history faces north.
	if g.history.is_empty():return
	var spawn=g.echo_pos(Vector2.UP)
	if spawn==null:return
	g.ghost=ghost_actor
	g.ghost.position=g.floor_pos(spawn)
	g.aim(g.ghost,Vector2.UP)
	g.cooldown[3]=12.
	g.ghost_frames=g.history.duplicate(true)
	var t0:float=g.ghost_frames[0].time
	for event in g.ghost_frames:event.time-=t0
	g.echo_time=0.
func fight(branch:int,a:int,b:int,mode:int,traits:Array):
	rewind(branch,a,b,mode,traits)
	var target_hp:=sumhp()
	var start_hp:int=int(g.foes[0].hp)
	var casts:=[0,0]
	var balls:=0
	var summons:=0
	var burst:=0
	var stunned:=0
	var next:=0
	var spent:=0
	var weak:=0
	var dt:=1./float(hz)
	var d17:=0
	var d20:=0
	var box:={}
	for frame in ((SEC+3*int(extended))*hz):
		if powder and g.powder_cd<=0. and g.powder_mark.is_empty():
			g.action(5,Vector2.UP)
			balls+=1
		if shadow and frame>=hz*3 and g.ghost==null and g.cooldown[3]<=0.:
			echo()
			if g.ghost!=null:summons+=1
		if not baseline and frame>=next:
			for slot in 2:
				if p.cd[slot]<=0. and g.mana>=p.cost(slot) and p.cast(slot):
					casts[slot]+=1
					spent+=p.cost(slot)
					next=frame+cast_gap
					break
		g.elapsed+=dt
		g.counter_time=maxf(0.,g.counter_time-dt)
		g.cooldown[3]=maxf(0.,g.cooldown[3]-dt)
		g.mana=minf(g.max_mana,g.mana+dt*(2+g.build.stats[3]+(p.rank(2) if p.active()==p.STORM else 0)))
		p.tick(dt)
		if g.state=="idle" and job==1 and g.mana<g.SPELL_COST:weak+=1
		g.update_hero(dt)
		if use_actor_pool and g.ghost!=null and g.ghost_frames.is_empty():g.ghost=null
		else:g.update_ghost(dt)
		g.update_spells(dt)
		for f in g.foes:
			f.shove=Vector2.ZERO
			g.motion.foe(f,dt)
			if f.stun>0.:stunned+=1
			f.stun=maxf(0.,f.stun-dt)
		if frame+1==hz*3:burst=target_hp-sumhp()
		if frame+1==hz*17:d17=target_hp-sumhp()
		if frame+1==hz*20:
			d20=target_hp-sumhp()
			box={"casts":casts.duplicate(),"spent":spent,"mana":snappedf(g.mana,.1),"lead":start_hp-int(g.foes[0].hp),"stun":snappedf(float(stunned)/hz,.01),"powder":balls,"echo":summons,"weak":weak}
		g.effects.clear()
		g.floating.clear()
	if not use_actor_pool:g.dismiss()
	var ids:=[p.skill_id(0),p.skill_id(1)] if not baseline else []
	var trait_ids:=[]
	for q in traits:
		if q>=0:trait_ids.append(p.trait_id(q))
	var result={"job":job,"path":p.active(),"mode":mode,"ids":ids,"trait_ids":trait_ids,"casts":casts,"spent":spent,"mana":snappedf(g.mana,.1),"burst":burst,"damage":target_hp-sumhp(),"lead":start_hp-int(g.foes[0].hp),"stun":snappedf(float(stunned)/hz,.01),"powder":balls,"echo":summons,"weak":weak}
	result.merge(box,true)
	result.damage=d20
	if extended:
		result.d17=d17
		result.d23=target_hp-sumhp()
		result.shifted=result.d23-burst
	out.store_line(JSON.stringify(result))
	runs+=1
	if runs%30==0:
		out.flush()
		print(" job ",job," n=",runs," seconds ",(Time.get_ticks_msec()-began)/1000.)
func go():
	began=Time.get_ticks_msec()
	await setup()
	out=FileAccess.open(location,FileAccess.WRITE)
	if out==null:
		print(FileAccess.get_open_error())
		quit(1)
		return
	var traits:Array=alt_traits if not alt_traits.is_empty() else [2,3 if job==1 else 4]
	for mode in 3:
		if spread and mode!=1:continue
		layout(mode)
		for branch in 4:
			if passive_test:
				p.selected=branch
				for win in winners:
					if win.mode!=mode or win.path!=p.active():continue
					var ids:=[]
					for n in 10:ids.append(p.id_for(n))
					var a:=ids.find(int(win.ids[0]))
					var b:=ids.find(int(win.ids[1]))
					assert(a>=0 and b>=0)
					baseline=false
					for u in 6:
						for v in range(u+1,6):fight(branch,a,b,mode,[u,v])
				await process_frame
				continue
			baseline=true
			fight(branch,0,1,mode,traits)
			baseline=false
			for a in range(part,limit):
				for b in 10:
					if a==b:continue
					fight(branch,a,b,mode,traits)
				if not use_actor_pool:await process_frame
			out.flush()
			await process_frame
	out.close()
	g.free()
	DirAccess.remove_absolute(ProjectSettings.globalize_path(path))
	print("done ",runs," ",(Time.get_ticks_msec()-began)/1000.)
	quit()
