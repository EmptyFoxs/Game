extends "log28.gd"
# Start at the gates. Turn around on the threshold, walk past both jambs
# without entering, then cross the room twice using the actual touch stick.
var recording:=false
var passing:=false
var peak:=0.
var peak_cut:=0.
var span:=0
var side_frames:=0
var blocked:=0
var swings:=0
var walls:TriangleMesh
var roof:TriangleMesh
var props:TriangleMesh

func screen(point:Vector3)->Vector2:
	var p:Vector3=g.camera.to_local(point)
	if p.z>=0.:return Vector2.INF
	return Vector2(.5,.5)+Vector2(p.x/root.size.aspect(),-p.y)/(-2.*p.z*tan(deg_to_rad(g.camera.fov*.5)))

func line_of_sight(point:Vector3):
	# Reject any first hit not fully clear in the opaque material's corridor.
	var eye:Vector3=g.camera.global_position
	var at:Vector3=v._root.global_position
	var focus:Vector3=v.house._surface.get_shader_parameter("focus")
	var aim:=eye-focus
	var opening:float=v.house.opening
	for shape in ([walls,props,roof] if opening<1. else [walls,props]):
		var hit:Dictionary=shape.intersect_segment(eye-at,point-at)
		if hit.is_empty():continue
		var local:Vector3=hit.position
		var pos:Vector3=local+at
		var offset:=pos-focus
		var depth:=offset.dot(aim)/aim.length_squared()
		if depth>0. and depth<1. and offset.y>-.64 and (offset-depth*aim).length_squared()<=1.12:continue
		if shape==roof and ((local-Vector3(0,2.28,3.24))*Vector3(.8,.65,.88)).length()+.14<opening*7.82:continue
		if shape!=roof and local.x>3.41 and local.z> -2.84 and eye.x>pos.x and focus.x<pos.x and local.y>lerpf(3.35,.52,opening)+.23*smoothstep(1.6,2.84,absf(local.z)):continue
		blocked+=1
		if blocked<=3:print("SIGHT ",w.pos()-HOME," ",local," point ",point-at," ",opening)

func tick(n:int):
	if not recording:
		super(n)
		return
	for i in n:
		var eye:Vector3=g.camera.position
		var prev:float=v.house.opening
		var was:bool=v._cut
		var old:Vector2=w.pos()
		g.step(1./60.)
		g.update_camera(1./60.)
		steps+=1
		var cut:float=v.house.opening
		if not was and v._cut:
			swings+=1
			verify(Site.inside(w.pos()),"only open from inside")
		if passing:
			side_frames+=1
			verify(not Site.inside(w.pos()) and not v._cut and cut==0. and v.framing==0.,"walk outside")
		peak=maxf(peak,eye.distance_to(g.camera.position))
		peak_cut=maxf(peak_cut,absf(prev-cut))
		verify(old.distance_to(w.pos())<.18 and w.travel_target==null,"continuous approach")
		verify(cut>=prev if v._cut else cut<=prev,"no reversal glitch")
		verify(is_equal_approx(v.house._cover.get_shader_parameter("opening"),cut) and v.house._hood.visible==(cut<1.),"material and visibility")
		if cut>0. and cut<1.:span+=1
		for h in [.15,1.,1.91]:
			var actor:Vector3=g.hero.global_position+Vector3.UP*h
			verify(Rect2(.075,.065,.85,.87).has_point(screen(actor)),"hero in view")
			line_of_sight(actor)
		for id in [Site.BENCH,Site.KILN]:
			if not v.reaches(w,id):continue
			var centre:=Vector3(-2.70,1.05,-.75) if id==Site.BENCH else Vector3(2.61,1.28,-1.64)
			verify(Rect2(.15,.12,.70,.67).has_point(screen(v._root.global_position+centre)),"target in view "+str(id))

func run():
	root.size=Vector2i(1280,720)
	path="user://threshold%d.cfg"%Time.get_ticks_usec()
	await start()
	g.display16.adaptive=false
	g.draft.preset()
	g.command("enter")
	g.muted=true
	await press("world_open")
	tick(6)
	v=a.village
	trail()
	for size in [Vector2i(1280,720),Vector2i(2400,1080)]:
		root.size=size
		await process_frame
		for quality in 4:
			g.quality=quality
			v.update(w,0.)
			walls=v.house._room.mesh.generate_triangle_mesh()
			roof=v.house._hood.mesh.generate_triangle_mesh()
			props=v.house._trade.mesh.generate_triangle_mesh()
			for zoom in g.ZOOM:
				g.zoom_to=zoom
				steer(HOME+Vector2(-2.6,4.4))
				tick(10)
				recording=true
				passing=true
				tick(8)
				for p in [Vector2(-1.4,4.12),Vector2(-.33,3.48),Vector2(.44,3.34),Vector2(1.42,4.04),Vector2(2.5,4.38)]:
					steer(HOME+p)
				passing=false
				steer(HOME+PORCH)
				steer(HOME+Vector2(0.,2.54))
				verify(v._cut and v.house.opening>0. and v.house.opening<1.,"turn during opening")
				steer(HOME+PORCH)
				tick(25)
				verify(v.house.opening==0.,"closed on retread")
				var flip:=1 if quality%2 else -1
				for p in [Vector2.ZERO,Vector2(-1.30*flip,-.74),Vector2.ZERO,Vector2(1.28*flip,-1.15),Vector2.ZERO,PORCH]:
					steer(HOME+p)
				tick(36)
				recording=false
				if not failures.is_empty():break
			print("THRESHOLD ",size," tier ",quality," turns ",swings," travel %.3f cut %.4f blocked "%[peak,peak_cut],blocked)
			if not failures.is_empty():break
		if not failures.is_empty():break
	verify(swings==80 and side_frames>6000 and span>1800,"all passes")
	verify(peak<.50 and peak_cut<.069 and blocked==0,"camera bounds and sight")
	await finish()
	terrain.free()
	DirAccess.remove_absolute(ProjectSettings.globalize_path(path))
	print("THRESHOLD11 ",checks," checks, ",side_frames," outside, ",span," transition ticks, ",failures.size()," failures")
	quit(int(not failures.is_empty()))
