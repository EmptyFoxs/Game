extends "quick203.gd"

const Pier204=preload("res://saga/pier204.gd")

func tail203(side:int):
	await super.tail203(side)
	if failed.is_empty():await pier204(side)

func defence204(side:int):
	var cash:int=g.town.data.silver
	if not ok(l.saga_site()=="companion" and not g.saga.ready() and not g.siege.active,"talk to Zena at the wall"):return
	await venue("companion")
	if not ok(g.hud.zones.has("guide_siege") and l.siege_briefing(),"defend only with consent"):return
	if not side:
		await press("guide_siege")
		if not ok(g.siege.active and g.siege.defending,"withdraw from active defence"):return
		for cmd in ["pause","home","guide_retreat"]:await press(cmd)
		await process_frame
		await process_frame
		await portable67()
		if not ok(l.active and l.kind=="city" and not g.saga.ready() and not Pier204.stage(g.saga) and g.town.data.silver==cash,"retreat pays nothing"):return
		await venue("companion")
	if not ok(g.hud.zones.has("guide_siege") and not Pier204.stage(g.saga),"offer the defence after withdrawal"):return
	await press("guide_siege")
	var b=g.siege
	if not ok(b.active and b.defending and b.region==7 and b.support.speaker=="Зена" and b.support.plan[1]=="volley","Zena leads the defence"):return
	var phases:={}
	var walked:=0.

	for j in 5100:
		if not failed.is_empty() or g.resolving or g.hp<=0.:break
		if not phases.has(b.phase):
			print("DEFENCE204 ",side," ",b.phase," hp ",g.hp," kills ",b.kills," gate ",b.gate_hp)
			phases[b.phase]=true
		if not ok(not Pier204.stage(g.saga) and g.saga.paid==204 and not g.saga.ready() and g.alive_count()<=6,"no signal until the real flag falls"):return
		var range_m:=INF
		var axis:=Vector2.ZERO
		for f in g.foes:
			if f.dead or not f.active:continue
			var d:Vector2=g.xz(f.node.position)-l._pos()
			if d.length()<range_m and l.clear_path(l._pos(),l._pos()+d,.05):
				range_m=d.length()
				axis=d
		if j%28==0:
			if b.phase==0 and b.ram_wait<=0. and g.hud.zones.has("siege_ram"):await press("siege_ram")
			elif b.phase==1 and range_m>4.7 and g.hud.zones.has("siege_focus"):await press("siege_focus")
			elif b.phase==2 and not l.near("flag") and g.hud.zones.has("siege_focus"):await press("siege_focus")
		if not b.support.used and b.phase==0 and g.hud.zones.has("siege_support"):await press("siege_support")
		if range_m<6.9 and j%6==0 and g.state in ["idle","run"]:strike159(0,axis)
		if range_m<4.7 and g.powder_cd<=0.:strike159(5,axis)
		if range_m<7. and g.ghost==null and g.cooldown[3]<=0. and g.history.size()>2 and j%23==0:strike159(3,axis)
		recover()
		var previous:Vector2=l._pos()
		frame_inside()
		walked+=l._pos().distance_to(previous)
		if j%22==0 and not g.resolving:await process_frame
	if not ok(b.won and b.progress>=1. and phases.size()==3 and b.kills>0 and walked>6. and b.support.used,"capture the flag with Zena "+str([phases,b.won,b.kills,b.progress,walked,b.support.used,g.hp])):return
	await process_frame
	await process_frame
	if not ok(l.active and l.kind=="city" and l.region==7 and not g.saga.ready() and Pier204.stage(g.saga)==1 and g.saga.paid==204 and g.town.data.silver>=cash+55,"victory starts the crossing "+str([l.kind,g.saga.ready(),g.saga.paid,Pier204.stage(g.saga),g.town.data.silver-cash])):return
	await portable67()
	if not failed.is_empty():return
	if not ok(Pier204.stage(g.saga)==1 and not g.siege.active and l.saga_site()==Pier204.SITES[0],"restore outside battle, head to the pier "+str([l.kind,l.saga_site(),Pier204.stage(g.saga)])):return
	await venue("companion")
	if not ok(not l.siege_briefing() and not g.hud.zones.has("guide_siege"),"Zena never orders a second defence"):return
	if g.page!="":await press("guide_back")

func shore204(side:int):
	if g.page!="saga":await menu_action("guide_saga")
	var start:Vector2=l._pos()
	for cmd in ["saga_trace","saga_close"]:await press(cmd)
	if not ok(g.saga.tracing and start.distance_to(l._pos())<.2 and l.saga_site()=="exit","leave to investigate by hand"):return
	await venue("exit")
	if not ok(w.active and w.objs.has_all(Pier204.STANDS) and w.travel_target==null,"gate 7 to the field"):return
	for key in Pier204.STANDS:
		var item:Dictionary=w.objs[key]
		if not ok(w.valid(item.pos,.48) and w.data.land(item.pos) and item.node.is_visible_in_tree(),"shield on land "+str([key,item.pos])):return
	for i in 2:g.saga.signal_event("kill",7,"")
	if not ok(not g.saga.trace_count and not g.saga.ready(),"ordinary kills are not a rescue"):return
	for p in [Vector2(8.3,292.),Vector2(13.6,292.1),Pier204.PLACES[0]]:await along169(p)
	var straw:Vector2=Pier204.PLACES[2]
	if side:
		await along169(straw)
		await press("world_use")
		for frame in 150:advance()
		if not ok(Pier204.stage(g.saga,817)==4,"standing by decoy is unsafe"):return
		await transfer169()
		if not failed.is_empty():return
		if not ok(Pier204.stage(g.saga,817)==4 and l.saga_world_point()==Pier204.PLACES[0],"resume the volley"):return
		await along169(Pier204.PLACES[1])
		for frame in 180:
			if Pier204.stage(g.saga,817)==5:break
			advance()
		if not ok(Pier204.stage(g.saga,817)==5,"shelter until arrows hit"):return
	else:
		await along169(Pier204.PLACES[1])
		await press("world_use")
		await press("world_use")
		if not ok(Pier204.stage(g.saga,817)==2,"one panel cannot cover both paths"):return
		await transfer169()
		if not failed.is_empty():return
		if not ok(Pier204.stage(g.saga,817)==2 and l.saga_world_point()==Pier204.PLACES[0],"restore raised panel"):return
		await along169(Pier204.PLACES[0])
		await press("world_use")
		if not ok(Pier204.stage(g.saga,817)==3,"both approaches covered"):return
	await along169(straw)
	if not ok(w.focus==Pier204.STANDS[2] and not g.saga.ready(),"finish at lookout"):return
	await view159("pier204-guard"+str(side))
	await press("world_use")
	if not ok(g.page=="saga" and g.saga.ready() and g.saga.witness.history.get(817)==[7,"field",side],"path held "+g.notice):return
	var p:Vector2=w.pos()
	await press("saga_care" if side else "saga_watch")
	if not ok(g.saga.decision==1-side and not g.saga.tracing and w.pos().distance_to(p)<.2,"decision does not teleport"):return
	await press("saga_close")
	await press("world_use")
	if not ok(g.notice==Pier204.SIGNS[side],"field result "+g.notice):return
	for point in [Pier204.PLACES[0],Vector2(13.6,292.1),Vector2(8.3,292.)]:await along169(point)
	await road(w.center(7)+l.DOOR,"return to Frontier","door7")

func board204(side:int):
	var keys:=Pier204.SITES
	if not space185(keys):return
	await station151(keys[2])
	if not ok(Pier204.stage(g.saga)==1 and not g.saga.ready(),"cannot board yet"):return
	if side:
		await station151(keys[1])
		await portable67()
		if not failed.is_empty():return
		if not ok(Pier204.stage(g.saga)==5 and l.saga_site()==keys[1],"load cradle"):return
		var item:Dictionary=l.sites[keys[1]]
		await press("nearby")
		if not ok(Pier204.stage(g.saga)==5,"hook too high"):return
		for frame in 175:
			if item.open:break
			frame_inside()
		if not ok(item.open and item.part.position.y<1.27,"catch on descent"):return
		await view159("pier204-hook")
		await press("nearby")
		if not ok(Pier204.stage(g.saga)==6,"cradle suspended"):return
		await station151(keys[2])
		if not ok(Pier204.stage(g.saga)==7,"take rope from stern"):return
		var ship:Vector2=l.sites[keys[2]].pos
		await pull182(ship+Vector2(.94,.77))
		await press("nearby")
		if not ok(Pier204.stage(g.saga)==7,"cannot drag across boat"):return
		await pull182(ship+Vector2(.0,1.28))
		if not ok(l.sites[keys[2]].part.position.y<.98,"cradle lowered"):return
		await press("nearby")
	else:
		await station151(keys[0])
		var at:Vector2=l.sites[keys[0]].pos
		if Pier204.stage(g.saga)==1:
			await pull182(at+Vector2(-1.04,0.))
			await press("nearby")
		var n:=Pier204.stage(g.saga)
		if not ok(n in [2,3],"tie one side of the ramp"):return
		await portable67()
		if not failed.is_empty():return
		if not ok(Pier204.stage(g.saga)==n,"restore first cleat"):return
		await pull182(at+Vector2(-1.04 if n==2 else 1.04,0.))
		await press("nearby")
		if not ok(Pier204.stage(g.saga)==n,"same cleat twice"):return
		await view159("pier204-planks")
		await pull182(at+Vector2(1.04 if n==2 else -1.04,0.))
		await press("nearby")
		if not ok(Pier204.stage(g.saga)==4 and not g.saga.ready(),"both cleats secured"):return
		await station151(keys[2])
	if not ok(g.page=="saga" and g.saga.ready() and g.saga.witness.history.get(816)==[7,"city",side],"board at the pier "+str([g.page,g.notice,l.nearest(),l._pos()])):return

func pier204(side:int):
	if not ok(l.active and l.kind=="city" and l.region==7 and Pier204.live(g.saga),"204 at Frontier"):return
	if side:await shore204(side)
	if not failed.is_empty():return
	await defence204(side)
	if not failed.is_empty():return
	await board204(side)
	if not failed.is_empty():return
	if not side:await shore204(side)
	if not failed.is_empty():return
	if g.page!="saga":await menu_action("guide_saga")
	if not ok(g.saga.ready() and not g.saga.tracing and g.saga.encounter()[0]=="read" and l.kind=="city","boarding replaces lights"):return
	var due:int=g.town.data.silver+g.saga.silver(204)
	var feet:Vector2=l._pos()
	await press("saga_pick0")
	if not ok(g.saga.receipt and g.saga.paid==205 and g.town.data.silver==due and l._pos().distance_to(feet)<.2,"pay once"):return
	for cmd in ["saga_next","saga_close"]:await press(cmd)
	await portable67()
	if not failed.is_empty():return
	if not ok(g.saga.current()==205 and g.saga.traces.get(204)==1-side and Pier204.result(g.saga,816)==side and Pier204.result(g.saga,817)==side,"save both outcomes"):return
	await station151(Pier204.SITES[2])
	if not ok(g.notice==Pier204.AFTER[side] and g.town.data.silver==due and not g.saga.ready() and l.sites[Pier204.SITES[2]].part.visible==bool(side),"return to the pier "+g.notice):return
	await view159("pier204-board"+str(side))
	print("PIER204 ",side," ",taps," taps ",reloads," DR34 ",local_steps," steps")
