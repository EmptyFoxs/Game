extends "quick234.gd"

# Decode the automatic loot save without touching Pause, returning to title
# or requesting an extra save. Use only single strikes to split the patrol.
func sting234():
	var den:=Lash234.den(w)
	var group:String=w.packs._quest_key(den)
	if not ok(l.saga_site()=="exit" and not l.sites.has(Lash234.SITES[0]),"no lash before the two creatures"):return
	await venue("exit")
	if not ok(w.active and w.region(w.pos())==34 and w.travel_target==null,"walk through the east gate"):return
	var members:={}
	var moving:=false
	var strikes:=0
	var resumed:=false
	for i in 2600:
		if not failed.is_empty() or Lash234.stage(g.saga)>=2:break
		var axis:Vector2=den-w.pos()
		var closest:=INF
		for f in g.foes:
			if f.dead or not f.has("pack") or f.pack.group!=group:continue
			if not ok(f.pack.role=="sting" and f.pack.story,"named patrol only"):return
			members[f.pack.member]=true
			var gap:Vector2=g.xz(f.node.position)-w.pos()
			if gap.length()<closest:
				axis=gap
				closest=gap.length()
		if moving!=(axis.length()>4.8):
			moving=not moving
			finger(moving)
		if moving:steer(bearing(w.pos()+axis),false)
		if closest<7. and i%6==0 and g.state in ["idle","run"]:
			_attack(0,axis)
			strikes+=1
		recover()
		advance()
		if not resumed and Lash234.stage(g.saga)==1:
			if moving:
				finger(false)
				moving=false
			var current:Array=w.packs._ambushes[group].roles.duplicate()
			if not ok(current.count("sting")==1,"one left"):return
			var cfg:=ConfigFile.new()
			if not ok(cfg.load(save)==OK,"saved after first kill"):return
			var codec=g.profiles.transfer
			var code:String=codec.encode(cfg)
			var restored=codec.decode(code)
			if not ok(code.begins_with("DR34.") and restored!=null,"decode first kill"):return
			await retire()
			if not ok(restored.save(save)==OK,"restore first kill"):return
			await launch()
			await press("continue")
			reloads+=1
			if not ok(w.active and Lash234.stage(g.saga)==1 and w.packs._ambushes[group].roles==current and not g.saga.ready(),"same last sting "+str([w.active,Lash234.stage(g.saga),current,w.packs._ambushes])):return
			resumed=true
			print("HALF234 ",current," ",w.pos())
		if i%30==0:await process_frame
	if moving:finger(false)
	if not ok(resumed and members.size()==2 and strikes>0 and Lash234.stage(g.saga)==2 and not w.packs._ambushes.has(group) and not g.saga.ready(),"two stings defeated by touch "+str([members,strikes,Lash234.stage(g.saga),g.hp,w.pos(),w.packs._ambushes,g.page,g.tracker.active()])):return
	for j in 130:advance()
	await transfer169()
	if not failed.is_empty():return
	var gate:Vector2=w.center(34)+l.DOOR
	if not ok(Lash234.stage(g.saga)==2 and l.saga_world_point()==gate and not w.packs._ambushes.has(group) and not g.saga.ready(),"return to the wall without more creatures"):return
	await road(gate,"Lash","door34")
	if not ok(l.kind=="city" and l.region==34 and not g.saga.ready() and l.saga_site()==Lash234.SITES[0],"reach the support by hand"):return
	print("STING234 ",members," ",strikes," attacks")
