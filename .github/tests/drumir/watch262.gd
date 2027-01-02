extends "cross262.gd"

func go():
	await start_eight(260,watch262)

func watch262(side:int):
	await finish262(side,true)
