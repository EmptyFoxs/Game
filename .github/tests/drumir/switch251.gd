extends "collection251.gd"

func go():
	await start_eight(251,switch251)

var interrupted251:=0
var returned251:=false
var purse251:=0

func both251(lead:bool,record:int)->bool:
	var s=g.saga
	if not ok(s.current()==251 and s.paid==251 and not s.receipt and not s.ready() and s.tracing==lead and not s.main_count and not s.trace_count,"no credit for changing leads"):return false
	if not ok(Collection251.stage(s)==interrupted251 and Collection251.stage(s,1005)==record and Collection251.result(s,1004)<0 and Collection251.result(s,1005)<0,"keep both unfinished actions"):return false
	return ok(g.town.data.silver==purse251 and not w.travel_target,"no payment or travel order on switching")

func change251(trace:bool,record:int):
	var feet:Vector2=l._pos()
	var room:Node=l.root
	await menu_action("guide_saga")
	for cmd in ["saga_trace","saga_close"]:await press(cmd)
	if not failed.is_empty() or not both251(trace,record):return
	if not ok(room==l.root and feet.distance_to(l._pos())<.2 and l.saga_site()=="exit","change leads without leaving the room"):return
	await super.portable67()
	if not failed.is_empty() or not both251(trace,record):return
	if not ok(l.saga_site()=="exit" and not l.sites.has(Collection251.SITES[int(not trace)]) and feet.distance_to(l._pos())<.51,"inactive station stays hidden on restore"):return
	await venue("exit")
	if not failed.is_empty() or not both251(trace,record):return
	if not ok(l.kind=="city" and l.saga_site()==("house" if trace else "market"),"cross the square on foot"):return
	await venue("house" if trace else "market")
	if not failed.is_empty() or not both251(trace,record):return
	ok(l.saga_site()==Collection251.SITES[int(trace)],"find the interrupted station")

# Interrupt the normal house route after choosing the evidence. Return to
# the market while both jobs are unfinished, then resume the same evidence.
func portable67():
	await super.portable67()
	if not failed.is_empty() or not interrupted251 or returned251:return
	var record:=Collection251.stage(g.saga,1005)
	if not ok(record in [2,3] and l.kind=="house","house evidence selected") or not both251(true,record):return
	var desk:Vector2=l.sites[Collection251.SITES[1]].pos
	await change251(false,record)
	if not failed.is_empty():return
	await change251(true,record)
	if not failed.is_empty():return
	if not ok(l.sites[Collection251.SITES[1]].pos.distance_to(desk)<.01,"same register after walking back"):return
	steer180(desk+Collection251.PANS[2*(record-2)])
	returned251=true

func switch251(side:int):
	var key:String=Collection251.SITES[0]
	returned251=false
	interrupted251=0
	purse251=g.town.data.silver
	await venue("market")
	await station151(key)
	if not failed.is_empty():return
	var p:Vector2=l.sites[key].pos
	steer180(p+Collection251.PANS[2*side])
	await press("nearby")
	steer180(p+Collection251.PANS[1])
	if side:
		for j in 98:frame_inside()
	await press("nearby")
	interrupted251=11 if side else 4
	if not both251(false,0):return
	await roll251(1-side)
	if not failed.is_empty():return
	if not ok(returned251 and l.kind=="city" and l.saga_site()=="market" and not g.saga.ready() and g.saga.decision==side and Collection251.result(g.saga,1005)==1-side,"trace alone does not repair the wall"):return
	await venue("market")
	await portable67()
	if not failed.is_empty():return
	if not ok(Collection251.stage(g.saga)==interrupted251 and l.sites[key].pos.distance_to(p)<.01 and g.saga.paid==251 and g.town.data.silver==purse251,"resume at the same workbench"):return
	steer180(p+Collection251.PANS[1])
	await press("nearby")
	if not ok(Collection251.stage(g.saga)==interrupted251 and not g.saga.ready(),"no duplicate contribution or second lift"):return
	for i in [0,2]:
		steer180(p+Collection251.PANS[i])
		if not side:await press("nearby")
	if not side:
		if not ok(Collection251.stage(g.saga)==9,"all three donations retained in a different order"):return
		steer180(p)
	await press("nearby")
	if not ok(g.page=="saga" and g.saga.ready() and Collection251.result(g.saga,1004)==side and g.town.data.silver==purse251,"finish the interrupted job without spending personal silver"):return
	var due:int=purse251+g.saga.silver(251)
	for cmd in ["saga_pick0","saga_next","saga_close"]:await press(cmd)
	await portable67()
	if not failed.is_empty():return
	var s=g.saga
	if not ok(s.current()==252 and s.paid==252 and s.answers[251]==-1 and s.traces.get(251)==side and Collection251.result(s,1004)==side and Collection251.result(s,1005)==1-side and g.town.data.silver==due and not s.ready(),"one reward after two interrupted jobs"):return
	print("SWITCH251 ",side," ",reloads," DR34 ",taps," taps ",local_steps," steps")
