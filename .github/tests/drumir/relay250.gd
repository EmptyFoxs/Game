extends "cross250.gd"

func go():
	await start_eight(246,relay250)

func relay250(side:int):
	await relay248(side)
	if not failed.is_empty():return
	await finish250(side)
