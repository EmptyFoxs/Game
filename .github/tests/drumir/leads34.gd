extends "ribbon34.gd"

# 000–025 are the circle26 history. From the altar to the return to
# the castle: normal inputs, no scene switch, no changes to position,
# quest flags, enemy stats or the clock. In both chapters take a trail
# decision opposite to the main route. The original tests skip the clues.
var reports27:=0
var reports28:=0
var album27:=[]
var arc28:=[]
var payouts28:=0
var messages27:=0
var clashes27:=0

func take(label:String):
	if label.begins_with("memory-leads-"):await super.take(label)
func photo27(_label:String,_side:int):pass
func picture28(_label:String,_side:int):pass

func lead_view(label:String,side:int):
	if not failed.is_empty():return
	var code:="memory-leads-"+label+"-"+str(side)
	ok(code not in album27,"no duplicate image "+code)
	album27.append(code)
	await take(code)

func verify27(side:int,n:int):
	var cfg:=ConfigFile.new()
	if not ok(cfg.load(save)==OK,"save exists after "+str(n)):return
	var codec=g.profiles.transfer
	var copy=codec.decode(codec.encode(cfg))
	if not ok(copy!=null and copy.get_value("saga","traces",{}).get(n)==1-side and copy.get_value("saga","kirill34")[3].get(n)==side,"independent DR34 "+str(n)):return
	messages27+=1

func before_gong(side:int):
	await menu_action("guide_saga")
	await press("saga_trace")
	if not ok(g.saga.goal()[0]=="kill" and g.saga.goal()[1]==31 and not g.saga.ready(),"ambush before draw"):return
	var required:int=g.saga.trace_needed()
	await press("saga_go")
	var origin:Vector2=l.saga_world_point()
	var group:String=w.packs._quest_key(origin)
	var walking:=false
	var amount:=0
	var found:=0
	for i in 1650:
		if not failed.is_empty():return
		if g.saga.ready() and not w.danger() and g.state=="idle":break
		var d:=INF
		var axis:=Vector2.ZERO
		var active27:=0
		for enemy in g.foes:
			if enemy.dead or not enemy.has("pack") or enemy.pack.group!=group:continue
			active27+=1
			var to:Vector2=g.xz(enemy.node.position)-w.pos()
			if to.length()<d:
				axis=to
				d=to.length()
		found=maxi(active27,found)
		if amount>0 and d>=7.25 and d<INF:
			if not walking:
				finger(true)
				walking=true
			steer(bearing(w.pos()+axis),true)
		elif walking and (d<=6.2 or d==INF):
			finger(false)
			walking=false
		if d<8.45 and i%6==0 and g.state in ["idle","run"]:
			_attack(0,axis)
			amount+=1
			if amount==1:await lead_view("ambush",side)
		if d<4.8 and g.powder_cd<=0.:_attack(5,axis)
		if d<7. and g.ghost==null and g.cooldown[3]<=0 and g.history.size()>2 and i%12==0:_attack(3,axis)
		recover()
		advance()
		if i%45==0:await process_frame
	if walking:finger(false)
	if not ok(g.saga.ready() and g.saga.tracing and not w.danger() and amount>0 and required==g.saga.trace_count and found>=required,"real patrol before gong "+str([found,required,amount,origin,w.pos(),g.saga.trace_count])):return
	clashes27+=amount
	await menu_action("guide_saga")
	await lead_view("gong",side)
	await press("saga_care" if side else "saga_watch")
	if not ok(g.saga.decision==1-side and g.saga.paid==27 and not g.saga.ready(),"judges do not pay before the contest"):return
	await hit("begin")
	await restore27()
	if not ok(g.saga.decision==1-side and g.saga.field.playing(g.saga) and not g.saga.field.choice.has(27),"patrol retained without contest"):return

func contest27(side:int):
	await circle26(side)
	if not failed.is_empty():return
	await venue("exit")
	await venue("exit")
	await press("world_open")
	stick=InputEventScreenTouch.new()
	stick.index=3
	drag=InputEventScreenDrag.new()
	drag.index=3
	if not g.muted:await press("sound")
	await road(Vector2(-12,154),"fork")
	await road(Vector2(-42,289),"middle")
	await road(Vector2(-76,359),"coast")
	var c:Vector2=w.center(31)
	await road(c+Vector2(0,6),"south")
	if not failed.is_empty():return
	await before_gong(side)
	if not failed.is_empty():return
	await mark(27,0)
	await hit("cord" if side else "print")
	await hit("track" if side else "shields")
	await mark(27,side+1)
	await hit("stand")
	await trial27(side)
	if not failed.is_empty():return
	await restore27()
	await mark(27,0)
	if not failed.is_empty():return
	var silver:int=g.town.data.silver
	var p:Vector2=w.pos()
	await hit("seal")
	if not ok(g.saga.receipt and g.saga.traces.get(27)==1-side and g.saga.field.choice.get(27)==side and g.saga.paid==28 and g.town.data.silver==silver+g.saga.silver(27) and p==w.pos(),"single contested victory"):return
	await press("saga_next")
	await press("saga_close")
	await restore27()
	await road(c+l.DOOR,"court","door31")
	if not ok(l.region==31 and l.sites.landmark.title==g.saga.field.result(27)[0],"posted result"):return
	await venue("exit")
	await road(pick27(0).pos,"return",g.saga.field.id(27,0))
	if not ok(g.page=="" and g.saga.paid==28 and g.town.data.silver==silver+g.saga.silver(27) and g.notice==g.saga.field.result(27)[1],"no second payment at board"):return
	ends27.append(mesh27())
	verify27(side,27)
	await lead_view("board",side)
	await road(c+l.DOOR,"court","door31")
	reports27+=1

func wax28(side:int):
	if not failed.is_empty():return
	await menu_action("guide_saga")
	await press("saga_trace")
	await press("saga_close")
	await venue("castle")
	if not ok(l.sites.has(ITEM) and l.sites[ITEM].case_id==113 and not g.saga.ready() and not l.sites.has(R.FRAME),"histories separate"):return
	await venue(ITEM)
	await press("saga_sign_0")
	if not ok(not g.saga.ready() and g.saga.witness.notice!="","both marks needed"):return
	await press("saga_sign_wax" if side else "saga_sign_steam")
	await reload_local()
	if not ok(g.saga.witness.progress.get(113)==1+side and g.saga.tracing,"partial impression remembered"):return
	await venue(ITEM)
	await press("saga_sign_steam" if side else "saga_sign_wax")
	await lead_view("paper",side)
	await press("saga_sign_1")
	if not ok(not g.saga.ready() and g.saga.witness.notice!="","wrong crest rejected"):return
	await press("saga_sign_2")
	if not ok(g.saga.ready() and g.saga.witness.history.has(113) and not g.saga.receipt and g.saga.paid==28,"wax separate from verdict"):return
	await lead_view("ribbon",side)
	await press("saga_care" if side else "saga_watch")
	if not ok(g.saga.decision==1-side and not g.saga.ready(),"portrait unfinished"):return
	await press("saga_close")
	await venue("exit")
	await menu_action("guide_saga")
	await hit("begin")
	await reload28()
	if not ok(g.saga.decision==1-side and g.saga.field.playing(g.saga),"clue persists beside portrait"):return
	payouts28=g.town.data.silver
	await chosen28(side)

func settle28(side:int):
	if not failed.is_empty():return
	var gold:int=payouts28+g.saga.silver(28)
	if not ok(g.saga.receipt and g.saga.answers[28]==side and g.saga.field.choice.get(28)==side and g.saga.traces.get(28)==1-side and g.saga.paid==29 and g.town.data.silver==gold,"portrait paid once and distinct clue"):return
	await reload28()
	await menu_action("guide_saga")
	await press("saga_next")
	await press("saga_close")
	await reload28()
	if not ok(g.saga.current()==29 and l.sites.has(R.REMAINS) and g.saga.witness.history[113]==[31,"castle",1-side] and g.saga.traces.get(27)==1-side and g.saga.traces.get(28)==1-side,"signed record"):return
	verify27(side,28)
	await venue("castle")
	if not ok(l.sites.has(ITEM) and l.sites[ITEM].case_id==113 and l.sites[ITEM].result==1-side and not l.sites.has(R.FRAME) and not l.sites.has(R.PRESS),"only signed statement left"):return
	await revisit(ITEM)
	await venue("exit")
	await revisit(R.REMAINS)
	await lead_view("remains",side)
	arc28.append(g.saga.echo(29))
	if not ok(g.saga.paid==29 and g.town.data.silver==gold and g.notice==R.LORE[side] and not g.saga.ready(),"no duplicate on either return"):return
	reports28+=1

func go():
	OS.set_environment("ECHO_QA","1")
	root.disable_3d=true
	if DisplayServer.get_name()=="headless":root.size=Vector2i(844,390)
	scene=load("res://world.tscn")
	capture_dir=OS.get_environment("LEADS34_SHOTS")
	for side in 2:
		await contest27(side)
		await wax28(side)
		if failed.is_empty() and side==1:
			ok(reports27==2 and reports28==2 and ends27[0]!=ends27[1] and arc28[0]!=arc28[1] and messages27==4,"different outcomes, persistent stories")
			ok(album27.size()==12,"twelve frames")
			if not capture_dir.is_empty() and DisplayServer.get_name()!="headless":ok(snapshots==12,"all pictures")
		await retire()
		DirAccess.remove_absolute(ProjectSettings.globalize_path(save))
		if not failed.is_empty():break
	print("LEADS34 ",count," checks ",length_m," m ",taps," taps ",restored+indoor_loads," restores ",clashes27," attacks ",messages27," DR34 ",album27.size()," views ",snapshots," images ",failed.slice(0,4))
	quit(int(not failed.is_empty()))
