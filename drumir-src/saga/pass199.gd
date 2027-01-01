extends RefCounted

const ID:=199
const REGION:=17
const KEY:=796
const TRACE:=797
const SITES:=["pass199_fang","pass199_horn","pass199_tail","pass199_scale","pass199_tents"]
const ARC:=[Vector2(-1.25,0.),Vector2(0.,1.25),Vector2(1.25,0.)]
const AFTER:=[
	"Обе пары под навесом. Щиты остались у зубов хранителя.",
	"Хранитель ушёл на зов рога. За последней семьёй натянули сеть."
]
const SIGNS:=[
	"Палатки отнесли за гребень. У ряда щитов теперь больше места.",
	"По дуге Тянь-Лун облетит лагерь. Сеть можно ставить без спешки."
]

static func valid(k:int,n:int)->bool:return k in [KEY,TRACE] and n>=0 and n<=4
static func stage(s,k:int=KEY)->int:return s.witness.progress.get(k,0)
static func result(s,k:int)->int:return s.witness.history.get(k,[REGION,"",-1])[2]
static func job(s)->int:return TRACE if s.tracing else KEY
static func applies(s)->bool:return s.current()==ID and not s.oath and not s.scout
static func live(s)->bool:return applies(s) and s.active and not s.receipt and not s.ready() and result(s,job(s))<0

static func room(l)->bool:
	return l.active and l.region==REGION and l.kind=="dungeon" and not l.level and not l.vault and not l.annex and l.sites.has_all(["exit","secret","chest"])

static func city(l)->bool:
	return l.active and l.region==REGION and l.kind=="city" and l.sites.has("exit")

static func hint(s)->String:
	if s.tracing:
		return ["У стены Долины найди чешую Тянь-Луна. Оцени размах крыла.",
			"Отнеси чешую к палаткам. Или прочерти дугу у стены от левой метки.",
			"Не срезай через чешую. Веди дугу к золотой метке посередине.",
			"Доведи дугу до правой метки.",
			"Отдай чешую проводнику у палаток. Покажи ему дугу полёта."][stage(s,TRACE)]
	if not room(s.g.locals):return "Спустись на первый ярус Провала Страха к нижней тропе."
	return ["Подними щиты у пасти хранителя или вымани зверя звуком рога.",
		"Встань на левый щит у пасти. Прикрой первую пару до укуса.",
		"Перейди на правый щит. Не сходи до второго укуса.",
		"Хранитель пошёл на звук. Пропусти всю колонну у его пасти.",
		"Беги к сетям в конце тропы. Перекрой ход до возвращения зверя!"][stage(s)]

static func route(l)->String:
	var s=l.g.saga
	if not live(s) or l.region!=REGION or not l.active:return ""
	if s.tracing:
		if not city(l):return "exit"
		return SITES[4 if stage(s,TRACE) in [1,4] else 3]
	if city(l):return "dungeon"
	if not room(l):return "exit"
	return SITES[2 if stage(s)==4 else 0]

static func positions(l)->Array[Vector2]:
	return l.g.saga.witness.Lock148.around(l,[l.sites.secret.pos,l.data.start,l.sites.chest.pos],SITES)

static func install(l):
	var street:=city(l)
	if not street and not room(l):return
	var s=l.g.saga
	var k:=TRACE if street else KEY
	var side:=result(s,k)
	if side<0 and (s.current()!=ID or not s.active):return
	var n:=stage(s,k)
	var names:=["Поднять щиты","Выманить зверя","Сеть","Снять чешую","Палатки"]
	if street:
		if side>=0:
			names[3]="Изгиб крыла"
			names[4]="Свободный гребень" if not side else "Безопасная дуга"
		elif n>0:
			names[3]="Начать дугу заново" if n>1 else "Чертить дугу"
			names[4]="Показать дугу" if n==4 else "Свернуть лагерь"
	else:
		if side>=0:
			names[0]="Путь под щитами" if not side else "Пустая пасть"
			names[1]="Умолкший рог"
			names[2]="Семьи под навесом" if not side else "Крепкая сеть"
		elif n in [1,2]:names[0]="Влево!" if n==1 else "Вправо!"
		elif n==3:names[0]="Пустить колонну"
		elif n==4:
			names[0]="Скорее к сети!"
			names[2]="Натянуть сеть"
	var points:Array=[]
	if not street and not l.sites.has_all(SITES.slice(0,3)):
		points=positions(l)
		if points.size()!=3:return
	for i in ([3,4] if street else [0,1,2]):
		var key:String=SITES[i]
		if not l.sites.has(key):
			var p:Vector2=s.witness.Ribbon190.place(l,5 if i==3 else 0) if street else points[i]
			if not p.is_finite():continue
			var node:=MeshInstance3D.new()
			node.name=key
			node.position=Vector3(p.x,0.,p.y)
			node.material_override=l.streets._material._material if street else l.hollows._material
			node.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			l.root.add_child(node)
			l.sites[key]={"node":node,"key":key,"pos":p,"state":-1,"elapsed":0.,"limit":0.,"parts":[]}
			if i==0:
				var paint:=StandardMaterial3D.new()
				paint.vertex_color_use_as_albedo=true
				for j in 3:
					var part:=MeshInstance3D.new()
					node.add_child(part)
					part.cast_shadow=node.cast_shadow
					part.material_override=paint
					part.mesh=Art.new().part(j)
					l.sites[key].parts.append(part)
		var item:Dictionary=l.sites[key]
		var mark:=n+10*(1+side)
		if item.state==mark:continue
		item.state=mark
		item.title=names[i]
		item.elapsed=0.
		item.node.mesh=Art.new().build(i,n,side)
		if i==0:
			item.parts[0].visible=side!=1 and n not in [3,4]
			item.parts[0].position=Vector3(0.,1.43,-.29)
			for j in 2:
				item.parts[j+1].position=Vector3((j*2-1)*.48,.04,-.67)
				item.parts[j+1].visible=side<0 and n!=4 and not (j==0 and n==2)
	# Estimate the escape window along the walkable route, not through walls.
	if not street and n==4 and side<0:
		var gate:Dictionary=l.sites[SITES[0]]
		if gate.limit<=0.:
			var last:Vector2=gate.pos
			var distance:=0.
			for step:Vector2 in l.nav.plan(last,l.sites[SITES[2]].pos):
				distance+=last.distance_to(step)
				last=step
			gate.limit=distance/3.8+(8. if result(s,TRACE)==1 else 4.)

static func change(l,n:int,line:=""):
	var s=l.g.saga
	s.witness.progress[job(s)]=n
	install(l)
	l.g.note(line if line!="" else hint(s),6.)
	l.g.save_game()

static func finish_job(l,side:int):
	var s=l.g.saga
	var k:=job(s)
	s.witness.progress.erase(k)
	s.witness.history[k]=[REGION,l.kind,side]
	if k==KEY:s.signal_event("boss",REGION,"dungeon")
	else:s.signal_event("gather",REGION,"")
	install(l)
	var line:String=AFTER[side] if k==KEY else SIGNS[side]
	l.g.note(line,6.)
	l.g.trail.speech.say(l.g.trail,line,"Тянь-Лун")
	l.g.save_game()
	if s.ready():s.open()

static func tick(l,dt:float):
	if not l.active or l.region!=REGION or l.g.page!="" or l.g.hp<=0.:return
	var s=l.g.saga
	if not live(s):return
	var n:=stage(s,job(s))
	if s.tracing:
		if not city(l) or not l.sites.has(SITES[3]) or n not in [1,2,3]:return
		var delta:Vector2=l._pos()-l.sites[SITES[3]].pos
		if n>1 and (delta.length()<.49 or delta.length()>2.12):
			change(l,1,"Мел сорвался. От левой метки веди дугу вокруг чешуи.")
		elif delta.distance_to(ARC[n-1])<.36:change(l,n+1)
		return
	if not room(l) or not l.sites.has(SITES[0]) or l.danger():return
	var gate:Dictionary=l.sites[SITES[0]]
	if n in [1,2]:
		var hold:=Vector2(-.48 if n==1 else .48,.38)
		var covered:bool=l._pos().distance_to(gate.pos+hold)<(.49 if result(s,TRACE)==0 else .39)
		var interval:=2.8 if result(s,TRACE)!=0 else 3.5
		gate.elapsed+=dt
		var fraction:=clampf(gate.elapsed/interval,0.,1.)
		gate.parts[0].position=Vector3(hold.x,1.61-.87*pow(fraction,4.),.36*fraction)
		gate.parts[n].position.z=lerpf(-.67,.51,fraction)
		gate.title=("Держи щит!" if covered else ("Влево!" if n==1 else "Вправо!"))+" "+str(ceili(interval-gate.elapsed))
		if fraction>=1.:
			if not covered:
				l.g.sound.play("hit")
				change(l,0,"Хранитель разогнал строй. Собери обе пары заново или возьми рог.")
			elif n==1:
				l.g.sound.play("parry")
				change(l,2)
			else:finish_job(l,0)
	elif n==4:
		gate.elapsed+=dt
		l.sites[SITES[2]].title="Натянуть сеть · "+str(maxi(0,ceili(gate.limit-gate.elapsed)))
		if gate.elapsed>=gate.limit:
			gate.limit=0.
			change(l,0,"Зверь вернулся. Колонна отступила под скалу. Позови его снова.")

static func use(l,key:String):
	var i:=SITES.find(key)
	if i<0 or not (city(l) if i>=3 else room(l)) or not l.near(key) or l.g.hp<=0. or l.danger():return
	var s=l.g.saga
	var k:=TRACE if i>=3 else KEY
	var side:=result(s,k)
	if side>=0:
		l.g.note(SIGNS[side] if k==TRACE else AFTER[side],6.)
		return
	if not live(s) or job(s)!=k:return
	var n:=stage(s,k)
	match i:
		0:
			if n==0:change(l,1)
			elif n==3:change(l,4)
			else:l.g.note(hint(s),4.)
		1:
			l.g.sound.play("echo")
			change(l,3)
		2:
			if n==4:finish_job(l,1)
			else:l.g.note(hint(s),5.)
		3:change(l,1)
		4:
			if n in [1,4]:finish_job(l,int(n==4))
			else:l.g.note(hint(s),5.)

class Art extends "res://craft24/geometry.gd":
	func part(i:int)->Mesh:
		if i==0:
			stone(Vector3.ZERO,Vector3(.56,.42,.47),PINE,STONE,11)
			stone(.4*Z-U*.11,Vector3(.47,.22,.39),PINE,STONE,9)
			for a:float in S:
				jewel(a*.29,.06,.46,.081,FIRE,LIGHT)
				rod(Vector3(.34*a,.15,0.),Vector3(.62*a,.53,-.46),.12,IVORY,STONE,7,.014)
				rod(Vector3(.31*a,-.17,.57),Vector3(.3*a,-.54,.62),.07,IVORY,STONE,6,.009)
		else:
			for a:float in S:
				var x:=a*.175
				ring(x,0.,.08,.154,.49,.093,ROSE if i==1 else WATER_BLUE,CLOTH,7)
				stone(Vector3(x,.57,0.),Vector3(.103,.117,.114),IVORY,STONE,8)
		return finish()

	func build(i:int,n:int,side:int)->Mesh:
		match i:
			0:
				for a:float in S:
					stone(Vector3(a*.84,.61,-.61),Vector3(.27,.86,.45),STONE_GREY,STONE,8)
					band(.48*a,.38,.05,.32,.06,BRASS if n==(1 if a<0 else 2) or side==0 else IRON,METAL)
					if side==0:box(a*.49,.54,.24,.74,.86,.12,BRONZE,METAL)
			1:
				for a:float in S:rod(Vector3(a*.34,0.,0.),Vector3(0.,.92,0.),.082,OAK,WOOD)
				stem([Vector3(-.53,1.21,0.),Vector3(-.3,.83,0.),Vector3(.15,.89,0.),Vector3(.61,1.24,0.)],[.04,.11,.19,.33],IVORY,STONE,9)
			2:
				for a:float in S:box(.79*a,.83,0.,.12,1.66,.12,BEAM,WOOD)
				for j in 6:
					var height:=.19+j*(.24 if side==1 else .046)
					rod(Vector3(-.8,height,0.),Vector3(.8,height,0.),.026,OAK,WOOD)
					if side==1:rod(Vector3(-.75+j*.28,.1,0.),Vector3(-.75+j*.28,1.48,0.),.025,IVORY,CLOTH)
				if side==0:flag(-.8,1.63,0.,.67,.38,ROSE)
			3:
				for j in 4:
					stone(Vector3(.0,.27+j*.13,-.18*j),Vector3(.55-j*.08,.14,.52),WATER_BLUE,METAL,9)
				if n or side==1:
					for j in 3:
						var p:Vector2=ARC[j]
						band(p.x,p.y,.05,.24,.05,BRASS if j==n-1 else IVORY,METAL)
						if j and (j<n-1 or side==1):rod(Vector3(ARC[j-1].x,.07,ARC[j-1].y),Vector3(p.x,.07,p.y),.041,IVORY,CLOTH)
			4:
				for a:float in S:
					var z:=.71*a if side==0 else .0
					for b:float in S:
						rod(Vector3(a*.51+b*.45,0.,z),Vector3(a*.51,.91,z),.069,OAK,WOOD)
						face([Vector3(a*.51,.91,z-.46),Vector3(a*.51,.91,z+.46),Vector3(a*.51+b*.45,0.,z+.46),Vector3(a*.51+b*.45,0.,z-.46)],IVORY,CLOTH)
		return finish()
