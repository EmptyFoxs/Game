extends "wall254.gd"

func go():
	await start_eight(254,quick254)

func quick254(side:int):
	await pair254(side,side)
