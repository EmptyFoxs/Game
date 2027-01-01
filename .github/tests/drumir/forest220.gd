extends "cross220.gd"

func go():
	await start_eight(216,forest)

func forest(side:int):
	await forest218(side)
	if not failed.is_empty():return
	await supper220(side)
