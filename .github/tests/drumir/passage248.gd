extends "relay248.gd"

# The letter, the keeper from the siege and the new decision must coexist
# even when the player switches routes after leaving the forge.
func go():
	await start_eight(240,passage248)

func passage248(seed:int):
	imported245.clear()
	await import245(seed)
	if not failed.is_empty():return
	var prior:Dictionary=g.saga.witness.history.duplicate(true)
	await relay248(seed)
	if not failed.is_empty():return
	for key in prior:
		if not ok(prior[key]==g.saga.witness.history.get(key),"preserve the journey from the market "+str(key)):return
	for id in range(246,249):
		if not ok(imported245.get(id,0)>=2,"multiple DR34 restores "+str(id)):return
	if not ok(g.saga.used_paths.get(246)==1-seed and g.saga.promise(253)==1-seed,"the keeper's message survives the rescue"):return
	print("PASSAGE248 ",seed," ",imported245," ",reloads," DR34 ",taps," taps ",local_steps," steps ",underground," attacks")
