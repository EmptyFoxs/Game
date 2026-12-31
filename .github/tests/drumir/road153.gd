extends "ring152.gd"

# Neither the guard nor the meeting commits the player to a solution.
func at_keep153(side:int)->bool:
	var s=g.saga
	return l.active and l.kind=="city" and l.region==2 and not g.siege.active and s.active and s.current()==153 and s.paid==153 and s.answers.size()==153 and not s.receipt and s.decision==-1 and s.witness.history.get(608)==[2,"city",side] and s.echo(153).contains(Ring152.AFTER[side])

func transfer153(side:int):
	if not failed.is_empty():return
	var point:Vector2=l._pos()
	var money:int=g.town.data.silver
	var stage:int=g.saga.witness.progress.get(612,0)
	var target:String=l.saga_site()
	var evidence:bool=g.saga.accounts.evidence.has(153)
	await press("pause")
	await press("title")
	var src:=ConfigFile.new()
	if not ok(src.load(save)==OK,"save on the way to Bagira"):return
	var codec=g.profiles.transfer
	var text:String=codec.encode(src)
	var copy=codec.decode(text)
	if not ok(text.begins_with("DR34.") and copy!=null,"transfer from the square"):return
	await retire()
	if not ok(copy.save(save)==OK,"write transferred profile"):return
	await launch()
	await press("continue")
	reloads+=1
	if not ok(at_keep153(side) and l._pos().distance_to(point)<.51 and g.town.data.silver==money,"same quarter and payment after DR34"):return
	ok(g.saga.accounts.evidence.has(153)==evidence and l.visitor=="Багира" and not g.saga.ready() and l.saga_site()==target and g.saga.witness.progress.get(612,0)==stage,"testimony, Bagira and active destination restored")

func journey153(side:int):
	if not failed.is_empty():return
	if not ok(at_keep153(side) and l.visitor=="Багира" and l.saga_site()=="companion" and not g.saga.ready(),"Bagira waits in the same quarter after the return"):return
	var steps:=local_steps
	var money:int=g.town.data.silver
	var witness:String=g.saga.accounts.witness(153)
	if side:
		await venue(witness)
		if not ok(l.near(witness) and g.saga.accounts.evidence.has(153) and not g.saga.ready(),"the guard can speak before the meeting"):return
		await press("life_back")
	await transfer153(side)
	if not failed.is_empty():return
	await venue("companion")
	if not ok(local_steps>steps and at_keep153(side) and l.guide=="companion" and l.near("companion") and l.sites.companion.node.is_visible_in_tree() and not g.saga.ready(),"reach the speaker on foot without credit"):return
	var point:Vector2=l._pos()
	await press("talk34_read" if side else "talk34_private")
	for j in 3:await process_frame
	if not ok(g.saga.accounts.told.get(153)==side and g.saga.speaker()=="Багира","testimony or private meeting"):return
	if not ok(g.page=="saga" and not g.saga.ready() and g.saga.witness.progress.get(612)==1 and l.sites.has_all(g.saga.witness.Paw.SITES),"meeting opens the field work"):return
	await press("saga_trace")
	for j in 3:await process_frame
	if not ok(g.saga.tracing and not g.saga.ready() and l.saga_site()=="dungeon" and not l.sites.has("paw153_beast"),"walk to the moat independently"):return
	await press("saga_trace")
	for j in 3:await process_frame
	if not ok(at_keep153(side) and l.sites.has_all(g.saga.witness.Paw.SITES) and g.town.data.silver==money and l._pos().distance_to(point)<.15,"same quarter and no payout"):return
	await press("saga_close")
	print("ROAD153 flank ",side," speaker ",l.visitor," testimony ",g.saga.accounts.told[153]," steps ",local_steps-steps)

func go():
	root.disable_3d=true
	if DisplayServer.get_name()=="headless":root.size=Vector2i(844,390)
	scene=load("res://world.tscn")
	for side in 2:
		await opening150(side)
		await crypt150(side)
		await journey151(side)
		await relief151(side)
		await journey152(1-side)
		await formation152(1-side)
		await journey153(side)
		await retire()
		DirAccess.remove_absolute(ProjectSettings.globalize_path(save))
		if not failed.is_empty():break
	print("ROAD153 ",count," checks ",length_m," m ",local_steps," local steps ",reloads," DR34 ",taps," taps ",failed.slice(0,3))
	quit(int(not failed.is_empty()))
