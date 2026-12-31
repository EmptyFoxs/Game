extends "pin161.gd"

# The same touch route as pin161, with the independent acid investigation
# before the main recovery. PIN161_FULL=1 starts both heroes at chapter 157.
const Drop161=preload("res://saga/acid161.gd")

func sample161(i:int,n:int):
	if not failed.is_empty():return
	await use130(Drop161.SITES[i])
	ok(Drop161.stage(g.saga)==n and not g.saga.ready(),"sample %d expected %d got %d "%[i,n,Drop161.stage(g.saga)]+g.notice)

func free_pin(side:int):
	var keys:=Drop161.SITES
	var p:Vector2=l._pos()
	await menu_action("guide_saga")
	for cmd in ["saga_trace","saga_close"]:await press(cmd)
	if not ok(Drop161.live(g.saga) and Drop161.in_room(l) and l.sites.has_all(keys) and l._pos().distance_to(p)<.25 and l.saga_site()==keys[0],"open trace here "+str(l.sites.keys())):return
	var target:=Drop161.source(g.saga)-Drop161.LINE
	await sample161(2,0)
	await sample161(3,4)
	await sample161(0,target+4)
	await sample161(3-target,4)
	if side:
		await sample161(0,target+4)
		await portable67()
		if not ok(l.saga_site()==keys[target] and Drop161.stage(g.saga)==target+4,"same trail after handoff"):return
		await view159("acid-aim-"+str(target))
		await use130(keys[target])
	else:
		await sample161(3,0)
		var first:=int(g.saga.witness.history.has(628))
		await sample161(first,1<<first)
		await portable67()
		await sample161(1-first,3)
		if not ok(l.saga_site()==keys[2],"both ingredients reach press"):return
		await use130(keys[2])
	if not ok(g.page=="saga" and g.saga.ready() and g.saga.witness.history.get(645)==[10,"dungeon",side] and not g.saga.witness.progress.has(645),"physical evidence before reply"):return
	var cash:int=g.town.data.silver
	await press("saga_care" if side else "saga_watch")
	await press("saga_close")
	if not ok(Clasp161.live(g.saga) and g.saga.decision==1-side and g.saga.paid==161 and g.town.data.silver==cash,"independent testimony without payment "+str([g.saga.decision,g.saga.paid,Clasp161.live(g.saga),cash,g.town.data.silver])):return
	await usable_trace161(side)
	if failed.is_empty():await super.free_pin(side)
	if not failed.is_empty():return
	cash=g.town.data.silver
	await use130(keys[0])
	if not ok(g.notice==Drop161.AFTER[side] and g.town.data.silver==cash and g.saga.current()==162,"revisit after pin"):return
	print("ACID161 side ",side," target ",target," ",taps," taps ",reloads," DR34")

func usable_trace161(side:int):
	await use130(Drop161.SITES[3 if side else 2])
	if not ok(g.notice==Drop161.AFTER[side],"remains at the scene"):return
	await view159("acid-proof-"+str(side))

# An optional investigation installs the press before the pin. Loading
# the same floor must not move the well or tongs to a different room.
func portable67():
	if not failed.is_empty():return
	var before:={}
	if Clasp161.in_room(l):
		for key in Clasp161.SITES+Drop161.SITES+g.saga.witness.Sluice.SITES:
			if l.sites.has(key):before[key]=l.sites[key].pos
	await super.portable67()
	if not failed.is_empty():return
	for key in before:
		if not ok(l.sites.has(key) and before[key].distance_to(l.sites[key].pos)<.01,"same station after DR34 "+key):return
