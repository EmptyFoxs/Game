extends "res://chronicle/minepiece34.gd"
const LINE=preload("res://voices23/testimony.gd").SCENES[5]
const OFFER="Сложить Камень Душ"
const INTRO="Камень Душ или старый проход"
const CUT=[Vector2(-.1,.81),Vector2(.183,.31),Vector2(-.157,.0),Vector2(.122,-.3),Vector2(-.087,-.76)]
const GAP=.555
enum {JOIN=1, LISTEN, GIFT, END}
var finger:=-1
var movement:=0.
var start_at:=Vector2.ZERO

# The same asymmetric fracture line is shared by both meshes. Two loud
# incompatible halves can touch, but only one orientation seats the seam.
class Resonance extends Node3D:
	var aligned:=false
	func _process(_dt):
		if not is_visible_in_tree():return
		var s:=sin(Time.get_ticks_msec()*.022)
		var amp:=.009 if aligned else .059
		get_node("Left").position.y=amp*s
		get_node("Right").position.y=amp*s if aligned else -amp*s

func reset():
	stage=0
	data={"turn":0,"lock":0,"cue":0}
	note=""
	finger=-1
	movement=0.

func opening(t)->int:
	data.turn=1 if t.choice(4)==0 else 2
	return JOIN

func validate(t):
	data.turn=clampi(data.turn,0,2)
	data.lock=clampi(data.lock,0,3)
	data.cue=clampi(data.cue,0,2)
	if stage==END:stage=GIFT
	if stage>=GIFT and t.evidence(5)==0:stage=LISTEN
	if stage>=LISTEN and (data.lock!=3 or data.turn!=0):stage=JOIN
	if stage==JOIN and data.lock==3:data.lock=0

func marker()->String:return "passage5"

func title(t)->String:
	match stage:
		JOIN:return "Живая трещина"
		LISTEN:return "По губам Мела"
		GIFT:return "На один вдох"
	return "Песня без имени" if t.choice(5)==0 else "Эхо первого крика"

func hint()->String:return "Смотритель ждёт за весовой Холма. У алтаря лежат две половины Камня Душ."

func coda(t)->Array:
	if t.choice(5)==0:
		return ["Мел напевает, будто укачивает кого-то.","«А дальше её имя. Я его не отдам».","Мира подхватывает мелодию без слов.","На рельсы падает первая капля.","На этот раз Мел кричит сам. «Бегите!»"]
	return ["Мел открывает рот. За ним оборачиваются","даже те, кто привык к грохоту клети.","Он смеётся. «Ещё раз!» Эхо отвечает.","Дальше эхо подхватывает плотина.","Мел поворачивается к смене. «Бегите!»"]

func _line(t)->String:
	if stage==GIFT:return LINE.trick if t.evidence(5)==2 else LINE.yes
	return LINE.no if note!="" else LINE.tell

func speak(t):
	if stage==JOIN:
		var beat:Dictionary=t.speech.scene(t)[0]
		t.speech.play(t,beat.key,beat.text,beat.speaker)
	elif stage in [LISTEN,GIFT]:t.speech.say(t,_line(t),LINE.speaker)
	elif stage==END:t.speech.say(t,"А дальше имя сестры. Я его не отдам." if t.choice(5)==0 else "Ещё раз!", "Мел")

func _turn(i:int)->float:return PI if data.turn&(1<<i) else 0.
func _offset(i:int)->float:return (-GAP if i==0 else GAP)*(0. if data.lock&(1<<i) else 1.-(movement if finger==i else 0.))

func place(i:int)->Vector3:
	return Vector3(_offset(i)+(-.375 if i==0 else .375),1.07,.21)

func _pose(n):
	var root=n.get_node("Resonance")
	root.aligned=data.turn==0
	for i in 2:
		var half=root.get_child(i)
		half.position.x=_offset(i)
		half.rotation.x=_turn(i)

func grab(t,p:Vector2)->bool:
	if stage!=JOIN:return false
	for i in 2:
		if not (data.lock&(1<<i)) and p.distance_to(point(t,place(i)))<90.:
			finger=i
			movement=0.
			start_at=p
			note=""
			return true
	return false

func drag(t,p:Vector2):
	if finger<0:return
	var shift:=point(t,Vector3(GAP,1.07,.21))-point(t,Vector3(0,1.07,.21))
	movement=clampf((p-start_at).x*(1 if finger==0 else -1)/maxf(1.,shift.x),0.,1.)
	_pose(site(t))

func cancel(t):
	finger=-1
	movement=0.
	if stage==JOIN and site(t)!=null:_pose(site(t))

func release(t):
	if finger<0:return
	var side:=finger
	if movement<.12:
		data.turn^=1<<side
	elif movement>=.76:
		if _turn(side)!=0.:
			note="Скол выпирает. Переверни эту половину."
		else:
			data.lock|=1<<side
			t.g.sound.play("reply")
			note="Одна грань легла в паз."
	cancel(t)
	if data.lock==3:t.mines.start(t,LISTEN)

func press(t,key:String):
	match stage:
		LISTEN:
			if key=="sing":
				note=LINE.no
				speak(t)
			elif key in ["water","trick"]:
				t.living.clues[5]=2 if key=="trick" else 1
				t.mines.start(t,GIFT)
		GIFT:
			if key=="memory":
				data.cue=1 if data.cue!=1 else 2
				var beat:Dictionary=t.speech.scene(t)[data.cue]
				t.speech.play(t,beat.key,beat.text,beat.speaker)
			if key in ["song","cry"]:t.mines.resolve(t,int(key=="cry"))

func _gem(tool,n,i:int):
	var p:=Pieces.new()
	var rim:=CUT.duplicate()
	var s:=1. if i==1 else -1.
	rim.append_array([Vector2(.54*s,-.448),Vector2(.694*s,.158),Vector2(.437*s,.556)])
	var peak:=Vector3(s*.322,.0,.327)
	var ink:=p.BLUE if i else p.PALE
	for j in rim.size():
		var a:=Vector3(rim[j].x,rim[j].y,.024)
		var b:=Vector3(rim[(j+1)%rim.size()].x,rim[(j+1)%rim.size()].y,.024)
		p.face(PackedVector3Array([a,b,peak]),ink.lightened(.046*(j%3)),p.GLASS)
		p.face(PackedVector3Array([a,b,b-Vector3.BACK*.13,a-Vector3.BACK*.13]),p.TEAL,p.GLASS)
		p.face(PackedVector3Array([a-Vector3.BACK*.13,b-Vector3.BACK*.13,Vector3(s*.3,0,-.22)]),ink.darkened(.19),p.GLASS)
		if j<4:p.rod(a,b,.022,p.IVORY,p.LIGHT,6)
	tool.part(n,p,"Left" if i==0 else "Right")

func _altar(tool,n):
	var p:=Pieces.new()
	for x in [-1.32,1.32]:
		p.band(x,0,.0,.27,.261,p.SLATE,p.STONE)
		p.band(x,0,.258,.191,.815,p.BEAM,p.WOOD)
		p._light(x,1.076,.0)
	p.box(.0,.213,0,2.56,.209,.423,p.SLATE,p.STONE)
	p._hoop(Vector3(0,1.08,-.176),.893,.112,.061,p.BRONZE)
	for j in 12:
		var a:=j*PI/6.
		p.jewel(.84*cos(a),1.08+.84*sin(a),-.086,.044,p.BRASS)
	tool.part(n,p,"Altar")

func setup(t,n):
	var tool=t.weigh.scenery
	_altar(tool,n)
	if stage==JOIN:
		var frame:=Resonance.new()
		n.add_child(frame)
		frame.name="Resonance"
		frame.position=Vector3(0,1.07,.21)
		_gem(tool,frame,0)
		_gem(tool,frame,1)
		_pose(n)
	else:
		mel(n,Vector3(-.302,.0,.391))
		tool.actor(n,"gravekeeper","Caretaker",1.02,.658)
		var p:=Pieces.new()
		for i in 3:
			var r:=.107 if i==2 else .057
			p.jewel(-.528+.159*i,1.631,.789,r,p.PALE,p.LIGHT)
		tool.part(n,p,"Warning")
		var q:=Pieces.new()
		q.band(.553,.184,.024,.043,1.47,q.BRONZE,q.METAL,9)
		for i in 6:q.box(.555,.32+.185*i,.23,.16,.018,.018,q.CHALK,q.CLOTH)
		tool.part(n,q,"Gauge")
		var float_mesh:=Pieces.new()
		float_mesh.band(.553,.184,.0,.118,.141,float_mesh.WINE,float_mesh.WOOD,12)
		float_mesh.band(.553,.184,.069,.119,.038,float_mesh.CHALK,float_mesh.WOOD,12)
		var bob=tool.part(n,float_mesh,"Float",Vector3(.0,.295,0))
		bob.create_tween().tween_property(bob,"position:y",1.21,3.6)
		if t.choice(4)==1:
			var bug:=Pieces.new()
			bug.jewel(.046,1.014,.749,.052,bug.BRASS,bug.LIGHT)
			tool.part(n,bug,"Firefly")

func outcome(t,n):
	var tool=t.weigh.scenery
	_altar(tool,n)
	mel(n,Vector3(-.34,.0,.548))
	var face=n.get_node("Mel/ChalkFace")
	var p:=Pieces.new()
	if t.choice(5)==0:
		for i in 4:
			var x:float=.148+.156*i
			p.rod(Vector3(x,1.349+.06*i,.616),Vector3(x,1.626+.06*i,.616),.018,p.BRASS,p.METAL,7)
			p.jewel(x-.042,1.35+.06*i,.616,.055,p.PALE,p.GLASS)
		tool.part(n,p,"Song")
		face.rotation.x=-.168
	else:
		for i in 3:p._hoop(Vector3(.17+.305*i,1.32,.565),.096+i*.068,.022,.028,p.BLUE)
		tool.part(n,p,"Cry")
		face.rotation.x=.164

func camera(_t)->Array:
	if stage==JOIN:return [Vector3(.0,1.086,.191),Vector3(.0,.137,1.),6.57]
	return [Vector3(.0,1.05,.36),Vector3(.017,.271,1.),6.33]

func controls(t,h,c:Vector2,w:float):
	var j=t.journal
	match stage:
		JOIN:
			j.fit(h,"Мастер   ·   Два осколка. В одном песня.",c+Vector2(0,-126),21,w,h.IVORY,h.BODY)
			j.fit(h,"В другом первый крик.",c+Vector2(0,-93),21,w,h.IVORY,h.BODY)
			j._lines(h,["Коснись осколка, чтобы перевернуть его.","Когда трещины задрожат в такт,","сдвинь обе половины к центру."],c+Vector2(0,-30),w,21)
			j.fit(h,note if note!="" else ("Дрожь совпала." if data.turn==0 else "Края дрожат вразнобой."),c+Vector2(0,112),21,w,h.GOLD,h.BODY)
			for i in 2:
				var p:=point(t,place(i))
				if data.lock&(1<<i):h.gem(p,13,h.GOLD)
				else:
					ring(h,p,52.)
					j.fit(h,"К пазу" if _turn(i)==0. else "Переверни",p+Vector2(0,124),19,160,h.HIGHLIGHT,h.BODY)
			j.fit(h,"Стук из корзины замер." if t.choice(4)==0 else "Светляк остался с Мелом.",c+Vector2(0,203),20,w,h.IVORY,h.BODY)
		LISTEN,GIFT:
			t.g.wild.atlas._two_lines(h,_line(t),c+Vector2(0,-95),w,21,h.IVORY)
			if stage==LISTEN:
				j._lines(h,["За спиной Мела плывёт поплавок.","Что он пытается сказать?"],c+Vector2(0,-19),w,22)
				for i in 3:h.button("mines34_"+["sing","water","trick"][i],[LINE.guess[1],LINE.guess[0],LINE.tricks[t.g.build.job]][i],c+Vector2(0,96+i*76),w,false,62)
			else:
				if data.cue>0:
					var b:Dictionary=t.speech.scene(t)[data.cue]
					t.g.wild.atlas._two_lines(h,b.speaker+"  ·  "+b.text,c+Vector2(0,8),w,21,h.GOLD)
				else:j.fit(h,"У него хватит дыхания на один осколок.",c+Vector2(0,11),21,w,h.GOLD,h.BODY)
				h.button("mines34_memory","Голос Миры" if data.cue!=1 else "Ответ мастера",c+Vector2(0,118),w,false,61)
				pair(h,c,w,218,["song","cry"],["Вернуть песню","Вернуть крик"])
