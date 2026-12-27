extends "campaignparty.gd"
## Physical touches for recruiting and accepting. Inject simultaneous
## threats, then let the same two people return to their pending dialogue.
const Aid=preload("res://company23/aid28.gd")
const V=preload("res://company23/voices.gd")

class Trace extends RefCounted:
	var view:=Vector3.BACK
	var up:=Vector3.UP
	var strokes:=0
	func _ray(a:Vector3,b:Vector3,w:float,end:float,_color:Color,power:float):
		assert(a.is_finite() and b.is_finite() and w>0. and end>=0. and power>=-.0001 and power<=1.)
		strokes+=1
	func _shard(p:Vector3,d:Vector3,r:float,width:float,tint:Color,power:float):
		_ray(p,p+d*r,width,0.,tint,power)

func try_pair(pair:Array,size:Vector2i,room:int):
	root.size=size
	g=load("res://world.tscn").instantiate()
	g.save_path="user://duet-%d.cfg"%Time.get_ticks_usec()
	root.add_child(g)
	g.set_process(false)
	g.set_physics_process(false)
	g.sound.set_enabled(false)
	g.muted=true
	g.hud.touch=true
	g.draft.preset()
	g.command("enter")
	t=g.trail
	c=t.company
	t.index=12
	g.command("trail_map")
	await tap("company23")
	for i in pair:
		await tap("company23_view"+str(i))
		await tap("company23_add"+str(i))
	await tap("company23_back")
	check(c.party==pair,"order")
	t.begin()
	t.kind="hunt"
	for f in g.foes:f.active=false
	var at:Vector2=g.xz(g.hero.position)
	var threat=g.spawn_enemy("knight",at.x+1.5,at.y)
	var other=g.spawn_enemy("knight",at.x-1.5,at.y)
	threat.active=true
	other.active=true
	await tap("pause")
	await tap("company23")
	for i in pair:
		await tap("company23_view"+str(i))
		await tap("company23_talk%d_0"%i)
	await tap("company23_back")
	await tap("resume")
	check(c.replies==pair and g.page=="","both replies pending")
	threat.wind=.9
	threat.duration=1.
	g.hp=g.max_hp*.4
	g.mana=g.max_mana-room
	g.note("Вторая волна")
	c.tick(t,DT)
	await draw()
	var notice:String=g.notice
	check(notice.begins_with("Удар в обух") if c.has(2) else notice=="Вторая волна","mission banner")
	var health:int=roundi(.16*g.max_hp)
	var captions=["","","Замах прерван","+%d здоровья"%health,"Отбой   +%d маны"%mini(room,21) if room>0 else "Отбой"]
	var prev:Rect2
	for j in pair.size():
		var i:int=pair[j]
		var m:Dictionary=c.march.members[i]
		check(m.remaining==Aid.HOLD and m.caption==captions[i] and not m.reply,"combat before talk "+str(i))
		var box:=Aid.slot(g.hud,2,j)
		check(not box.intersects(prev) and box.position.x>=374 and box.end.x<=g.hud.size.x-310 and box.end.y<102,"two slots above notice")
		for button in ["bag_open","pause","sound"]:
			check(g.hud.zones.has(button) and not g.hud.zones[button].grow(6.).intersects(box),"clear "+button)
		check(g.hud.BODY.get_string_size(m.caption,HORIZONTAL_ALIGNMENT_LEFT,-1,22).x<box.size.x-64,"caption width")
		check(not g.hud.in_play_area(box.get_center()),"avoid enemy markers")
		prev=box
	g.panel("pause")
	for k in 12:c.tick(t,DT)
	for i in pair:check(c.march.members[i].remaining==Aid.HOLD,"freeze banner")
	g.panel("")
	var normal:=Trace.new()
	var low:=Trace.new()
	for k in 160:
		c.tick(t,DT)
		Aid.paint(g,normal,false)
		Aid.paint(g,low,true)
		if k in [19,27,48]:await draw()
	check(normal.strokes>low.strokes and low.strokes>0,"visible strokes and reduced effects")
	for i in pair:check(c.march.members[i].remaining==0.,"retire banners")
	check(c.replies==pair,"no interruption during combat")
	for f in g.foes:f.dead=true
	for i in pair:
		g.notice_time=0.
		c.tick(t,DT)
		check(g.notice==c.name_of(i)+"   ·   "+V.ROADSIDE[i+1][0],"correct request after interruption")
		check(t.speech.queued.is_empty(),"muted")
		for k in 125:c.tick(t,DT)
	check(c.replies.is_empty(),"both replies delivered")
	print("DUET ",pair," ",size," ",notice," strokes ",normal.strokes," / ",low.strokes)
	t.set_area(false)
	await close()

func run():
	var sizes:=[Vector2i(640,360),Vector2i(960,540),Vector2i(1600,720),Vector2i(2400,1080),Vector2i(1280,960),Vector2i(2340,1080)]
	var pairs:=[[2,3],[3,2],[2,4],[4,2],[4,3],[3,4]]
	for i in pairs.size():await try_pair(pairs[i],sizes[i],[0,0,0,3,40,1][i])
	print("DUET10 ",checks," checks, ",failures," failures")
	quit(0 if failures==0 else 1)
