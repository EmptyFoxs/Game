extends "crypts34.gd"

# A7. Road 20 is a fixture. After the normal regional XP preparation
# all movement, combat, optional controls and reloads use the touch HUD.
const WEST="pressWest"
const EAST="pressEast"
var photos:=[]
var returns:=0
var peak:=0
var tiers:=0

func shot(label:String):
	if not failures.is_empty():return
	photos.append(label)
	await gimbal(label)

func gimbal(label:String):
	# Skip the parent floor-only terrace checks inside the detour.
	g.update_camera(1.)
	await process_frame
	verify(g.detail_quality()==3 and g.sun.shadow_enabled and light().is_finite(),"sun and exposure")
	if shots.is_empty() or DisplayServer.get_name()=="headless":return
	root.disable_3d=false
	g.hud.queue_redraw()
	await process_frame
	await RenderingServer.frame_post_draw
	var img:=root.get_texture().get_image()
	verify(img.save_webp(shots+"/"+label+".webp",false,.94)==OK,"capture "+label)
	root.disable_3d=true
	captured+=1

func _restore():
	if not failures.is_empty():return
	var old:Vector2=l._pos()
	var state:Dictionary=l.marks.duplicate()
	var before:bool=l.vault
	var coins:int=g.town.data.silver
	var gems:int=g.gear.materials[4]
	var pearl:int=g.gear.pearls
	await button("pause")
	await button("title")
	await finish()
	await start()
	l=g.locals
	await button("continue")
	if not failures.is_empty():return
	verify(l.region==20 and l.annex and l.chamber.clock==before and l.vault==before,"kind saved")
	verify(l._pos().distance_to(old)<.12 and l.marks==state,"position and marks")
	verify(g.town.data.silver==coins and g.gear.materials[4]==gems and pearl==g.gear.pearls,"reward saved once")
	for i in 2:
		var key:String=[WEST,EAST][i]
		verify(l.chamber.press.strikes[i]==float(l.done(key)),"punch persisted")
	returns+=1
	print("STAMPS34 restore ",returns," ",l.data.title," ",l._pos())

func _details():
	var art=l.chamber.press
	var blockers:Array=l.nav.walls.duplicate()
	var nodes:Array=[art.layer]+art.slides+art.gates
	var base:Mesh=art.layer.mesh
	for q in [0,1,2,3]:
		g.quality=q
		g.display16.shadow_mode=0 if q<3 else 2
		g.tune_rendering()
		frame()
		verify(art.layer.visible==(q>0) and g.sun.shadow_enabled==(q==3),"Retro and shadows")
		verify(l.nav.walls==blockers and nodes==[art.layer]+art.slides+art.gates,"unchanged physical room")
		var tri:=0
		for obj in [art.layer]+art.slides+art.gates:
			if obj==art.layer and q==0:continue
			verify(obj.visible and not obj.cast_shadow and obj.mesh.get_surface_count()==1,"visible functional parts")
			tri+=int(obj.mesh.surface_get_array_index_len(0)/3.)
		verify(tri>0 and tri<8500,"draw budget "+str(q)+" "+str(tri))
		peak=maxi(peak,tri)
		tiers+=1
	verify(art.layer.mesh.surface_get_arrays(0)==base.surface_get_arrays(0),"same plate on rebuild")

func _stamp(key:String):
	if not failures.is_empty():return
	var i:=int(key==EAST)
	var part:MeshInstance3D=l.chamber.press.slides[i]
	var height:float=part.position.y
	await visit(key)
	if not failures.is_empty():return
	for j in 40:frame()
	verify(l.near(key) and not l.usable(key) and part.position.y<height-.12,"plate pressed "+key)
	if l.chamber.clock:verify(l.chamber.press.gates[i].position.y>.0,"visible stop")

func floors(_id:int):
	await visit("dungeon")
	await visit("chest")
	await visit("draft")
	if not failures.is_empty():return
	verify(l.annex and not l.vault and not l.chamber.clock and not l.done("cache_paid"),"first detour")
	_details()
	await shot("01-knock")
	var order:Array=[WEST,EAST] if l.chamber.first_stamp(l)==0 else [EAST,WEST]
	await menu("guide_walk:"+order[1])
	for j in 380:
		if l.trail.is_empty() and l.target=="":break
		frame()
	verify(l.near(order[1]) and not l.done(order[1]) and g.notice.contains("Сначала"),"wrong order declined")
	if not failures.is_empty():return
	await shot("02-wrong")
	await _stamp(order[0])
	await _restore()
	if not failures.is_empty():return
	verify(not l.usable(order[0]) and l.usable(order[1]),"first plate persists")
	await shot("03-first")
	await _stamp(order[1])
	await shot("04-key")
	await visit("backdoor")
	verify(l.usable("draft") and not l.done("cache_paid"),"unclaimed stash")
	await visit("draft")
	if not failures.is_empty():return
	var money:int=g.town.data.silver
	var stock:int=g.gear.materials[5]
	verify(l.sites.lock.title=="Поднять крышку","latch carried")
	await menu("guide_walk:lock")
	for j in 380:
		if l.done("cache_paid") or g.page!="":break
		frame()
	verify(g.page=="" and l.done("cache_paid") and g.town.data.silver==money+18 and g.gear.materials[5]==stock+int(w.resources(l.region)[0]==5),"manual opening")
	if not failures.is_empty():return
	verify(not l.done("broken") and not l.marks.has("klop/scroll"),"no force or scroll")
	for j in 40:frame()
	await shot("05-stash")
	await _restore()
	if not failures.is_empty():return
	verify(not l.usable("lock") and not l.usable(WEST) and not l.usable(EAST),"closed out")
	await visit("backdoor")
	verify(l.near("draft") and not l.usable("draft") and not l.done("secret"),"independent floor gate")
	await visit("exit")

func vault(_id:int):
	await menu("guide_vault")
	await visit("chest")
	await visit("chest2")
	await visit("secret")
	await visit("draft")
	if not failures.is_empty():return
	verify(l.annex and l.vault and l.chamber.clock and l.usable(WEST) and l.usable(EAST),"separate brakes")
	_details()
	await shot("06-clock")
	await _stamp(WEST)
	await _restore()
	if not failures.is_empty():return
	var gems:int=g.gear.materials[4]
	var pearls:int=g.gear.pearls
	await _start_trial()
	if not failures.is_empty():return
	verify(not l.usable(EAST),"no brake under load")
	for j in 79:frame()
	verify(l.chamber.teeth[0].position.y<-.7 and l.chamber.teeth[1].position.y>0 and l.chamber.teeth[2].position.y>0,"only west stopped")
	await shot("07-left")
	await _crystal(0)
	await shot("08-niche")
	await _restore()
	if not failures.is_empty():return
	verify(l.done("gem0") and l.chamber.pulse<0. and l.usable(EAST),"interrupt at beat")
	await _stamp(EAST)
	await shot("09-right")
	await _start_trial()
	if not failures.is_empty():return
	for j in 53:frame()
	verify(l.chamber.teeth[1].position.y>-.6 and l.chamber.teeth[1].position.y<0,"warning before strike")
	await shot("10-warning")
	for j in 26:frame()
	verify(l.chamber.teeth[0].position.y<-.7 and l.chamber.teeth[1].position.y>0 and l.chamber.teeth[2].position.y<-.7,"centre remains dangerous")
	await shot("11-strike")
	for i in [1,2]:
		for j in 251:
			if l.chamber.beat==i:break
			frame()
		await _crystal(i)
		if not failures.is_empty():return
		await shot("12-distant" if i==1 else "13-east")
	verify(l.chamber.cleared(l) and g.gear.pearls==pearls+1 and g.gear.materials[4]==gems+3,"three gems one pearl")
	await _restore()
	if not failures.is_empty():return
	verify(not l.usable("heart") and not l.usable(WEST) and not l.usable(EAST),"no double pay")
	await visit("backdoor")
	if not failures.is_empty():return
	verify(l.vault and l.near("draft") and l.done("secret") and not l.usable("draft"),"return to open portcullis")
	await visit("relic")
	verify(l.done("relic") and g.gear.pearls==pearls+2,"vault prize separate")
	await shot("14-return")
	await visit("exit")
	verify(l.kind=="city" and l.region==20,"street")

func run():
	if DisplayServer.get_name()=="headless":root.size=Vector2i(844,390)
	root.disable_3d=true
	await route_w2(20)
	verify(returns==5 and photos.size()==14 and progress==1 and tiers==8,"both routes")
	if not shots.is_empty() and DisplayServer.get_name()!="headless":verify(captured==14,"captures")
	print("STAMPS34 training ",preparation)
	print("STAMPS34 ",checks," checks, ",steps," steps, ",casts," attacks, ",taps," taps, ",returns," restores, ",captured," captures, peak ",peak," failures ",failures)
	quit(int(not failures.is_empty()))
