extends "grym34.gd"

# Only the previous eight records are prepared. The hero then walks to the
# hill on the normal roads. The pursuit is defeated via HUD attack touches.
var battles:=0
var strikes:=0
func photo(label:String,side:int):
	if label.begins_with("tuzik"):await take("memory-"+label+str(side))

func _attack(index:int,axis:Vector2):
	var from:Vector2=g.hud.action_center(index)
	var base:Vector2=g.camera.unproject_position(g.hero.position)
	var travel:Vector2=g.camera.unproject_position(g.hero.position+Vector3(axis.x,0,axis.y))-base
	for down in [true,false]:
		var touch=InputEventScreenTouch.new()
		touch.pressed=down
		touch.index=1
		touch.position=from if down else from+travel.normalized()*54.
		g.hud._input(touch)
		if down:ok(g.hud.held.get(1,-1)==index,"skill "+str(index))
	taps+=1

func battle(side:int):
	var hunt=g.saga.field.tuzik
	var group:String=w.packs._quest_key(hunt.origin)
	var peak:=0
	for i in 1220:
		if hunt.cleared or not failed.is_empty():break
		var near:=INF
		var axis:=Vector2.ZERO
		var live:=0
		for f in g.foes:
			if f.dead or not f.has("pack") or f.pack.group!=group:continue
			live+=1
			var gap:Vector2=g.xz(f.node.position)-w.pos()
			if gap.length()<near:
				near=gap.length()
				axis=gap
		if live==2 and peak<2:await photo("tuzik-duel",side)
		peak=maxi(peak,live)
		if near<8. and i%6==0 and g.state in ["idle","run"]:
			_attack(0,axis)
			strikes+=1
		if near<4.8 and g.powder_cd<=0:_attack(5,axis)
		if near<7. and g.ghost==null and g.cooldown[3]<=0 and g.history.size()>2 and i%12==0:_attack(3,axis)
		recover()
		advance()
		if i%45==0:await process_frame
	if not ok(peak==2 and hunt.cleared and not hunt.pending(w) and not g.saga.receipt,"pursuers "+str([peak,hunt.origin,w.pos(),w.packs._ambushes,g.hp,g.state])):return
	for i in 34:advance()
	battles+=1

func start_hill(side:int):
	save="user://hunt_%d_%d.cfg"%[side,Time.get_ticks_usec()]
	await launch()
	for key in ["class1","next","next","enter","pause","settings16","settings16_reset","settings16_auto","quality","quality","shadows","settings16_back","resume"]:await press(key)
	for n in 8:g.saga.answers.append(side if g.saga.scene(n)[0]=="vow" else -1)
	g.saga.paid=8
	g.saga.traces={7:side}
	g.saga._prepare()
	await press("quarter")
	stick=InputEventScreenTouch.new()
	stick.index=3
	drag=InputEventScreenDrag.new()
	drag.index=3
	await press("guide_open")
	for page in 4:
		if g.hud.zones.has("guide_saga") or not g.hud.zones.has("guide_next"):break
		await press("guide_next")
	await press("guide_saga")
	await press("saga_play")
	await hit("begin")
	if not ok(g.saga.field.playing(g.saga) and l.active and g.page=="","accepted at the gate"):return
	await venue("exit")
	await press("world_open")
	await road(Vector2(145,-9),"north")
	await road(w.center(1)+Vector2(-13,-1),"arrival1")

func hunt_path(side:int):
	if not failed.is_empty():return
	var area:Vector2=w.center(1)
	for n in 3:
		var key:String=g.saga.field.id(8,n)
		if not ok(w.objs.has(key),"loaded "+key):return
		var dest:Vector2=w.objs[key].pos
		if n>0:ok(dest.distance_to(area)>=26. and w.cell(dest)==w.cell(area),"outside the sanctuary")
	await mark(8,0)
	if not failed.is_empty():return
	if not ok(g.tracker.info(g.tracker.Pin.SAGA).detail.contains("Холм Гнолов"),"tracker"):return
	await hit("at2")
	await hit("resume")
	await relaunch()
	if not ok(g.saga.field.tuzik.seen==4 and not g.saga.field.tuzik.found,"one print after reload"):return
	for i in 12:advance()
	await press("world_use")
	await hit("at0")
	await hit("at1")
	await hit("at2")
	if not ok(g.saga.field.note!="" and not g.saga.field.tuzik.found,"breath or body"):return
	await photo("tuzik-print",side)
	await hit("at"+str(side))
	if not ok(g.saga.field.tuzik.found,"clue depends on the rope"):return
	await hit("hold" if side==0 else "mislead")
	if not ok(g.page=="" and g.saga.field.tuzik.side==side,"chosen path"):return
	var anchor:Vector2=w.objs[g.saga.field.id(8,side+1)].pos
	if not ok(g.saga.field.target(g.saga)==anchor,"trek to ambush"):return
	await mark(8,side+1)
	if not failed.is_empty():return
	await hit("call")
	if not ok(g.page=="" and g.saga.field.tuzik.pending(w) and not g.saga.receipt,"a real ambush"):return
	await relaunch()
	if not ok(g.saga.field.tuzik.pending(w) and not g.saga.field.tuzik.cleared and g.saga.field.tuzik.origin==anchor,"saved pursuit"):return
	await battle(side)
	if not failed.is_empty():return
	await relaunch()
	if not ok(g.saga.field.tuzik.cleared and not g.saga.receipt,"the fight persists"):return
	for i in 10:advance()
	if side==1:await road(area+Vector2(-11,-18),"ridge")
	await mark(8,0)
	if not failed.is_empty():return
	await hit("resume")
	await photo("tuzik-pair",side)
	await press("world_use")
	var p:Vector2=w.pos()
	var cash:int=g.town.data.silver
	var loot:int=g.gear.materials[1-side]
	var pay:int=g.saga.silver(8)
	await hit("release")
	if not ok(g.saga.receipt and g.saga.traces.get(8)==side and g.saga.field.choice.get(8)==side,"the lead and the way"):return
	await press("saga_next")
	if not ok(g.saga.current()==9 and not g.saga.echo(9).is_empty(),"Gunar remembers"):return
	await press("saga_close")
	if not ok(w.active and w.pos()==p,"no move"):return
	await relaunch()
	if not failed.is_empty():return
	for i in 12:advance()
	var mark8:Dictionary=w.objs[g.saga.field.id(8,0)]
	if not ok(w.focus==mark8.key and mark8.node.has_node("Cast_Тузик") and mark8.node.has_node("Cast_Лаит"),"the two witnesses"):return
	await press("world_use")
	ok(g.page=="" and g.town.data.silver==cash+pay and g.saga.traces.get(8)==side and g.gear.materials[1-side]==loot+1,"single reward")
	await photo("tuzik-outcome",side)
	runs+=1

func go():
	OS.set_environment("ECHO_QA","1")
	root.disable_3d=true
	if DisplayServer.get_name()=="headless":root.size=Vector2i(844,390)
	scene=load("res://world.tscn")
	capture_dir=OS.get_environment("TUZIK34_SHOTS")
	for side in 2:
		await start_hill(side)
		await hunt_path(side)
		await retire()
		DirAccess.remove_absolute(ProjectSettings.globalize_path(save))
		if not failed.is_empty():break
	if not capture_dir.is_empty() and DisplayServer.get_name()!="headless":ok(snapshots==8,"saved views")
	if failed.is_empty():ok(runs==2 and restored==8 and battles==2 and strikes>1 and worst<.45,"two journeys")
	print("TUZIK34 ",runs," journeys ",battles," battles ",strikes," attacks ",count," checks ",restored," reloads ",length_m," m ",taps," taps ",snapshots," frames, failures ",failed.slice(0,4))
	quit(int(not failed.is_empty()))
