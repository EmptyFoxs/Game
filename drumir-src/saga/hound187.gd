extends RefCounted

const ID:=187
const REGION:=25
const KEY:=748
const TRACE:=749
const SITES:=["hound187_dog","hound187_trap","hound187_brush"]
const AFTER:=[
	"Уборщик в ловушке. Белка скребёт дверь. За ней стучат копыта.",
	"Уборщик крутится над приманкой. Белка нашла дверь единорога."
]
const SIGNS:=[
	"Белка узнала запах хозяина. Для поиска хватит одного вдоха.",
	"Щетина тормозит вал. Поймать уборщика в пазу стало легче."
]

static func valid(k:int,n:int)->bool:
	return n>=0 and ((k==KEY and n<=5) or (k==TRACE and n<=1))

static func stage(s,k:int=KEY)->int:return s.witness.progress.get(k,0)
static func job(s)->int:return TRACE if s.tracing else KEY
static func live(s)->bool:
	return s.active and s.current()==ID and not s.receipt and (s.tracing or not s.oath) and not s.scout and not s.ready() and not s.witness.history.has(job(s))

static func room(l)->bool:
	return l.active and l.region==REGION and l.kind=="dungeon" and not l.level and not l.vault and not l.annex and l.sites.has_all(["exit","secret","chest"])

static func hint(s)->String:
	var l=s.g.locals
	if s.tracing:
		if not room(l) or not l.done("chest"):return "Вскрой сундук на первом ярусе Ледяных катакомб."
		if not stage(s,TRACE):return "Вытяни ткань из щётки возле сундука."
		return "Дай ткань Белке или замедли вал тряпкой у паза."
	if not room(l) or not l.done("secret"):return "Подними решётку на первом ярусе Ледяных катакомб."
	return ["Взведи ловушку у паза или позови Белку.",
		"Зажми вал, когда уборщик в центре паза.",
		"Дай Белке взять уцелевший след.",
		"У щётки набери комок шерсти для приманки.",
		"Высыпь шерсть в паз уборщика.",
		"Стой рядом с Белкой, пока она не возьмёт след."][stage(s)]

static func route(l)->String:
	var s=l.g.saga
	if not live(s) or l.region!=REGION or not l.active:return ""
	if l.kind=="city":return "dungeon"
	if not room(l):return "exit"
	if s.tracing:
		if not l.done("chest"):return "chest"
		return SITES[0 if stage(s,TRACE) else 2]
	if not l.done("secret"):return "secret"
	return SITES[[1,1,0,2,1,0][stage(s)]]

static func install(l):
	if not room(l):return
	var s=l.g.saga
	var main:int=s.witness.history.get(KEY,[REGION,l.kind,-1])[2]
	var trace:int=s.witness.history.get(TRACE,[REGION,l.kind,-1])[2]
	if main<0 and trace<0 and (s.current()!=ID or not s.active):return
	var points:Array=[]
	if not l.sites.has_all(SITES):
		points=s.witness.Lock148.around(l,[l.data.start,l.sites.secret.pos,l.sites.chest.pos],SITES)
		if points.size()!=3:return
	var n:=stage(s)
	var t:=stage(s,TRACE)
	var names:=["Позвать Белку","Взвести капкан","Щётка"]
	if main>=0:
		names[0]="След к двери"
		names[1]="Вал зажат" if not main else "Приманка"
	elif n==2:names[0]="Взять след"
	elif n==3:names[2]="Набрать шерсть"
	elif n==4:names[1]="Высыпать шерсть"
	if trace>=0 and n!=3:names[2]="Запах хозяина" if not trace else "Вал замедлен"
	if s.current()==ID and s.tracing and trace<0:
		names=["Дать ткань","Затормозить","Без ткани" if t else "Достать ткань"]
	for i in 3:
		var key:String=SITES[i]
		if not l.sites.has(key):
			var p:Vector2=points[i]
			var obj:=MeshInstance3D.new()
			obj.name=key
			obj.position=Vector3(p.x,0.,p.y)
			obj.material_override=l.hollows._material
			obj.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			l.root.add_child(obj)
			l.sites[key]={"node":obj,"pos":p,"key":key,"state":-1,"phase":0.,"nose":0.,"aligned":false}
			if i==1:
				var drum:=MeshInstance3D.new()
				obj.add_child(drum)
				drum.mesh=Art.new().drum()
				drum.material_override=obj.material_override
				drum.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
				l.sites[key].drum=drum
		var item:Dictionary=l.sites[key]
		item.title=names[i]
		var mark:=n+t*10+(main+1)*100+(trace+1)*1000
		if item.state==mark:continue
		item.state=mark
		item.node.mesh=Art.new().build(i,main,t>0 or trace>=0)
		item.phase=0.
		item.aligned=false
		item.nose=0.
		if i==1:item.drum.position.x=0. if main==0 or n==2 else .6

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
	s.signal_event("secret" if k==KEY else "chest",REGION,"")
	install(l)
	var line:String=AFTER[side] if k==KEY else SIGNS[side]
	l.g.note(line,6.)
	l.g.trail.speech.say(l.g.trail,line,"Стас")
	l.g.save_game()
	if s.ready():s.open()

static func tick(l,dt:float):
	if not room(l) or l.g.page!="" or not l.sites.has_all(SITES):return
	var s=l.g.saga
	if not live(s) or s.tracing or not l.done("secret"):return
	var n:=stage(s)
	var help:int=s.witness.history.get(TRACE,[REGION,l.kind,-1])[2]
	var trap:Dictionary=l.sites[SITES[1]]
	if n!=2:
		trap.phase=fmod(trap.phase+dt*(.72 if help==1 else 1.37),TAU)
		trap.drum.rotation.y=trap.phase*3.
		trap.drum.position.x=.59*cos(trap.phase) if n!=5 else .6
		if n==1:
			trap.aligned=absf(trap.drum.position.x)<(.35 if help==1 else .24)
			trap.title="Зажать вал!" if trap.aligned else "Ждать у паза"
	if n==5:
		var dog:Dictionary=l.sites[SITES[0]]
		if l.near(SITES[0]) and not l.danger():dog.nose=minf(1.,dog.nose+dt*(1.4 if help==0 else .4))
		else:dog.nose=0.
		dog.title="К двери!" if dog.nose>=1. else "Нюх · %d%%"%int(dog.nose*100)

static func use(l,key:String):
	var i:=SITES.find(key)
	if i<0 or not room(l) or not l.near(key) or l.g.hp<=0. or l.danger():return
	var s=l.g.saga
	if not live(s):
		var k:=TRACE if i==2 else KEY
		if s.witness.history.has(k):
			var side:int=s.witness.history[k][2]
			l.g.note(AFTER[side] if k==KEY else SIGNS[side],6.)
		return
	var n:=stage(s,job(s))
	if s.tracing:
		if not l.done("chest"):l.g.note(hint(s),6.)
		elif i==2 and not n:advance(l,1)
		elif i<2 and n==1:finish_job(l,i)
		else:l.g.note(hint(s),6.)
	elif not l.done("secret"):l.g.note(hint(s),6.)
	elif i==0 and n==2:finish_job(l,0)
	elif i==0 and n==5 and l.sites[key].nose>=1.:finish_job(l,1)
	elif i==0 and n in [0,1]:advance(l,3)
	elif i==1 and n in [0,3]:advance(l,1)
	elif i==1 and n==1 and l.sites[key].aligned:advance(l,2)
	elif i==2 and n==3:advance(l,4)
	elif i==1 and n==4:advance(l,5)
	else:l.g.note(hint(s),6.)

class Art extends "res://craft24/geometry.gd":
	func drum()->Mesh:
		band(0.,0.,.25,.32,.41,BRONZE,METAL)
		band(0.,0.,.67,.27,.09,BRASS,METAL)
		for j in 10:
			var v:=X.rotated(U,j*TAU/10.)
			rod(v*.19+U*.31,v*.43+U*.11,.064,SOOT,CLOTH,6)
		jewel(0.,.5,.31,.115,ROSE)
		return finish()

	func build(i:int,main:int,bare:bool)->Mesh:
		rng.seed=1870+i
		match i:
			0:
				for a:float in S:
					for b:float in S:rod(Vector3(.31*a,.1,.15*b),Vector3(.25*a,.53,.14*b),.093,IVORY,CLOTH,7)
				stone(U*.61,Vector3(.6,.28,.24),IVORY,CLOTH,17)
				rod(Vector3(-.39,.66,0.),Vector3(-.84,.99,0.),.085,IVORY,CLOTH,7)
				stone(Vector3(.43,.86,.05),Vector3(.29,.31,.26),IVORY,CLOTH,17)
				for d:float in S:
					rod(Vector3(.36,1.,.14*d),Vector3(.26,1.36,.21*d),.101,OAK,CLOTH,6)
					jewel(.59,.93,.19*d,.045,SOOT)
				rod(Vector3(.51,.84,.05),Vector3(.78,.79,.18),.114,IVORY,CLOTH,7)
				jewel(.78,.79,.18,.09,SOOT)
				band(.33,0.,.66,.28,.103,ROSE if main<0 else BRASS,METAL)
			1:
				box(0.,.07,0.,1.83,.12,.73,BEAM,WOOD)
				for d:float in S:
					box(0.,.18,d*.36,1.81,.11,.087,BRONZE,METAL)
					box(0.,.35,d*.36,.086,.53,.083,BRASS,METAL)
				if main==0:box(0.,.81,0.,.23,.09,.82,IRON,METAL)
				if main==1:band(.6,0.,.12,.39,.11,IVORY,CLOTH)
			2:
				band(0.,0.,.05,.38,.63,BEAM,WOOD)
				rod(U*.69,U*1.68+X*.29,.076,OAK,WOOD,7)
				box(.26,1.42,0.,.76,.19,.32,BRONZE,METAL)
				for j in 7:box(.062+.09*j,1.23,0.,.061,.29,.24,IVORY,CLOTH)
				if not bare:box(.42,1.12,.14,.18,.51,.09,ROSE,CLOTH)
		return finish()
