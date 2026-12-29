extends "undercroft34.gd"

# Six distinct contracts. No receipts, kills, items or XP are injected.
# Area zero starts in town. Later entrances use regional road fixtures.
const Art=preload("res://delves/heirloom34.gd")
const Display=preload("res://delves/reliquary34.gd")
const Nav=preload("res://journey/navigation.gd")
var seen:=[]
var peak:=[0,0,0,0]
var minimum:=[0,10000,10000,10000]
var contracts:=[]

func catalogue():
	verify(Art.INSCRIPTION.size()==Vault.BOOK.size(),"one inscription per treasure")
	for id in Vault.BOOK.size():
		var plan=Plan.new(id,0,Vault.ID)
		var nav:=Nav.new()
		nav.setup(plan.result)
		nav.walls.append(plan.result.gate)
		var pos:=Display.display_point(nav,plan.result)
		var origin:Vector2=plan.result.start
		verify(pos.is_finite() and pos.distance_to(origin)>1.8,"display "+str(id))
		for point in plan.result.sites:
			verify(pos.distance_to(point.pos)>2.1,"clear "+str(id))
		var previous:=0
		for tier in [1,2,3]:
			var shape:=Art.new().build(id,tier)
			var arrays:=shape.surface_get_arrays(0)
			var vertices:PackedVector3Array=arrays[Mesh.ARRAY_VERTEX]
			var normals:PackedVector3Array=arrays[Mesh.ARRAY_NORMAL]
			var coords:PackedVector2Array=arrays[Mesh.ARRAY_TEX_UV]
			var indices:PackedInt32Array=arrays[Mesh.ARRAY_INDEX]
			var triangles:=int(indices.size()/3.)
			peak[tier]=maxi(peak[tier],triangles)
			minimum[tier]=mini(minimum[tier],triangles)
			var label:="item "+str(id)+" tier "+str(tier)
			verify(shape.get_surface_count()==1 and triangles>=previous and triangles<1600,label+" budget "+str(triangles))
			previous=triangles
			var valid:=true
			for i in vertices.size():
				if not vertices[i].is_finite() or not normals[i].is_finite() or normals[i].length()<.88 or vertices[i].length()>.84 or coords[i].x<0. or coords[i].x>6.:valid=false
			verify(valid,label+" finite & local")
			var bounds:=shape.get_aabb()
			verify(bounds.size.x>.35 and bounds.size.y>.35 and bounds.size.z>.04,label+" recognizable "+str(bounds))
			if tier==3:
				var token:=hash(vertices)
				verify(token not in seen and Art.new().build(id,tier).surface_get_arrays(0)==arrays,label+" stable distinct geometry")
				seen.append(token)
	print("HEIRLOOM34 ",seen.size()," variants, peak ",peak," minimum ",minimum)

# Reuse exterior stick walking and quarter entrance from below34.
# The ordinary floors do not grant vault relics.
func floors(id:int):
	verify(l.kind=="city" and l.region==id,"quarter")

func check_lights(count:int):
	for i in 2:frame()
	var rack=l.chamber.reliquary
	verify(rack.marks.count(true)==count,"progress %s / %d"%[str(rack.marks),count])

func ordeal(rule:int):
	if rule==Vault.WARDEN:
		await pull()
		return
	verify(l.sealed("secret"),"sealed until quest")
	if rule==Vault.ORDER:
		await menu("guide_walk:chest2")
		verify(l.target=="chest" and not l.done("chest2"),"reverse denied")
	await menu("guide_walk:secret")
	if not failures.is_empty():return
	verify(not l.done("secret") and l.nav.walls.has(l.data.gate) and not l.trail.is_empty(),"refusal")
	if rule==Vault.RAID:
		for j in 25:
			for i in 1500:
				if l.danger() or l.trail.is_empty() or g.page!="":break
				frame()
			fight()
			if not failures.is_empty():return
			var wins:=0
			for i in l.data.enemies.size():wins+=int(l.done("mob"+str(i)))
			check_lights(mini(5,wins))
			if l.objective()=="secret":break
			await button("vault_step")
	else:
		var first:String=l.objective()
		for i in 1540:
			if l.danger() or l.trail.is_empty() or g.page!="":break
			frame()
		if not l.done(first):await visit(first)
		if not failures.is_empty():return
		check_lights(1)
		if rule in [Vault.PAIR,Vault.ORDER]:
			verify(l.sealed("secret") and l.done("chest"),"one seal insufficient")
			await visit("chest2")
	if not failures.is_empty():return
	verify(l.objective()=="secret" and not l.sealed("secret"),"ready")
	await pull()

# Interrupt a real guided approach with the stick before the loot radius.
func walk_to_case():
	for attempt in 14:
		fight()
		if not failures.is_empty():return
		var to:Vector2=l.sites.relic.pos
		if l.near("relic",3.6):break
		await menu("guide_walk:relic")
		if not failures.is_empty():return
		for i in 1750:
			if l.danger() or l.trail.is_empty():break
			if l.near("relic",3.48):
				drive(l._pos()-to)
				frame()
				drive(Vector2.ZERO)
				break
			frame()
		if not failures.is_empty():return
	verify(l.near("relic",3.62) and not l.done("relic") and l.trail.is_empty(),"stopped outside loot triggers")
	g.update_camera(1.)

func preset():
	for key in ["pause","settings16","quality","settings16_back","resume"]:await button(key)
	frame()

func tap_object(node:MeshInstance3D):
	await process_frame
	var screen:Vector2=g.camera.unproject_position(node.global_position)
	var label:Rect2=g.hud.zones.get("walk:relic",Rect2())
	verify(not label.has_point(screen),"caption clear of item")
	for down in [true,false]:
		var touch:=InputEventScreenTouch.new()
		touch.index=1
		touch.pressed=down
		touch.position=screen
		g.hud._input(touch)
	taps+=1
	verify(l.target=="relic","object contact "+str(screen)+" target "+l.target)
	for i in 240:
		if l.done("relic") or not failures.is_empty():break
		frame()

func vault(id:int):
	await menu("guide_vault")
	if not failures.is_empty():return
	var rule:int=Vault.rule(id)
	verify(l.vault and l.chamber.reliquary!=null,"vault")
	var rack=l.chamber.reliquary
	check_lights(0)
	verify(not rack.trophy.visible and not rack.relic.visible and rack.record.visible,"empty cabinet, treasure sealed")
	verify(rack.stand_at.is_finite() and l.clear_path(l.data.start,rack.stand_at,.51),"loaded cabinet clear")
	verify(rack.tier==3 and rack.relic.mesh!=rack.retro and not rack.trophy.cast_shadow,"full detail")
	await shot("relic-%02d-entry"%id)
	await ordeal(rule)
	if not failures.is_empty():return
	check_lights(rack.marks.size())
	verify(rack.relic.visible and not rack.trophy.visible and l.usable("relic"),"only altar holds the treasure")
	await restore_room(id,0,true)
	if not failures.is_empty():return
	await walk_to_case()
	if not failures.is_empty():return
	rack=l.chamber.reliquary
	var children:int=l.root.get_child_count()
	var at:Vector2=l._pos()
	for q in [0,1,2,3]:
		await preset()
		if not failures.is_empty():return
		verify(rack.tier==q and rack.record.visible==(q>0) and rack.relic.visible and not rack.trophy.visible,"switch before")
		verify((rack.relic.mesh==rack.retro)==(q==0) and rack.relic.material_override==l.hollows._material,"retro and material")
		verify(g.sun.shadow_enabled and not rack.record.cast_shadow and l.root.get_child_count()==children,"fixed node count")
	verify(l._pos().distance_to(at)<.27,"no walk after settings")
	await shot("relic-%02d-object"%id)
	var pearls:int=g.gear.pearls
	verify(g.camera.is_position_in_frustum(rack.relic.global_position) and l.near("relic",4.),"in view")
	await tap_object(rack.relic)
	if not failures.is_empty():return
	frame()
	verify(l.vault_done(id) and g.gear.pearls==pearls+1 and not rack.relic.visible and rack.trophy.visible,"minted once")
	verify(rack.trophy.mesh==rack.relic.mesh and not l.usable("relic"),"display copy shares mesh, no second pickup")
	await restore_room(id,0,true)
	if not failures.is_empty():return
	verify(l.chamber.reliquary.trophy.visible and not l.hollows._relic.visible,"reload display only")
	await visit("exit")
	if not failures.is_empty():return
	verify(l.kind=="city" and l.near("dungeon"),"returned to city")
	await menu("guide_vault")
	if not failures.is_empty():return
	rack=l.chamber.reliquary
	verify(l.objective()=="exit" and rack.taken and rack.trophy.visible and g.gear.pearls==pearls+1,"display at entrance")
	await shot("relic-%02d-return"%id)
	verify(g.camera.is_position_in_frustum(rack.trophy.global_position),"display in view")
	verify(not rack.reading,"no spoiler on arrival")
	for j in 90:
		if l._pos().distance_to(rack.stand_at)<1.48:break
		if j%5==0:drive(rack.stand_at-l._pos())
		frame()
	drive(Vector2.ZERO)
	for j in 8:frame()
	verify(rack.reading and g.notice==Art.INSCRIPTION[id] and g.gear.pearls==pearls+1,"inspect without looting twice")
	if id==0:
		for q in [0,1,2,3]:
			await preset()
			verify(rack.trophy.visible==(q!=0) and not rack.relic.visible,"switch after")
	await visit("exit")
	if not failures.is_empty():return
	contracts.append(rule)
	print("HEIRLOOM34 ",id," ",Vault.BOOK[id][5]," ",g.town.level()," ",checks)

func run():
	catalogue()
	if DisplayServer.get_name()=="headless":root.size=Vector2i(844,390)
	path="user://heirloom34_%d.cfg"%Time.get_ticks_usec()
	root.disable_3d=true
	await start()
	l=g.locals
	for key in ["class1","next","next","enter","pause","settings16","settings16_reset","settings16_auto","quality","quality","shadows","settings16_back","resume","quarter"]:
		await button(key)
	if failures.is_empty():await vault(0)
	for id in [1,2,3,4,5]:
		if not failures.is_empty():break
		await district(id)
	verify(contracts.size()==6 and progress==5 and saves==12,"six contracts and twelve restarts")
	print("HEIRLOOM34 ",checks," checks, ",steps," steps, ",casts," attacks, ",taps," taps, ",saves," restores, ",captured," shots, errors ",failures)
	await finish()
	DirAccess.remove_absolute(ProjectSettings.globalize_path(path))
	quit(int(not failures.is_empty()))
