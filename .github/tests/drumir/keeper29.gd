extends "bell29.gd"
func duel(floor_id:int,key:String,mark:String):
	l.enter(9,"belfry",floor_id)
	l.bell.set_flag(l,"warddoor")
	l.bell.set_flag(l,"breach")
	await drive(key,1 if key=="treasury" else 0)
	if not failures.is_empty():return
	verify(g.foes.size()==1 and l.danger(),"encounter "+key)
	if g.foes.is_empty():return
	var foe:Dictionary=g.foes[0]
	var cast:=0
	var fired:=false
	for i in 900:
		if foe.dead or g.hp<=0:break
		var diff:Vector2=g.xz(foe.node.position)-l._pos()
		if diff.length()<3.:g.move_dir=-diff.normalized()
		else:g.move_dir=Vector2.ZERO
		if i%35==0:
			g.action(0,diff.normalized())
			cast+=1
		if g.hp<g.max_hp*.45 and g.potions>0:g.command("potion")
		fired=fired or foe.hp<foe.maximum
		tick(1)
	g.move_dir=Vector2.ZERO
	print("DUEL ",key," hp ",g.hp," foe ",foe.hp," of ",foe.maximum," casts ",cast)
	verify(fired,"damaged by real staff")
	verify(foe.dead and g.hp>0,"win by real staff damage")
	verify(l.bell.has(l,mark),"defeated "+key)

func run():
	path="user://wardens29_%d.cfg"%Time.get_ticks_usec()
	await start()
	g.draft.preset()
	g.quality=1
	g.command("enter")
	g.muted=true
	l=g.locals
	await duel(1,"treasury","ward2")
	if failures.is_empty():
		await drive("treasury",1)
		verify(l.bell.has(l,"cargo"),"cargo from secret room")
		l.bell.set_flag(l,"relic")
		l.enter(9,"belfry",5)
		g.hp=0
		tick(90)
		verify(g.page=="dead" and not l.bell.has(l,"cargo") and l.bell.has(l,"lost5") and l.bell.has(l,"relic"),"cargo lost without story loss")
		g.command("retry")
		verify(l.bell.has(l,"cargo") and l.bell.has(l,"recovered") and not l.bell.has(l,"lost5"),"recovered in room")
	if failures.is_empty():
		await duel(5,"gaoler","ward6")
	if failures.is_empty():
		g.hp=g.max_hp
		g.mana=g.max_mana
		await duel(7,"boss","slain")
		verify(l.bell.has(l,"paid"),"reward")
		var money:int=g.town.data.silver
		l.bell._reward(l)
		verify(g.town.data.silver==money,"award once")
	print("KEEPER29 ",checks," ticks ",steps," failures ",failures)
	await finish()
	DirAccess.remove_absolute(ProjectSettings.globalize_path(path))
	quit(int(not failures.is_empty()))
