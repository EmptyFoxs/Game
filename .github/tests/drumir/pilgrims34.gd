extends "doc34.gd"
# One hero through 049–057. 053 and 055 have independent decisions,
# so the two paths deliberately alternate choices within the same save.
var warrants:=0

func shot53(_label:String,_side:int):pass

func stamp49(index:int):
	if not failed.is_empty():return
	var before:=[g.saga.answers.duplicate(),g.saga.traces.duplicate(),g.saga.field.choice.duplicate(),g.saga.witness.history.duplicate(true),g.saga.deeds.duplicate(),g.town.data.silver]
	var k:String=l.kind
	var p:Vector2=l._pos() if l.active else w.pos()
	var here:int=l.region if l.active else -1
	if not ok(g.saga.current()==index and g.saga.paid==index and g.page=="" and not g.saga.receipt,"between chapters "+str(index)):return
	await press("pause")
	await press("title")
	await retire()
	await launch()
	await press("continue")
	if not failed.is_empty():return
	if not ok(g.saga.current()==index and g.saga.paid==index and g.saga.active and g.muted and g.page=="","manual resume "+str(index)):return
	if not ok((l.active and l.kind==k and l.region==here if here>=0 else w.active) and p.distance_to(l._pos() if l.active else w.pos())<.51,"same spot "+str(index)):return
	if not ok(before==[g.saga.answers,g.saga.traces,g.saga.field.choice,g.saga.witness.history,g.saga.deeds,g.town.data.silver],"manual save preserves independent outcomes"):return
	warrants+=1
	print("PILGRIMS34 continue ",index," ",p," paid ",g.saga.paid," silver ",g.town.data.silver)

func start54(side:int):
	await depart52(side)
	if not failed.is_empty():return
	await road52(side)
	await stamp49(53)
	if not failed.is_empty():return
	await road53(1-side)
	await stamp49(54)
	if not failed.is_empty():return
	if not ok(g.saga.traces.get(53)==side and g.saga.answers[50]==side and g.saga.witness.history.get(208)==[17,"forge",side],"carry the press to Lena"):return
	await menu_action("guide_saga")
	await hit("begin")

func route56(side:int):
	await super.route56(side)
	await stamp49(57)
	if not failed.is_empty():return
	ok(g.saga.witness.history.get(208)==[17,"forge",1-side] and g.saga.field.doc.rolled(g.saga)==(side==0) and g.saga.traces.get(52)==side,"real Durin history in Fear Valley")

func go():
	OS.set_environment("ECHO_QA","1")
	OS.set_environment("ASSAY34_LONG","1")
	OS.set_environment("DURIN34_LONG","1")
	OS.set_environment("MAKARIA34_LONG","0")
	long55=true
	bridge56=true
	linked57=true
	bare57=false
	root.disable_3d=true
	if DisplayServer.get_name()=="headless":root.size=Vector2i(844,390)
	scene=load("res://world.tscn")
	for side in 2:
		await route57(side)
		await stamp49(58)
		if failed.is_empty():
			for index in range(49,58):
				ok(g.saga.traces.has(index),"all nine second leads "+str(index))
			ok(g.saga.witness.history.get(208)==[17,"forge",1-side] and g.saga.field.choice.get(57)==side and g.saga.witness.history.get(229)==[17,"forge",1-side],"smithing and golem")
		await retire()
		DirAccess.remove_absolute(ProjectSettings.globalize_path(save))
		if not failed.is_empty():break
	if failed.is_empty():
		ok(warrants==8 and rigs57.size()==2 and rigs57[0]!=rigs57[1] and lines58[0]!=lines58[1],"two different endings after four manual saves each")
	print("PILGRIMS34 ",count," checks ",warrants," manual ",length_m," m ",taps," taps ",failed.slice(0,4))
	quit(int(not failed.is_empty()))
