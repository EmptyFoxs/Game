extends "cross242.gd"

func go():
	await start_eight(238,passage242)

func passage242(side:int):
	await cross239(side)
	if not failed.is_empty():return
	await cross242(side)
	if not failed.is_empty():return
	if not ok(g.saga.promise(246)==1-side and g.saga.paid==243,"the keeper from the siege is remembered after the trade"):return
	print("PASSAGE242 ",side," ",taps," taps ",reloads," DR34 ",local_steps," steps ",underground," attacks")
