extends "world34.gd"

var walked:=0.
var reloads:=0
var photos:=0
var hands:={}

func picture34(label:String):
	photos+=1
	await capture(label)

func tap34(key:String):
	if not failures.is_empty():return
	await process_frame
	await process_frame
	var zones:Dictionary=g.hud.zones
	if not zones.has(key):
		verify(false,"missing "+key+" "+g.page+" "+str(zones.keys()))
		return
	var here:Rect2=zones[key]
	if g.page=="talk" and not g.town.hand34.is_empty():
		for other in zones:
			if other!=key:verify(not here.intersects(zones[other]),"overlap "+key+" "+other)
	await press(key)

func visit34(key:String):
	if not failures.is_empty():return
	if g.page=="talk":await tap34("resume")
	await tap34("journal")
	await tap34("go_"+key)
	for i in 1170:
		if g.page!="":break
		var prior:=Vector2(g.hero.position.x,g.hero.position.z)
		g.step(DT)
		var now:=Vector2(g.hero.position.x,g.hero.position.z)
		verify(prior.distance_to(now)<.23,"walk in city")
		walked+=prior.distance_to(now)
	g.update_camera(1.)
	verify(g.page=="talk" and g.town.speaker==key and g.town.nearest()==key,"reach "+key+" "+g.page)

func reload34():
	if not failures.is_empty():return
	var cfg:=ConfigFile.new()
	verify(cfg.load(path)==OK,"city save")
	var copy=Transfer.new().decode(Transfer.new().encode(cfg))
	verify(copy!=null,"valid transport")
	if copy==null:return
	var before:Vector2=g.xz(g.hero.position)
	var data:Dictionary=g.town.data.duplicate()
	await finish()
	DirAccess.remove_absolute(ProjectSettings.globalize_path(path))
	path+="r"
	verify(copy.save(path)==OK,"save import")
	await start()
	await tap34("continue")
	verify(g.in_city and g.xz(g.hero.position).distance_to(before)<.02,"resume in place")
	for k in ["courier","die34","braid34","witness34","silver","souls","oath"]:
		verify(g.town.data[k]==data[k],"read "+k)
	reloads+=1

func reeds34(job:int):
	path="user://herbs_%d.cfg"%Time.get_ticks_usec()
	await start()
	for key in ["class"+str(job),"next","next","enter"]:await tap34(key)
	await visit34("merchant")
	await tap34("buy_seal")
	var die:int=g.town.data.die34-1
	hands[die]=true
	if job==1:
		await visit34("priest")
		await tap34("buy_trace")
		verify(g.town.data.witness34==1 and g.town.data.courier==1,"before heat")
		await picture34("wax")
		await reload34()
	await visit34("smith")
	await tap34("buy_mend")
	await tap34("buy_press%d"%((die+2)%3))
	verify(g.town.data.courier==1 and g.town.data.silver==12,"cold fit is free")
	await picture34("mould%d"%job)
	await tap34("buy_press%d"%die)
	verify(g.town.data.courier==2,"joined")
	await reload34()
	await visit34("priest")
	await tap34("buy_bless")
	await picture34("cleft%d"%job)
	await tap34("buy_seam" if job==1 else "buy_knot")
	await visit34("merchant")
	await tap34("buy_deliver")
	await tap34("buy_salt")
	await tap34("buy_linen")
	verify(g.town.data.courier==3 and g.town.data.silver==12 and g.town.data.xp==0,"only herbs")
	await picture34("parcel%d"%job)
	await tap34("buy_hyssop")
	verify(g.town.data.courier==4 and g.town.data.silver==30 and g.town.data.xp==50,"exact reward")
	await reload34()
	verify(g.town.root.has_node("Gathered34") and g.town.data.braid34==1+int(job==1),"display")
	await picture34("herbs%d"%job)
	await visit34("merchant")
	await process_frame
	await process_frame
	verify(not g.hud.zones.has("buy_deliver") and g.town.data.silver==30,"no duplicate")
	await tap34("resume")
	if job==0 and failures.is_empty():await roots34()
	await finish()
	DirAccess.remove_absolute(ProjectSettings.globalize_path(path))

func roots34():
	await enter_trail(0)
	await press("meet")
	tick(390)
	await press("accept")
	fight(0)
	if g.page=="perks":await press("gift0")
	fight(1)
	verify(g.stage==2 and g.town.data.souls==1,"first stone")
	if g.stage!=2:return
	await press("pause")
	await press("home")
	await visit34("gravekeeper")
	await tap34("buy_oath")
	await picture34("offer")
	await tap34("buy_keep")
	verify(not g.town.data.oath and g.town.data.souls==1,"refused")
	await reload34()
	await visit34("gravekeeper")
	await tap34("buy_oath")
	var xp:int=g.town.data.xp
	await tap34("buy_plant")
	verify(g.town.data.oath==1 and g.town.data.souls==0 and g.town.data.xp==xp+35,"single sacrifice")
	await reload34()
	verify(g.town.root.has_node("Yew34") and g.town.root.has_node("Gathered34"),"both marks persist")
	await picture34("roots")
	await enter_trail(2)
	# Stay in range until the first hostile blow, then counter with
	# ordinary touch input. Do not inject damage or set a health value.
	var hurt:=false
	var siphon:=false
	for i in 700:
		if g.hp<=0. or g.page!="" or g.stage!=2:break
		if i%4==0:
			g.update_camera(DT*4.)
			var victim=g.nearest(100.)
			if victim==null:break
			var delta:Vector2=g.xz(victim.node.position)-w.pos()
			drive(g.direction_to(w.pos(),w.pos()+delta) if delta.length()>1.3 else Vector2.ZERO)
			if hurt and delta.length()<1.98:skill(0,delta.normalized())
		var old_hp:float=g.hp
		g.step(DT)
		if g.hp<g.max_hp:hurt=true
		for marker in g.floating:
			if marker.text.begins_with("+") and marker.color==Color("8beabe") and g.hp>old_hp:
				siphon=true
				print("HERBS34 drain ",old_hp," -> ",g.hp," ",marker.text)
		if siphon:break
	drive(Vector2.ZERO)
	verify(hurt and siphon,"healing on contact")
	# The first blow can already defeat an opponent. Reload the actual
	# checkpoint with the oath and fight the full encounter from its start.
	await finish()
	await start()
	await tap34("continue")
	verify(g.town.data.oath==1 and g.stage==2 and g.alive_count()==4,"guarded restart")
	fight(2)
	verify(g.stage==3 and g.town.data.wins==7,"hill cleared")
	verify(g.town.data.souls==1,"second stone")
	if g.stage==3:
		await press("pause")
		await press("home")
		await visit34("gravekeeper")
		await process_frame
		await process_frame
		verify(not g.hud.zones.has("buy_oath"),"oath cannot consume next stone")

func run():
	root.disable_3d=true
	root.size=Vector2i(844,390)
	for job in 3:
		await reeds34(job)
		if not failures.is_empty():break
	verify(hands.size()==3 and reloads==9 and photos==15,"complete routes")
	print("HERBS34 ",checks," checks ",snappedf(walked,.1)," m ",reloads," reloads ",photos," frames ",failures.size()," errors")
	quit(int(not failures.is_empty()))
