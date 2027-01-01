extends "cross225.gd"

# A different visit to the Citadel. A promise was used instead of the stairs,
# so taking the ransom later must not create a second way through that door.
func go():
	await start_eight(221,shadow225)

func shadow225(side:int):
	await pair221(1-side,side)
	if not failed.is_empty():return
	await vow222(side)
	if not failed.is_empty():return
	await cross225(1-side)
	if not failed.is_empty():return
	var paid:int=g.town.data.silver
	await venue(Vow222.ROOMS[side])
	await station151(Vow222.SITES[1+side])
	if not ok(g.notice==Vow222.AFTER[side] and g.town.data.silver==paid and g.saga.paid==226,"remember the parcel after obtaining the grant"):return
	await venue("exit")
	await portable67()
	if not failed.is_empty():return
	var s=g.saga
	if not ok(s.used_paths.get(222)==side and s.promise(228)==1-side and s.witness.history.get(890)==[34,"city",side] and not s.witness.history.has(888) and s.witness.history.get(897)==[34,"dungeon",side],"the ransom is distinct from opening the stairs"):return
	print("SHADOW225 ",side," ",taps," taps ",reloads," DR34 ",local_steps," steps ",underground," attacks")
