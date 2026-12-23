extends SceneTree

const Traffic=preload("res://residents/traffic.gd")
const ORIGIN=Vector2(0.,10.)
const FAR=Vector2(25.,25.)
var g
var checks:=0
var failures:=0
var path:="user://crowds21-%d.cfg"%Time.get_ticks_usec()
var reference:=0.

# Synthetic streets exercise the same steering code as the real city tour.
# Pose requests can therefore be compared with the actual displacement.
class Walker extends Node3D:
	var distant:=false
	var stride:=0.
	var greeting:=false
	var moving:=false
	func attend(_gaze:float,greets:bool,_salute:bool,_job:String):greeting=greets
	func walking(is_moving:bool):moving=is_moving

func _initialize():
	OS.set_environment("ECHO_QA","1")
	call_deferred("run")

func check(ok:bool,label:String):
	checks+=1
	if not ok:
		failures+=1
		push_error(label)

func street(walls:Array=[]):
	var flow:=Traffic.new()
	flow.nav.setup({"bounds":Rect2(-6.,-5.,12.,10.),"walls":walls})
	return flow

func walker(flow,p:Vector2,q:Vector2,id:int,pace:=1.32):
	var actor:=Walker.new()
	root.add_child(actor)
	var plan:={"points":PackedVector2Array([q,p]),"stops":PackedVector2Array([p,q]),"tasks":["stall","well"],"centers":[q,p]}
	flow.add(plan,actor,{"pos":p,"key":"walker%d"%id},pace,id,0.)
	return plan

func clear_walkers(flow):
	for w in flow.crowd:w.actor.queue_free()

func crossing(hz:int,arch:bool):
	var walls:=[]
	if arch:walls=[Rect2(-1.3,-5,2.6,4.4),Rect2(-1.3,.6,2.6,4.4)]
	var flow=street(walls)
	var a=walker(flow,Vector2(-3.6,0.),Vector2(3.6,0.),1)
	var b=walker(flow,Vector2(3.6,0.) if arch else Vector2(0.,3.6),Vector2(-3.6,0.) if arch else Vector2(0.,-3.6),2)
	var space:=INF
	var valid:=true
	var pose:=true
	var retreat:=false
	for n in hz*14:
		var pa:Vector2=a.site.pos
		var pb:Vector2=b.site.pos
		flow.tick(FAR,"",1./hz)
		retreat=retreat or b.shelter.is_finite()
		space=minf(space,a.site.pos.distance_to(b.site.pos))
		valid=valid and flow.nav.clear(pa,a.site.pos,flow.RADIUS) and flow.nav.clear(pb,b.site.pos,flow.RADIUS)
		valid=valid and pa.distance_to(a.site.pos)<1.36/hz and pb.distance_to(b.site.pos)<1.36/hz
		pose=pose and a.actor.moving==(pa.distance_squared_to(a.site.pos)>.00000001)
		pose=pose and b.actor.moving==(pb.distance_squared_to(b.site.pos)>.00000001)
		if a.visits>=1 and b.visits>=1:break
	var tag:=" %s @%d"%["archway" if arch else "junction",hz]
	check(valid and space>=.77,"Wall, speed and body clearance"+tag)
	check(pose,"Walk only on real motion"+tag)
	check(a.visits>0 and b.visits>0,"Both travellers complete the route"+tag+" "+str(a.site.pos)+" / "+str(b.site.pos))
	if arch:check(retreat,"Back out of a single-file opening"+tag)
	clear_walkers(flow)

func greeting(hz:int):
	var flow=street()
	var actor=walker(flow,Vector2(-2,0),Vector2(3,0),3)
	var dt:=1./hz
	var p:=Vector2(-1.5,-4.)
	var anticipating:=false
	var gap:=INF
	for n in hz:
		p+=Vector2(0,5.6*dt)
		flow.tick(p,"",dt)
		if p.y<-.9 and actor.site.pos.x<-2.15:anticipating=true
		gap=minf(gap,p.distance_to(actor.site.pos))
	check(anticipating and gap>.78,"Leave the path of a fast rider before contact @%d"%hz)
	for n in hz*2:flow.tick(p,actor.key,dt)
	check(actor.actor.greeting and actor.speed==0. and not actor.actor.moving,"Conversation target stops @%d"%hz)
	var same:Vector2=actor.site.pos
	for n in hz*2:flow.tick(same,actor.key,dt)
	check(actor.site.pos.distance_to(same)>.69 and actor.actor.greeting,"Yield to close rider @%d"%hz)
	for n in hz*7:flow.tick(FAR,"",dt)
	check(actor.visits>0 and not actor.actor.greeting,"Resume route after conversation @%d"%hz)
	clear_walkers(flow)

func market(hz:int):
	var flow=street()
	var stall:=Vector2(-2,0)
	var merchant=walker(flow,stall,Vector2(3,0),341)
	var biggest:=0.
	for n in hz*4:
		var hero:=Vector2(-1.5,-4.+5.6*n/hz)
		flow.tick(hero,"",1./hz,19.)
		biggest=maxf(biggest,stall.distance_to(merchant.site.pos))
	check(biggest>.25 and merchant.visits==0,"Shopkeeper makes room during night shift @%d"%hz)
	check(stall.distance_to(merchant.site.pos)<.02 and not merchant.actor.moving,"Returns to the counter after passing @%d"%hz)
	clear_walkers(flow)

func reset():
	for f in g.foes:f.node.queue_free()
	g.foes.clear()
	g.elements.props.clear()
	g.arrows.clear()
	g.effects.clear()
	g.floating.clear()
	g.locals.active=false
	g.hero.position=g.floor_pos(ORIGIN)
	g.grace=0.
	g.hp=g.max_hp
	g.invulnerable=12.

func foe(q:Vector2,kind:="knight")->Dictionary:
	var f:Dictionary=g.spawn_enemy(kind,q.x,q.y)
	f.cool=0.
	f.active=true
	return f

func attacks(hz:int):
	reset()
	var far:=foe(ORIGIN+Vector2(-1.54,0.))
	var close:=foe(ORIGIN+Vector2(1.05,0.))
	var third:=foe(ORIGIN+Vector2(0.,1.43))
	var starts:=[]
	var order:=[]
	for n in hz*2:
		for f in g.foes:
			var before:int=f.attack
			g.update_foe(f,1./hz)
			if f.attack>before:
				starts.append(n/float(hz))
				order.append(f.node)
		g.separate_actors()
		if starts.size()>=3:break
	check(starts.size()==3 and close.attack==1 and third.attack==1 and far.attack==1,"Fair attack queue @%d"%hz)
	if starts.size()>=3:
		check(order[0]==close.node,"Closest within reach first @%d"%hz)
		check(starts[1]-starts[0]>=.25 and starts[2]-starts[1]>=.25,"Separated windups @%d"%hz)
	reset()
	var sleeping:=foe(ORIGIN+Vector2(1.,0.))
	sleeping.stun=.82
	var attacker:=foe(ORIGIN+Vector2(0.,1.52))
	g.update_foe(attacker,1./hz)
	check(attacker.wind>0.,"Stunned actor reserves no attack")
	reset()
	var bow:=foe(ORIGIN+Vector2(-4.,0.),"archer")
	var blade:=foe(ORIGIN+Vector2(1.16,0.))
	for f in g.foes:g.update_foe(f,1./hz)
	check(blade.wind>0. and bow.wind==0.,"Immediate threat before distant arrow @%d"%hz)
	for n in hz:
		for f in g.foes:g.update_foe(f,1./hz)
		if bow.wind>0.:break
	check(bow.wind>0. and blade.duration-blade.wind>=.14,"Bow gets a separate warning @%d"%hz)

func flank(hz:int):
	reset()
	for x in [-1.25,-2.36,-3.49]:foe(ORIGIN+Vector2(x,0.))
	var side:=0.
	var low:=INF
	for n in hz*5:
		for f in g.foes:
			g.update_foe(f,1./hz)
			side=maxf(side,absf(f.node.position.z-ORIGIN.y))
		g.separate_actors()
		for i in g.foes.size():
			for j in i:low=minf(low,g.foes[i].node.position.distance_to(g.foes[j].node.position))
		if g.foes.all(func(f):return f.attack>0):break
	check(side>.58 and low>.65,"Spread, keep spacing @%d"%hz)
	check(g.foes.all(func(f):return f.attack>0),"Rear fighters reach an open side @%d"%hz)
	reset()
	var scout:=foe(ORIGIN+Vector2(-4.,0.))
	scout.cool=5.
	g.trail.ai.configure(scout,"scout",0)
	var distance:=0.
	var peak:=0.
	for n in int(hz*.5):
		var p:Vector3=scout.node.position
		g.trail.ai.tick(scout,1./hz)
		g.update_foe(scout,1./hz)
		var d:=p.distance_to(scout.node.position)
		distance+=d
		peak=maxf(peak,d*hz)
	check(peak<=scout.speed+.001,"One speed budget for pursuit and strafing @%d"%hz)
	if reference==0.:reference=distance
	check(absf(distance-reference)<.027,"Stable pursuit at 30, 60 and 120 Hz")

func masonry(hz:int):
	reset()
	g.locals.active=true
	g.locals.nav.setup({"bounds":Rect2(-6.,-6.,12.,12.),"walls":[Rect2(-.42,-.8,.84,3.8)]})
	g.hero.position=Vector3(2.,0.,0.)
	var f:=foe(Vector2(-2.,0.))
	var valid:=true
	for n in hz*4:
		g.update_foe(f,1./hz)
		valid=valid and g.locals.nav.valid(g.xz(f.node.position),.345)
		if f.wind>0.:break
	check(valid and f.wind>0. and f.node.position.x>.76,"Approach around a masonry corner @%d"%hz)
	reset()
	g.locals.active=true
	g.locals.nav.setup({"bounds":Rect2(-6.,-6.,12.,12.),"walls":[Rect2(-2.61,-4.,.2,8.)]})
	g.hero.position=Vector3(-.2,0.,0.)
	var backed:=foe(Vector2(-2.,0.),"archer")
	backed.cool=.9
	for n in int(hz*.65):g.update_foe(backed,1./hz)
	check(absf(backed.node.position.z)>.4 and backed.node.position.x>=-2.065,"Cornered archer steps along wall @%d"%hz)
	reset()
	g.hero.position=Vector3(2.,0.,10.)
	var archer:=foe(Vector2(-2.,10.),"archer")
	check(g.elements.props.spawn("crate",ORIGIN),"Crate setup")
	g.update_foe(archer,1./hz)
	check(archer.wind==0.,"Seek firing angle before shooting cover")
	for n in hz*2:
		g.update_foe(archer,1./hz)
		if archer.wind>0.:break
	check(archer.wind>0. and g.elements.props.obstruction(g.xz(archer.node.position),g.xz(g.hero.position),.06)==null,"Unblocked shot @%d"%hz)

func run():
	g=load("res://world.tscn").instantiate()
	g.save_path=path
	root.add_child(g)
	g.set_process(false)
	g.set_physics_process(false)
	g.sound.set_enabled(false)
	g.draft.preset()
	g.command("enter")
	g.spawn_stage(1)
	g.panel("")
	for hz in [30,60,120]:
		crossing(hz,false)
		crossing(hz,true)
		greeting(hz)
		market(hz)
		attacks(hz)
		flank(hz)
		masonry(hz)
		await process_frame
	g.queue_free()
	await process_frame
	for suffix in ["",".profiles"]:DirAccess.remove_absolute(ProjectSettings.globalize_path(path+suffix))
	print("CROWDS21 ",checks," checks, ",failures," failures")
	quit(1 if failures>0 else 0)
