extends RefCounted

const ID:=244
const REGION:=35
const KEY:=976
const TRACE:=977
const SITES:=["debt244_six","debt244_palm","debt244_smith","debt244_plaque"]
const AFTER:=[
	"Медная гребёнка держит седьмую косу. Из ладони выпал рубин. Дурин узнал камень из своей бороды.",
	"Молот развернул каменную кисть. Дурин выловил рубин из жёлоба и просит заглянуть ему за спину."
]
const SIGNS:=[
	"Под статуей золотится имя Квазимодо. Мастер провёл пальцами по первой букве и поклонился Стражам.",
	"Под углём проступила цифра семь. Стражи узнали свой старый номер и принесли к плите семь медных колец."
]

static func valid(k:int,n:int)->bool:return n>=0 and ((k==KEY and n<=3) or (k==TRACE and n<=5))
static func stage(s,k:int=KEY)->int:return s.witness.progress.get(k,0)
static func result(s,k:int)->int:return s.witness.history.get(k,[REGION,"",-1])[2]
static func job(s)->int:return TRACE if s.tracing else KEY
static func applies(s)->bool:return s.current()==ID and not s.oath and not s.scout
static func live(s)->bool:return applies(s) and s.active and not s.receipt and not s.ready() and result(s,job(s))<0

static func hint(s)->String:
	if s.tracing:return [
		"Спроси Квазимодо, чьё имя стёрли с плиты.",
		"У плиты слева возьми резец для имени, справа — уголь для старого номера.",
		"Выбей имя. Приложи резец в центре и ударь, когда молот поднят.",
		"Протри плиту углём от края до края и обратно, пока не увидишь цифру.",
		"Позови Квазимодо взглянуть на первую букву.",
		"Покажи Квазимодо оттиск старого номера."
	][stage(s,TRACE)]
	return [
		"Прочти зарубки на городском памятнике.",
		"Нужны семь кос и пустая ладонь. У шестикосого возьми гребёнку или одолжи молот у кузнеца.",
		"У Стража с пустой ладонью зацепи косу сверху и оттяни вниз и влево. Закрепи гребёнку.",
		"У Стража с пустой ладонью нажми на рукоять справа. Вернись в центр и вытяни штифт, пока кисть раскрыта."
	][stage(s)]

static func route(l)->String:
	var s=l.g.saga
	if not live(s) or not l.active or l.region!=REGION:return ""
	if l.kind!="city":return "exit"
	if s.tracing:return "companion" if stage(s,TRACE) in [0,4,5] else SITES[3]
	return "landmark" if not stage(s) else SITES[0] if stage(s)==1 else SITES[1]

static func install(l):
	if not l.active or l.region!=REGION or l.kind!="city" or not l.sites.has("exit"):return
	var s=l.g.saga
	for i in 4:
		var key:String=SITES[i]
		var k:=TRACE if i==3 else KEY
		var side:=result(s,k)
		var n:=stage(s,k)
		if not ((side>=0 and i in [1,3]) or (live(s) and job(s)==k)):
			if l.sites.has(key):
				if l.target==key:l.stop()
				l.sites[key].node.queue_free()
				l.sites.erase(key)
			continue
		if not l.sites.has(key):
			var p:Vector2=s.witness.Ribbon190.place(l,[0,4,3,5][i])
			if not p.is_finite():continue
			var node:=MeshInstance3D.new()
			node.name=key
			node.position=Vector3(p.x,0.,p.y)
			node.material_override=l.streets._material._material
			node.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			l.root.add_child(node)
			var tool:=MeshInstance3D.new()
			tool.material_override=node.material_override
			tool.cast_shadow=node.cast_shadow
			node.add_child(tool)
			l.sites[key]={"node":node,"tool":tool,"key":key,"pos":p,"state":-1}
		var a:Dictionary=l.sites[key]
		var stamp:=n+10*(side+1)
		if a.has("dwarf") and s.current()!=ID:
			a.dwarf.queue_free()
			a.erase("dwarf")
		if a.state==stamp:continue
		a.state=stamp
		a.node.mesh=Art.new().build(i,n,side)
		a.title=["Шесть кос","Страж","Кузнец","Плита"][i]
		a.count=0
		a.age=0.
		a.ready=false
		a.tool.visible=side<0 and i in [1,3] and n in [2,3]
		if a.tool.visible:
			a.tool.mesh=Art.new().moving(i,n)
			a.tool.position=Vector3(.61,1.16,-.21) if i==1 and n==3 else Vector3(0.,1.3,-.12)
			a.tool.rotation=Vector3.ZERO
		if i==1 and side>=0:
			a.title="Гребёнка" if side==0 else "Рукоять"
			if s.current()==ID and not a.has("dwarf"):a.dwarf=l.g.castbook.spawn(a.node,"Дурин",Vector2(.86,.02))
		if i==3 and (n>=4 or side>=0):a.title="Имя" if side==0 or n==4 else "Семёрка"

static func tick_local(l,dt:float):
	if not l.active or l.region!=REGION or l.kind!="city" or l.g.page!="" or l.g.hp<=0. or l.danger():return
	var s=l.g.saga
	if not live(s):return
	var n:=stage(s,job(s))
	var key:String=SITES[3 if s.tracing else 1]
	if not l.sites.has(key):return
	var a:Dictionary=l.sites[key]
	var p:Vector2=l._pos()-a.pos
	var x:=clampf(p.x,-.6,.6)
	if n==1 and s.tracing:
		a.title="Резец" if x<-.31 else "Уголь" if x>.31 else "Выбери край"
	elif n==2 and not s.tracing:
		if p.length()>1.15:a.count=0
		if p.distance_to(Vector2.UP*.55)<.29:a.count=1
		if a.count and p.y>.29 and absf(p.x)<.29:a.count=2
		a.ready=a.count==2 and p.y>.29 and x<-.38 and p.length()<1.1
		a.title="Закрепить" if a.ready else ["Наверх","Тяни вниз","Влево"][a.count]
		a.tool.position=Vector3(x if a.count==2 else 0.,1.62-clampf(p.y,-.45,.49)*.56 if a.count else 1.88,-.1)
	elif n==3 and not s.tracing:
		if p.distance_to(Vector2.RIGHT*.6)<.31:a.age=minf(2.,a.age+2.*dt)
		else:a.age=maxf(0.,a.age-dt)
		a.tool.rotation.z=.61*a.age
		a.ready=a.age>.94 and p.length()<.3
		a.title="Снять штифт" if a.ready else "В центр" if a.age>1.55 else "Нажми справа"
	elif n==2:
		a.age+=dt
		var lift:=.5-.5*cos(a.age*3.4)
		a.tool.position=Vector3(x,1.06+.75*lift,-.12)
		a.ready=p.length()<.32 and lift>.68
		a.title="К центру" if p.length()>=.32 else "Ударь" if a.ready else "Жди взмаха"
	elif n==3:
		if p.length()>1.12:a.count=0
		if absf(p.y)<.34 and absf(x)>.38:
			if not a.count or signf(x)!=signf(a.count):a.count=int(signf(x))*(absi(a.count)+1)
		a.tool.position=Vector3(x,.84,-.11)
		a.ready=absi(a.count)>=3
		a.title="Оттиск" if a.ready else "К краю" if not a.count else "Влево" if a.count>0 else "Вправо"

static func advance(l,n:int):
	var s=l.g.saga
	s.witness.progress[job(s)]=n
	install(l)
	l.g.note(hint(s),6.)
	l.g.save_game()

static func finish_job(l,side:int):
	var s=l.g.saga
	var k:=job(s)
	s.witness.progress.erase(k)
	s.witness.history[k]=[REGION,l.kind,side]
	if k==KEY:s.signal_event("landmark",REGION,"")
	else:s.signal_event("meet",REGION,"Квазимодо")
	install(l)
	var line:String=AFTER[side] if k==KEY else SIGNS[side]
	l.g.note(line,6.)
	l.g.trail.speech.say(l.g.trail,line,"Дурин" if k==KEY else "Квазимодо")
	l.g.save_game()
	if s.ready():s.open()

static func listen(l)->bool:
	if not l.active or l.kind!="city" or l.region!=REGION or not l.near("landmark"):return false
	var s=l.g.saga
	if not live(s) or s.tracing or l.danger() or l.g.hp<=0.:return false
	if not stage(s):advance(l,1)
	else:l.g.note(hint(s),6.)
	return true

static func begin(l)->bool:
	if not l.active or l.kind!="city" or l.region!=REGION or not l.near("companion") or l.visitor!="Квазимодо":return false
	var s=l.g.saga
	if not live(s) or not s.tracing or l.danger() or l.g.hp<=0.:return false
	var n:=stage(s,TRACE)
	if not n:advance(l,1)
	elif n>=4:finish_job(l,n-4)
	else:l.g.note(hint(s),6.)
	return true

static func use(l,key:String):
	var i:=SITES.find(key)
	if i<0 or not l.active or l.kind!="city" or l.region!=REGION or not l.near(key) or l.danger() or l.g.hp<=0.:return
	var s=l.g.saga
	var k:=TRACE if i==3 else KEY
	var side:=result(s,k)
	if side>=0:
		l.g.note(AFTER[side] if k==KEY else SIGNS[side],6.)
		return
	if not live(s) or job(s)!=k:return
	var n:=stage(s,k)
	var a:Dictionary=l.sites[key]
	if not n:l.g.note(hint(s),6.)
	elif i in [0,2]:advance(l,2 if i==0 else 3)
	elif i==3 and n==1:
		var x:float=l._pos().x-a.pos.x
		if absf(x)>.31 and l.near(key,1.):advance(l,2 if x<0. else 3)
		else:l.g.note(hint(s),6.)
	elif not a.ready:l.g.note(hint(s),6.)
	elif i==3:advance(l,n+2)
	else:finish_job(l,n-2)

class Art extends "res://craft24/geometry.gd":
	func hammer():
		rod(-U*.32,U*.17,.054,BEAM,WOOD)
		box(0.,.21,0.,.5,.23,.21,IRON,METAL)
		box(0.,.21,0.,.102,.24,.22,BRASS,METAL)

	func comb():
		box(0.,.0,.0,.63,.084,.1,BRASS,METAL)
		for j in 7:box(.093*(j-3),-.152,.0,.037,.242,.074,BRASS,METAL)

	func moving(i:int,n:int)->Mesh:
		if i==1 and n==3:
			# The head wedges into the wrist. The mobile stone lid conceals the ruby.
			box(.09,.105,.0,.31,.125,.32,IVORY,STONE)
			for j in 4:box(.237,.066,.098*(j-1.5),.126,.096,.078,IVORY,STONE)
			frame.origin=Vector3(.03,.28,.0)
			hammer()
		elif i==1 and n==2:comb()
		elif n==3 and i==3:box(.0,.0,.0,.14,.11,.34,SOOT,STONE)
		else:hammer()
		return finish()

	func build(i:int,n:int,side:int)->Mesh:
		rng.seed=244+i
		var z:=-.6
		box(0.,.15,z,1.44,.3,.94,STONE_GREY,STONE)
		if i==3:
			box(0.,.7,z,1.24,.88,.64,IRON,STONE)
			box(0.,.77,-.27,1.14,.57,.07,IVORY,STONE)
			if side==0 or n==4:
				box(-.12,.78,-.21,.065,.46,.06,BRASS,METAL)
				for d:float in S:rod(Vector3(-.1,.76,-.21),Vector3(.19,.77+.22*d,-.21),.044,BRASS,METAL)
			elif side==1 or n==5:
				box(0.,.95,-.21,.36,.068,.06,SOOT,STONE)
				rod(Vector3(.18,.95,-.21),Vector3(-.07,.57,-.21),.038,SOOT,STONE)
				if side==1:
					for j in 7:ring((j-3)*.16,z,1.14,.072,.062,.04,BRASS,METAL)
			return finish()
		for d:float in S:
			box(.21*d,.58,z,.31,.56,.46,STONE_GREY,STONE)
			rod(Vector3(.4*d,1.49,z),Vector3(.61*d,1.16,-.25),.14,IVORY,STONE)
		band(0.,z,.83,.49,.82,STONE_GREY,STONE)
		band(0.,z,1.64,.39,.58,IVORY,STONE)
		band(0.,z,2.19,.43,.15,BRONZE,METAL)
		stone(Vector3(0.,2.33,z),Vector3(.4,.21,.4),BRASS,METAL,10)
		for d:float in S:jewel(d*.16,2.04,-.23,.05,DARK,STONE)
		var braids:=6 if i==0 else 7
		for j in braids:
			var x:float=(j-.5*(braids-1))*.116
			var end:=Vector3(x,.91+absf(x),-.087)
			rod(Vector3(x*.87,1.89,-.24),end,.058,BRASS,METAL,6,.035)
			jewel(end.x,end.y,end.z,.048,ROSE)
		box(.60,1.12,-.21,.32,.11,.28,IVORY,STONE)
		if i==1 and n==3:jewel(.675,1.174,-.21,.092,ROSE,LIGHT)
		if i==2 or side==1:
			frame.origin=Vector3(.61,1.36,-.21)
			if side==1:frame.basis=Basis(Z,1.22)
			hammer()
		elif i==0 or side==0:
			frame.origin=Vector3(-.5,1.31,-.08)
			comb()
		return finish()
