extends "skills14.gd"

const View=preload("res://fx.gd")
var view
var count:=0
var captures:=0
var styles:=["cleave","shot","smash"]
var samples:={}

func snap(job:int,phase:int):
	var folder:=OS.get_environment("TALES34_SHOTS")
	if DisplayServer.get_name()=="headless" or folder.is_empty():return
	root.disable_3d=false
	g.update_camera(1.)
	for i in 2:
		await process_frame
		await RenderingServer.frame_post_draw
	var path:=folder.path_join(styles[job]+str(phase)+".webp")
	check(root.get_texture().get_image().save_webp(path,false,.94)==OK,"save "+path)
	captures+=1
	root.disable_3d=true

func draw_case(job:int):
	var foe=prepare(job,0)
	foe.node.position=Vector3(.55,0.,-2.7)
	g.windup(foe,Vector2.DOWN)
	# Readability sample only. Real wind-up and damage are tested separately.
	foe.style=styles[job]
	foe.reach=[1.6,8.,3.2][job]
	for i in range(1,g.foes.size()):g.foes[i].node.position=Vector3(4+i,0,-5)
	for phase in 2:
		var progress:float=[.18,.57][phase]
		foe.wind=foe.duration*(1.-progress)
		foe.node.pose(.016,"attack",progress)
		check(absf(View.warning_time(foe)-progress/(g.Tempo.CLEAVE_BEGIN if job==0 else .66))<.001,"lead time")
		await snap(job,phase)
	foe.wind=foe.duration*.33
	check(View.warning_time(foe)<0.,"no delayed prompt")
	foe.wind=foe.duration*.9
	foe.stun=.1
	check(View.warning_time(foe)<0.,"stun hides prompt")
	var id=foe.node.get_instance_id()
	view.recent_hp[id]=.87
	for k in 19:view.recent_hp[-10-k]=.15
	view.prune_health()
	check(view.recent_hp.get(id)==.87 and not view.recent_hp.has(-10),"preserve chip damage")
	foe.dead=true
	view.prune_health()
	check(not view.recent_hp.has(id),"discard defeated enemy")

func run():
	g=load("res://world.tscn").instantiate()
	g.save_path=uid
	root.add_child(g)
	g.set_process(false)
	g.set_physics_process(false)
	g.sound.set_enabled(false)
	for child in g.hud.get_parent().get_children():
		if child is View:view=child
	p=g.paths
	await process_frame
	g.command("enter")
	g.hud.touch=true
	root.disable_3d=true
	for job in 3:
		for branch in 4:
			for fps in [30,60]:
				var f=prepare(job,branch)
				p.points[branch]=[5,5,5]
				var skill:int=p.active()
				var label:="%s @%d"%[p.title(),fps]
				check(p.equipped(0) and p.skill_id(0)==skill,label+" signature")
				check(p.cast(0,Vector2.UP),label+" activation")
				var duration:float=p.cd[0]
				check(duration>0. and not p.cast(0,Vector2.UP),label+" lock")
				for frame in fps:p.tick(1./fps)
				check(absf(p.cd[0]-maxf(duration-1.,0.))<.001,label+" clock")
				check(f.hp>=0. and f.hp<=BASE and g.mana>=0. and g.mana<=g.max_mana,label+" resources")
				var record:=[roundi(f.hp),roundi(g.mana),roundi(p.cd[0]*100.)]
				if fps==30:samples[skill]=record
				else:check(samples[skill]==record,label+" cadence "+str([samples[skill],record]))
				count+=1
		await draw_case(job)
	check(samples.size()==12,"all specializations")
	g.queue_free()
	await process_frame
	DirAccess.remove_absolute(ProjectSettings.globalize_path(uid))
	print("CLASH34 ",checks," checks, ",count," casts, ",captures," frames, ",errors.size()," failures")
	quit(int(not errors.is_empty()))
