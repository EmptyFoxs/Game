extends "drawing211.gd"

# Stop before using the bowl. Check access, separate leads and transport
# from the last completed job. This is not a completion test for 212.
func go():
	await start_eight(211,lead212)

func intact212(side:int)->bool:
	var s=g.saga
	if not ok(s.current()==212 and s.active and s.paid==212 and not s.ready() and not s.trace_count and not s.main_count and not s.oath_count and not s.receipt,"walking or switching cannot choose a fate"):return false
	if not ok(s.promise(212)==side and s.answers[211]==side and not s.used_paths.has(212) and not s.deeds.has(212),"preserve the wizard and the child without resolving the shadow"):return false
	return ok(Drawing211.result(s,844)==side and Drawing211.result(s,845)==side and w.travel_target==null,"keep the report and the drawing")

func choose212(side:int,cmd:String,goal:Array):
	var here:Vector2=l._pos()
	await menu_action("guide_saga")
	for key in [cmd,"saga_close"]:await press(key)
	if not failed.is_empty() or not intact212(side):return
	if not ok(l.region==18 and l.kind=="city" and l._pos().distance_to(here)<.25 and g.saga.goal()==goal,"choose in place "+str([cmd,g.saga.goal(),l._pos(),here])):return
	await portable67()
	if not failed.is_empty() or not intact212(side):return
	if not ok(l.active and l.region==18 and l.kind=="city" and l._pos().distance_to(here)<.25 and g.saga.goal()==goal,"restore the same objective "+str([cmd,g.saga.goal()])):return
	if goal[0]=="room":ok(l.saga_site()==goal[2],"building on the route "+str([l.saga_site(),goal]))

func lead212(side:int):
	await drawing211(side)
	if not failed.is_empty() or not intact212(side):return
	await choose212(side,"saga_oath",["room",18,"castle" if side else "house"])
	if not failed.is_empty():return
	await choose212(side,"saga_fight",["landmark",18])
	if not failed.is_empty():return
	await choose212(side,"saga_trace",["room",18,"temple"])
	if not failed.is_empty():return
	await choose212(side,"saga_trace",["landmark",18])
	if not failed.is_empty():return
	print("LEAD212 ",side," ",taps," taps ",reloads," DR34 ",local_steps," steps")
