extends "below34.gd"

# W2 play-through. District starts and XP preparation are separate fixtures,
# all subsequent travel, combat, chests, gates and reloads use the touch HUD.
const REGIONS=[2,3,5,6,8,9]

func pull():
	if not l.vault or Vault.rule(l.region)!=Vault.WARDEN:
		await super.pull()
		return
	if not failures.is_empty():return
	var h=l.hollows
	await process_frame
	verify(l.nav.walls.has(l.data.gate) and not l.done("boss") and l.objective()=="secret","guardian beyond gate")
	var before:Transform3D=h._drive.transform
	await visit("secret")
	if not failures.is_empty():return
	for i in 55:frame()
	verify(h._stroke==1. and h._drive.transform!=before and not l.nav.walls.has(l.data.gate),"working gate")
	verify(l.objective()=="boss" and l.sealed("relic") and not l.usable("relic"),"treasure guarded")
	await menu("guide_walk:relic")
	if not failures.is_empty():return
	verify(not l.done("relic") and not l.trail.is_empty(),"guarded relic leads to boss")
	await visit("boss")
	if not failures.is_empty():return
	verify(l.done("boss") and l.usable("relic"),"guardian defeated")

func vault(id:int):
	await menu("guide_vault")
	if not failures.is_empty():return
	verify(l.vault and l.data.title==Vault.title(id) and not l.done("relic"),"separate vault")
	await shot("area-%02d-vault"%id)
	var rule:int=Vault.rule(id)
	if rule==Vault.RAID:
		verify(l.sealed("secret") and l.objective()=="patrol","patrol required")
		await menu("guide_walk:secret")
		verify(not l.done("secret") and l.nav.walls.has(l.data.gate) and not l.trail.is_empty(),"patrol redirect")
		for j in 25:
			for i in 1500:
				if l.danger() or l.trail.is_empty() or g.page!="":break
				frame()
			fight()
			if not failures.is_empty():return
			if l.objective()=="secret":break
			await button("vault_step")
			if not failures.is_empty():return
		var wins:=0
		for j in l.data.enemies.size():wins+=int(l.done("mob"+str(j)))
		verify(wins>=5 and not l.sealed("secret"),"at least five patrol kills")
	elif rule==Vault.KEY:
		verify(l.objective()=="chest" and l.sealed("secret"),"key required")
		await menu("guide_walk:secret")
		verify(l.target=="chest" and not l.done("secret") and l.nav.walls.has(l.data.gate),"redirect to key")
		await visit("chest")
		if not failures.is_empty():return
		verify(l.done("chest") and not l.sealed("secret"),"key acquired")
	else:verify(rule==Vault.WARDEN,"known rule")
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

func route_w2(id:int):
	path="user://undercroft%d_%d.cfg"%[id,Time.get_ticks_usec()]
	await start()
	l=g.locals
	for key in ["class1","next","next","enter","pause","settings16","settings16_reset","settings16_auto","quality","quality","shadows","settings16_back","resume"]:
		await button(key)
	var goal:int=mini(w.level(id)+4,g.town.Growth.LIMIT)
	var xp:int=g.town.Growth.threshold(goal)-g.town.data.xp
	w.gain(xp,0,[])
	preparation.append([id,xp,goal])
	verify(g.town.level()==goal,"XP only")
	await district(id)
	await finish()
	DirAccess.remove_absolute(ProjectSettings.globalize_path(path))

func run():
	if DisplayServer.get_name()=="headless":root.size=Vector2i(844,390)
	root.disable_3d=true
	var selected:int=OS.get_environment("W2_REGION").to_int()
	var ids:Array=[selected] if selected in REGIONS else REGIONS
	var expected:=0
	for id in ids:
		expected+=Plan.BOOK[id][1].split("|").size()
		await route_w2(id)
		if not failures.is_empty():break
	verify(progress==ids.size() and walked.size()==expected and caches==expected and special.size()==ids.size() and saves==4*ids.size(),"all W2")
	print("UNDERCROFT34 training ",preparation)
	print("UNDERCROFT34 ",walked," ",special)
	print("UNDERCROFT34 ",checks," checks, ",progress," regions, ",steps," steps, ",casts," attacks, ",taps," taps, ",saves," restores, ",caches," caches, failures ",failures)
	quit(int(not failures.is_empty()))
