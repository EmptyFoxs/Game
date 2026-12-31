extends RefCounted

const ID:=172
const REGION:=21
const KEY:=688
const TRACE:=689
const SITES:=["cloak172_rack","cloak172_coals","cloak172_astra","cloak172_buckle","cloak172_bait","cloak172_weight"]
const SPOTS:=[Vector2(2.64,4.81),Vector2(-5.53,2.02),Vector2(5.37,-1.43)]
const AFTER:=[
	"Астра кутается в сухой плащ. Камешек из складки — кристалл Демонической Души.",
	"Подкладка распорота. В чаше звенят кристаллы. За упавшим в воду камнем нырнула крылатая тень."
]
const SIGNS:=[
	"Зверёк спит в корзине кузнеца. Его зубы оставили метку на шве подола.",
	"Пряжка выдержала три гири. Кузнец оставил её на ремне у горна."
]
# 1–2 are the washed and dried cloak. 3–5 orient the lining over the bowl.
# Save elapsed tenths in the same profile as the work, not in the mesh.
const HEAT:=10
const DRY:=31
const SCORCH:=60

static func valid(k:int,n:int)->bool:
	if k==KEY:return n in [0,1,2,3,4,5] or (n>=HEAT and n<SCORCH)
	return k==TRACE and n>=0 and n<=6

static func job(s)->int:return TRACE if s.tracing else KEY
static func stage(s,k:int=KEY)->int:return s.witness.progress.get(k,0)
static func live(s)->bool:
	return s.active and s.current()==ID and not s.receipt and not s.oath and not s.scout and not s.ready() and not s.witness.history.has(job(s))

static func room(l)->int:
	if not l.active or l.region!=REGION:return -1
	if l.kind=="forge" and l.sites.has("forge"):return TRACE
	if l.kind=="dungeon" and not l.level and not l.vault and not l.annex and l.sites.has_all(["exit","chest"]):return KEY
	return -1

static func hint(s)->String:
	var n:=stage(s,job(s))
	if s.tracing:
		if n>=3:
			if n==6:return "Три гири на ремне. Замкни пряжку. Четвёртая сорвёт ремень."
			return "На ремне %d из трёх гирь. Подвесь ещё одну."%(n-3)
		return ["У кузнеца возьми приманку для зверька или закрепи ремень на стойке с гирями.","Заманивай зверька крошками от пряжки.","Зверёк выбрался. Отнеси его к корзине с кормом."][n]
	var l=s.g.locals
	if room(l)!=KEY or not l.done("chest"):return "Достань мокрый плащ из сундука на первом ярусе Пенного причала."
	if n>=DRY:return "Пар исчез! Сними плащ с жаровни, пока не пошёл дым."
	if n>=HEAT:return "Суши над углями. Сними плащ, когда исчезнет пар."
	return ["Отожми плащ на стойке или возьми у Астры чашу для тайника.",
		"Развесь отжатый плащ над жаровней.",
		"Плащ сухой. Укрой Астру.",
		"На стойке поверни подкладку к чаше. Звенит подол.",
		"У чаши ворот. Поверни плащ на стойке ещё раз.",
		"Подол над чашей! Возьми у жаровни горячий нож и распори шов."][n]

static func route(l)->String:
	var s=l.g.saga
	if not live(s) or room(l)!=job(s) or not l.sites.has(SITES[3 if s.tracing else 0]):return ""
	var n:=stage(s,job(s))
	if s.tracing:return SITES[[4,3,4,5,5,5,3][n]]
	if not l.done("chest"):return "chest"
	if n>=HEAT:return SITES[1]
	return SITES[[0,1,2,0,0,1][n]]

static func positions(l)->Array[Vector2]:
	var anchors:=[l.sites.chest.pos,l.data.start,l.sites.exit.pos]
	for order in [[0,1,2],[0,2,1],[1,0,2],[1,2,0],[2,0,1],[2,1,0]]:
		var p:Array[Vector2]=l.g.saga.witness.Lock148.around(l,[anchors[order[0]],anchors[order[1]],anchors[order[2]]],SITES)
		if p.size()==3:return p
	return []

static func titles(k:int,n:int,side:int)->Array:
	if k==TRACE:
		if side>=0:return ["Следы зубов" if not side else "Испытанная пряжка","Корзина","Гири"]
		var buckle:="Подманить" if n==1 else ("Замкнуть пряжку" if n==6 else "Пряжка Астры")
		var stand:="Добавить гирю · %d"%(n-3) if n>=3 else ("Стойка с гирями" if n==2 else "Закрепить ремень")
		return [buckle,"Посадить в корзину" if n==2 else "Взять крошки",stand]
	if side>=0:return ["Пустая стойка" if not side else "Вскрытый шов","Угли","Астра в плаще" if not side else "Чаша с кристаллами"]
	var heat:="Развесить плащ" if n==1 else "Жаровня"
	if n>=HEAT:heat="Снять сухой плащ" if n>=DRY else "Снять сырым"
	elif n>=3:heat="Распороть шов"
	var rack:="Отжать плащ" if not n else "Стойка"
	var astra:="Укрыть Астру" if n==2 else "Астра"
	if n in [3,4,5]:
		rack="Повернуть плащ"
		astra="Вернуть чашу"
	elif n<=1:astra="Взять чашу"
	return [rack,heat,astra]

static func install(l):
	var k:=room(l)
	if k<0:return
	var s=l.g.saga
	var side:int=s.witness.history.get(k,[REGION,l.kind,-1])[2]
	var start:=3 if k==TRACE else 0
	var keys:=SITES.slice(start,start+3)
	if side<0 and (s.current()!=ID or not s.active):return
	var n:=stage(s,k)
	var mark:=(HEAT if n>=HEAT and n<DRY else mini(n,DRY))+100*(side+1)
	if l.sites.has_all(keys) and l.sites[keys[0]].state==mark:return
	var points:Array=[]
	if not l.sites.has_all(keys):
		points=SPOTS if k==TRACE else positions(l)
		if points.size()!=3:return
	var labels:=titles(k,n,side)
	for i in 3:
		var key:String=keys[i]
		if not l.sites.has(key):
			var part:=MeshInstance3D.new()
			part.name=key
			part.material_override=l.streets._material._material if k==TRACE else l.hollows._material
			part.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			part.position=Vector3(points[i].x,0.,points[i].y)
			l.root.add_child(part)
			l.sites[key]={"node":part,"key":key,"pos":points[i],"elapsed":0.}
		var item:Dictionary=l.sites[key]
		item.state=mark
		item.title=labels[i]
		item.node.mesh=Art.new().build(start+i,n,side)

static func tick(l,dt:float):
	if room(l)!=KEY or not l.sites.has(SITES[1]):return
	var s=l.g.saga
	var n:=stage(s)
	if n<HEAT or s.tracing or not live(s):return
	var rack:Dictionary=l.sites[SITES[1]]
	rack.elapsed+=dt
	var ticks:=floori(rack.elapsed*10.)
	if ticks<=0:return
	rack.elapsed-=.1*ticks
	if n+ticks>=SCORCH:
		s.witness.progress.erase(KEY)
		l.g.note("Пошёл дым! Астра окунула плащ в воду. Снова отожми ткань.",6.)
		install(l)
		l.g.save_game()
		return
	s.witness.progress[KEY]=n+ticks
	if n<DRY and n+ticks>=DRY:
		l.g.note(hint(s),4.)
		install(l)

static func use(l,key:String):
	var i:=SITES.find(key)
	var k:=room(l)
	if i<0 or k<0 or (i>=3)!=(k==TRACE) or not l.near(key) or l.g.hp<=0. or l.danger():return
	var s=l.g.saga
	var history:Dictionary=s.witness.history
	var results:=SIGNS if k==TRACE else AFTER
	if history.has(k):
		l.g.note(results[history[k][2]],6.)
		return
	if not live(s) or job(s)!=k or (k==KEY and not l.done("chest")):
		if live(s):l.g.note(hint(s),5.)
		return
	var n:=stage(s,k)
	var side:=-1
	var msg:=""
	match i:
		0:
			if not n:n=1
			elif n==3:n=5 if history.get(TRACE)==[REGION,"forge",0] else 4
			elif n in [4,5]:n=9-n
		1:
			if n==1:
				l.sites[key].elapsed=0.
				n=HEAT
			elif n>=HEAT:n=2 if n>=DRY else 1
			elif n==5:side=1
			elif n in [3,4]:msg="Нож у воротника. Отложи его и поверни к чаше нижний край плаща."
		2:
			if n==2:side=0
			elif n in [0,1]:n=3
			elif n in [3,4,5]:n=0
		3:
			if n==1:n=2
			elif n==6:side=1
		4:
			if n==2:side=0
			else:n=1
		5:
			if n==6:
				n=0
				msg="Ремень соскользнул. Закрепи его снова или попробуй выманить зверька."
			elif n!=2:n=3 if n<3 else n+1
	if side>=0:
		s.witness.progress.erase(k)
		history[k]=[REGION,l.kind,side]
		if k==KEY:s.signal_event("chest",REGION,"")
		else:s.signal_event("room",REGION,"forge")
		msg=results[side]
	else:
		if n:s.witness.progress[k]=n
		else:s.witness.progress.erase(k)
		if msg.is_empty():msg=hint(s)
	install(l)
	l.g.note(msg,6.)
	l.g.trail.speech.say(l.g.trail,msg,"Астра")
	l.g.save_game()
	if side>=0 and s.ready():s.open()

class Art extends "res://craft24/geometry.gd":
	func build(i:int,n:int,side:int)->Mesh:
		rng.seed=1720+i
		var blue:=Color("267a91")
		var red:=Color("ec4c33")
		match i:
			0,1:
				for d:float in S:box(.56*d,.72,0.,.1,1.44,.1,OAK,WOOD)
				box(0.,1.41,0.,1.32,.11,.12,OAK,WOOD)
				if i==1:
					band(0.,0.,0.,.55,.32,IRON,METAL,9)
					for j in 5:stone(X*(j-2)*.16+U*.32,Vector3(.12,.16,.14),red,STONE,7)
					if n>=HEAT and n<DRY:
						for j in 4:stone(X*(j-2)*.21+U*(1.72+.18*(j%2)),Vector3(.09,.17,.07),IVORY,CLOTH,6)
				if (i==1 and n>=HEAT) or (i==0 and side!=0 and n<HEAT and n!=2):
					for j in 5:box((j-2)*.18,1.,.12+.045*(j%2),.19,.91,.09,blue,CLOTH)
					if n>=3 or side==1:box(0.,1.36 if n==4 else .59,.22,.85,.08,.08,BRASS,METAL)
				if not i and n in [3,4,5]:
					band(0.,.29,0.,.32,.26,BRASS,METAL,9)
					if n==5:stone(U*.34+Z*.25,Vector3(.09,.12,.08),red,STONE,5)
			2:
				var mantle:=blue if side==0 else IVORY
				ring(0.,0.,.07,.37,.92,.22,mantle,CLOTH,10)
				ring(0.,0.,.92,.22,1.17,.32,mantle,CLOTH,10)
				ring(0.,0.,1.17,.32,1.27,.12,mantle,CLOTH,10)
				band(0.,0.,.82,.25,.09,OAK,WOOD,10)
				band(0.,0.,1.18,.33,.045,BRASS,METAL,10)
				if side==0:
					for j in 5:rod(U*1.2-X*(j-2)*.123-Z*.17,U*.17-X*(j-2)*.174-Z*.38,.11,blue,CLOTH,6)
					jewel(.08,1.19,.33,.09,red)
				stone(U*1.44,Vector3(.24,.26,.21),BRONZE,CLOTH,9)
				stone(U*1.6,Vector3(.28,.17,.25),OAK,CLOTH,8)
				for d:float in S:rod(U*1.17+X*d*.27,U*.92+X*d*.4+Vector3(0.,0.,.29),.103,blue,CLOTH,7)
				if n not in [3,4,5] and side!=0:band(.52,.25,0.,.28,.24,BRASS,METAL,9)
				if side==1:
					for j in 3:stone(X*(.36+j*.15)+Vector3(0.,.37,.25),Vector3(.1,.2,.09),red,STONE,5)
			3,4,5:
				band(0.,0.,0.,.51,.84,OAK,WOOD,9)
				if i==3:
					for d:float in S:
						box(.28*d,1.12,0.,.07,.68,.09,BRASS,METAL)
						box(0.,1.12+.3*d,0.,.6,.08,.08,BRASS,METAL)
					rod(U*1.12-X*.28,U*1.05+X*.1,.04,IRON,METAL)
				if i==4:
					band(0.,0.,.84,.41,.29,BRONZE,WOOD,10)
					if side==0:
						stone(U*1.16,Vector3(.25,.17,.18),IVORY,CLOTH,7)
						for d:float in S:rod(U*1.24+X*.12*d,U*1.48+X*.2*d,.055,IVORY,CLOTH)
				if i==5:
					box(0.,1.24,0.,.1,.93,.1,IRON,METAL)
					for j in (3 if side==1 else maxi(0,n-3)):band(0.,0.,.84+j*.21,.29,.18,IRON,METAL,8)
		return finish()
