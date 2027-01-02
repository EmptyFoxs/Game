extends "gear264.gd"

func go():
	await start_eight(264,watch264)

func watch264(side:int):
	# Visit the guard before the comb as well as after it in the same castle.
	var reverse:=OS.get_environment("WATCH264_REVERSE")=="1"
	await pair264(1-side if reverse else side,side if reverse else 1-side,true)
