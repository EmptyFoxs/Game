extends SceneTree

# Three real patrol sites on the 0.12.1 map. No opponents or attacks are
# injected. The stepped world must recruit both members of a streamed pair.
const SITES:=[Vector2i(-5,9),Vector2i(-31,-1),Vector2i(20,18)]
const Roles=preload("res://wild/packs/ranges.gd")
const Alliance=preload("res://wild/packs/alliance.gd")
const Gait=preload("res://wild/packs/gait.gd")
var g
var w
var errors:=[]
var checks:=0
var dt:=1./60.
var warnings:=0
var pair:=[]
var link:Dictionary
var hit_times:={}
var side:=Vector2.ZERO
class Ramp:
	extends "res://wild/terrain/relief.gd"
	var origin:=Vector2.ZERO
	func elevation(p:Vector2)->float:return .28*(p.x-origin.x)

func _initialize():
	OS.set_environment("ECHO_QA","1")
	call_deferred("run")

func check(ok:bool,what:String):
	checks+=1
	if not ok and not errors.has(what):
		errors.append(what)
		printerr("FAIL ",what)

func burn(p:Vector2,axis:Vector2,r:float,shape:int,t:float,_color:Color):
	warnings+=1
	check(p.is_finite() and axis.is_finite() and r>0. and t>=0. and t<=1. and shape in [1,2,3],"bad combat marker")

func stage(mode:int)->bool:
	var a:Dictionary=w.packs._field(SITES[mode])
	if a.is_empty():return false
	# Exercise coordinated attacks at the region level, outside the low-level traveller protection.
	g.town.data.xp=g.town.Growth.threshold(w.level(a.area))
	var first:Vector2=a.pos+Roles.offset(a,0)
	var second:Vector2=a.pos+Roles.offset(a,1)
	var mid:=first.lerp(second,.5)
	side=first.direction_to(second)
	g.move_dir=Vector2.ZERO
	w.enter(mid+side.orthogonal()*3.65)
	await process_frame
	g.hp=g.max_hp
	g.invulnerable=0.
	g.grace=0.
	g.impact_time=0.
	pair.clear()
	for k in ceili(1.5/dt):
		g.step(dt)
		for f in g.foes:
			if f.pack.group!=a.key or not f.pack.has("link"):continue
			link=f.pack.link
			for key in link.keys:pair.append(Alliance._partner(g,key))
			check(link.mode==mode,"wrong pair mode %d"%mode)
			check(pair[0].pack.link==pair[1].pack.link,"unshared cue")
			check(g.floating.any(func(t):return t.text.contains(Alliance.CAPTIONS[mode])),"missing cue %d"%mode)
			return true
	return false

func resolve(mode:int,dodge:bool):
	if not await stage(mode):
		check(false,"streamed pair %d"%mode)
		return
	var before:float=g.hp
	var first_hit:=-1.
	var damage:=0.
	var previous:float=link.time
	var initial:PackedVector2Array=link.ends.duplicate()
	var moved:=0.
	var ticks:=0
	var arrows:=0
	for k in ceili((link.warning+.65)/dt):
		if dodge:g.move_dir=side if k*dt<.79 else Vector2.ZERO
		var last:Vector3=pair[0].node.position
		g.step(dt)
		arrows=maxi(arrows,g.arrows.size())
		check(link.ends==initial,"target followed player")
		check(link.time-previous<=dt+.00001,"clock advanced once per actor")
		previous=link.time
		if link.time<link.warning:
			for f in pair:g.trail.ai.warn(self,f)
			check(is_equal_approx(before,g.hp),"damage before release")
		else:moved+=last.distance_to(pair[0].node.position)
		if before>g.hp+.5:
			ticks+=1
			damage+=before-g.hp
			before=g.hp
			if first_hit<0.:first_hit=k*dt
		for f in pair:
			var p:Vector2=g.xz(f.node.position)
			check(w.data.land(p) and w.valid(p,.32) and f.node.position.is_finite(),"unsafe endpoint")
	g.move_dir=Vector2.ZERO
	var label:="%d / %d Hz / evade=%s"%[mode,roundi(1./dt),str(dodge)]
	check(link.closed and not pair[0].pack.has("link") and not pair[1].pack.has("link"),"stale link "+label)
	if mode==Alliance.PINCER:check(moved>1.52,"rush did not move "+label)
	if mode==Alliance.VOLLEY:check(arrows==2,"volley projectiles "+label)
	print("LINK ",label," hit=",first_hit," damage=",damage," arrows=",arrows," moved=",moved)
	if dodge:check(ticks==0,"safe lane "+label)
	else:
		check(ticks==1,"missed or repeated damage "+label)
		if hit_times.has(mode):check(absf(hit_times[mode]-first_hit)<.065,"rate-dependent timing "+label)
		else:hit_times[mode]=first_hit

func interrupt(mode:int):
	if not await stage(mode):
		check(false,"pair to interrupt")
		return
	for j in 7:g.step(dt)
	var victim:Dictionary=pair[mode%2]
	var partner:Dictionary=pair[1-mode%2]
	var before:float=g.hp
	g.damage_foe(victim,3.,Vector2.ZERO)
	check(not victim.dead and not victim.pack.has("link") and not partner.pack.has("link"),"hit must cancel both")
	check(partner.stun>=.48 and partner.get("breach",0.)>0.,"survivor's guard not broken")
	var other_hp:float=partner.hp
	g.damage_foe(partner,20.,Vector2.ZERO)
	check(partner.hp<=other_hp-27 and partner.get("breach",0.)<=0.,"one bonus hit")
	for j in 25:g.step(dt)
	check(g.arrows.is_empty() and g.hp==before and partner.pack.rally>0.,"interrupted cast survived")
	if mode==0:
		# A retreat cancels any future coordinated attacks, no kill rewards.
		g.hero.position=g.floor_pos(w.center(victim.pack.region))
		g.step(dt)
		check(not victim.active and not partner.active and not w.danger(),"pursuit in town")

func movement():
	if not await stage(0):
		check(false,"bison for movement")
		return
	Alliance.release(g,link)
	var f:Dictionary=pair[0]
	var c=f.node.creature
	var here:Vector2=g.xz(f.node.position)
	var prior=w.scenery.relief
	var ramp:=Ramp.new()
	ramp.origin=here
	w.scenery.relief=ramp
	var travel:=[]
	var path:=[]
	for rate in [30,60,120]:
		for dir in [Vector2.RIGHT,Vector2.LEFT]:
			var at:Vector2=here
			f.node.position=g.floor_pos(here)
			f.pack.sample=Vector2.INF
			Gait.stop(f.pack)
			var peak:=0.
			for j in roundi(rate*.4):
				var before:float=f.node.rotation.y
				Gait.move(g,f,at,dir*2.,Vector2.ZERO,2.,1./rate)
				at=g.xz(f.node.position)
				if j==0:check(f.pack.velocity.length()<.4,"instant acceleration")
				peak=maxf(peak,f.pack.velocity.length())
				check(absf(angle_difference(before,f.node.rotation.y))<5.2/rate,"instant turn")
				for leg in c._legs:
					var toe:Vector3=leg[7].global_position
					var level:=ramp.elevation(g.xz(toe))
					check(toe.y>level-.004 and toe.y<level+.31,"paw misses terrain")
			var length:=at.distance_to(here)
			if rate==30:path.append(length)
			else:check(absf(path[0 if dir.x>0. else 1]-length)<.035,"rate-dependent travel")
			travel.append(peak)
	check(travel[0]<travel[1],"slope has no effect")
	w.scenery.relief=prior
	print("GAIT peak speeds=",travel," displacement=",path)

func run():
	g=load("res://world.tscn").instantiate()
	g.save_path="user://alliance_%d.cfg"%Time.get_ticks_usec()
	root.add_child(g)
	g.set_process(false)
	g.set_physics_process(false)
	g.sound.set_enabled(false)
	g.command("enter")
	w=g.wild
	for hz in [30,60]:
		dt=1./hz
		for mode in 3:
			await resolve(mode,false)
			await resolve(mode,true)
	for mode in 3:await interrupt(mode)
	await movement()
	check(warnings>100,"missing circular markers")
	print("ALLIANCE | checks=",checks," warnings=",warnings," errors=",errors)
	quit(0 if errors.is_empty() else 1)
