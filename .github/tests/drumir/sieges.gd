extends SceneTree

const Fortress=preload("res://sieges/fortress.gd")
const Navigation=preload("res://journey/navigation.gd")
var g
var failures:=[]
var checks:=0
var peak:=0
var profile:="user://drumir_siege_%d.cfg"%Time.get_ticks_usec()

func _initialize():
	OS.set_environment("ECHO_QA","1")
	call_deferred("run")
func check(ok:bool,label:String):
	checks+=1
	if not ok and label not in failures:
		failures.append(label)
		printerr("SIEGE FAIL ",label)

func maps():
	for i in 36:
		for defend in [false,true]:
			var fort:=Fortress.new()
			var parent:=Node3D.new()
			var data:=fort.build(parent,i,defend,Color("d87032"),Color("7ceccc"),2)
			var nav:=Navigation.new()
			nav.setup(data)
			var label:="%s / %d "%[data.title,i]
			check(nav.valid(data.start,.36),label+"spawn")
			for site in data.sites:
				check(nav.valid(site.pos,.36),label+site.key)
				var path:=nav.plan(data.start,site.pos)
				check(path.is_empty()==(not defend and site.key=="flag"),label+"closed "+site.key)
			fort.tick(.1,data.start,.0,.1)
			fort.hit(.4)
			check(not fort.bands.back().visible,label+"lost bolt")
			fort.hit(.0)
			fort.tick(1.7,data.start,.5,1.1)
			check(not fort.panels.front().visible,label+"collapsed gate")
			nav.walls.erase(fort.gate)
			nav.grids.clear()
			for site in data.sites:check(not nav.plan(data.start,site.pos).is_empty(),label+"open "+site.key)
			parent.free()

# Pilot a live hero using ordinary attack, movement and command input. There
# are no forced hits, teleports, deleted enemies or skipped phases.
func fight(defend:bool):
	g.start_siege(28,defend)
	var s=g.siege
	check(s.active and s.defending==defend and g.locals.hostile(),"start")
	if not s.active:return
	check(s.squad.size()>=2,"allied reinforcements")
	check(g.locals.nav.walls.has(s.fort.gate),"closed gate collision")
	g.command("siege_order")
	check(not s.following,"issue order")
	g.command("siege_order")
	var visited:={}
	var clock:=-999
	var fired:=false
	var ram:=false
	for n in 3600:
		visited[s.phase]=true
		peak=maxi(peak,g.alive_count())
		if n%30==0 and g.hp<g.max_hp*.49:g.action(4)
		var nearby=g.nearest(6.0)
		if nearby!=null and not g.clear_path(g.xz(nearby.node.position),s.hero_pos()):nearby=null
		g.attack_held=nearby!=null
		if nearby!=null:g.hud.auto_dir=s.hero_pos().direction_to(g.xz(nearby.node.position))
		if n-clock>11:
			if s.phase==0:
				if defend and s.ram_wait<=0 and s.stage_time>=2.:
					g.command("siege_ram")
					clock=n
				elif defend and s.fire_wait<=0:
					g.command("siege_engine")
					clock=n
				elif not defend and s.ram_wait<=0:
					g.command("siege_ram")
					clock=n
			elif not g.attack_held and (s.phase==1 or (not g.locals.near("flag") and s.phase==2)):
				g.command("siege_focus")
				clock=n
		g.step(1./30.)
		fired=fired or s.fire_wait>0.
		ram=ram or s.ram_wait>0.
		if g.resolving or g.hp<=0:break
	g.attack_held=false
	g.hud.auto_dir=Vector2.ZERO
	check(s.won and g.hp>0,"won "+str(defend))
	check(visited.has_all([0,1,2]),"all phases")
	check(s.kills>0 and s.progress>=1.,"hold")
	check(s.fort.gate not in g.locals.nav.walls or defend,"removal")
	check(fired if defend else ram,"used siege engine")
	if not g.resolving:g.finish_siege(false)
	await process_frame
	await process_frame
	check(not s.active and s.squad.is_empty() and s.shots.is_empty(),"unload")
	check(g.locals.kind=="city" and g.locals.region==28,"return to district")
	check(g.politics.owner(28)==g.politics.member,"territory")

func run():
	maps()
	g=load("res://world.tscn").instantiate()
	g.save_path=profile
	root.add_child(g)
	g.set_process(false)
	g.set_physics_process(false)
	g.sound.set_enabled(false)
	g.command("new")
	g.draft.job=1
	g.command("enter")
	g.politics.member=1
	g.politics.projects[3]=1
	await fight(false)
	await fight(true)
	check(peak<=6,"mobile enemy cap")
	# Let a hostile party breach and occupy an undefended flag.
	g.start_siege(28,true)
	var s=g.siege
	if s.active:
		g.locals.walk(g.locals.sites.exit.pos)
		for n in 2400:
			g.step(1./30.)
			if g.resolving:break
		check(g.resolving and (s.lost or g.hp<=0),"ignored incursion loses")
		await process_frame
		await process_frame
		check(g.politics.owner(28)!=g.politics.member,"lost territory")
	else:check(false,"start defeat")
	DirAccess.remove_absolute(ProjectSettings.globalize_path(profile))
	print("SIEGES | 72 layouts, checks ",checks,", peak ",peak,", failures ",failures)
	quit(0 if failures.is_empty() else 1)
