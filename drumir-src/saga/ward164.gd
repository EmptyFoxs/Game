extends RefCounted

const KEY:=656
const TRACE:=657
const WEB:=661
const BEAT:=665
const ROOMS:={KEY:"house",TRACE:"house",WEB:"market",BEAT:"cellar"}
const AFTER:={
	KEY:["Беглец встал с койки и помогает Асклепию. Жрец отдаёт последнюю склянку Руате.","Вчерашние враги держат носилки вдвоём. В лазарете нашлось место для Руаты."],
	TRACE:["Под белым полотном больше не спрашивают клан.","Два караульных обменялись щитами и пропускают раненых с обеих сторон."],
	WEB:["У Гестии чистый лён. Нить Ллос больше не врастёт в рану.","Ядовитый шёлк бьётся под стеклом. Гестия изучит его на свету."],
	BEAT:["Вода из лопнувшей трубы ушла в сток. Теперь даже тихий стук хорошо слышен.","Сквозняк выдул пауков из-под завала. Разведчица дроу вернулась к плите."]
}
const SITES:=["ward164_left","ward164_right","ward164_desk"]
static func stage(s,k:int=KEY)->int:return s.witness.progress.get(k,0)
static func live(s)->bool:
	return s.active and not s.receipt and s.witness.key(s) in ROOMS and not s.ready() and not s.witness.history.has(s.witness.key(s))
static func begin(l):
	var s=l.g.saga
	if not stage(s):s.witness.progress[KEY]=1
	l.g.panel("")
	l.g.save_game()
	s.open()

const SPOTS:={
	"house":[Vector2(-4,1),Vector2(4,-1),Vector2(4,5)],
	"market":[Vector2(-6,-5),Vector2(-4,-1),Vector2(-2,3)],
	"cellar":[Vector2(-4,1),Vector2(4,1),Vector2(-2,-5)]
}

static func route(l)->String:
	var s=l.g.saga
	if not l.active or l.region!=16 or not live(s):return ""
	var k:int=s.witness.key(s)
	var n:=stage(s,k)
	if k==KEY and not n:return "" if l.kind=="city" else "exit"
	if l.kind=="city":return ROOMS[k]
	if l.kind!=ROOMS[k]:return "exit"
	if not l.sites.has_all(SITES):return ""
	match k:
		KEY:return SITES[[0,0,2,2,1,0,1,0][n]]
		WEB:return SITES[[0,0,1,2,1,2,0,0][n]]
		BEAT:return SITES[[0,1,0,2,1,0,0,0][n]]
	return SITES[[0,1,0,2,0,1,0,0][n]]

static func hint(s)->String:
	var k:int=s.witness.key(s)
	var n:=stage(s,k)
	match k:
		KEY:
			match n:
				0:return "Поговори с Асклепием на площади, чтобы открыть лазарет в доме."
				1:return "В доме одна перевязь. Выбери, кого лечить первым, или возьми у стола носилки."
				2,3:return "Одна рана закрыта. Возьми чистую перевязь на столе."
				4,5:return "Отнеси чистую перевязь к соседней койке."
				6:return "Закрепи носилки у жреца справа."
				7:return "Подведи беглеца слева под свободную ручку."
		TRACE:
			if not n:return "Сними оба знамени с коек или набери у стола общий караул."
			if n==3:return "Сшей белые подкладки у стола."
			if n>=4:return "Раздай воинам щиты чужого клана у обеих коек."
			return "Сними второе знамя. Подкладки у кланов одного цвета."
		WEB:return ["Дважды вычеши лён на дальней стойке или возьми склянку со стола.","Лён ещё в узлах. Проведи гребнем ещё раз.","Намотай лён на среднюю стойку.","Сверни повязку у стола.","Сними паутину со средней стойки в склянку.","Закрой склянку на столе."][n]
		BEAT:return ["Закрепи трубу с двух сторон или открой тягу на дальнем пульте.","Подставь опору справа.","Подставь опору слева.","Открой слив на дальнем пульте.","Тяга открыта. Приоткрой решётку справа.","Пауки у выхода. Распахни левую решётку."][n]
	return ""

static func titles(k:int,n:int)->Array:
	match k:
		TRACE:return ["Щит жреца" if n>=4 else "Знамя беглеца","Щит беглеца" if n>=4 else "Знамя жреца","Сшить полотна" if n==3 else "Общий караул"]
		WEB:return ["Чесать лён · %d/2"%mini(n,2) if n<4 else "Гребень","Собрать паутину" if n>=4 else "Намотать лён","Запечатать яд" if n==5 else ("Свернуть лён" if n==3 else "Взять склянку")]
		BEAT:return ["Левая решётка" if n>=4 else "Левая опора","Правая решётка" if n>=4 else "Правая опора","Слив" if n==3 else "Открыть тягу"]
	return ["Беглец","Жрец","Носилки" if n==1 else "Перевязь"]

static func install(l):
	if not l.active or l.region!=16 or not SPOTS.has(l.kind):return
	var s=l.g.saga
	var k:int=s.witness.key(s)
	if not live(s) or ROOMS.get(k)!=l.kind or (k==KEY and not stage(s)):
		k=0
		for old in ROOMS:
			if ROOMS[old]==l.kind and s.witness.history.has(old):
				k=old
				break
	for i in SITES.size():
		var key:String=SITES[i]
		if not k:
			if l.sites.has(key):
				if l.target==key:l.stop()
				l.sites[key].node.queue_free()
				l.sites.erase(key)
			continue
		if not l.sites.has(key):
			var node:=MeshInstance3D.new()
			node.name=key
			node.material_override=l.streets._material._material
			node.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			var p:Vector2=SPOTS[l.kind][i]
			node.position=Vector3(p.x,0.,p.y)
			l.root.add_child(node)
			l.sites[key]={"key":key,"node":node,"pos":p,"state":-1}
		var item:Dictionary=l.sites[key]
		var side:int=s.witness.history.get(k,[16,l.kind,-1])[2]
		var n:=stage(s,k)
		var mark:=k*32+n+8*(side+1)
		if item.state==mark:continue
		item.state=mark
		item.job=k
		item.title=titles(k,n)[i] if side<0 else {KEY:"Лазарет",TRACE:"Общий пост",WEB:"Прилавок Гестии",BEAT:"Водоотвод"}[k]
		item.node.mesh=Art.new().build(k,i,n,side)

static func use(l,key:String):
	if not l.sites.has(key) or not l.near(key):return
	var s=l.g.saga
	var k:int=l.sites[key].job
	if s.witness.history.has(k):
		var line:String=AFTER[k][s.witness.history[k][2]]
		if k==KEY and s.witness.history.has(TRACE):line+=" "+AFTER[TRACE][s.witness.history[TRACE][2]]
		l.g.note(line,7.)
		return
	if not live(s) or s.witness.key(s)!=k or l.kind!=ROOMS[k]:return
	var i:=SITES.find(key)
	var n:=stage(s,k)
	var side:=-1
	match k:
		KEY:
			if n==1:n=[2,3,6][i]
			elif n in [2,3] and i==2:n+=2
			elif (n==4 and i==1) or (n==5 and i==0):side=0
			elif n==6 and i==1:n=7
			elif n==7 and i==0:side=1
		TRACE:
			if i==2:
				if n==3:side=0
				elif not n:n=4
			else:
				n|=1<<i
				if n==7:side=1
		WEB:
			if i==0 and n<2:n+=1
			elif i==1 and n in [2,4]:n+=1
			elif i==2:
				if n in [3,5]:side=int(n==5)
				elif not n:n=4
		BEAT:
			if i==2:
				if n==3:side=0
				elif not n:n=4
			elif n<4:n|=1<<i
			elif i==1 and n==4:n=5
			elif i==0 and n==5:side=1
	if side>=0:
		s.witness.progress.erase(k)
		s.witness.history[k]=[16,l.kind,side]
		if k==KEY:s.signal_event("meet",16,s.speaker())
		else:s.signal_event("room",16,l.kind)
	elif n:s.witness.progress[k]=n
	install(l)
	var message:String=AFTER[k][side] if side>=0 else hint(s)
	l.g.note(message,6.)
	l.g.trail.speech.say(l.g.trail,message,"Гестия" if k==WEB else ("Эйлистри" if k==BEAT else "Асклепий"))
	l.g.save_game()
	if side>=0 and s.ready():s.open()

class Art extends "res://craft24/geometry.gd":
	func build(k:int,i:int,n:int,side:int)->Mesh:
		rng.seed=k*5+i
		var red:=Color("bb4638")
		var blue:=Color("5b83c0")
		if k==665:
			band(0.,0.,0.,.31,.94,IRON,METAL,12)
			for y in [.08,.64,.94]:band(0.,0.,y,.38,.09,BRASS,METAL,12)
			rod(U*.95,U*1.25,.06,IRON,METAL)
			rod(U*1.25-X*.4,U*1.25+X*.4,.07,red if i==2 else blue,METAL)
			if i<2 and (side>=0 or (n&(1<<i))):
				for d:float in S:rod(X*d*.53,U*.72,.07,OAK,WOOD)
		elif k==661 and i<2:
			for d:float in S:box(.43*d,.73,0.,.09,1.46,.16,OAK,WOOD)
			for y in [.3,1.3]:box(0.,y,0.,1.15,.12,.12,BRASS,METAL)
			for j in 8:
				var x:=.085*(j-3.5)
				rod(X*x+U*.31,X*(x if n>=2 or side>=0 else -x)+U*1.29,.027,IVORY if not i or side>=0 else blue,CLOTH)
		elif i<2:
			for d:float in S:
				for e:float in S:box(d*.44,.33,e*.72,.12,.66,.12,OAK,WOOD)
			box(0.,.52,0.,1.,.15,1.67,BEAM,WOOD)
			box(0.,.65,-.52,.81,.19,.35,IVORY,CLOTH)
			box(0.,.65,.21,.92,.22,1.,red if not i else blue,CLOTH)
			rod(X*.42-Z*.72,U*1.8+X*.42-Z*.72,.045,BRASS,METAL)
			var white:=side>=0 or (k==657 and n&(1<<i)) or (k==656 and n in [2+i,4+i])
			box(.17,1.58,-.72,.51,.36,.05,IVORY if white else (red if not i else blue),CLOTH)
		else:
			box(0.,.38,0.,.85,.76,.45,BEAM,WOOD)
			box(0.,.8,0.,1.08,.12,.63,OAK,WOOD)
			for j in 3:band(-.29+j*.3,0.,.86,.12,.3,IVORY if j else blue,CLOTH,10)
		return finish()
