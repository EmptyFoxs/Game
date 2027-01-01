extends "dome238.gd"

const Evac238=preload("res://saga/evac238.gd")

func go():
	await start_eight(237,cross238)

func cross238(side:int):
	await pair237(side,1-side)
	if failed.is_empty():await pair238(side,1-side)

func wave238():
	var den:=Evac238.den(w)
	var group:String=w.packs._quest_key(den)
	if not ok(l.saga_site()=="exit" and not l.sites.has(Evac238.SITES[2]),"no support before the wave"):return
	await venue("exit")
	if not ok(w.active and w.region(w.pos())==34 and w.travel_target==null and l.saga_site()=="kill","walk out to the southern road"):return
	var roles:={}
	var moving:=false
	var strikes:=0
	var reloaded:=false
	for i in 2600:
		if not failed.is_empty() or Evac238.stage(g.saga,953)>=2:break
		var axis:Vector2=den-w.pos()
		var closest:=INF
		for f in g.foes:
			if f.dead or not f.has("pack") or f.pack.group!=group:continue
			if not ok(f.pack.role in ["shade","drake"] and f.pack.story,"wave patrol only"):return
			roles[f.pack.role]=true
			var gap:Vector2=g.xz(f.node.position)-w.pos()
			if gap.length()<closest:
				axis=gap
				closest=gap.length()
		if moving!=(axis.length()>4.3):
			moving=not moving
			finger(moving)
		if moving:steer(bearing(w.pos()+axis),false)
		if closest<7. and i%6==0 and g.state in ["idle","run"]:
			_attack(0,axis)
			strikes+=1
		recover()
		advance()
		if not reloaded and Evac238.stage(g.saga,953)==1:
			if moving:
				finger(false)
				moving=false
			var pair:Array=w.packs._ambushes[group].roles.duplicate()
			if not ok(pair.size()==2 and pair.count("")==1 and not g.saga.trace_count,"one actual casualty, no credit yet"):return
			var cfg:=ConfigFile.new()
			if not ok(cfg.load(save)==OK,"first kill was saved with loot"):return
			var codec=g.profiles.transfer
			var code:String=codec.encode(cfg)
			var restored=codec.decode(code)
			if not ok(code.begins_with("DR34.") and restored!=null,"decode wave"):return
			await retire()
			if not ok(restored.save(save)==OK,"restore wave"):return
			await launch()
			await press("continue")
			reloads+=1
			if not ok(w.active and Evac238.stage(g.saga,953)==1 and w.packs._ambushes[group].roles==pair and not g.saga.ready(),"same surviving member of the wave"):return
			reloaded=true
		if i%30==0:await process_frame
	if moving:finger(false)
	if not ok(reloaded and roles.size()==2 and strikes>0 and Evac238.stage(g.saga,953)==2 and not w.packs._ambushes.has(group) and not g.saga.ready(),"two real enemies "+str([roles,strikes,Evac238.stage(g.saga,953),g.hp,w.pos(),w.packs._ambushes,g.page,g.tracker.active()])):return
	for j in 130:advance()
	await transfer169()
	if not failed.is_empty():return
	var gate:Vector2=w.center(34)+l.DOOR
	if not ok(Evac238.stage(g.saga,953)==2 and l.saga_world_point()==gate and not w.packs._ambushes.has(group) and not g.saga.ready(),"no new patrol after transfer"):return
	await road(gate,"Wave","door34")
	if not ok(l.kind=="city" and l.region==34 and not g.saga.ready() and l.saga_site()==Evac238.SITES[2],"return to the pillar"):return
	print("WAVE238 ",roles," ",strikes," attacks")

func select238(key:String,side:int,job:int,base:int):
	await station151(key)
	if not failed.is_empty():return
	var p:Vector2=l.sites[key].pos
	steer180(p)
	await press("nearby")
	if not ok(Evac238.stage(g.saga,job)==base and not g.saga.ready(),"the middle does not select a side "+str([l._pos(),p,g.notice])):return
	steer180(p+Vector2.RIGHT*(.56 if side else -.56))
	await press("nearby")
	if not ok(Evac238.stage(g.saga,job)==base+1+side and not g.saga.ready(),"select by walking"):return
	await portable67()
	if not failed.is_empty():return
	if not ok(Evac238.stage(g.saga,job)==base+1+side and not g.saga.ready(),"the selection survives DR34"):return

func brace238(clue:int):
	var here:Vector2=l._pos()
	if g.page!="saga":await menu_action("guide_saga")
	for cmd in ["saga_trace","saga_close"]:await press(cmd)
	if not ok(g.saga.tracing and not g.saga.ready() and l._pos().distance_to(here)<.2,"take the wave without leaving the square"):return
	await wave238()
	var k:String=Evac238.SITES[2]
	if not failed.is_empty() or not space185([k]):return
	await select238(k,clue,953,2)
	if not failed.is_empty():return
	var a:Dictionary=l.sites[k]
	if clue:
		steer180(a.pos+Vector2.RIGHT*.55)
		for j in 100:frame_inside()
		await press("nearby")
		if not ok(not a.ready and not g.saga.ready(),"the hammer misses the ring from the side"):return
		steer180(a.pos)
		for j in 200:
			if a.ready:break
			frame_inside()
		if not ok(a.ready and a.tool.position.y<.74,"strike at the clamps"):return
	else:
		steer180(a.pos+Vector2.LEFT*.56)
		for j in 118:frame_inside()
		await press("nearby")
		if not ok(not a.count and not a.ready and not g.saga.ready(),"stones fell on the wrong side of the shield"):return
		for side in 2:
			steer180(a.pos+Vector2.RIGHT*(-.56 if side else .56))
			for j in 135:
				if a.count>side:break
				frame_inside()
			if not ok(a.count==side+1,"cover the patrol from both sides"):return
		if not ok(a.ready and not a.rock.visible,"both stones blocked"):return
	await view159("evac238-brace"+str(clue))
	await press("nearby")
	if not ok(g.page=="saga" and g.saga.ready() and g.saga.witness.history.get(953)==[34,"city",clue],"the wall is secure "+str([g.page,g.saga.trace_count,g.notice])):return
	await press("saga_care" if clue else "saga_watch")
	if not ok(g.saga.decision==1-clue and not g.saga.tracing,"reputation separate from the action"):return
	if not g.saga.ready():await press("saga_close")

func party238(side:int):
	var keys:=Evac238.SITES
	if not ok(l.saga_site()=="companion" and not l.sites.has(keys[0]),"no party before the battle"):return
	await venue("companion")
	if not ok(l.siege_briefing() and not g.siege.active,"confirm the defence in person"):return
	await defend238(side)
	if not failed.is_empty() or not space185(keys.slice(0,2)):return
	if not ok(l.saga_site()==keys[0] and Evac238.stage(g.saga)==1 and not g.saga.ready(),"the garrison held, the evacuation remains"):return
	await station151(keys[1])
	if not ok(not g.saga.ready() and Evac238.stage(g.saga)==1,"stairs alone do nothing"):return
	await select238(keys[0],side,952,1)
	if not failed.is_empty():return
	if side:
		var p:Vector2=l.sites[keys[0]].pos
		steer180(p+Vector2.LEFT*.52)
		for j in 78:frame_inside()
		await press("nearby")
		if not ok(Evac238.stage(g.saga)==3,"do not lift from the wrong end"):return
		steer180(p+Vector2(.46,.52))
		for j in 75:frame_inside()
		await press("nearby")
		if not ok(Evac238.stage(g.saga)==4 and not g.saga.ready(),"the stretcher is clear of the ground"):return
		await portable67()
		if not failed.is_empty():return
	var a:Dictionary=l.sites[keys[0]]
	var stairs:Dictionary=l.sites[keys[1]]
	if not ok(a.party.size()==2-side and l.saga_site()==keys[1] and not stairs.ready and a.pos.distance_to(stairs.pos)>3.,"the group has to walk"):return
	await station151(keys[1])
	if not failed.is_empty():return
	if not ok(not g.saga.ready() and not stairs.ready,"wait for the stragglers"):return
	steer180(stairs.pos)
	for j in 940:
		if stairs.ready:break
		frame_inside()
	if not ok(stairs.ready and not g.saga.ready(),"wait for the rear of the party "+str([a.pos,stairs.pos,l._pos(),a.party[0].position])):return
	for actor in a.party:
		var p:Vector2=a.pos+g.xz(actor.position)
		if not ok(p.distance_to(stairs.pos)<1.95 and l.valid(p,.19) and l.clear_path(p,stairs.pos,.14),"living party at the stairs"):return
	await view159("evac238-party"+str(side))
	await press("nearby")
	if not ok(g.page=="saga" and g.saga.ready() and g.saga.witness.history.get(952)==[34,"city",side],"one group through the passage"):return

func pair238(side:int,clue:int):
	if not ok(l.active and l.kind=="city" and l.region==34 and Evac238.live(g.saga),"begin the defence"):return
	for trace in [bool(side),not bool(side)]:
		if trace:await brace238(clue)
		else:await party238(side)
		if not failed.is_empty():return
	if not ok(g.saga.ready() and not g.saga.tracing and g.saga.encounter()[0]=="read","the rescued party determines the promise"):return
	var due:int=g.town.data.silver+g.saga.silver(238)
	var here:Vector2=l._pos()
	await press("saga_pick0")
	if not ok(g.saga.receipt and g.saga.paid==239 and g.town.data.silver==due and l._pos().distance_to(here)<.2,"one chapter payment in place"):return
	for cmd in ["saga_next","saga_close"]:await press(cmd)
	await portable67()
	if not failed.is_empty():return
	var s=g.saga
	if not ok(s.current()==239 and s.answers[238]==side and s.traces.get(238)==1-clue and Evac238.result(s,952)==side and Evac238.result(s,953)==clue,"promise, wave and testimony survive separately"):return
	if not ok(s.echo(239).contains(Evac238.AFTER[side]) and s.echo(239).contains(Evac238.SIGNS[clue]),"remember both outcomes"):return
	if not space185(Evac238.SITES.slice(1)):return
	await station151(Evac238.SITES[2])
	if not ok(g.notice==Evac238.SIGNS[clue] and g.town.data.silver==due,"old patrol and pillar "+g.notice):return
	await station151(Evac238.SITES[1])
	if not ok(g.notice==Evac238.AFTER[side] and l.sites[Evac238.SITES[1]].party.size()==2-side and not l.sites.has(Evac238.SITES[0]) and not g.siege.active and s.paid==239 and not s.ready() and g.town.data.silver==due and w.travel_target==null,"one party remains, no new battle "+g.notice):return
	await view159("evac238-return"+str(side))
	print("EVAC238 ",side,"/",clue," ",taps," taps ",reloads," DR34 ",local_steps," steps")
