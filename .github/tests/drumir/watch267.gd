extends "nut267.gd"

func go():
	await start_eight(267,watch267)

func watch267(side:int):
	# Switch the order of the temple and the inherited pledge.
	var reverse:=OS.get_environment("WATCH267_REVERSE")=="1"
	await pair267(1-side if reverse else side,side if reverse else 1-side,true)
