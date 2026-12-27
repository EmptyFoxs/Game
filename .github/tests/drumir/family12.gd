extends "log28.gd"
# Revisit both banks and the dry track. Use on-screen dialogue buttons and
# the real quest controller, sampling arm chains between each pair of taps.
var peak:=0.
var jump:=0.
var last_pin:=[]
var lids:=[]
var words:=[]
var views:=0

func capture(title:String):
	if not OS.has_environment("KIN_HUD"):return
	await process_frame
	await RenderingServer.frame_post_draw
	var file:=OS.get_environment("KIN_HUD").path_join(title+".png")
	verify(root.get_texture().get_image().save_png(file)==OK,"capture "+title)

func follow(fam,frames:int):
	var mom=fam.mother()
	var girl=fam.get_node("Stesha")
	for i in frames:
		fam._process(1./60.)
		var j:=0
		for person in [mom,girl]:
			var rig:Skeleton3D=person.rig
			var pin:Vector3=person.contact
			peak=maxf(peak,rad_to_deg(person.bend))
			if last_pin[j]!=Vector3.INF:jump=maxf(jump,pin.distance_to(last_pin[j]))
			last_pin[j]=pin
			var state:Vector4=person.head._state
			lids[j]=maxf(lids[j],state.x)
			words[j]=maxf(words[j],state.y)
			for idx in [2,5]:
				var p:=rig.get_bone_pose_position(idx)
				var e:=rig.get_bone_pose_position(idx+1)
				var h:=rig.get_bone_pose_position(idx+2)
				verify(absf(p.distance_to(e)-person.UPPER)<.0001 and absf(e.distance_to(h)-person.FORE)<.0001,"constant length")
			var palm:=rig.get_bone_global_pose(7 if person.side>0 else 4)
			verify((palm*Vector3(-person.side*.027,.005,.151)).distance_to(pin)<.009,"pinch on index")
			if i==frames-1:
				var eye:Vector3=person.head.global_position
				var uv:Vector2=g.camera.unproject_position(eye)/root.get_visible_rect().size
				verify(uv.x>.04 and uv.x<.55 and uv.y>.06 and uv.y<.72,"head in view "+str(uv))
				verify(person.cloth.mesh.get_surface_count()==1 and person.head._head.mesh.get_surface_count()==1,"two surfaces")
				verify(person.high==(g.detail_quality()>=2),"portrait LOD")
			j+=1
		if fam.beat>0:
			var bobbin:Transform3D=girl.rig.get_bone_global_pose(4 if girl.side>0 else 7)
			verify((bobbin*Vector3(.099,-.025,.062)).distance_to(girl.spool)<.026,"shuttle in outer hand")
			verify(fam.cord.visible and fam.mesh.get_surface_count()==1,"wound thread")
			verify(fam.to_global(fam.from).distance_to(girl.to_global(girl.contact))<.009,"thread meets daughter's fingers")
			if fam.travel==1.:
				verify(fam.to_global(fam.to).distance_to(mom.to_global(mom.contact))<.009,"thread meets mother's fingers")
		if not failures.is_empty():return
	views+=frames

func scene_test(water:int,choice:int,quality:int):
	on_bank=false
	root.size=Vector2i(800,360) if quality%2 else Vector2i(640,360)
	if OS.has_environment("KIN_HUD") and quality>1:root.size=Vector2i(1152,648)
	path="user://family12_%d.cfg"%Time.get_ticks_usec()
	await start()
	g.display16.adaptive=false
	g.quality=quality
	g.draft.preset()
	g.command("enter")
	g.muted=true
	v=a.village
	a.grotto.choice=water
	a.grotto.opened=water!=0
	a.grotto.large=4 if water else 0
	v.ending=choice
	v.evidence=3
	v.stitches=4
	v.die=3
	v.day=1
	g.watch.elapsed=540.
	await press("world_open")
	tick(6)
	outside=w.root
	on_bank=true
	steer(Vector2(-16,8))
	steer(a.POINTS[v.site(a)]+Vector2(1.55,.65))
	await talk()
	if not failures.is_empty():return
	var fam=v.family._family(a)
	fam.set_process(false)
	var girl=fam.get_node("Stesha")
	verify(fam.mother().side==-girl.side and fam.mother().side==(1 if water==1 else -1),"inside hands mirrored")
	last_pin=[Vector3.INF,Vector3.INF]
	lids=[0.,0.]
	words=[0.,0.]
	follow(fam,54)
	if not failures.is_empty():return
	await press("wander28_kin_next")
	follow(fam,74)
	verify(girl.greeting and not fam.mother().greeting and girl.reach>.68,"unwinding")
	await press("wander28_stay" if choice==1 else "wander28_join")
	follow(fam,71)
	if not failures.is_empty():return
	verify(fam.travel==float(choice==1) and (girl.palm_up>.94)==(choice==2),"open palm or shared thread")
	var fingers:Skeleton3D=girl.rig
	var palm:=fingers.get_bone_global_pose(7 if girl.side>0 else 4)
	for i in range(1,4):
		var offset:=palm.affine_inverse()*fingers.get_bone_global_pose(7+i)
		var root_point:=Vector3(girl.side*(-.029+i*.0195),.004,.072-i*.002)
		var tip:=Vector3(root_point.x,-.022-.012*i,.134-.008*i)
		verify((offset*root_point).distance_to(root_point)<.0001,"fixed knuckle")
		verify(((offset*tip).y>-.015)==(choice==2),"unfold free fingers for invitation")
	await capture("choice-"+str(quality))
	await press("wander28_kin_next")
	follow(fam,54)
	verify((fam.mother().salute>.95)==(choice==2),"different reply")
	await press("wander28_kin_next")
	follow(fam,42)
	verify(v.paid and v.promised==choice,"reward")
	for j in 2:verify(words[j]>.64 and lids[j]>.87,"both speak and blink while muted")
	for parcel in [1,2,3]:
		v.fourth.state=parcel
		v._speak(a)
		follow(fam,43)
		if parcel==1:verify(fam.mother().salute>.92,"hand at heart")
		if parcel==2:verify(girl.salute>.86 and "Нины" in v._dialogue(a)[1],"parcel on the road")
		if parcel==3:verify(girl.look<-.74 and fam.mother().look<-.49,"look towards the water")
	v.fourth.state=0
	fam.set_process(true)
	await press("wander28_back")
	verify(not fam.cord.visible and g.hero.visible,"return to exploration")
	for person in [girl,fam.mother()]:
		var spot:Vector3=person.global_position
		steer(Vector2(spot.x,spot.z+.92))
		w.refresh()
		verify(w.tap(g.camera.unproject_position(spot+Vector3.UP)) and a.scene==Site.FAMILY,"touch "+str(person.name))
		if not failures.is_empty():return
		await press("wander28_back")
	await wake(false)
	verify(v.paid and v.promised==choice and v.family._family(a).who<0,"reload between visits")
	await finish()
	DirAccess.remove_absolute(ProjectSettings.globalize_path(path))

func run():
	for i in 4:
		await scene_test([0,1,2,1][i],[1,2,2,1][i],i)
		if not failures.is_empty():break
	verify(peak<33. and jump<.067,"wrist angle and maximum motion "+str([peak,jump]))
	print("POSE12 ",views," frames, ",steps," steps, wrist ",peak," deg, largest step ",jump)
	print("FAMILY12 ",checks," checks, ",failures.size()," failures")
	terrain.free()
	quit(int(not failures.is_empty()))
