extends "quick194.gd"

# The brothers and the boatman use different objects, rooms and timing.
# The deed was recorded in chapter 187, the present request starts here.
func crystal194(side:int):
	var path:=1-side
	var here:Vector2=l._pos()
	var due:int=g.town.data.silver+g.saga.silver(194)
	var keys:=["promise194_fork","promise194_hook"]
	await menu_action("guide_saga")
	for cmd in ["saga_oath","saga_close"]:await press(cmd)
	if not ok(g.saga.oath and g.saga.promise(194)==path and l._pos().distance_to(here)<.2 and not g.saga.ready(),"choose a helper in place"):return
	if path:
		await venue("inn")
		if not ok(l.kind=="inn" and not g.saga.ready(),"no credit on entering"):return
		await station151(keys[1])
		if not ok(g.saga.witness.progress.get(778)==1 and not g.saga.ready(),"take the hook"):return
		await portable67()
		await venue("exit")
		await station151(keys[0])
		if not ok(g.saga.witness.progress.get(778)==2 and not g.saga.ready(),"fit the hook"):return
	else:
		await station151("citizen2")
		if not ok(g.saga.witness.progress.get(778)==2,"right hand first"):return
		await portable67()
		await station151("citizen2")
		if not ok(g.saga.witness.progress.get(778)==2,"same brother cannot hold both sides"):return
		await station151("citizen1")
		if not ok(g.saga.witness.progress.get(778)==3,"both hands"):return
		await station151(keys[0])
	if not failed.is_empty():return
	if not ok(l.kind=="city" and g.saga.oath and not g.saga.ready() and not g.saga.main_count and l.near(keys[0]),"wait at the frame"):return
	for frame in 220:
		if l.sites[keys[0]].aligned:break
		frame_inside()
	if not ok(l.sites[keys[0]].aligned and l.nearest()==keys[0],"frame steady"):return
	await press("nearby")
	if not ok(g.page=="saga" and g.saga.ready() and g.saga.encounter()[0]=="read" and not g.saga.witness.history.has(776),"the promise is the solution"):return
	await press("saga_pick0")
	if not ok(g.saga.receipt and g.saga.used_paths.get(194)==path and g.town.data.silver==due,"one payment"):return
	for cmd in ["saga_next","saga_close"]:await press(cmd)
	await portable67()
	await station151(keys[0])
	if not ok(g.saga.current()==195 and not g.saga.ready() and g.town.data.silver==due and g.notice==g.saga.witness.Promise194.AFTER[path],"keepsake and no second payment"):return
	print("PROMISE194 ",path," ",taps," taps ",reloads," DR34")
