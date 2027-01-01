extends "brief189.gd"

const Chain189=preload("res://saga/chain189.gd")

# The same hero walks from White Watch, withdraws at Lilim's briefing,
# then retries the assault. The siege reward and the story payment differ.
func unicorn188(side:int):
	await super.unicorn188(side)
	if failed.is_empty():await chain189(side)

func assault189(side:int):
	var cash:int=g.town.data.silver
	if not ok(g.hud.zones.has("guide_siege") and not Chain189.stage(g.saga),"offer the assault after withdrawal"):return
	await press("guide_siege")
	var b=g.siege
	if not ok(b.active and not b.defending and b.region==35 and b.support.speaker=="Лилим" and b.support.plan[1]=="strike","Lilim leads the attack"):return
	var phases:={}
	var walked:=0.
	var ram:=false
	for j in 5100:
		if not failed.is_empty() or g.resolving or g.hp<=0.:break
		if not phases.has(b.phase):
			print("ASSAULT189 ",side," ",b.phase," hp ",g.hp," kills ",b.kills," gate ",b.gate_hp)
			phases[b.phase]=true
		if not ok(not Chain189.stage(g.saga) and g.saga.paid==189 and not g.saga.ready() and g.alive_count()<=6,"no signal until the real flag falls"):return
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
		if b.phase==1 and range_m<6.9 and not b.support.used and g.hud.zones.has("siege_support"):await press("siege_support")
		if range_m<6.9 and j%6==0 and g.state in ["idle","run"]:strike159(0,axis)
		if range_m<4.7 and g.powder_cd<=0.:strike159(5,axis)
		if range_m<7. and g.ghost==null and g.cooldown[3]<=0. and g.history.size()>2 and j%23==0:strike159(3,axis)
		recover()
		var previous:Vector2=l._pos()
		frame_inside()
		ram=ram or b.ram_wait>0.
		walked+=l._pos().distance_to(previous)
		if j%22==0 and not g.resolving:await process_frame
	if not ok(b.won and b.progress>=1. and phases.size()==3 and b.kills>0 and walked>6. and ram and b.support.used,"capture the flag with Lilim and ram "+str([phases,b.won,b.kills,b.progress,walked,ram,b.support.used,g.hp])):return
	await process_frame
	await process_frame
	if not ok(l.active and l.kind=="city" and l.region==35 and not g.saga.ready() and Chain189.stage(g.saga)==1 and g.saga.paid==189 and g.town.data.silver>=cash+55,"victory starts the crossing "+str([l.kind,g.saga.ready(),g.saga.paid,Chain189.stage(g.saga),g.town.data.silver-cash])):return
	await portable67()
	if not failed.is_empty():return
	if not ok(Chain189.stage(g.saga)==1 and not g.siege.active and l.saga_site()==Chain189.SITES[0],"restore outside battle, head to the horn "+str([l.kind,l.saga_site(),Chain189.stage(g.saga)])):return
	await venue("companion")
	if not ok(not l.siege_briefing() and not g.hud.zones.has("guide_siege"),"Lilim never orders a second capture"):return
	if g.page!="":await press("guide_back")

func march189(side:int):
	var keys:=Chain189.SITES
	if not space185(keys.slice(0,3)):return
	await station151(keys[1])
	if not ok(Chain189.stage(g.saga)==1,"drum alone cannot start the convoy"):return
	await station151(keys[0])
	if not ok(Chain189.stage(g.saga)==2,"sound horn"):return
	if side:
		await station151(keys[2])
		await portable67()
		if not failed.is_empty():return
		if not ok(Chain189.stage(g.saga)==5,"switch from signal to cart"):return
		var at:Vector2=l.sites[keys[2]].pos
		await pull182(at+Vector2(.98,1.1))
		if not ok(Chain189.stage(g.saga)==5 and l.sites[keys[2]].part.position.x<-.6,"walking ahead leaves the axle behind"):return
		await pull182(at+Vector2(-1.,1.1))
		await view159("chain189-cart")
		for i in 8:
			await pull182(at+Vector2(-.75+i*.25,1.1))
			for j in 7:frame_inside()
		if not ok(Chain189.stage(g.saga)==6,"move along the tracks "+str([l._pos()-at,l.sites[keys[2]].part.position.x])):return
	else:
		await station151(keys[1])
		await portable67()
		if not failed.is_empty():return
		var beat:Dictionary=l.sites[keys[1]]
		for i in 3:
			for j in 180:
				if beat.open:break
				frame_inside()
			if not ok(beat.open,"drum swings towards the mark"):return
			if i==1:await view159("chain189-drum")
			await press("nearby")
			if not ok(Chain189.stage(g.saga)==(4 if i==2 else 3),"count on-beat hits "+str([Chain189.stage(g.saga),l.nearest()])):return
			if not i:
				for j in 173:frame_inside()
				if not ok(Chain189.stage(g.saga)==2,"missed beat resets rhythm only"):return
	await station151(keys[2])
	if not ok(g.saga.ready() and g.page=="saga" and g.saga.witness.history.get(756)==[35,"city",side],"column passes "+str([g.page,g.notice])):return

func under189(side:int):
	var keys:=Chain189.SITES
	var p:Vector2=l._pos()
	if g.page!="saga":await menu_action("guide_saga")
	for cmd in ["saga_trace","saga_close"]:await press(cmd)
	if not ok(g.saga.tracing and p.distance_to(l._pos())<.2 and l.saga_site()=="dungeon","select the chain in place"):return
	await venue("dungeon")
	if not ok(l.under_city and Chain189.room(l)==757 and l.sites.has_all(keys.slice(3)) and not l.sites.has("fit34_work"),"Zastyvshiy Karaul below Statue City "+str(l.sites.keys())):return
	if not l.done("secret"):
		await use130(keys[3])
		if not ok(not Chain189.stage(g.saga,757),"lever inaccessible until the actual grate opens"):return
		await use130("secret")
	if not ok(l.done("secret") and not g.saga.ready() and l.saga_site()==keys[3],"lever alone is not the solution "+str([l.saga_site(),g.saga.ready()])):return
	await use130(keys[3+side])
	await portable67()
	if not failed.is_empty():return
	if not ok(Chain189.stage(g.saga,757)==(4 if side else 1) and l.done("secret"),"grate saved with the chain"):return
	if side:
		var ring:Dictionary=l.sites[keys[4]]
		for j in 250:
			if ring.open:break
			frame_inside()
		if not ok(ring.open,"dogs slacken chain"):return
		await view159("chain189-loop")
		await press("nearby")
	else:
		for i in 2:await use130(keys[3])
		await use130(keys[5])
		if not ok(Chain189.stage(g.saga,757)==3 and not g.saga.ready(),"third link jams the pin"):return
		await use130(keys[4])
		if not ok(Chain189.stage(g.saga,757)==2,"take one link back"):return
		await view159("chain189-pawl")
		await use130(keys[5])
	if not ok(g.saga.ready() and g.page=="saga" and g.saga.witness.history.get(757)==[35,"dungeon",side],"physical chain outcome "+g.notice):return
	await press("saga_care" if side else "saga_watch")
	if not ok(g.saga.decision==1-side and not g.saga.tracing,"order independent of chain work"):return
	await press("saga_close")
	await venue("exit")

func chain189(side:int):
	await assault189(side)
	if not failed.is_empty():return
	var clue:=1-side
	for trace in [bool(side),not bool(side)]:
		if trace:await under189(clue)
		else:await march189(side)
		if not failed.is_empty():return
	if g.page!="saga":await menu_action("guide_saga")
	if not ok(g.saga.ready() and not g.saga.tracing and g.saga.encounter()[0]=="read" and l.kind=="city","ready by the arch"):return
	var due:int=g.town.data.silver+g.saga.silver(189)
	var p:Vector2=l._pos()
	await press("saga_pick0")
	if not ok(g.saga.receipt and g.saga.paid==190 and g.town.data.silver==due and l._pos().distance_to(p)<.2,"single payment on site"):return
	for cmd in ["saga_next","saga_close"]:await press(cmd)
	await portable67()
	if not failed.is_empty():return
	if not ok(g.town.data.silver==due,"payment survives DR34"):return
	await venue("dungeon")
	# Guards may drop silver. Check only the completed mechanisms for a repeat award.
	await use130(Chain189.SITES[5])
	var balance:int=g.town.data.silver
	await use130(Chain189.SITES[5])
	if not ok(g.notice==Chain189.SIGNS[clue] and l.done("secret") and g.town.data.silver==balance,"saved chain on return "+g.notice):return
	await venue("exit")
	balance=g.town.data.silver
	await station151(Chain189.SITES[2])
	if not ok(g.notice==Chain189.AFTER[side] and not g.saga.ready() and g.saga.current()==190 and g.saga.traces.get(189)==1-clue and g.town.data.silver==balance,"column remains after return "+str([g.notice,g.saga.ready(),g.saga.current(),g.saga.traces.get(189),g.town.data.silver,balance])):return
	print("CHAIN189 ",side," ",taps," taps ",reloads," DR34 ",local_steps," local steps")
