extends "res://chronicle/minepiece34.gd"
# Shared props for the four banks. Dialogue and the six persistent fields
# remain owned by ford25, including the fallback when the witness died.
const Voice=preload("res://voices23/speaker.gd")
const Costume=preload("res://cinema23/costume.gd")

func text(t,who:int)->Array:return t.ford.dialogue(t)[who]

func say(t,who:int):
	var cue:=text(t,who)
	t.ford.say(t,cue[1],cue[0])

func caption(t,h,c:Vector2,w:float,who:int):
	var row:=text(t,who)
	t.journal.fit(h,row[0],c+Vector2(0,-121),22,w,h.GOLD,h.BODY)
	t.g.wild.atlas._two_lines(h,row[1],c+Vector2(0,-67),w,20,h.IVORY)

func info(t,h,c:Vector2,w:float,at:float):
	t.g.wild.atlas._two_lines(h,note,c+Vector2(0,at),w,20,h.GOLD)

func interact(h,key:String,p:Vector2,r:=37.):
	ring(h,p,r)
	h.zones["mines34_"+key]=Rect2(p-Vector2(52,46),Vector2(104,92))

func speaker(n:Node3D,role:String,key:String,at:Vector3,yaw:float):
	var npc:=Voice.new()
	npc.name=key
	n.add_child(npc)
	npc.prepare(role,16)
	npc.position=at
	npc.rotation.y=yaw
	npc.respond("open")
	npc.process_mode=Node.PROCESS_MODE_PAUSABLE
	return npc

func stream(n,tool):
	var p:=Pieces.new()
	p.rng.seed=1732
	p.box(0,.079,0,3.29,.125,2.437,Color("247577"),p.WATER)
	for k in 19:
		var x:=p.rng.randf_range(-1.298,1.298)
		var z:=p.rng.randf_range(-1.16,1.16)
		p.box(x,.15,z,p.rng.randf_range(.117,.49),.008,.015,p.vary(p.PALE,.72,.98),p.GLASS)
	for s in [-1.,1.]:
		for k in 11:
			var x:float=(k-5)*.323
			var z:float=(1.177+.076*cos(k*4.1))*s
			p._slag(x,.0,z,.198+.074*cos(k*2.31),.33+.062*sin(k*2.13),p.vary(p.SLATE))
			if k in [2,3,7,8,9]:continue
			for j in 7:
				var foot:=Vector3(x+.117*cos(11.*j),.103,z+.072*sin(5.*j))
				var high:float=.316+.133*sin(j+1.313*k)
				var tip:=foot+Vector3(.161*cos(145.*j),high+.211,.14*sin(84.*j))
				p.rod(foot,tip,.019,p.vary(p.PINE),p.CLOTH,5,.006)
				if j%2==0:p.rod(tip,tip+Vector3.UP*.108,.025,p.OAK,p.WOOD,6,.014)
	tool.part(n,p,"River")

func boards(n,tool):
	var p:=Pieces.new()
	p.rng.seed=194
	for i in 11:
		var x:float=(i-5)*.293
		p.box(x,.145,.0,.285,.152,1.728,p.vary(p.OAK),p.WOOD)
		for s in [-1,1]:p.band(x,s*.739,.223,.027,.013,p.IRON,p.METAL,8)
	for x in [-1.412,1.412]:
		p.band(x,-.736,.204,.082,.962,p.BEAM,p.WOOD,14)
		for y in [.427,.934,1.048]:p.band(x,-.736,y,.094,.059,p.BRONZE,p.METAL,12)
	p.rod(Vector3(-1.413,.987,-.734),Vector3(1.413,.987,-.734),.04,p.BEAM,p.WOOD,9)
	tool.part(n,p,"Landing")

func flag34(n,tool,white:bool,at:Vector3,name_:String):
	var p:=Pieces.new()
	p.rod(Vector3.ZERO,Vector3(0,1.832,0),.044,p.BEAM,p.WOOD,11)
	p.rod(Vector3(0,1.791,0),Vector3(0,2.061,0),.093,p.BRASS,p.METAL,9,.002)
	var color:=p.IVORY if white else p.ROSE
	for i in 10:
		var a:=Vector3(i*.077,1.734-.014*i,.093*sin(i*.83))
		var b:=Vector3((i+1)*.077,1.72-.014*i,.093*sin((i+1)*.83))
		p.face([a,b,b-Vector3.UP*.422,a-Vector3.UP*.422],p.TEAL,p.CLOTH)
		p.face([a-Vector3.UP*.422,b-Vector3.UP*.422,b-Vector3.UP*.56,a-Vector3.UP*.56],color,p.CLOTH)
	if not white:
		p._hoop(Vector3(.22,1.511,.131),.117,.034,.027,p.ROSE)
		p.rod(Vector3(.115,1.413,.166),Vector3(.322,1.649,.166),.029,p.ROSE,p.CLOTH,7)
	return tool.part(n,p,name_,at)
