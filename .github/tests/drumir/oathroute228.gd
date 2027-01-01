extends "vow228.gd"

func go():
	await start_eight(226,oathroute228)

func oathroute228(side:int):
	await pair226(side,side)
	if not failed.is_empty():return
	await pair227(side,side)
	if not failed.is_empty():return
	await vow228(side)
