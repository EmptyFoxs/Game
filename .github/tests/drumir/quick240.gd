extends "cage240.gd"

func go():
	await start_eight(240,quick240)

func quick240(side:int):
	await pair240(side,side)
