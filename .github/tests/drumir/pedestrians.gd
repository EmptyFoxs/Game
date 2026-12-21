extends SceneTree

var g
var checks:=0
var failed:=0
var memories:={}
const Voices=preload("res://residents/voices.gd")

func _initialize():
	OS.set_environment("ECHO_QA","1")
	call_deferred("run")

func check(ok:bool,label:String):
	checks+=1
	if ok:return
	failed+=1
	push_error(label)

func gait(actor):
	# World-space contact on a straight street. Look for a fixed ankle in
	# stance, sufficient toe clearance in swing, and no phase jump on stop.
	actor.set_process(false)
	actor.walking(true)
	var prev:=Vector3.ZERO
	var error:=0.
	var lift:=0.
	var samples:=0
	for n in 210:
		actor.position+=actor.transform.basis.z.normalized()*.02
		actor._process(1./60.)
		var ankle:Vector3=actor._rig.to_global(actor._rig.get_bone_global_pose(actor._bones[9]).origin)
		if n>50:
			if actor._phase>.05 and actor._phase<.49:
				error=maxf(error,prev.distance_to(ankle))
				samples+=1
			lift=maxf(lift,ankle.y)
		prev=ankle
	check(samples>40 and error<.001,"Foot stays planted %.6f"%error)
	check(lift>.17,"Foot lifted above cobbles")
	actor.walking(false)
	var phase:float=actor._phase
	for n in 40:actor._process(1./60.)
	check(actor._gait==0. and actor._phase==phase,"No walking when stopped")

func exercise(flow,label:String,count:int):
	var clear:=true
	var spacing:=true
	var braking:=false
	var moving:=false
	var job:=false
	for n in 360:
		flow.tick(Vector2(120,120),"",.05)
		for i in flow.crowd.size():
			var w:Dictionary=flow.crowd[i]
			var p:Vector2=w.site.pos
			clear=clear and flow.nav.valid(p,flow.RADIUS)
			for j in i:
				spacing=spacing and p.distance_squared_to(flow.crowd[j].site.pos)>.77*.77
			braking=braking or (n>50 and w.speed>0 and w.get("previous",0.)>w.speed and w.pause==0.)
			moving=moving or (w.speed>.05 and w.speed<w.pace)
			job=job or w.actor.station!=""
			w.previous=w.speed
	check(flow.crowd.size()==count,label+" pedestrian count %d"%flow.crowd.size())
	check(clear and spacing,label+" spacing around scenery and neighbours")
	check(job and moving and braking,label+" start, brake and work")
	for w in flow.crowd:
		check(w.distance>2.,label+" route "+w.key)
	if flow.crowd.is_empty():return
	var person:Dictionary=flow.crowd[0]
	var hero:Vector2=person.site.pos
	for j in 30:flow.tick(hero,person.key,.05)
	check(person.actor.greeting and person.speed==0.,label+" greet")
	check(person.site.pos.distance_to(hero)>.6,label+" makes room")

func stories(city:int,flow):
	for actor in flow.crowd:
		var badge=actor.actor._rig.get_node_or_null("CivicDress")
		check(badge!=null and badge.get_meta("city")==city,"Town insignia %d"%city)
	for i in 4:
		var memory:String=Voices.MEMORIES[city][i]
		memories[memory]=true
		var sentence:String=g.residents.lines(city*4+i)[0]+" "+memory
		var lines:=1
		var line:=""
		for word in sentence.split(" ",false):
			var candidate:String=word if line.is_empty() else line+" "+word
			if g.hud.BODY.get_string_size(candidate,HORIZONTAL_ALIGNMENT_LEFT,-1,23).x>701:
				lines+=1
				line=word
			else:line=candidate
		check(lines<=3,"Three dialogue lines "+sentence)

func run():
	g=load("res://world.tscn").instantiate()
	g.save_path="user://npc_%d.cfg"%Time.get_ticks_usec()
	root.add_child(g)
	g.sound.set_enabled(false)
	g.set_process(false)
	g.set_physics_process(false)
	g.draft.preset()
	g.command("enter")
	exercise(g.town.root.get_meta("town_crowd"),"Town",4)
	for city in 36:
		g.locals.enter(city,"city")
		var flow=g.residents.street.traffic
		exercise(flow,str(city),9)
		stories(city,flow)
		if city==0 and not flow.crowd.is_empty():gait(flow.crowd[0].actor)
		await process_frame
	check(memories.size()==144,"Each town artisan has a personal story")
	g.queue_free()
	await process_frame
	print("PEDESTRIANS ",checks," checks, ",failed," errors")
	quit(int(failed>0))
