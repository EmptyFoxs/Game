extends "road226.gd"

# No fresh hero between the drawing, the courier's decision, Lana and the mines.
func go():
	await start_eight(211,passage225)

func passage225(side:int):
	await cross213(side)
	if not failed.is_empty():return
	await journey221(side,true)
	if not failed.is_empty():return
	await pair221(side,1-side)
	if not failed.is_empty():return
	await pair222(side,1-side)
	if not failed.is_empty():return
	await road226(1-side)
	if not failed.is_empty():return
	var s=g.saga
	for id in range(212,226):
		var way:=side if id<223 else 1-side
		if not ok(s.witness.history[4*id][2]==way and s.witness.history[4*id+1][2]==1-way and s.traces.get(id)==way,"all fourteen reports in the mining town "+str(id)):return
	if not ok(s.promise(222)==1-side and s.promise(228)==1-side and not s.used_paths.has(212) and not s.used_paths.has(222),"retain both choices on the same hero"):return
	print("PASSAGE225 ",side," ",snappedf(length_m,.01)," m ",crossings," edges ",reloads," DR34 ",taps," taps ",underground," attacks")
