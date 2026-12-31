extends RefCounted

# Two ways to release the captive. An acoustic solution preserves the
# signal. A mechanical one severs just the taut end of the puppet line.
const ID:=162
const REGION:=10
const KEY:=649
const SITES:=["leash162_horn","leash162_copper","leash162_bone","leash162_shears"]
const AFTER:=[
	"Пашка услышал Макарию. В раструбе осталось эхо его голоса.",
	"Нить оборвалась. Зубцы удержали узел с печатью кукловода."
]
const ARMED:=4

static func valid(n:int)->bool:return n>=0 and n<=ARMED
static func stage(s)->int:return s.witness.progress.get(KEY,0)
static func live(s)->bool:
	return s.active and s.current()==ID and s.tracing and not s.receipt and not s.ready() and not s.witness.history.has(KEY)

static func in_room(l)->bool:
	return l.active and l.kind=="dungeon" and l.region==REGION and l.level==2 and not l.vault and not l.annex

static func pitch(s)->int:
	return 2 if s.witness.history.get(644)==[REGION,"dungeon",0] else 3

static func taut(s)->int:
	return 2 if s.witness.history.get(645)==[REGION,"dungeon",1] else 1

static func hint(s)->String:
	if not s.main_count:return "Спустись на третий ярус и одолей хранителя у раструба."
	var n:=stage(s)
	if n==ARMED:return "Перекуси натянутую нить у %s трубки."%("медной" if taut(s)==1 else "костяной")
	if n==pitch(s):return "Раструб отзывается. Позови Пашку голосом Макарии."
	return "Тон %d из %d. Медь +1, кость +2. Или возьми ножницы."%[n,pitch(s)]

static func route(l)->String:
	var s=l.g.saga
	if not live(s) or not l.active or l.kind!="dungeon" or l.region!=REGION or l.vault or l.annex:return ""
	if l.level<2:return "down" if l.sites.has("down") else ""
	if not s.main_count:return "boss"
	if not l.sites.has_all(SITES):return ""
	var n:=stage(s)
	if n==ARMED:return SITES[taut(s)]
	if n==pitch(s):return SITES[0]
	return SITES[2] if pitch(s)-n>=2 else SITES[1]

static func title(i:int,n:int,side:int,s)->String:
	if side==0:return ["Голос Пашки","Медная трубка","Костяная трубка","Ножницы"][i]
	if side==1:return ["Тихий раструб","Медная трубка","Костяная трубка","Узел с печатью"][i]
	if i==0:return "Позвать Пашку" if n==pitch(s) else "Слушать тон"
	if i==3:return "Вернуть ножницы" if n==ARMED else "Взять ножницы"
	if n==ARMED:return "Срез у меди" if i==1 else "Срез у кости"
	return "Медь +1" if i==1 else "Кость +2"

static func positions(l)->Array[Vector2]:
	var a:Vector2=l.sites.boss.pos
	var b:Vector2=l.sites.chest.pos
	var c:Vector2=l.sites.chest2.pos
	var d:Vector2=l.sites.secret.pos
	for anchors in [[a,b,c,d],[a,d,b,c],[a,b,c,l.data.start],[b,d,c,l.sites.exit.pos]]:
		var pts:Array[Vector2]=l.g.saga.witness.Lock148.around(l,anchors)
		if pts.size()==4:return pts
	return []

static func install(l):
	if not in_room(l):return
	var s=l.g.saga
	var side:int=s.witness.history.get(KEY,[REGION,"dungeon",-1])[2]
	if side<0 and (not live(s) or not s.main_count):
		for key in SITES:
			if not l.sites.has(key):continue
			if l.target==key:l.stop()
			l.sites[key].node.queue_free()
			l.sites.erase(key)
		return
	if not l.sites.has_all(SITES):
		var pts:=positions(l)
		if pts.size()!=4:return
		for i in 4:
			var k:String=SITES[i]
			var node:=MeshInstance3D.new()
			node.name=k
			node.position=Vector3(pts[i].x,0.,pts[i].y)
			node.material_override=l.hollows._material
			node.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			l.root.add_child(node)
			l.sites[k]={"key":k,"pos":pts[i],"node":node,"state":-1}
	var n:=stage(s)
	var stamp:=n+8*(side+1)
	for i in 4:
		var item:Dictionary=l.sites[SITES[i]]
		if item.state==stamp:continue
		item.title=title(i,n,side,s)
		item.node.mesh=Art.new().build(i,n,side,taut(s),pitch(s))
		item.state=stamp

static func use(l,key:String):
	var i:=SITES.find(key)
	if i<0 or not in_room(l) or not l.near(key) or l.g.hp<=0. or l.danger():return
	var s=l.g.saga
	if s.witness.history.has(KEY):
		l.g.note(AFTER[s.witness.history[KEY][2]],5.)
		return
	if not live(s) or not s.main_count:return
	var n:=stage(s)
	var side:=-1
	var msg:=""
	if i==3:
		n=0 if n==ARMED else ARMED
	elif i==0:
		if n==pitch(s):side=0
		elif n!=ARMED:msg="Слышен только свист. "+hint(s)
	elif n==ARMED:
		if i==taut(s):side=1
		else:
			n=0
			msg="Нить провисла. Пружина отбросила ножницы к стойке."
	else:
		n+=i
		if n>pitch(s):
			n=0
			msg="Лишний воздух ушёл со свистом. Начни с нуля."
	if side>=0:
		s.witness.progress.erase(KEY)
		s.witness.history[KEY]=[REGION,"dungeon",side]
		s.signal_event("secret",REGION,"")
	elif n:s.witness.progress[KEY]=n
	else:s.witness.progress.erase(KEY)
	install(l)
	if msg.is_empty():msg=AFTER[side] if side>=0 else hint(s)
	l.g.note(msg,6.)
	l.g.trail.speech.say(l.g.trail,msg,"Макария")
	l.g.save_game()
	if side>=0 and s.ready():s.open()

class Art extends "res://craft24/geometry.gd":
	func build(i:int,n:int,side:int,tight:int,wanted:int)->Mesh:
		rng.seed=1620+i
		ashlar(U*.22,Vector3(.49,.22,.38),.04,STONE_GREY,STONE)
		rod(U*.44,U*.49,.36,BRONZE,METAL,10)
		if i==0:
			rod(U*.49,U*.84,.11,BRASS,METAL,8)
			var tip:=U*1.38+Z*.28
			rod(U*.84,tip,.11,BRONZE,METAL,12,.43)
			rod(tip,tip+U*.035+Z*.018,.46,BRASS,METAL,12)
			rod(tip+U*.035+Z*.018,tip+U*.05+Z*.027,.38,WATER_BLUE if side==0 or n==wanted else DARK,GLASS,12)
			for j in wanted:
				rod(Vector3(-.39,.55+j*.2,0),Vector3(-.39,.67+j*.2,0),.082,IVORY if j<n and n<ARMED or side==0 else IRON,METAL,6)
		elif i in [1,2]:
			var brass:=BRONZE if i==1 else IVORY
			for j in i:
				var start:=X*(j-.5*(i-1))*.3
				var top:=start+U*(1.6-j*.35)
				rod(start+U*.49,top,.12,brass,METAL,9)
				rod(top-U*.09,top,.16,BRASS,METAL,9)
				rod(top,top+U*.025,.107,DARK,METAL,9)
			for x in S:rod(X*.46*x+U*.38,X*.46*x+U*1.14,.04,IRON,METAL,5)
			for x in S:
				var end:=Z*.21+U*(1.14 if tight==i else .72)
				if side==1 and tight==i:end=U*.63+Z*.21+X*.32*x
				rod(X*.46*x+U*1.14,end,.032,ROSE,CLOTH,6)
		else:
			ashlar(U*.66,Vector3(.41,.17,.3),.04,OAK,WOOD)
			if n!=ARMED:
				for x in S:
					rod(X*.22*x+U*.88,U*1.53-X*.22*x,.061,IRON,METAL,7,.012)
					rod(X*.21*x+U*.82,U*.93+X*.21*x,.12,BRASS,METAL,8)
				rod(U*1.2-Z*.09,U*1.2+Z*.09,.075,BRONZE,METAL,7)
				if side==1:stone(U*1.3+Z*.1,Vector3(.15,.16,.14),ROSE,CLOTH,7)
		return finish()
