extends "heroes28.gd"
## Capture both builds through their own world, combat, and journal commands.
## One simulation step per movie frame. Still views select the very same ticks.
const ROLES:=["smith","priest","drum"]
const CONTACT:=[26,47,70]
const RESPONSE:=[59,49,64]
const STREET:=Vector2(-64.,96.)
const HEADING:=-.49
var seat_offset:=Vector2(1.28,1.6).rotated(HEADING)
var sample:=OS.get_environment("SAMPLE")
var film:=OS.get_environment("PARTY_FILM")
var t
var c
var fx

func setup(i:int):
	seed(386)
	g=load("res://world.tscn").instantiate()
	g.save_path="user://aid28-%d-%d.cfg"%[OS.get_process_id(),Time.get_ticks_usec()]
	root.add_child(g)
	g.set_process(false)
	g.set_physics_process(false)
	g.draft.preset()
	g.command("enter")
	if not g.muted:g.command("sound")
	g.hud.hide()
	fx=g.hud.get_parent().get_child(0)
	check(fx.get_script()==g.Fx and fx.is_processing(),"effects")
	g.display16.adaptive=false
	g.display16.shadow_mode=2
	g.quality=3
	g.display16.reset()
	t=g.trail
	c=t.company
	t.index=12
	t.decisions[0]=0
	t.decisions[5]=1
	g.command("trail_map")
	g.command("company23")
	var other:=2+(i-1)%3
	for ally in [other,i]:
		g.command("company23_view"+str(ally))
		g.command("company23_add"+str(ally))
	g.command("company23_back")
	check(c.party==[other,i],"recruit")
	t.voyage._launch(t,0,true)
	g.hero.position=g.floor_pos(STREET)
	g.face=Vector2.UP.rotated(HEADING)
	g.aim(g.hero,g.face)
	g.camera_target=g.hero.position
	g.lens=.66
	g.zoom_to=.66
	g.watch.elapsed=528.
	g.watch.tick(.001)
	g.tune_rendering()
	g.notice_time=0.
	for k in 42:
		step()
		if k==0:
			# Resident idle phase normally starts from its instance ID.
			for a in c.party:c.march.members[a].node._time=2.+.1*a
		g.update_camera(DT)
	check(g.foes.is_empty() and g.page=="","quiet street")
	check(c.march.members[i].node.position.distance_to(g.floor_pos(STREET+seat_offset))<.04,"seat")
	await process_frame

func step():
	g.step(DT)
	# In dev9 these folk still own an independent animation clock. Give
	# each exactly one update even on the unrendered ticks between stills.
	if sample=="before":
		for i in c.party:
			var n=c.march.members[i].node
			n.set_process(false)
			n._process(DT)

func finish():
	t.set_area(false)
	DirAccess.remove_absolute(ProjectSettings.globalize_path(g.save_path))
	g.queue_free()
	t=null
	c=null
	g=null
	fx=null
	await process_frame
	await process_frame

# Headless uses a dummy square viewport. Project onto the actual 16:9
# capture plane so the same framing check can run without a display.
func screen(p:Vector3)->Vector2:
	var v:Vector3=g.camera.to_local(p)
	if v.z>=-g.camera.near:return Vector2.INF
	return Vector2(.5,.5)+Vector2(v.x*9./16.,-v.y)/(-2.*v.z*tan(deg_to_rad(g.camera.fov*.5)))

func composition(i:int,wide:bool,key:String):
	if wide:
		var centres:=[]
		for n in [g.hero,c.march.members[i].node,c.march.members[c.party[0]].node,g.foes[0].node,g.foes[1].node]:
			var centre:=screen(n.position+Vector3.UP*.95)
			check(n.is_visible_in_tree() and Rect2(.1,.22,.8,.58).has_point(centre),"battle area "+key)
			for prev in centres:check(centre.distance_to(prev)>.085,"separation "+key)
			centres.append(centre)
		return
	var n=c.march.members[i].node
	var eye:Vector2=g.xz(g.camera.position)
	var subject:Vector2=g.xz(n.position)
	check(g.clear_path(eye,subject,.01),"blocked "+key)
	var rig:Skeleton3D=n._rig
	# Face, right and left grips at their current animated heights.
	for point in [[2,Vector3(0.,.23,.04)],[4,Vector3(-.022,-.229,.123)],[6,Vector3(.022,-.229,.123)]]:
		var at:Vector3=rig.global_transform*rig.get_bone_global_pose(n._bones[point[0]])*point[1]
		check(Rect2(.05,.02,.90,.96).has_point(screen(at)),"portrait "+key+" joint "+str(point[0]))

func capture(i:int,view:String,k:int):
	var key:String=ROLES[i-2]+"-"+view
	var wide:=view=="battle"
	if not film.is_empty():key="%04d"%count
	# Keep 3D effects live, including the new aid ribbons. Only the
	# combat view draws the 2D HUD and projected enemy health labels.
	g.hud.visible=wide
	fx.visible=wide
	g.hud.queue_redraw()
	var before:float=fx.clock
	for j in (3 if film.is_empty() else 1):
		await process_frame
		if DisplayServer.get_name()!="headless":await RenderingServer.frame_post_draw
	var env=g.camera.environment if g.camera.environment else g.get_world_3d().environment
	check(g.detail_quality()==3 and g.display16.shadow_mode==2 and g.page=="" and g.muted,"settings "+key)
	check(g.hero.is_visible_in_tree() and c.march.members.size()==2 and fx.clock>before,"world "+key)
	if sample=="after" and (wide or view=="work" and k==32):
		check(fx.arcana.mesh.get_surface_count()>0 and fx.get_child(1).is_visible_in_tree(),"effects "+key)
	var seats:=[]
	for a in c.party:
		seats.append(str(c.march.members[a].node.position))
	var attack:=[]
	for f in g.foes:
		attack.append([str(f.node.transform),f.stun,f.wind,str(f.shove)])
	var scene:=[view,k,c.party,seats,c.requests,c.delay,attack,g.hp,g.mana,g.muted,wide]
	print("PAIR28 ",key," ",JSON.stringify([str(g.hero.global_position),str(g.camera.global_transform),g.camera.fov,g.sun.light_energy,str(g.sun.rotation),env.tonemap_exposure,env.tonemap_white,scene,g.detail_quality(),g.display16.shadow_mode,g.wild.sail()]))
	composition(i,wide,key)
	if not folder.is_empty() and DisplayServer.get_name()!="headless":
		var pic:=root.get_texture().get_image()
		check(pic.get_size()==(Vector2i(1152,648) if film.is_empty() else Vector2i(960,540)),"size")
		check(pic.save_png(folder+"/"+key+".png")==OK,"write "+key)
	count+=1

func close_view(i:int,view:String,k:int):
	# Local +Z is the front of these folk, -X their right hand. Authored
	# anchors use the street's floor and the rest facing, never a moving bone.
	var seat:Vector3=g.floor_pos(STREET+seat_offset)
	var basis:=Basis(Vector3.UP,atan2(-seat_offset.x,-seat_offset.y))
	var aim:Vector3
	var arm:Vector3
	match view:
		"work":
			aim=[Vector3(-.14,1.32,.36),Vector3(-.09,1.33,.33),Vector3(0.,1.39,.25)][i-2]
			arm=[Vector3(-2.67,.61,1.61),Vector3(-2.46,.52,1.33),Vector3(-2.01,1.51,1.92)][i-2]
			arm=arm.rotated(Vector3.UP,(smoothstep(0.,81.,k)-.5)*.26)
		"tools":
			aim=[Vector3(-.12,1.29,.10),Vector3(-.11,1.30,.13),Vector3(.01,1.34,.22)][i-2]
			arm=[Vector3(-2.12,.47,2.25),Vector3(-2.01,.49,2.16),Vector3(-2.27,.83,2.10)][i-2]
			arm=arm.rotated(Vector3.UP,(smoothstep(0.,41.,k)-.5)*.43)
		"talk":
			aim=Vector3(0.,1.32 if i==3 else 1.38,.15)
			arm=Vector3(-1.76,.48,2.26).rotated(Vector3.UP,(smoothstep(0.,85.,k)-.5)*.27)
	var target:=seat+basis*aim
	g.camera.global_position=target+basis*arm
	g.camera.look_at(target)
	await capture(i,view,k)

func fight(i:int):
	await setup(i)
	# A real alerted knight begins a cleave with an archer in support.
	# Only the encounter setup is injected. World.step advances movement,
	# contact, assistance, cooldowns and all effects from here on.
	var f=g.spawn_enemy("knight",STREET.x-1.52,STREET.y-.42)
	var other=g.spawn_enemy("archer",STREET.x+1.45,STREET.y-2.97)
	f.active=true
	other.active=true
	g.windup(f,g.xz(f.node.position).direction_to(STREET))
	g.hp=g.max_hp*.4
	g.mana=0.
	var wounded:float=g.hp
	for k in 82:
		step()
		if k==0:
			check(c.delay[i]>0. and c.delay[c.party[0]]>0.,"both aided")
			check((f.wind==0. and f.stun==1.2) if c.has(2) else f.wind>0.,"interrupt")
			check(absf(g.hp-wounded-(roundf(g.max_hp*.16) if c.has(3) else 0.))<.2,"heal")
			check(absf(g.mana-(21. if c.has(4) else 0.))<.5,"restore")
			check((f.shove.length()>5.9 and other.shove.length()>5.9)==c.has(4),"push")
		if k==CONTACT[i-2] and sample=="after":
			for a in c.party:
				var m:Dictionary=c.march.members[a]
				check(m.act>0. and not m.reply and m.remaining>0. and not m.caption.is_empty(),"aid "+str(a))
		g.update_camera(DT)
		if film.is_empty() and k==32:await capture(i,"battle",k)
		if not film.is_empty() or k==CONTACT[i-2]:await close_view(i,"work",k)
	await finish()

func request(i:int):
	await setup(i)
	for k in 42:
		step()
		if not film.is_empty() or k==22:await close_view(i,"tools",k)
	g.panel("pause")
	g.command("company23")
	g.command("company23_view"+str(i))
	g.command("company23_talk%d_0"%i)
	g.command("company23_back")
	check(g.page=="pause" and c.requests[i]==1,"request")
	g.command("resume")
	for k in 86:
		step()
		if k==RESPONSE[i-2] and sample=="after":
			var m:Dictionary=c.march.members[i]
			check(m.act>0. and m.reply and m.answer==0 and g.notice.contains(c.V.ROADSIDE[i+1][0]),"answer "+str(i))
			print("ANSWER28 ",g.notice)
		if not film.is_empty() or k==RESPONSE[i-2]:await close_view(i,"talk",k)
	await finish()

func run():
	check(sample in ["before","after"],"SAMPLE")
	for i in range(2,5):
		if film.is_empty() or film==ROLES[i-2]:
			await fight(i)
			await request(i)
	check(count==(12 if film.is_empty() else 210),"frame count")
	print("AID28 ",count," errors ",errors)
	quit(int(errors>0))
