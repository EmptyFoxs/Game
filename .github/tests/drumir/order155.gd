extends "snare155.gd"

# Silence first, then move the handle. On the other route, change plans
# at the horn and deliberately use the south handle before the north one.
var observed:={}
var widest:float=0.

func take(label:String):
	await super.take(label)
	if not failed.is_empty():return
	var n:=Trap.stage(g.saga)
	var hint:=Trap.hint(g.saga)
	if n and not g.saga.ready():observed[n]=hint
	for note in [hint,Trap.AFTER[0],Trap.AFTER[1]]:
		var width:float=g.hud.BODY.get_string_size(note,HORIZONTAL_ALIGNMENT_LEFT,-1,14).x
		widest=maxf(widest,width)
		if not ok(width>0. and width<=514.,"unclipped field hint "+note):return

func visit155(j:int,label:String):
	if label.ends_with("-winch"):
		await press("watch_sneak")
		await super.visit155(0,"silence-first")
		if not ok(Trap.stage(g.saga)==1,"muffle before lifting"):return
		await press("watch_sneak")
	elif label.ends_with("-call"):
		await super.visit155(1,"raise-first")
		await super.visit155(0,"change-mind")
		if not ok(Trap.stage(g.saga)==6,"alarm after raising gate"):return
		await press("watch_sneak")
		await super.visit155(0,"muffle-again")
		if not ok(Trap.stage(g.saga)==3,"switch back to quiet with gate raised"):return
		await press("watch_sneak")
		await super.visit155(0,"signal-again")
		if not ok(Trap.stage(g.saga)==6,"keep prior lift when changing strategy"):return
		return
	await super.visit155(j,label)
	if label.ends_with("-return"):print("ORDER155 ",observed.keys()," max px ",widest)
