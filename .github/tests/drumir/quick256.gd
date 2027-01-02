extends "map256.gd"

func go():
	await start_eight(256,quick256)

func quick256(side:int):
	await pair256(side,side)
