extends "../../tests/drumir/hearth11.gd"

# Full touch journey from a new hero, with a return to the workshop.
# Complete the two stories in either order. No writes to quest state.
func visit(id:int):
	w.refresh()
	await process_frame
	await process_frame
	verify(w.focus==a.pier.KEYS[id-13],"pier clue "+str(id))
	if not failures.is_empty():return
	await press("world_use")
	verify(a.scene==id and g.page=="wander28","on site")

func walk_to_dock():
	for p in Pier.WAY.slice(0,-1):
		steer(p)
		if not failures.is_empty():return
	steer(Pier.PIER)

func repair(route:int):
	await berth()
	if not failures.is_empty():return
	await press(DOCK+["","cloth","iron","rope"][route])
	for op in Pier.SOLVES[route]:await press(DOCK+op)
	verify(a.pier.repair==route,"repair "+str(route))
	await press("wander28_back")

func siblings(mark:int,delivered:bool):
	steer(Pier.LETTER)
	await visit(15)
	if not failures.is_empty():return
	await press(DOCK+"feather")
	await press("wander28_back")
	steer(Pier.LADS)
	await visit(14)
	await press(DOCK+("flag" if mark==1 else "pair"))
	verify(a.pier.answer==mark,"sibling outcome")
	await press("wander28_back")
	steer(Vector2(-234.3,10.6))
	for i in 2:
		if a.pier.dawn(a):break
		await wait_at_camp()
	steer(Pier.LADS)
	await visit(14)
	verify(a.pier.dawn(a) and a.pier.boy.nina.visible,"sister arrives")
	verify(("уговорились" in a.pier.line(a)[0])==delivered,"count only after delivery")
	await press(DOCK+"gift")
	await press("wander28_back")
	await wake(true)
	await visit(14)
	verify(a.pier.answer==mark and a.pier.paid and a.pier.keepsake.visible==delivered,"transfer after gift")
	await press("wander28_back")

func journey(mark:int,late:bool):
	root.size=Vector2i(2400,1080) if mark==2 else Vector2i(1280,720)
	on_bank=false
	await trip(mark,mark)
	if not failures.is_empty():return
	verify(v.paid and v.reunited(a) and v.ending==mark and v.promised==mark,"family")
	steer(Vector2(-16,8))
	on_bank=true
	outside=w.root
	trail()
	on_bank=false
	if late:
		walk_to_dock()
		if not failures.is_empty():return
		await repair(3)
		await siblings(mark,false)
		if not failures.is_empty():return
		for n in range(Pier.WAY.size()-2,-1,-1):
			steer(Pier.WAY[n])
			if not failures.is_empty():return
	verify(v.house.craft==mark and not v.house._token.visible,"return to work")
	steer(HOME)
	steer(HOME+(Vector2(-1.30,-.74) if mark==1 else Vector2(1.28,-1.15)))
	await inspect_room(Site.BENCH if mark==1 else Site.KILN)
	if not failures.is_empty():return
	for op in (["left","right","right","left"] if mark==1 else ["west","outer","outer"]):
		await press(CRAFT+op)
	await press(CRAFT+"carry")
	await press(CRAFT+"confirm")
	await press("wander28_back")
	verify(v.fourth.state==v.fourth.PACKED,"in pack")
	steer(HOME)
	walk_to_dock()
	if not failures.is_empty():return
	if not late:await repair(mark)
	await berth()
	await press(DOCK+"deliver")
	await press("wander28_back")
	await wake(false)
	await berth()
	verify(v.fourth.state==v.fourth.SENT and a.pier.keepsake.visible,"delivered once")
	verify(a.pier.repair==(3 if late else mark) and a.pier.paid==late,"repair and gift independent")
	await press("wander28_back")
	if late:
		steer(Pier.LETTER)
		steer(Pier.LADS)
	else:await siblings(mark,true)
	if not failures.is_empty():return
	await visit(14)
	var answer:Array=a.pier.line(a)
	verify("уговорились" in answer[0] and ("рукаве" if mark==1 else "ласточки") in answer[1],"child response")
	var silver:int=g.town.data.silver
	g.command(DOCK+"gift")
	verify(a.pier.paid and g.town.data.silver==silver and a.pier.answer==mark,"second gift refused")
	await press("wander28_back")
	print("RETURN11 ",mark," late ",late," ticks ",steps," ",answer[1])
	await finish()
	DirAccess.remove_absolute(ProjectSettings.globalize_path(path))

func run():
	for late in [false,true]:
		for mark in [1,2]:
			await journey(mark,late)
			if not failures.is_empty():break
		if not failures.is_empty():break
	terrain.free()
	print("RETURN11 ",checks," checks, ",failures.size()," failures")
	quit(int(not failures.is_empty()))
