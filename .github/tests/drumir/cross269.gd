extends "window269.gd"

func go():
	await start_eight(263,cross269)

func cross269(side:int):
	var earlier:Dictionary=g.saga.witness.history.duplicate(true)
	await pair263(side,1-side)
	if not failed.is_empty():return
	await pair264(1-side,side)
	if not failed.is_empty():return
	await pair265(side,1-side)
	if not failed.is_empty():return
	await pair266(1-side,side)
	if not failed.is_empty():return
	await pair267(side,1-side)
	if not failed.is_empty():return
	await pair268(1-side,side)
	if not failed.is_empty():return
	await pair269(side,side)
	if not failed.is_empty():return
	var s=g.saga
	for k in earlier:
		if not ok(earlier[k]==s.witness.history.get(k),"preserve earlier sites "+str(k)):return
	for id in range(263,270):
		if not ok(s.witness.history.has(4*id) and s.witness.history.has(4*id+1) and s.traces.has(id) and not s.witness.progress.has(4*id) and not s.witness.progress.has(4*id+1),"permanent testimony "+str(id)):return
	print("CROSS269 ",side," ",taps," taps ",reloads," DR34 ",local_steps," steps")
