extends "letter260.gd"

func go():
	await start_eight(260,quick260)

func quick260(side:int):
	await pair260(side,side,OS.get_environment("WATCH260")=="1")
