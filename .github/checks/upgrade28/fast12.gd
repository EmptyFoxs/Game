extends "../../tests/drumir/log28.gd"

# Stress the gesture clock with rapid taps, variable deltas and quality
# changes mid-pose. This intentionally supplies all eight saved states.
func run():
	root.size=Vector2i(640,360)
	path="user://swift12_%d.cfg"%Time.get_ticks_usec()
	await start()
	g.display16.adaptive=false
	g.draft.preset()
	g.command("enter")
	g.muted=true
	v=a.village
	v.ending=1
	v.evidence=3
	v.stitches=4
	v.day=1
	v.paid=true
	g.watch.elapsed=540.
	await press("world_open")
	tick(6)
	steer(Vector2(-16,8))
	steer(a.POINTS[v.site(a)]+Vector2(1.55,.65))
	await talk()
	if not failures.is_empty():quit(1);return
	var fam=v.family._family(a)
	fam.set_process(false)
	var girl=fam.get_node("Stesha")
	var mom=fam.mother()
	var max_step:=0.
	var hands:Vector3=girl.to_global(girl.thread_tip)
	var n:=0
	var budget:=[]
	for i in 32:
		v.promised=i%2+1
		v.fourth.state=floori(i/2.)%4
		v._begin_talk(a)
		for beat in range(1,5):
			g.command("wander28_kin_next")
			verify(v.beat==beat,"rapid advancement")
		for k in 108:
			var previous:=hands
			g.quality=(i+floori(k/6.))%4
			fam._process([1./30.,1./60.,1./15.,1./120.][k%4])
			hands=girl.to_global(girl.thread_tip)
			max_step=maxf(max_step,previous.distance_to(hands))
			if i==0 and k%6==0 and k<24:
				var row:=[g.quality]
				for actor in [mom,girl]:
					row.append((actor.cloth.mesh.surface_get_array_index_len(0)+actor.head._head.mesh.surface_get_array_index_len(0))/3)
				budget.append(row)
			verify(hands.is_finite() and girl.high==mom.high and girl.high==(g.detail_quality()>=2),"detail cycle")
			verify(fam.to_global(fam.from).distance_to(hands)<.001,"finger follows through detail change")
			if k>=34:
				if v.promised==1:verify(fam.to_global(fam.to).distance_to(mom.to_global(mom.thread_tip))<.001,"pinch after taps")
				else:verify(fam.travel==0. and girl.palm_up>.99,"open after taps")
			n+=1
		fam.speak(-1)
		verify(not fam.cord.visible,"thread not retained")
	g.command("wander28_back")
	await finish()
	terrain.free()
	DirAccess.remove_absolute(ProjectSettings.globalize_path(path))
	print("FAST12 ",n," frames ",checks," checks ",failures.size()," failures, max sampled motion in mm ",max_step*1000.," budget ",budget)
	quit(int(not failures.is_empty()))
