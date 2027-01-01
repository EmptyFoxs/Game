extends "letter245.gd"

func go():
	await start_eight(245,quick245)

func quick245(side:int):
	await pair245(side,side)
