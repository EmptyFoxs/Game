extends "evac238.gd"

func go():
	await start_eight(238,evac238)

func evac238(side:int):
	await pair238(side,side)
