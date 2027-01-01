extends "cross225.gd"

# A real first visit to the service stairs before the two orders use the same nave.
func go():
	await start_eight(221,through225)

func through225(side:int):
	await pair221(side,1-side)
	if not failed.is_empty():return
	await pair222(1-side,side)
	if not failed.is_empty():return
	await cross225(side)
	if not failed.is_empty():return
	var s=g.saga
	if not ok(s.answers[221]==side and s.deeds[222]==side and Door222.result(s,888)==1-side and Door222.result(s,889)==side and not s.used_paths.has(222),"preserve both sides of Jean and the open stairs"):return
	print("THROUGH225 ",side," ",taps," taps ",reloads," DR34 ",local_steps," steps ",underground," attacks")
