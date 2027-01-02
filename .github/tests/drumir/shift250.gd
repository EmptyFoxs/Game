extends "bloom250.gd"

# Leave water in the roots, then fetch the last drop in the temple.
# Loading on either side of the threshold must not duplicate a filled cup.
func go():
	await start_eight(250,shift250)

func pending250(n:int,m:int)->bool:
	var s=g.saga
	if not ok(s.current()==250 and s.paid==250 and not s.ready() and not s.main_count and not s.trace_count and s.decision<0 and not w.travel_target,"no credit while changing tools"):return false
	return ok(Bloom250.stage(s)==n and Bloom250.stage(s,1001)==m and Bloom250.result(s,1000)<0 and Bloom250.result(s,1001)<0,"remember only poured water and caught dew "+str(s.witness.progress))

func change250(trace:bool,n:int,m:int):
	var feet:Vector2=l._pos()
	var room:String=l.kind
	var due:int=g.town.data.silver
	await menu_action("guide_saga")
	for cmd in ["saga_trace","saga_close"]:await press(cmd)
	for restore in 2:
		if restore:await portable67()
		if not failed.is_empty() or not pending250(n,m):return
		var here:=trace==(room=="temple")
		var key:String=Bloom250.SITES[int(room=="temple")]
		if not ok(l.kind==room and l.region==35 and l._pos().distance_to(feet)<.3 and g.town.data.silver==due and g.saga.tracing==trace,"keep the same position and money"):return
		if not ok(l.sites.has(key)==here and l.saga_site()==(key if here else "exit"),"only the active tool is visible"):return

func shift250(side:int):
	var key:String=Bloom250.SITES[0]
	var dew:String=Bloom250.SITES[1]
	await venue("dungeon")
	await use130(key)
	if not failed.is_empty():return
	var p:Vector2=l.sites[key].pos
	await pour250(side)
	if not failed.is_empty():return
	var n:=2+side
	steer180(p+Bloom250.OFFSETS[2])
	await press("nearby")
	if not ok(l.sites[key].cup==5 and pending250(n,0),"full but unpoured cup"):return
	await change250(true,n,0)
	if not failed.is_empty():return
	await venue("exit")
	await venue("temple")
	await station151(dew)
	if not failed.is_empty():return
	steer180(l.sites[dew].pos)
	for j in 150:
		if l.sites[dew].ready:break
		frame_inside()
	await press("nearby")
	if not pending250(n,2):return
	await change250(false,n,2)
	if not failed.is_empty():return
	await change250(true,n,2)
	if not failed.is_empty():return
	await change250(false,n,2)
	if not failed.is_empty():return
	await venue("exit")
	await venue("dungeon")
	await portable67()
	if not failed.is_empty() or not pending250(n,2):return
	if not ok(l.sites[key].pos.distance_to(p)<.01 and not l.sites[key].cup and not l.sites.has(dew),"restore the root without a duplicate cup"):return
	await use130(key)
	if not failed.is_empty() or not pending250(n,2):return
	await pour250(side)
	if not failed.is_empty():return
	await pour250(1 if side else 2)
	if not failed.is_empty():return
	if not ok(g.saga.ready() and Bloom250.result(g.saga,1000)==side and Bloom250.stage(g.saga,1001)==2 and not g.saga.trace_count and g.saga.paid==250,"only the flower is open"):return
	await portable67()
	if not failed.is_empty():return
	await menu_action("guide_saga")
	for cmd in ["saga_trace","saga_close"]:await press(cmd)
	await venue("exit")
	await venue("temple")
	if not failed.is_empty():return
	if not ok(l.saga_site()==dew and l.sites.has(dew) and Bloom250.stage(g.saga,1001)==2 and not g.saga.ready(),"choose the fate of the captured drop without catching it again"):return
	print("SHIFT250 ",side," ",reloads," DR34 ",taps," taps ",local_steps," steps")
