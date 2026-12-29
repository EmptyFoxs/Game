extends "chapter434.gd"

var regions5:=[]
var m5:=0.
var arrived:=0

func photo(_label:String):
	await process_frame

func heading(destination:Vector2)->Vector2:
	var w=game.wild
	var g=game
	var p:Vector2=w.pos()
	var delta:=destination-p
	var nav:=AStarGrid2D.new()
	var start:=Vector2i(29,29)
	nav.region=Rect2i(0,0,59,59)
	nav.offset=p-Vector2(start)
	nav.diagonal_mode=AStarGrid2D.DIAGONAL_MODE_ONLY_IF_NO_OBSTACLES
	nav.default_estimate_heuristic=AStarGrid2D.HEURISTIC_OCTILE
	nav.default_compute_heuristic=AStarGrid2D.HEURISTIC_OCTILE
	nav.update()
	for b in w.blockers(p,29.):
		var at:=Vector2(b.x,b.y)
		var center:=Vector2i((at-nav.offset).round())
		var extent:=ceili(b.z+.91)
		for x in range(maxi(center.x-extent,0),mini(center.x+extent+1,59)):
			for y in range(maxi(center.y-extent,0),mini(center.y+extent+1,59)):
				var cell:=Vector2i(x,y)
				if at.distance_to(nav.get_point_position(cell))<b.z+.91:nav.set_point_solid(cell,true)
	for f in g.foes:
		if f.dead:continue
		var at:Vector2=g.xz(f.node.position)
		var center:=Vector2i((at-nav.offset).round())
		for x in range(maxi(center.x-10,0),mini(center.x+11,59)):
			for y in range(maxi(center.y-10,0),mini(center.y+11,59)):
				var cell:=Vector2i(x,y)
				var d:=at.distance_to(nav.get_point_position(cell))
				if d<10.:nav.set_point_weight_scale(cell,1.+maxf(0.,10.-d)*1.1)
	nav.set_point_solid(start,false)
	var goal:=Vector2i(delta.limit_length(20.).round())+start
	var route:=nav.get_point_path(start,goal,true)
	if route.size()<2:return destination
	var aim:Vector2=route[1]
	for i in range(2,mini(route.size(),6)):
		if not w.clear(p,route[i],.67):break
		aim=route[i]
	return aim


func hike(target:Vector2):
	var w=game.wild
	if not require(w.active and game.page=="","hike begins"):return
	await process_frame
	await process_frame
	var aim:=target
	var last:Vector2=w.pos()
	var down:=InputEventScreenTouch.new()
	var drag:=InputEventScreenDrag.new()
	down.index=3
	down.position=Vector2(159,game.hud.size.y-157)
	down.pressed=true
	drag.index=3
	game.hud._input(down)
	if not require(game.hud.stick_id==3,"joystick"):return
	for k in 5000:
		if w.pos().distance_to(target)<1.8:break
		if k%18==0 or w.pos().distance_to(aim)<.55:aim=heading(target)
		var p:Vector2=w.pos()
		var v3:Vector3=game.hero.position+Vector3(aim.x-p.x,0,aim.y-p.y)
		var dir:Vector2=game.camera.unproject_position(v3)-game.camera.unproject_position(game.hero.position)
		drag.position=down.position+dir.normalized()*(56. if p.distance_to(target)<2.7 else 90.)
		game.hud._input(drag)
		if game.hp<game.max_hp*.61 and game.potions>0 and game.cooldown[4]<=0:
			for hit in [true,false]:
				var e:=InputEventScreenTouch.new()
				e.index=4
				e.pressed=hit
				e.position=game.hud.action_center(4)
				game.hud._input(e)
		game.step(DT)
		game.update_camera(DT)
		var d:float=w.pos().distance_to(p)
		if not require(d<.45 and game.page=="" and w.active and not w.sail() and not game.stable.is_mounted() and game.hp>0,"walking to the mines"):return
		walked+=d
		m5+=d
		var region:int=w.region(w.pos())
		if not region in regions5:regions5.append(region)
		if k%45==0:await process_frame
		if k%180==179:
			if not require(last.distance_to(w.pos())>1.,"blocked "+str(w.pos())):return
			last=w.pos()
	down.pressed=false
	game.hud._input(down)
	advance(8)
	require(w.pos().distance_to(target)<2.36,"arrived "+str(target))
	print("CHAPTER534 walked ",w.pos()," hp=",game.hp," distance=",m5," areas=",regions5)

func hill():
	await hike(Vector2(1.,77.))
	if failed:return
	await hike(t.road.point())
	if failed:return
	if not require(game.wild.region(game.wild.pos())==1 and t.road.near() and t.road.marker()=="witness4","priest of the hill"):return
	await tap("world_use")
	if not require(game.page=="trail_map","open at priest"):return
	await tap("trail_begin")
	await tap("track16_open")
	await tap("track16_go")
	advance(1200)
	if not require(t.road.near() and game.page=="trail_map","arrived at baskets"):return
	arrived+=1

var resolved5:=[]
func photo5(label:String):
	await super.photo(label)

func scene5(n:int):
	if failed:return
	for i in 2:await process_frame
	var r=t.mines.room
	if not require(t.mines.close_up(t) and r.stage==n and t.mines.present(t) and game.wild.region(game.wild.pos())==1,"mine stage "+str(n)+" here "+str(game.wild.pos())+" at "+str(t.road.point())):return
	for cmd in game.hud.zones:
		if not cmd.begins_with("mines34_"):continue
		var b:Rect2=game.hud.zones[cmd]
		require(b.size.y>=50. and Rect2(Vector2.ZERO,game.hud.size).encloses(b),"screen "+cmd)
		for key in game.hud.zones:
			if key!=cmd:require(not b.intersects(game.hud.zones[key]),cmd+" overlaps "+key)

func press5(key:String,n:int):
	if failed:return
	var actor:int=game.hero.get_instance_id()
	await tap("mines34_"+key)
	advance(1300)
	await scene5(n)
	require(actor==game.hero.get_instance_id(),"scene continuity")

func hand5(path:Array,cancel:=false):
	if failed:return
	var hud=game.hud
	var press:=InputEventScreenTouch.new()
	press.index=3
	press.pressed=true
	press.position=path[0]
	hud._input(press)
	if not require(t.mines.pointer==3,"grip "+str(press.position)):return
	var drag:=InputEventScreenDrag.new()
	drag.index=3
	for i in range(1,path.size()):
		for k in range(1,13):
			drag.position=path[i-1].lerp(path[i],float(k)/12.)
			if not require(Rect2(Vector2.ZERO,Vector2(hud.size.x-t.rescue.width34(hud.size)-24,hud.size.y-104)).has_point(drag.position),"hand inside playfield"):return
			hud._input(drag)
	press.canceled=cancel
	press.pressed=false
	press.position=path[-1]
	hud._input(press)
	require(t.mines.pointer==-20,"gesture ended")
	strokes+=1
	await process_frame

func collect5(index:int):
	var p:Vector2=game.wild.pos()
	var silver:int=game.town.data.silver
	var value:int=t.silver_reward()
	await tap("mines34_finish")
	if not require(t.index==index and t.reward and game.page=="trail_reward","pending"):return
	await tap("trail_claim")
	game.command("trail_claim")
	if not require(t.index==index+1 and t.mines.remember(t,index) and game.page=="" and game.town.data.silver==silver+value and game.wild.pos().distance_to(p)<.2,"single payout"):return
	await restart4()
	var c=game.wild.objs["passage"+str(index)]
	if not require(t.mines.remember(t,index) and c.has("mine_trace34") and c.mine_trace34.visible,"on return"):return
	if not require(t.journal.introduction(t)[0]==t.Story.JOURNEYS[index].answers[t.choice(index)][2],"journal"):return
	await tap("track16_open")
	await tap("track16_go")
	advance(1300)
	require(game.page=="trail_map" and t.road.near() and t.road.marker()=="witness"+str(index+1),"next witness")

func walk5():
	var choice:=int(branch==3)
	if not require(t.mines.offered(t) and t.index==4,"chapter 5 offered"):return
	await tap("trail_mines34")
	advance(1400)
	var r=t.mines.room
	if not require(r!=null,"route active"):return
	if choice:
		await scene5(r.TRAIL)
		if failed:return
		require(t.road.marker()=="witness6" and game.wild.objs[t.road.marker()].prop34.has_node("Chalk"),"detour")
		await photo5("chalk")
		await press5("follow",r.SEARCH)
	else:await scene5(r.SEARCH)
	if failed:return
	await press5("tilt1",r.SEARCH)
	require(r.site(t).get_node("Basket1").rotation.x<-.9,"actual tilt")
	await press5("lift",r.SEARCH)
	require(not t.evidence(4) and not r.note.is_empty(),"coal basket")
	var target:=0 if choice else 2
	await press5("tilt"+str(target),r.SEARCH)
	if not choice:
		await photo5("palm")
		await reboot()
		r=t.mines.room
		await scene5(r.SEARCH)
		require(r.data.inspect==target and r.site(t).get_node("Basket"+str(target)).rotation.x<-.9,"saved tilt")
		await tap("trail_back")
		game.command("mines34_lift")
		require(t.evidence(4)==0,"closed and no clue")
		await tap("world_use")
	await press5("lift",r.ASK)
	if failed:return
	require(t.evidence(4)==1 and t.choice(4)<0,"priest")
	if choice:
		await press5("feint",r.ASK)
		await press5("light",r.FIREFLY)
		var p:=[]
		for i in 4:p.append(r.point(t,r._perch(i)))
		await hand5([p[0],p[1]],true)
		require(r.data.perch==0,"cancel light")
		await hand5([p[0],p[1]])
		require(r.data.perch==1,"first handle")
		await photo5("firefly")
		await reboot()
		r=t.mines.room
		await scene5(r.FIREFLY)
		require(r.data.perch==1 and t.evidence(4)==2,"feint and perch saved")
		await hand5([p[1],p[2],p[3]])
		await scene5(r.END)
		if failed:return
		require(r.site(t).has_node("Sleeve") and r.site(t).has_node("Younger"),"child stepped out")
		await photo5("sleeve")
	else:
		await press5("light",r.FIREFLY)
		await press5("back",r.ASK)
		await press5("step",r.KNOCK)
		await press5("sole",r.KNOCK)
		require(r.data.knocks==0 and r.note!="","mistake")
		await press5("toe",r.KNOCK)
		await reboot()
		r=t.mines.room
		await scene5(r.KNOCK)
		require(r.data.knocks==1,"first tap saved")
		await press5("toe",r.KNOCK)
		await press5("sole",r.END)
		if failed:return
		require(r.site(t).has_node("Heel"),"reply from the basket")
		await photo5("heel")
	if failed:return
	require(t.choice(4)==choice,"decision")
	await collect5(4)
	if failed:return
	var trace=game.wild.objs["passage4"].mine_trace34
	require(trace.has_node("Mel") and trace.has_node("Sleeve" if choice else "Heel"),"return")
	resolved5.append(t.choice(4))

func start():
	root.disable_3d=true
	for i in [0,3]:
		branch=i
		job=floori(branch*.5)
		mask=0 if job==0 else 3
		answer=int(branch>=2)
		profile="user://qa_chapter534_"+str(branch)+".cfg"
		DirAccess.remove_absolute(ProjectSettings.globalize_path(profile))
		if DisplayServer.get_name()=="headless":root.size=Vector2i(844,390) if branch%2 else Vector2i(1280,720)
		await boot(true)
		await prologue()
		if not failed:await outside()
		previous=walked
		if not failed:await walk2()
		if not failed:await walk3()
		if not failed:await walk4()
		if not failed:await hill()
		if not failed:await walk5()
		game.trail.speech.stop()
		game.queue_free()
		await process_frame
		await process_frame
		if failed:break
	print("CHAPTER534 ","FAIL" if failed else "PASS"," exports=",exports," touches=",buttons," walked=",snappedf(walked,.1)," road=",m5," arrived=",arrived," outcomes=",resolved5)
	quit(int(failed or arrived!=2 or resolved5!=[0,1]))
