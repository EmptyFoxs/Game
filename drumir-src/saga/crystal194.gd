extends RefCounted

const ID:=194
const REGION:=25
const KEY:=776
const TRACE:=777
const SITES:=["crystal194_fork","crystal194_bow","crystal194_stern","crystal194_grille"]
const AFTER:=[
	"Стопор держит рычаг. Створки разошлись, и первая ладья прошла под причалом.",
	"Два груза на тягах. Теперь створ раскрывается сам под весом каждой ладьи."
]
const SIGNS:=[
	"Химеры бросились за звоном в пустую галерею. Рычаг больше не дрожит от их ударов.",
	"Щели забиты инеем. Химеры ушли, а замёрзший трос подхватит второй груз."
]

static func valid(k:int,n:int)->bool:
	return n>=0 and ((k==KEY and n<=7) or (k==TRACE and n<=4))

static func stage(s,k:int=KEY)->int:return s.witness.progress.get(k,0)
static func result(s,k:int)->int:return s.witness.history.get(k,[REGION,"dungeon",-1])[2]
static func job(s)->int:return TRACE if s.tracing else KEY
static func applies(s)->bool:return s.current()==ID and (s.tracing or not s.oath) and not s.scout
static func live(s)->bool:return applies(s) and s.active and not s.receipt and not s.ready() and result(s,job(s))<0

static func room(l)->bool:
	return l.active and l.region==REGION and l.kind=="dungeon" and not l.level and not l.vault and not l.annex and l.sites.has_all(["exit","secret","chest"])

static func hint(s)->String:
	if s.tracing:
		if not room(s.g.locals):return "В Белом дозоре спустись на первый ярус катакомб. Прислушайся к скрежету под настилом."
		return ["В Ледяных катакомбах ударь в гонг у решётки стока или набери иней у хрустального створа.",
			"У гонга дождись двух пар глаз за прутьями. Ударь ещё раз, чтобы увести обеих Химер.",
			"Закупорь инеем обе щели под грузами. Начать можно с любой.",
			"Забей инеем кормовую щель, пока твари не вернулись.",
			"Иней остался для носовой щели."][stage(s,TRACE)]
	var l=s.g.locals
	if not room(l) or not l.done("secret"):return "В Белом дозоре спустись на первый ярус Ледяных катакомб. Подними решётку."
	return ["Под причалом качни рычаг или сними противовес с любой тяги.",
		"Жди, пока створки сойдутся у золотых рисок. Вбей стопор в этот момент.",
		"Рычаг встал на зубец. Закрой скобу на носовой тяге.",
		"С носовой тяги снят груз. Подвесь его к кормовой.",
		"С кормовой тяги снят груз. Подвесь его к носовой.",
		"Открой хрустальный створ под тяжестью грузов.",
		"Верни оставшийся груз на пустую носовую тягу.",
		"Верни оставшийся груз на пустую кормовую тягу."][stage(s)]

static func route(l)->String:
	var s=l.g.saga
	if not live(s) or l.region!=REGION or not l.active:return ""
	if l.kind=="city":return "dungeon"
	if not room(l):return "exit"
	if s.tracing:return SITES[[3,3,1,2,1][stage(s,TRACE)]]
	if not l.done("secret"):return "secret"
	return SITES[[0,0,1,2,1,0,1,2][stage(s)]]

static func install(l):
	if not room(l):return
	var s=l.g.saga
	var main:=result(s,KEY)
	var trace:=result(s,TRACE)
	if main<0 and trace<0 and (s.current()!=ID or not s.active):return
	var points:Array=[]
	if not l.sites.has_all(SITES):
		points=s.witness.Lock148.around(l,[l.sites.secret.pos,l.sites.chest.pos,l.data.start,l.sites.secret.pos],SITES)
		if points.size()!=4:return
	var n:=stage(s)
	var t:=stage(s,TRACE)
	var names:=["Качнуть рычаг","Носовой груз","Кормовой груз","Гонг у стока"]
	if main>=0:names[0]="Стопор" if not main else "Грузы на месте"
	elif n==2:names[1]="Закрыть скобу"
	elif n==3:names[2]="Подвесить груз"
	elif n==4:names[1]="Подвесить груз"
	elif n==5:names[0]="Раскрыть створ"
	elif n in [6,7]:names[n-5]="Вернуть груз"
	if main>=0 or n==5:
		names[1]="Груз на месте" if main!=0 else "Скоба закрыта"
		names[2]="Кормовая тяга"
	if trace>=0:names[3]="Тихая галерея" if not trace else "Лёд на прутьях"
	if live(s) and s.tracing:
		names=["Собрать иней","Носовая щель","Кормовая щель","Ударить в гонг"]
		if t==3:names[1]="Запечатано"
		if t==4:names[2]="Запечатано"
	for i in 4:
		var key:String=SITES[i]
		if not l.sites.has(key):
			var p:Vector2=points[i]
			var node:=MeshInstance3D.new()
			l.root.add_child(node)
			node.name=key
			node.position=Vector3(p.x,0.,p.y)
			node.material_override=l.hollows._material
			node.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			l.sites[key]={"node":node,"key":key,"pos":p,"state":-1,"phase":0.,"aligned":false,"parts":[]}
			if i in [0,3]:
				# Keep both moving cues visible through the dungeon's scenery cutaway.
				var cue:=StandardMaterial3D.new()
				cue.vertex_color_use_as_albedo=true
				cue.roughness=.42
				if i==0:
					cue.emission_enabled=true
					cue.emission=Color("185c69")
				for j in 2:
					var part:=MeshInstance3D.new()
					node.add_child(part)
					part.material_override=cue
					part.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
					part.mesh=Art.new().part(i)
					l.sites[key].parts.append(part)
		var item:Dictionary=l.sites[key]
		item.title=names[i]
		var mark:=n+10*t+100*(main+1)+1000*(trace+1)+int(s.tracing)*10000
		if item.state==mark:continue
		item.state=mark
		item.phase=0.
		item.aligned=false
		item.node.mesh=Art.new().model(i,n,main,t,trace)
		if i==0:
			for j in 2:item.parts[j].position.x=(2*j-1)*(.7 if main>=0 or n==5 else .47 if n==2 else .19)
		if i==3:
			for j in 2:
				item.parts[j].position=Vector3((2*j-1)*.44,.47,-.11)
				item.parts[j].visible=trace<0

static func tick(l,dt:float):
	if not room(l) or l.g.page!="" or not l.sites.has_all(SITES):return
	var s=l.g.saga
	if not live(s) or stage(s,job(s))!=1:return
	var item:Dictionary=l.sites[SITES[3 if s.tracing else 0]]
	item.phase=fmod(item.phase+dt,5.)
	if s.tracing:
		for j in 2:
			item.parts[j].position.y=.23+.76*clampf((item.phase-.8*j)*1.8,0.,1.)
			item.parts[j].visible=item.phase>j*.8 and item.phase<3.6
		item.aligned=item.phase>=1.4 and item.phase<3.6
		item.title="Отвести обеих!" if item.aligned else "Ждать Химер"
	else:
		var offset:=.49-.31*cos(TAU*item.phase/2.5)
		for j in 2:item.parts[j].position.x=(2*j-1)*offset
		item.aligned=absf(offset-.49)<(.225 if result(s,TRACE)==0 else .132)
		item.title="Вбить стопор!" if item.aligned else "Ждать у риски"

static func advance(l,n:int):
	var s=l.g.saga
	s.witness.progress[job(s)]=n
	if s.tracing and n==1:l.g.sound.play("chime")
	if not s.tracing and n==2:l.g.sound.play("parry")
	install(l)
	l.g.note(hint(s),6.)
	l.g.save_game()

static func finish_job(l,side:int):
	var s=l.g.saga
	var k:=job(s)
	s.witness.progress.erase(k)
	s.witness.history[k]=[REGION,l.kind,side]
	if k==KEY:
		l.g.sound.play("crystal")
		s.signal_event("secret",REGION,"")
	else:
		l.g.sound.play("chime" if not side else "echo")
		s.signal_event("kill",REGION,"")
	install(l)
	var line:String=AFTER[side] if k==KEY else SIGNS[side]
	l.g.note(line,6.)
	l.g.trail.speech.say(l.g.trail,line,"Зена")
	l.g.save_game()
	if s.ready():s.open()

static func use(l,key:String):
	var i:=SITES.find(key)
	if i<0 or not room(l) or not l.near(key) or l.g.hp<=0. or l.danger():return
	var s=l.g.saga
	if not live(s):
		var k:=TRACE if i==3 else KEY
		var side:=result(s,k)
		if side>=0:l.g.note(AFTER[side] if k==KEY else SIGNS[side],6.)
		return
	var n:=stage(s,job(s))
	if s.tracing:
		if n in [0,2] and i==3:advance(l,1)
		elif n==1 and i==3 and l.sites[key].aligned:finish_job(l,0)
		elif n in [0,1] and i==0:advance(l,2)
		elif n==2 and i in [1,2]:advance(l,2+i)
		elif n in [3,4] and i==5-n:finish_job(l,1)
		else:l.g.note(hint(s),6.)
	elif not l.done("secret"):l.g.note(hint(s),6.)
	elif n in [0,3,4] and i==0:advance(l,1)
	elif n==1 and i==0 and l.sites[key].aligned:advance(l,2)
	elif n==2 and i==1:finish_job(l,0)
	elif n in [0,1] and i in [1,2]:advance(l,2+i)
	elif n in [3,4] and i==5-n:advance(l,5 if result(s,TRACE)==1 else 5+n-2)
	elif n in [6,7] and i==n-5:advance(l,5)
	elif n==5 and i==0:finish_job(l,1)
	else:l.g.note(hint(s),6.)

class Art extends "res://craft24/geometry.gd":
	func part(which:int)->Mesh:
		if which==0:
			box(0.,.95,0.,.23,1.56,.28,WATER_BLUE,GLASS)
			for y:float in [.26,.94,1.62]:jewel(0.,y,.16,.121,SNOW,GLASS)
			stone(U*1.8,Vector3(.15,.35,.17),SNOW,GLASS,11)
		else:
			stone(Vector3.ZERO,Vector3(.29,.32,.27),SOOT,CLOTH,13)
			for a:float in S:
				jewel(a*.125,.095,.255,.093,FIRE,LIGHT)
				rod(Vector3(.17*a,.16,.08),Vector3(.27*a,.51,.03),.099,IVORY,METAL,6,.012)
		return finish()

	func model(i:int,n:int,main:int,t:int,trace:int)->Mesh:
		rng.seed=1940+i
		match i:
			0:
				box(0.,.13,0.,2.1,.19,.62,IRON,METAL)
				box(0.,1.41,-.21,2.03,.12,.12,BRONZE,METAL)
				for a:float in S:
					box(a*.96,.86,-.17,.11,1.52,.22,BRONZE,METAL)
					box(a*.49,1.4,.19,.074,.39,.077,BRASS,METAL)
				var handle:=Vector3(.39 if main>=0 or n in [1,2] else -.39,.95,.52)
				rod(Vector3(0.,.14,.26),handle,.06,OAK,WOOD,7)
				jewel(handle.x,handle.y,handle.z,.128,BRASS)
				if main==0:box(0.,.51,.36,.76,.094,.15,ROSE,METAL)
			1,2:
				var frozen:=trace==1 or t==2+i
				box(0.,.065,0.,1.49,.12,.59,SNOW if frozen else SOOT,STONE)
				for a:float in S:rod(Vector3(.61*a,.09,0.),U*1.56,.082,BEAM,WOOD,6)
				var raised:=main==1 or n==5 or n in [6,7] and i!=n-5
				var height:=.95 if raised else .27
				if n!=i+2 or main>=0:
					rod(U*1.56,U*height,.056,BRASS,METAL,7)
					band(0.,0.,height,.26,.35,BRONZE,METAL)
					band(0.,0.,height+.19,.28,.08,BRASS,METAL)
				if i==1 and main==0:box(0.,1.61,0.,.54,.2,.27,ROSE,METAL)
			3:
				for j in 7:box((j-3)*.22,.74,0.,.057,1.48,.06,IRON,METAL)
				for y:float in [.11,1.49]:box(0.,y,0.,1.58,.15,.13,BEAM,WOOD)
				jewel(.77,1.19,.16,.3,BRASS)
				if trace==1:box(0.,.35,.08,1.4,.61,.24,SNOW,GLASS)
		return finish()
