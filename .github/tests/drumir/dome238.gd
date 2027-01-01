extends "approach238.gd"

func go():
	await start_eight(237,dome238)

# Rejoin the defence after retreat and a DR34 restart. Check the garrison
# reward independently of the chapter, before making the evacuation choice.
func dome238(side:int):
	await approach238(side)
	if not failed.is_empty():return
	await defend238(side)

func defend238(side:int):
	var cash:int=g.town.data.silver
	var history:Dictionary=g.saga.witness.history.duplicate(true)
	await press("guide_siege")
	var b=g.siege
	if not ok(b.active and b.defending and b.region==34 and b.support.speaker=="Сиреневый" and b.support.plan[1]=="mend","Lilac can heal the patrol"):return
	var phases:={}
	var walked:=0.

	for j in 5100:
		if not failed.is_empty() or g.resolving or g.hp<=0.:break
		if not phases.has(b.phase):
			print("DOME238 ",side," ",b.phase," hp ",g.hp," kills ",b.kills," gate ",b.gate_hp)
			phases[b.phase]=true
		if not ok(g.saga.paid==238 and not g.saga.ready() and g.alive_count()<=6,"no signal until the real flag falls"):return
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
	if not ok(b.won and b.progress>=1. and phases.size()==3 and b.kills>0 and walked>6. and b.support.used,"defend the dome with Lilac "+str([phases,b.won,b.kills,b.progress,walked,b.support.used,g.hp])):return
	await process_frame
	await process_frame
	if not ok(l.active and l.kind=="city" and l.region==34 and not g.siege.active and g.saga.paid==238 and g.town.data.silver>=cash+55,"return to the Citadel with garrison pay"):return
	var after:int=g.town.data.silver
	await portable67()
	if not failed.is_empty():return
	if not ok(g.saga.current()==238 and not g.saga.ready() and g.saga.witness.Evac238.stage(g.saga)==1 and not l.siege_briefing() and g.saga.paid==238 and g.saga.witness.history==history and g.town.data.silver==after and not g.siege.active and w.travel_target==null,"no duplicate defence, payout or evacuation after reloading"):return
	print("DOME238 win ",side," ",taps," taps ",reloads," DR34 ",local_steps," steps")
