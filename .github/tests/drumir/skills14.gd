extends SceneTree

# Regression cases for the 0.14 combat clock, loadout UI and buffered powder.
var g
var p
var errors:=[]
var checks:=0
var uid:="user://skills14-%d.cfg"%Time.get_ticks_usec()
const BASE=10000

func _initialize():
	OS.set_environment("ECHO_QA","1")
	call_deferred("run")

func check(ok:bool,label:String):
	checks+=1
	if not ok:
		errors.append(label)
		push_error(label)

func prepare(job:int,branch:int):
	g.town.fresh()
	g.town.data.xp=g.town.Growth.threshold(22)
	g.build.job=job
	g.build.preset()
	g.quest_taken=true
	p.fresh()
	g.spawn_stage(1)
	g.panel("")
	g.hero.position=Vector3.ZERO
	g.face=Vector2.UP
	g.aim(g.hero,g.face)
	g.hp=g.max_hp
	g.mana=g.max_mana
	g.weapon_bonus=0.
	g.gift=-1
	g.invulnerable=0.
	g.state="idle"
	g.effects.clear()
	g.update_camera(1.)
	p.selected=branch
	for i in g.foes.size():
		var f=g.foes[i]
		f.node.position=Vector3(0,0,-1.1-i*.75)
		f.hp=BASE
		f.maximum=BASE
	return g.foes[0]

func refresh():
	g.hud.queue_redraw()
	await process_frame
	await process_frame

func lockout():
	var f=prepare(1,0)
	p.loadout[0]=[5,6] # Orb / Nova
	p.spare_moves[0]=[1,4,0,5]
	p.traits[0]=[0,1]
	p.points[0]=[2,2,2]
	check(p.cast(0) and p.cast(1),"original two casts")
	check(p.swap_lock==4. and f.hp<BASE,"damaging move starts lock")
	g.command("bag_open")
	g.command("bag_paths")
	check(g.page=="talents","open skill book during combat")
	g.command("talent_spells")
	g.command("talent_slot1")
	g.command("talent_leaf1")
	await refresh()
	check(p.tab==1 and p.socket==1 and p.leaf==1,"read-only slot and page navigation")
	check(g.hud.zones.has("talent_back") and g.hud.zones.has("talent_traits"),"book exits available")
	check(not g.hud.zones.has("talent_kit1") and not g.hud.zones.has("talent_skill4"),"combat controls disabled")
	for cmd in ["talent_skill4","talent_path2","talent_kit1","talent_add0","talent_sub1","talent_none","talent_reset"]:
		g.command(cmd)
		check(p.selected==0 and p.points[0]==[2,2,2] and p.loadout[0]==[5,6] and p.kit[0]==0,"no mutation "+cmd)
	g.command("talent_traits")
	g.command("talent_remove")
	g.command("talent_trait2")
	await refresh()
	check(p.traits[0]==[0,1] and p.tab==2,"passives read-only")
	check(not g.hud.zones.has("talent_remove") and not g.hud.zones.has("talent_trait2"),"no passive swapping")
	g.command("talent_stats")
	await refresh()
	check(not g.hud.zones.has("talent_path1") and not g.hud.zones.has("talent_add1"),"no rank change")
	check(p.swap_lock==4.,"pause cannot consume battle time")
	g.command("talent_back")
	g.command("bag_back")
	check(g.page=="","resume")
	p.arts.clear()
	p._recover(.8)
	check(p.swap_lock==4.,"cooldown bonuses leave lock untouched")
	p.tick(3.9)
	check(p.swap_lock>0. and p.swap_lock<.11,"time remaining")
	g.take_hit(12.,f)
	check(p.swap_lock==4.,"incoming hit renews lock")
	p.tick(1.)
	g.invulnerable=2.
	g.take_hit(12.,f)
	check(p.swap_lock==3.,"miss does not renew lock")
	g.damage_foe(f,10.,Vector2.UP)
	check(p.swap_lock==4.,"dealing damage renews lock")
	for i in 240:p.tick(1./60.)
	check(p.swap_lock==0.,"unlocks after 240 ticks")
	g.panel("talents")
	g.command("talent_spells")
	await refresh()
	check(g.hud.zones.has("talent_kit1"),"controls restored")
	g.command("talent_kit1")
	check(p.kit[0]==1 and p.loadout[0]==[1,4,0,5],"kit can change")
	g.command("talent_kit0")
	check(p.cd[0]>0. and p.cd[1]>0.,"cooldowns survive rebinding")
	p.engage()
	g.reset_combat()
	check(p.swap_lock==0.,"new fight starts unlocked")

func powder():
	var f=prepare(2,1)
	f.node.position=g.floor_pos(g.powder_target(Vector2.UP))
	g.action(5,Vector2.UP)
	g.update_powder(.2)
	var first:Vector2=g.powder_mark.target
	g.action(5,Vector2.RIGHT)
	check(not g.powder_mark.has("next_dir"),"ordinary cooldown still holds")
	check(p.cast(0) and g.powder_cd==0.,"grapeshot resets airborne cooldown")
	var hp:int=f.hp
	g.action(5,Vector2.RIGHT)
	g.action(5,Vector2.DOWN)
	check(g.powder_mark.target==first and g.powder_mark.time==.2,"first bomb kept")
	check(g.powder_mark.get("next_dir")==Vector2.RIGHT,"only the first follow-up counts")
	g.update_powder(.27)
	check(f.hp==hp,"no early blast")
	g.update_powder(.02)
	check(f.hp<hp,"first blast lands")
	check(g.powder_mark.get("dir")==Vector2.RIGHT and g.powder_cd==g.POWDER_DELAY,"second throw commits and pays cooldown")
	var other=g.foes[1]
	other.node.position=g.floor_pos(g.powder_mark.target)
	hp=other.hp
	g.update_powder(.49)
	check(g.powder_mark.is_empty() and other.hp<hp,"second blast lands")
	check(g.effects.filter(func(e):return e.type=="rune").size()==2,"exactly two bombs")
	g.powder_cd=0.
	g.action(5,Vector2.UP)
	g.powder_cd=0.
	g.action(5,Vector2.LEFT)
	g.reset_combat()
	g.update_powder(.5)
	check(g.powder_mark.is_empty() and g.powder_cd==0.,"buffer does not leak into another fight")

func staff():
	prepare(1,0)
	g.mana=22.
	g.begin_swing(Vector2.UP)
	check(not g.hero_hit.weak and p.cast(0) and g.mana==0.,"mana spent during wind-up")
	g.strike_pose(g.hero,g.hero_hit,Vector2.UP,0,true,g.CAST_POINT,g.length_sec,false)
	check(g.hero_hit.weak and g.history.back().weak and g.mana==0.,"spark and its echo reflect actual mana")

func desktop():
	prepare(2,1)
	var h=g.hud
	h.touch=false
	await refresh()
	var button:Rect2=h.skill_rect(5)
	check(button.end.x<=h.size.x*.5+226 and not button.intersects(h.skill_rect(4)),"powder slot inside desktop strip")
	h.press(-1,button.get_center())
	h.lift(-1)
	check(not g.powder_mark.is_empty(),"mouse starts powder flight")
	await refresh()
	g.powder_cd=0.
	h.press(-1,button.get_center())
	h.lift(-1)
	await refresh()
	check(g.powder_mark.has("next_dir"),"mouse queues follow-up")
	h.touch=true

func poison():
	var f=prepare(2,3)
	p.loadout[3]=[0,6] # Needle / Sentence
	f.brace=5. # isolate poison without adding the unrelated +35% breach follow-up.
	check(p.cast(0) and p.empowered_sentence(),"needle empowers sentence")
	var other=g.foes[1]
	other.hp=50
	check(not p.empowered_sentence(),"unpoisoned weaker victim hides glow")
	other.veiled=true
	check(p.empowered_sentence(),"arena concealment excludes hidden targets")
	other.veiled=false
	other.node.position=Vector3(0,0,-7)
	check(p.empowered_sentence(),"out-of-range victim excluded")
	g.mana=0.
	check(not p.empowered_sentence(),"no glow if out of mana")
	g.mana=g.max_mana
	p.cd[1]=.3
	check(not p.empowered_sentence(),"no glow on cooldown")
	for i in 254:p.tick(1./60.)
	check(p.arts.poison_steps==1 and p.empowered_sentence(),"last frame before final dose")
	p.tick(1./60.)
	check(p.arts.poison_steps==0 and not p.empowered_sentence(),"poison expires at 4.25 seconds")
	check(f.hp==BASE-5*roundi(18.*p.power()),"five individual doses")
	f=prepare(2,3)
	p.loadout[3]=[0,6]
	check(p.cast(0) and p.cast(1) and f.hp==BASE-roundi(105.*p.power()),"sentence uses boosted hit")

func damage():
	var f=prepare(0,1)
	p.points[1]=[5,5,5]
	check(is_equal_approx(p.blade_damage(f,2,false,100.),160.),"breaker regular cleave retained")
	f.kind="boss"
	check(is_equal_approx(p.blade_damage(f,0,false,100.),120.),"breaker boss scaling")
	check(is_equal_approx(p.blade_damage(f,2,false,100.),192.),"third strike on boss")

func run():
	g=load("res://world.tscn").instantiate()
	g.save_path=uid
	root.add_child(g)
	g.set_process(false)
	g.set_physics_process(false)
	g.sound.set_enabled(false)
	p=g.paths
	await process_frame
	g.command("enter")
	g.hud.touch=true
	await lockout()
	powder()
	staff()
	await desktop()
	poison()
	damage()
	g.queue_free()
	await process_frame
	DirAccess.remove_absolute(ProjectSettings.globalize_path(uid))
	print("SKILLS14 ",checks," checks, ",errors.size()," failures")
	quit(0 if errors.is_empty() else 1)
