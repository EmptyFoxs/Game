extends "tribute228.gd"

func go():
	await start_eight(227,depth227)

func stairs227(key:String):
	var level:int=l.level
	for attempt in 8:
		fight_inside()
		if not failed.is_empty():return
		await menu_action("guide_walk:"+key)
		for j in 1500:
			if not l.active or l.level!=level or l.danger() or g.page!="" or (l.trail.is_empty() and l.target==""):break
			frame_inside()
		if not l.active or l.level!=level or g.page!="":break
	ok(l.active and l.level!=level,"walk to "+key+" "+str([l._pos(),g.notice,g.page]))

# Leave one rock unfinished, investigate the vent instead and go downstairs.
# Taking the ordinary chest in advance must not answer the envoy.
func depth227(side:int):
	var keys:=Vein227.SITES
	await venue("dungeon")
	await use130(keys[side])
	if not ok(Vein227.stage(g.saga)==1+side and not g.saga.ready(),"only one rock"):return
	fight_inside()
	var here:Vector2=l._pos()
	await menu_action("guide_saga")
	for cmd in ["saga_trace","saga_close"]:await press(cmd)
	if not ok(g.saga.tracing and here.distance_to(l._pos())<.2 and not Vein227.stage(g.saga,909),"leave sample in place"):return
	for k in ["secret","chest"]:
		if not l.done(k):await use130(k)
	if not failed.is_empty():return
	await use130(keys[3])
	fight_inside()
	if not ok(Vein227.stage(g.saga,909)==1 and not g.saga.ready(),"listen before descent"):return
	await stairs227("down")
	if not failed.is_empty():return
	for reload in 2:
		fight_inside()
		if reload:await portable67()
		if not failed.is_empty():return
		if not ok(l.level==1 and l.region==12 and l.kind=="dungeon" and l.saga_site()=="exit","separate lower floor "+str([l.level,l.saga_site(),g.notice])):return
		for k in keys+Tribute228.SITES:
			if not ok(not l.sites.has(k),"no copied mission below "+k):return
		if not ok(Vein227.stage(g.saga)==1+side and Vein227.stage(g.saga,909)==1 and not g.saga.ready(),"independent sample and tapping"):return
	await stairs227("exit")
	fight_inside()
	if not failed.is_empty():return
	if not ok(Vein227.room(l) and l.done("secret") and l.done("chest") and l.saga_site()==keys[3],"same open grille after returning"):return
	await menu_action("guide_saga")
	for cmd in ["saga_trace","saga_close"]:await press(cmd)
	await portable67()
	if not failed.is_empty():return
	if not ok(l.saga_site()==keys[1-side] and not g.saga.tracing and not g.saga.main_count and not g.saga.trace_count,"resume at the other rock"):return
	await use130(keys[1-side])
	if not ok(Vein227.stage(g.saga)==3 and Vein227.stage(g.saga,909)==1 and g.saga.paid==227 and not g.saga.ready(),"sieve still needed and no premature credit"):return
	print("DEPTH227 ",side," ",reloads," DR34 ",underground," attacks ",taps," taps")
