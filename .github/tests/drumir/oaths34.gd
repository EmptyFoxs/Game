extends "window269.gd"

func go():
	await start_eight(268,meet268)

func meet268(side:int):
	await pair268(side,1-side)
	if not failed.is_empty():return
	await pair269(side,1-side)
	if not failed.is_empty():return
	if not OS.get_environment("TALES34_SHOTS").is_empty() and DisplayServer.get_name()!="headless":ok(snapshots==8*(side+1),"eight frames for each ending")
	print("OATHS34 ",side," ",count," checks ",snapshots," frames")
