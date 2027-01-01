extends "path246.gd"

func go():
	await start_eight(246,relay248)

func relay248(seed:int):
	await path246(seed)
	if not failed.is_empty():return
	await finish248(seed,1-seed)
