extends "wells34.gd"

# Each route launches on the open-world road by this district. Only the
# test starts and high-level preparation use model APIs. All doors, combat,
# stairs, pickups and save / resume actions below use real touch input.
const Plan=preload("res://delves/strata.gd")
const Vault=preload("res://delves/vaults.gd")
const ORDER=[1,4,7,15,10]
var walked:=[]
var special:=[]
var preparation:=[]
var start_level:int
var saves:=0
var progress:=0
var caches:=0

# Guide routing pauses when combat starts. Close the gap at a corner
# with the left stick rather than firing into the masonry.
func drive(axis:Vector2):
	var base:=Vector2(159,g.hud.size.y-157)
	if axis.is_zero_approx() or g.hud.stick_id!=3:
		if axis.is_zero_approx() and g.hud.stick_id!=3:return
		var touch:=InputEventScreenTouch.new()
		touch.index=3
		touch.position=base
		touch.pressed=not axis.is_zero_approx()
		g.hud._input(touch)
		taps+=1
		if not touch.pressed:return
	g.update_camera(1.)
	var here:Vector3=g.hero.position
	var aim:=here+Vector3(axis.x,0.,axis.y)
	var drag:=InputEventScreenDrag.new()
	drag.index=3
	drag.position=base+g.camera.unproject_position(here).direction_to(g.camera.unproject_position(aim))*84.
	g.hud._input(drag)

func fight():
	if not l.hostile() or not l.danger():return
	var old_total:=INF
	var stuck:=0
	for i in 4600:
		if not l.danger() or g.hp<=0 or g.page!="" or not failures.is_empty():break
		var nearest:=INF
		var delta:=Vector2.ZERO
		var target
		var total:=0.
		for f in g.foes:
			if f.dead or not f.active:continue
			total+=f.hp
			var p:Vector2=g.xz(f.node.position)
			if not l.clear_path(l._pos(),p,.05):continue
			var d:Vector2=p-l._pos()
			if d.length()<nearest:
				nearest=d.length()
				delta=d
				target=f
		stuck=stuck+1 if total==old_total else 0
		old_total=total
		if target!=null:
			if i%8==0:
				var axis:=Vector2.ZERO
				if nearest>8. or stuck>98:
					var route:PackedVector2Array=l.nav.plan(l._pos(),l._pos()+delta)
					axis=delta if route.is_empty() else route[0]-l._pos()
				drive(axis)
			if target.wind>0. and target.style=="smash" and nearest<4.47 and target.wind<target.duration*.44 and target.wind>target.duration*.35 and g.cooldown[2]<=0:skill(2,-delta)
			elif target.wind>0. and target.style=="cleave" and target.wind<target.duration*.57 and target.wind>target.duration*.41 and g.cooldown[1]<=0:skill(1,delta)
			elif nearest<9. and i%28==0 and (stuck<98 or nearest<2.):
				skill(0,delta)
				casts+=1
			if nearest<4.8 and g.powder_cd<=0:skill(5,delta)
			if g.ghost==null and g.cooldown[3]<=0 and g.history.size()>2 and i%22==0:skill(3,delta)
		if g.hp<g.max_hp*.69 and g.potions>0 and g.cooldown[4]<=0:skill(4)
		frame()
	drive(Vector2.ZERO)
	verify(g.hp>0 and not l.danger(),"fight "+str(l.level)+" "+str(l._pos())+" hp "+str(g.hp)+" "+g.page)

func restore_room(id:int,level:int,vault:bool):
	if not failures.is_empty():return
	verify(l.active and l.region==id and l.kind=="dungeon" and l.vault==vault and l.level==level,"where before save")
	var gems:int=g.gear.pearls
	var treasure:bool=l.done("relic")
	var stage:bool=l.done("secret")
	for n in 56:frame()
	if l.danger():fight()
	if not failures.is_empty():return
	var here:Vector2=l._pos()
	var coins:int=g.town.data.silver
	await button("pause")
	await button("title")
	await finish()
	await start()
	l=g.locals
	await button("continue")
	if not failures.is_empty():return
	verify(l.active and l.region==id and l.kind=="dungeon" and l.vault==vault and l.level==level,"where after save")
	verify(l._pos().distance_to(here)<.12,"resume at "+str(here)+" actual "+str(l._pos()))
	verify(l.done("relic")==treasure and l.done("secret")==stage and l.vault_done(id)==(treasure and vault),"reload loot")
	verify(l.nav.walls.has(l.data.gate)!=stage and l.hollows._released==stage,"reload gate")
	verify(g.gear.pearls==gems and g.town.data.silver==coins,"reload balance")
	if stage:verify(l.hollows._stroke==1. and l.hollows._drive.visible,"reload motion")
	saves+=1
	print("BELOW34 reloaded ",id," ",level," vault=",vault," opened=",stage," treasure=",treasure)

func pull():
	if not failures.is_empty():return
	verify(l.nav.walls.has(l.data.gate) and not l.usable("relic") and not l.done("secret"),"gate closed")
	var h=l.hollows
	await process_frame
	verify(is_instance_valid(h._drive),"lever detail exists")
	if not failures.is_empty():return
	var start_pose:Transform3D=h._drive.transform
	await visit("secret")
	if not failures.is_empty():return
	verify(l.done("secret") and not l.nav.walls.has(l.data.gate) and l.usable("relic"),"gate opens")
	for j in 55:frame()
	verify(h._stroke==1. and h._drive.transform!=start_pose and h._relic.visible,"action completed")

func search_cache():
	if not failures.is_empty():return
	var before:int=g.town.data.silver
	var essence:int=g.gear.materials[5]
	var free:bool=not l.marks.has("klop/scroll")
	await menu("guide_walk:lock")
	for i in 480:
		if g.page!="" or not failures.is_empty():break
		frame()
	verify(l.near("lock") and l.guide=="lockbox" and g.page=="district","reach cache")
	await button("cache_scroll")
	if not failures.is_empty():return
	verify(g.page=="" and l.done("cache_paid") and not l.usable("lock"),"one cache per floor")
	verify(g.gear.materials[5]==essence-int(not free)+int(w.resources(l.region)[0]==5),"scroll price")
	verify(g.town.data.silver==before+18+l.level*3,"cache payment")
	caches+=1

func floors(id:int):
	var count:int=Plan.BOOK[id][1].split("|").size()
	await visit("dungeon")
	if not failures.is_empty():return
	for floor_id in count:
		verify(l.kind=="dungeon" and l.level==floor_id and not l.vault and not l.annex and l.region==id,"floor")
		verify(l.data.title.begins_with(Plan.BOOK[id][1].split("|")[floor_id]),"named floor")
		await shot("area-%02d-%d"%[id,floor_id])
		await visit("chest2")
		if not failures.is_empty():return
		verify(l.usable("draft") and not l.usable("chest2"),"hidden passage open")
		await visit("draft")
		if not failures.is_empty():return
		verify(l.annex and l.level==floor_id,"annex")
		await search_cache()
		await visit("backdoor")
		if not failures.is_empty():return
		verify(not l.annex and l.near("draft") and l.done("chest2") and not l.usable("draft") and l.done("cache_paid"),"annex return")
		await pull()
		if not failures.is_empty():return
		if floor_id==0:await restore_room(id,floor_id,false)
		if not failures.is_empty():return
		await visit("relic")
		if not failures.is_empty():return
		verify(l.done("relic") and not l.vault_done(id),"ordinary loot")
		walked.append(l.data.title)
		if floor_id<count-1:await visit("down")
		elif not l.done("boss"):await visit("boss")
		if not failures.is_empty():return
	verify(l.done("boss"),"final guardian")
	await restore_room(id,count-1,false)
	if not failures.is_empty():return
	verify(l.done("boss") and not l.usable("relic"),"guardian does not respawn")
	for back in range(count-1,-1,-1):
		verify(l.level==back and l.done("relic") and l.done("secret") and not l.usable("chest2") and l.done("cache_paid") and not l.usable("draft"),"stair flags")
		await visit("exit")
		if not failures.is_empty():return
		if back>0:verify(l.near("down"),"back to landing")
	verify(l.kind=="city" and l.region==id and l.near("dungeon"),"street at cellar")

func vault(id:int):
	await menu("guide_vault")
	if not failures.is_empty():return
	verify(l.region==id and l.vault and l.data.title==Vault.title(id) and not l.done("relic"),"separate vault")
	await shot("area-%02d-vault"%id)
	verify(l.sealed("secret") and not l.done("secret") and l.nav.walls.has(l.data.gate),"condition active")
	var rule:int=Vault.rule(id)
	var first:String=l.objective()
	if rule==Vault.ORDER:
		verify(l.sealed("chest2") and first=="chest","second rune blocked")
		await menu("guide_walk:chest2")
		verify(l.target=="chest" and not l.done("chest2") and not l.done("chest"),"wrong order redirects to I")
	await menu("guide_walk:secret")
	if not failures.is_empty():return
	verify(not l.done("secret") and l.nav.walls.has(l.data.gate) and not l.trail.is_empty(),"refusal and redirected walk")
	for i in 1600:
		if l.danger() or l.trail.is_empty() or g.page!="":break
		frame()
	if not l.done(first):await visit(first)
	if not failures.is_empty():return
	if rule==Vault.DUEL:
		verify(first=="boss" and l.done("boss"),"guardian's key")
	else:
		verify(first=="chest" and l.objective()=="chest2" and l.sealed("secret") and l.done("chest"),"first of two")
		if rule==Vault.ORDER:verify(l.direction()=="Ко второй руне","rune direction")
		if rule==Vault.PAIR:verify(l.vault_goal().contains("1/2"),"seal counter")
		await visit("chest2")
	if not failures.is_empty():return
	verify(l.objective()=="secret" and not l.sealed("secret"),"now switch")
	await pull()
	if not failures.is_empty():return
	await restore_room(id,0,true)
	if not failures.is_empty():return
	var gems:int=g.gear.pearls
	verify(l.objective()=="relic" and l.vault_goal().contains(Vault.BOOK[id][5]),"named relic")
	await visit("relic")
	if not failures.is_empty():return
	verify(l.done("relic") and g.gear.pearls==gems+1 and l.vault_done(id),"one pearl")
	await restore_room(id,0,true)
	if not failures.is_empty():return
	verify(not l.usable("relic") and l.objective()=="exit","no repeat after restart")
	await visit("exit")
	if not failures.is_empty():return
	verify(l.kind=="city" and l.near("dungeon") and l.region==id,"vault to gate")
	await menu("guide_vault")
	verify(l.vault and l.vault_done(id) and l.objective()=="exit" and not l.usable("relic"),"repeat trip")
	await visit("exit")
	if not failures.is_empty():return
	verify(g.gear.pearls==gems+1 and l.kind=="city" and l.region==id,"repeat still one pearl")
	special.append(Vault.title(id))

func district(id:int):
	if not failures.is_empty():return
	# Reuse the same adventurer. Equip for late-game testing through
	# the production XP path. No story, kill, location or loot flags.
	if id in [7,15,10]:
		var goal:int=mini(100,w.level(id)+4)
		var training:int=g.town.Growth.threshold(goal)-g.town.data.xp
		if training>0:
			w.gain(training,0,[])
			preparation.append([id,training,goal])
			verify(g.town.level()==goal,"profile progression")
	start_level=g.town.level()
	print("BELOW34 entering ",id," level ",start_level," hp ",g.hp,"/",g.max_hp)
	w.enter(w.center(id)+w.START)
	await process_frame
	var door:Vector2=w.center(id)+l.DOOR
	verify(w.active and w.region(w.pos())==id and w.pos().distance_to(door)>4.,"outside approach")
	var road:=0.
	for i in 400:
		if w.pos().distance_to(door)<.89:break
		if i%6==0:drive(door-w.pos())
		var old:Vector2=w.pos()
		frame()
		if w.active:
			var d:float=old.distance_to(w.pos())
			verify(d<.53,"road step")
			road+=d
	drive(Vector2.ZERO)
	for i in 9:frame()
	await process_frame
	verify(w.focus=="door"+str(id),"gate focus "+w.focus+" at "+str(w.pos()))
	await button("world_use")
	verify(road>=4. and l.active and l.kind=="city" and l.region==id,"walk to gate "+str(id)+" "+g.notice)
	print("BELOW34 gate ",id," ",road,"m")
	if not failures.is_empty():return
	await floors(id)
	if failures.is_empty():await vault(id)
	if failures.is_empty():
		await visit("exit")
		verify(w.active and w.region(w.pos())==id,"open world")
	if failures.is_empty():
		progress+=1
		print("BELOW34 PASS ",id," level ",g.town.level()," steps ",steps)

func run():
	if DisplayServer.get_name()=="headless":root.size=Vector2i(844,390)
	path="user://below34_%d.cfg"%Time.get_ticks_usec()
	root.disable_3d=true
	await start()
	l=g.locals
	for key in ["class1","next","next","enter","pause","settings16","settings16_reset","settings16_auto","quality","quality","shadows","settings16_back","resume"]:
		await button(key)
	var selected:int=OS.get_environment("BELOW34_REGION").to_int()
	var ids:Array=[selected] if selected in ORDER else ORDER
	for id in ids:
		await district(id)
		if not failures.is_empty():break
	var expected:=0
	for id in ids:expected+=Plan.BOOK[id][1].split("|").size()
	verify(progress==ids.size() and walked.size()==expected and caches==expected and special.size()==ids.size() and saves==4*ids.size(),"all W1")
	print("BELOW34 training ",preparation)
	print("BELOW34 ",walked," ",special)
	print("BELOW34 ",checks," checks, ",progress," regions, ",steps," steps, ",casts," attacks, ",taps," taps, ",saves," restores, ",caches," caches, failures ",failures)
	await finish()
	DirAccess.remove_absolute(ProjectSettings.globalize_path(path))
	quit(int(not failures.is_empty()))
