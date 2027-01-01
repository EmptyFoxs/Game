extends "door222.gd"

# Walk out of the Wild Forest with the same hero and no second setup.
func go():
	await start_eight(220,cross222)

func cross222(side:int):
	await road221(side)
	await office222(side,false)

func office222(side:int,from_supper:bool):
	if not failed.is_empty():return
	await pair221(side,1-side)
	if not failed.is_empty():return
	await pair222(side,1-side)
	if not failed.is_empty():return
	await portable67()
	if not failed.is_empty():return
	var s=g.saga
	if not ok(l.active and l.kind=="city" and l.region==34 and s.current()==223 and s.paid==223 and not s.ready() and w.travel_target==null,"leave the courier at the door"):return
	for id in [221,222]:
		if not ok(s.witness.history[4*id][2]==side and s.witness.history[4*id+1][2]==1-side and s.traces.get(id)==side,"separate entry and evidence "+str(id)):return
	if not ok(s.answers[221]==side and s.answers[222]==-1 and s.promise(228)==1-side and not s.used_paths.has(222) and (not s.used_paths.has(220) if from_supper else s.used_paths.get(220)==side),"report the duty and save the new promise"):return
	print("CROSS222 ",side," ",snappedf(length_m,.01)," m ",crossings," edges ",reloads," DR34 ",taps," taps ",underground," attacks")
