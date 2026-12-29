extends "fromgate34.gd"

# One profile from the city to two separate cave complexes, down the
# outside stairs, through a vault and back. Never insert an actor, change
# a receipt, set a coordinate, call a scene entry or grant experience.
const Egress=preload("res://delves/egress34.gd")
const DT=1./60.
var inside_m:=0.
var fights:=0
var exits:=[]
var entry:Vector2
var door_art:int
var entrance_key:=""
var cave_count:=0

func room_frame():
	var p:Vector2=l._pos()
	var before=l.root
	g.step(DT)
	local_steps+=1
	if l.active and l.root==before:
		var length:float=l._pos().distance_to(p)
		ok(length<.53,"indoor step without warp")
		inside_m+=length

func strike(which:int,target:Vector2):
	g.update_camera(1.)
	var pos:Vector2=g.hud.action_center(which)
	var a:Vector2=g.camera.unproject_position(g.hero.position)
	var b:Vector2=g.camera.unproject_position(g.hero.position+Vector3(target.x,0.,target.y))
	for down in [true,false]:
		var e:=InputEventScreenTouch.new()
		e.pressed=down
		e.index=1
		e.position=pos if down else pos+(b-a).normalized()*54.
		ok(Rect2(Vector2.ZERO,g.hud.size).has_point(e.position),"hit fits")
		g.hud._input(e)
		if down:ok(g.hud.held.get(1,-1)==which,"skill "+str(which))
	taps+=1

func engage():
	if not l.danger():return
	for i in 3200:
		if not l.danger() or g.hp<=0 or g.page!="" or not failed.is_empty():break
		var nearest:=INF
		var delta:=Vector2.ZERO
		for f in g.foes:
			if f.dead or not f.active:continue
			var foe:Vector2=g.xz(f.node.position)
			if not l.clear_path(l._pos(),foe,.05):continue
			var axis:Vector2=foe-l._pos()
			if axis.length()<nearest:
				nearest=axis.length()
				delta=axis
		if nearest<8.8 and i%28==0:
			strike(0,delta)
			fights+=1
		if nearest<4.8 and g.powder_cd<=0:strike(5,delta)
		if g.ghost==null and g.cooldown[3]<=0 and g.history.size()>2 and i%22==0:strike(3,delta)
		recover()
		room_frame()
	ok(g.hp>0 and not l.danger(),"fight "+str(l.region)+" "+str(l._pos())+" "+str(g.hp))

func seek(key:String):
	if not failed.is_empty():return
	if not ok(l.active and l.sites.has(key),"available "+key):return
	var before=l.root
	for j in 12:
		engage()
		if before!=l.root or l.done(key) or not failed.is_empty():break
		await press("guide_open")
		for i in 4:
			if g.hud.zones.has("guide_walk:"+key) or not g.hud.zones.has("guide_next"):break
			await press("guide_next")
		await press("guide_walk:"+key)
		for i in 1650:
			if before!=l.root or g.page!="" or l.danger() or l.trail.is_empty() or not failed.is_empty():break
			room_frame()
		if before!=l.root:break
	ok(before!=l.root or l.done(key),"reach "+key+" "+str(l._pos())+" "+g.notice)
	g.update_camera(1.)
	await process_frame

func checkpoint(interior:bool):
	if not failed.is_empty():return
	var at:Vector2=l._pos() if interior else w.pos()
	var hp:float=g.hp
	var cash:int=g.town.data.silver
	var marks:Dictionary=l.marks.duplicate()
	await press("pause")
	await press("title")
	await retire()
	await launch()
	await press("continue")
	if not failed.is_empty():return
	var active_pos:Vector2=l._pos() if interior else w.pos()
	ok(active_pos.distance_to(at)<.04 and g.town.data.silver==cash and absf(g.hp-hp)<.7,"restore point and purse")
	ok(l.marks==marks,"persistent receipts")
	if interior:
		ok(l.active and not l.under_city and l.origin=="world" and w.loc.distance_to(entry)<.045,"saved outer landing "+str(w.loc)+" vs "+str(entry))
	else:
		ok(not l.active and w.active and w.focus==entrance_key,"same exterior arch "+w.focus)
	restored+=1

func inspect_gate(id:int):
	super.inspect_gate(id)
	entry=w.pos()
	entrance_key=w.focus
	if not w.objs.has(entrance_key) or not w.objs[entrance_key].has("threshold34"):return
	var marker:MeshInstance3D=w.objs[entrance_key].threshold34
	ok(marker.is_visible_in_tree() and not marker.cast_shadow,"outside trail marking")
	door_art=hash(marker.mesh.surface_get_arrays(0)[Mesh.ARRAY_VERTEX])

func check_inside(id:int,vault:bool):
	if not ok(l.active and l.region==id and not l.under_city and l.origin=="world" and l.vault==vault,"entered by exterior arch"):return
	var token:MeshInstance3D=l.hollows.threshold
	ok(token.is_visible_in_tree() and hash(token.mesh.surface_get_arrays(0)[Mesh.ARRAY_VERTEX])==door_art,"matching landing")
	ok(l.sites.exit.title=="К выходу в мир" and w.loc.distance_to(entry)<.045,"world exit")
	var wrong:=Egress.mouth(l,id,not vault).lerp(Egress.mouth(l,id,vault),.46)
	ok(wrong.distance_to(Egress.mouth(l,id,vault))<w.DIST and not Egress.safe_approach(l,id,vault,wrong),"reject stale coordinate in overlap")
	ok(l.nav.plan(l._pos(),l.sites.relic.pos).is_empty(),"relic sealed")
	ok(not l.done("relic") and not l.done("secret"),"fresh variant")
	cave_count+=1

func check_outside(id:int):
	if not ok(w.active and not l.active and w.region(w.pos())==id,"on road"):return
	ok(w.pos().distance_to(entry)<.045 and w.focus==entrance_key,"same arch at "+str(w.pos())+" expected "+str(entry)+" "+w.focus)
	ok(w.valid(w.pos(),.345) and w.data.land(w.pos()),"standing on open ground")
	exits.append(entrance_key)
	print("THRESHOLD34 ",entrance_key," ",entry," actual ",w.pos()," hp ",g.hp," silver ",g.town.data.silver)

func close_cave(id:int):
	if not failed.is_empty():return
	room_frame()
	var badge:MeshInstance3D=l.hollows.threshold
	var hue:=hash(badge.mesh.surface_get_arrays(0)[Mesh.ARRAY_COLOR])
	ok(hue==hash(Egress.new().emblem(id,l.vault,true).surface_get_arrays(0)[Mesh.ARRAY_COLOR]),"completed landing")
	await seek("exit")
	if not failed.is_empty():return
	check_outside(id)
	ok(hue==hash(w.objs[entrance_key].threshold34.mesh.surface_get_arrays(0)[Mesh.ARRAY_COLOR]),"completed on both sides")
	await take("road-"+entrance_key+"-after")
	await checkpoint(false)
	if not failed.is_empty():return
	if entrance_key=="depth4":
		for quality in [0,1,2,3]:
			for key in ["pause","settings16","quality","settings16_back","resume"]:await press(key)
			ok(w.objs[entrance_key].threshold34.visible==(quality>0) and g.sun.shadow_enabled and w.pos().distance_to(entry)<.045,"live profile "+str(g.detail_quality()))
	var silver:int=g.town.data.silver
	var gems:int=g.gear.pearls
	await press("world_use")
	if not ok(l.active and l.done("secret") and l.done("relic") and not l.usable("relic") and not l.hollows._relic.visible,"reentry receipts"):return
	await seek("exit")
	if not failed.is_empty():return
	check_outside(id)
	ok(silver==g.town.data.silver and gems==g.gear.pearls,"no repeat payment")

func cave(id:int):
	if not failed.is_empty():return
	var d:Vector2=w.center(id)+l.DEPTH
	await road(d,"road-depth"+str(id)+"-before","depth"+str(id))
	if not failed.is_empty():return
	check_inside(id,false)
	await take("landing-"+entrance_key)
	await seek("chest")
	await seek("secret")
	if not failed.is_empty():return
	await checkpoint(true)
	if not failed.is_empty():return
	ok(l.done("chest") and l.done("secret") and l.usable("relic"),"after reload lever")
	await seek("relic")
	if l.sites.has("boss") and not l.done("boss"):await seek("boss")
	if not failed.is_empty():return
	ok(l.done("relic") and l.done("boss"),"ordinary treasure")
	await take("treasure-"+entrance_key)
	await close_cave(id)

func vault(id:int):
	if not failed.is_empty():return
	entrance_key="vault"+str(id)
	var gate=w.objs[entrance_key]
	door_art=hash(gate.threshold34.mesh.surface_get_arrays(0)[Mesh.ARRAY_VERTEX])
	await take("road-"+entrance_key+"-before")
	await press("site:"+entrance_key)
	if not failed.is_empty():return
	var meters:=0.
	for i in 300:
		entry=w.pos()
		g.step(1./30.)
		if not w.active:break
		var d:float=w.pos().distance_to(entry)
		ok(d<.45,"walk between arches")
		meters+=d
		if i%18==0:await process_frame
	if not ok(l.active and l.vault,"walk to "+entrance_key+" from "+str(entry)+" end "+str(w.pos())+" "+g.notice):return
	ok(w.loc.distance_to(entry)<.45,"walked to ingress on final step")
	entry=w.loc
	length_m+=meters
	ok(meters>1. and entry.distance_to(gate.pos)<w.DIST,"reach vault before descent")
	if not failed.is_empty():return
	check_inside(id,true)
	await take("landing-"+entrance_key)
	ok(l.sealed("secret"),"sealed")
	if id==4:
		await seek("chest")
		await seek("chest2")
	else:await seek("boss")
	await seek("secret")
	if not failed.is_empty():return
	await checkpoint(true)
	if not failed.is_empty():return
	ok(l.done("secret") and l.usable("relic"),"vault lever")
	await seek("relic")
	if not failed.is_empty():return
	ok(l.done("relic") and l.vault_done(id),"unique treasure")
	await take("treasure-"+entrance_key)
	await close_cave(id)

func route_from_home():
	for key in ["class1","next","next","enter","pause","settings16","settings16_reset","settings16_auto","quality","quality","shadows","settings16_back","resume","world_open"]:
		await press(key)
	if not ok(w.active and w.pos().distance_to(w.START)<.5,"world start"):return
	stick=InputEventScreenTouch.new()
	stick.index=3
	drag=InputEventScreenDrag.new()
	drag.index=3
	await road(Vector2(-88,45),"road-west")
	await cave(4)
	await vault(4)
	await road(Vector2(1,77),"road-south")
	await cave(1)
	await vault(1)
	if not failed.is_empty():return
	await road(Vector2(145,-9),"road-north")
	await road(w.center(0),"road-home","v0_3")
	if not failed.is_empty():return
	if not ok(g.in_city and not w.active and not l.active,"homecoming"):return
	await reopen(false)
	ok(w.visited(1) and w.visited(4) and l.vault_done(4) and l.vault_done(1),"discoveries")
	ok(length_m>940 and visited_cells.size()>=18 and worst<.45 and regions.has(4) and regions.has(1),"continuous journey")
	ok(exits==["depth4","depth4","vault4","vault4","depth1","depth1","vault1","vault1"],"all stair returns")
	complete=failed.is_empty()

func go():
	OS.set_environment("ECHO_QA","1")
	root.disable_3d=true
	if DisplayServer.get_name()=="headless":root.size=Vector2i(844,390)
	save="user://threshold34_%d.cfg"%Time.get_ticks_usec()
	scene=load("res://world.tscn")
	await launch()
	await route_from_home()
	ok(complete and restored==9 and cave_count==4,"four trips")
	if not capture_dir.is_empty() and DisplayServer.get_name()!="headless":ok(snapshots==20,"all route captures")
	print("THRESHOLD34 ",count," checks, outside ",length_m," m inside ",inside_m," m cells ",visited_cells.size()," road steps ",frames," interior steps ",local_steps," attacks ",fights," taps ",taps," restored ",restored," captures ",snapshots," failed ",failed)
	await retire()
	DirAccess.remove_absolute(ProjectSettings.globalize_path(save))
	quit(int(not failed.is_empty()))
