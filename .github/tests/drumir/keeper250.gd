extends "cross250.gd"

func go():
	await start_eight(239,keeper250)

func keeper250(side:int):
	await keeper248(side)
	if not failed.is_empty():return
	await finish250(side)
