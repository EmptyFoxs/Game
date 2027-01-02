extends "bloom250.gd"

func go():
	await start_eight(250,quick250)

func quick250(side:int):
	await pair250(side,side)
