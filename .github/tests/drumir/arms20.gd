extends SceneTree

var g
var a
var r
var count:=0
var failed:=0
var savefile:="user://arms20_%d.cfg"%Time.get_ticks_usec()

func _initialize():
	OS.set_environment("ECHO_QA","1")
	call_deferred("run")

func check(ok:bool,msg:String):
	count+=1
	if not ok:
		failed+=1
		if failed<15:push_error("Arms20 "+msg)

func frame():
	await process_frame
	await process_frame

func tap(key:String):
	await frame()
	var h=g.hud
	check(h.zones.has(key),"missing "+key+" on "+g.page)
	if not h.zones.has(key):return
	var b:Rect2=h.zones[key]
	check(Rect2(Vector2.ZERO,h.size).encloses(b) and b.size.y>=51.,"screen "+key)
	for cmd in h.zones:
		if cmd!=key:check(not b.intersects(h.zones[cmd]),key+" overlaps "+cmd)
	for down in [true,false]:
		var e:=InputEventScreenTouch.new()
		e.pressed=down
		e.index=0
		e.position=b.get_center()
		h._input(e)
	await frame()

func capture(label:String):
	var dir:=OS.get_environment("CAPTURE")
	if dir.is_empty() or DisplayServer.get_name()=="headless":return
	await frame()
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png(dir+"/"+label+".png")

func overview():
	g.panel("pause")
	await tap("legacy20")
	await tap("arms20")
	check(g.page=="arms20" and paused,"pause and open")
	await tap("arms20:bind")
	check(a.route==0 and not r.active,"locked before 5 souls")
	await capture("arms_start")
	if DisplayServer.get_name()=="headless":
		a.study.requested=true
		a.study._render(a)
		check(is_instance_valid(a.study.article) and a.study.article.mesh!=null,"display case geometry")
		await frame()
	for i in 5:r.fallen({"node":g.hero,"kind":"knight"})
	await tap("arms20:2")
	await tap("arms20:right")
	await tap("arms20:left")
	check(a.route==0 and not g.hero._rig.has_node("SoulForge"),"preview is isolated")
	# Combo/bolt/echo and cooldown locks must also apply to the new entry.
	g.bolts.append({})
	await tap("arms20:bind")
	check(not r.active,"in-flight bolt")
	g.bolts.clear()
	g.paths.swap_lock=.5
	await tap("arms20:bind")
	check(not r.active,"combat lock")
	g.paths.swap_lock=0.
	await tap("arms20:bind")
	check(a.route==2 and r.active and g.hero._rig.has_node("SoulForge"),"first inscription")
	await tap("arms20:forge")
	check(g.page=="rel15" and not is_instance_valid(a.study.view),"fitting room closes")
	await tap("rel15_back")
	check(g.page=="arms20","return to weapon")
	await tap("arms20:clear")
	check(a.route==0 and r.active,"removing sign keeps soul")
	await tap("arms20:1")
	await tap("arms20:bind")
	await tap("legacy20")
	check(g.page=="legacy20" and not is_instance_valid(a.study.view),"back closes study")
	g.panel("")

func grades():
	g.spawn_stage(1)
	var foe:Dictionary=g.foes[0]
	var other:Dictionary=g.foes[1]
	for tier in [1,2,3]:
		r.souls=r.TOTAL[tier]
		r.wakes=r.SEALS[tier]
		r.active=1
		for job in 3:
			g.build.job=job
			a.enter()
			a.route=1
			a.impact(foe,100.,false,true,false)
			a.impact(foe,100.,false,false,true)
			check(a.marks.is_empty(),"no echoes or weak bolts")
			check(is_equal_approx(r.blade({"grip":0},foe,0,false,100.),100.),"first mark")
			a.impact(foe,100.,false,false,false)
			check(a.impact(other,100.,true,false,false)==100.,"target ownership")
			g.mana=0.
			foe.stun=0.
			g.cooldown[3]=3.
			check(is_equal_approx(a.impact(foe,100.,true,false,false),100.+a.POWER[tier]),"tier burst")
			check(a.impact(foe,100.,true,false,false)==100.,"consumed")
			check([foe.stun>0.,g.mana==6.,g.cooldown[3]<3.][job]==(tier>=2),"class burst")
			a.impact(foe,100.,false,false,false)
			a.impact(foe,100.,false,false,false)
			a.step(2.5)
			check(a.marks.is_empty(),"missed window")
			a.route=2
			r.riposte=0.
			g.mana=0.
			g.cooldown[2]=1.
			a.impact(foe,100.,true,false,false)
			a.impact(other,100.,true,false,false)
			check(is_equal_approx(r.guard(100.),100.-a.BLOCK[tier]) and r.guard(100.)==100.,"single charge")
			check([r.riposte>0.,g.mana==8.,g.cooldown[2]==0.][job]==(tier>=2),"class defense")
			r.riposte=0.
			a.impact(foe,100.,true,false,false)
			a.step(3.1)
			check(r.guard(100.)==100.,"expired ward")

func bolts():
	g.build.job=1
	g.build.preset()
	g.spawn_stage(1)
	g.hero.position=Vector3.ZERO
	var f:Dictionary=g.foes[0]
	f.node.position=Vector3.FORWARD*3.
	f.hp=5000.
	f.maximum=f.hp
	a.route=1
	g.launch_spell(g.hero,Vector2.UP,0,false,false)
	check(a.marks.is_empty(),"casting alone has no effect")
	g.update_spells(.28)
	check(a.marks.size()==1,"intercept credits hit")
	g.launch_spell(g.hero,Vector2.UP,1,false,false)
	g.update_spells(.28)
	g.launch_spell(g.hero,Vector2.UP,2,false,false)
	g.update_spells(.28)
	check(a.marks.is_empty() and f.hp<5000.,"third bolt releases mark")

func trophy():
	check(a.undead({"pack":{"region":2,"native":true,"role":"guard"}}),"bone guard")
	check(not a.undead({"pack":{"region":2,"native":false,"role":"guard"}}),"living guard")
	check(not a.undead({"pack":{"region":2,"role":"stag"}}),"unrelated creature")
	g.arena14.active=true
	r.fallen({"node":g.hero,"kind":"knight","role":"shade"})
	g.arena14.active=false
	check(a.slain==0,"arena excluded")
	var f:Dictionary=g.foes[0]
	f.role="shade"
	g.damage_foe(f,100000.,Vector2.UP)
	r.fallen(f)
	check(a.slain==1,"one claim per corpse")
	for i in 98:r.fallen({"node":g.hero,"kind":"knight","hunt":{"role":"shade"}})
	check(a.slain==99 and not a.eater(),"threshold exclusive")
	r.fallen({"node":g.hero,"kind":"knight","pack":{"role":"shade"}})
	r.fallen({"node":g.hero,"kind":"knight","pack":{"role":"shade"}})
	check(a.slain==100 and r.name_of()=="Пожиратель мёртвых","100 exact trophy")
	r.wakes=0
	check(a.chapters()==[0,3],"no seal bypass")
	r.wakes=3
	check(is_equal_approx(a.impact({"role":"shade"},100.,false,false,false),115.),"trophy bonus")
	check(a.impact({"role":"guard"},100.,false,false,false)==100.,"no bonus versus normal guard")
	g.spawn_stage(0,true)
	g.panel("arms20")
	await frame()
	await tap("arms20:story")
	check(a.chapter==0,"reread inscription")
	await capture("arms_eater")
	g.panel("")

func models():
	var meshes:={}
	g.gear.made[0]=3
	g.gear.worn[0]=3
	for job in 3:
		g.build.job=job
		g.build.preset()
		g.spawn_stage(0,true)
		var rig=g.hero._rig
		var point:Vector3=g.hero.blade_points()[1]
		for path in [1,2]:
			a.route=path
			for trophy_on in [false,true]:
				a.slain=100 if trophy_on else 0
				r.dress(g.hero)
				var mesh=rig.get_node("SoulForge").get_child(0).mesh
				var verts=mesh.surface_get_arrays(0)[Mesh.ARRAY_VERTEX]
				check(mesh.get_surface_count()==1 and verts.size()>150 and verts.size()<12000,"bounded mesh")
				check(not meshes.has(hash(verts)),"distinct silhouette")
				meshes[hash(verts)]=true
				check(not rig.get_node("EquippedPiece0").visible,"one guard")
				check(g.hero.blade_points()[1].distance_to(point)<.00001,"identical collision socket")
				var study=r.art.legendary(job,path,3,trophy_on,true)
				check(study!=mesh and study.get_aabb().size.y>1.,"separate case model")
				if not trophy_on:
					g.panel("arms20")
					await capture("arms_%d_%d"%[job,path])
					g.panel("")
		r.active=0
		r.dress(g.hero)
		check(rig.get_node("EquippedPiece0").visible and not rig.has_node("SoulForge"),"original weapon returns")
		r.active=1

func save():
	g.build.job=2
	g.build.preset()
	g.save_game()
	var cfg:=ConfigFile.new()
	check(cfg.load(savefile)==OK,"save file")
	var copy=g.profiles.transfer.decode(g.profiles.transfer.encode(cfg))
	check(copy!=null,"transfer")
	if copy==null:return
	r.read_save(copy)
	check(a.slain==100 and a.route==2 and a.barrier==0. and a.marks.is_empty(),"no temporary charges on import")
	cfg.erase_section_key("relics","inscription20")
	cfg.erase_section_key("relics","undead20")
	r.read_save(cfg)
	check(a.slain==0 and a.route==0 and r.live()==3,"previous save remains valid")
	cfg.set_value("relics","inscription20",999)
	cfg.set_value("relics","undead20","100")
	r.read_save(cfg)
	check(a.slain==0 and a.route==0,"malformed data ignored")
	r.fresh()
	check(a.route==0 and a.slain==0 and a.marks.is_empty(),"per hero")

func run():
	g=load("res://world.tscn").instantiate()
	g.save_path=savefile
	root.add_child(g)
	g.set_process(false)
	g.set_physics_process(false)
	g.sound.set_enabled(false)
	g.draft.job=0
	g.draft.preset()
	g.command("enter")
	a=g.arms20
	r=g.relics
	await overview()
	grades()
	bolts()
	await trophy()
	await models()
	save()
	g.queue_free()
	await frame()
	DirAccess.remove_absolute(ProjectSettings.globalize_path(savefile))
	print("ARMS20 %d checks · %d errors"%[count,failed])
	quit(int(failed>0))
