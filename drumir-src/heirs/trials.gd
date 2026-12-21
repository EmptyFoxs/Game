extends RefCounted

# Five new guest matches in the Eastern Castle. Arenas use a snapshot of the
# real hero. A result and its evolution point are one and the same save field.
const TrialUI=preload("res://heirs/trials_panel.gd")
const TITLES=["Клятва у ворот","Водяной проход","Щит василиска","Истинное пламя","Сердце Хроноса"]
const SOURCES=["Срыв","Война","Война","Срыв","Инферно"]
const RULES=[
	"Сними защиту с Ловчего, открыв руну в центре арены.",
	"Две руны качаются на волнах. Переберись с одного берега на другой.",
	"Открой две руны. Выходи из красного круга до удара каменного хвоста.",
	"Открой две руны и раскрой Ловчего хотя бы раз. Когда он исчезнет, подойди к голубым следам и зажги факел.",
	"Открой три вращающиеся руны и раскрой Ловчего факелом. Под бой сердца красные круги вспыхивают чаще."]
const TASK=["В круге нажми «Блок»","В круге выстрели из посоха за ману","Сделай перекат через круг"]
const SHORT=["Поставь блок в круге","Выстрели из посоха в круге","Сделай перекат через круг"]
const GIFT=[
	"Щит от ударов на 1,5 с","Оглушение врагов на 1,6 с",
	"Возврат 24 маны","Тень готова к призыву",
	"Восстановление 10% здоровья","Порох снова готов",
	"Откат приёмов короче на 3 с","Контрудар в течение 4 с",
	"Заморозка врагов на 2 с","Возврат 12 маны и 5% здоровья",
	"Перекат готов и 2 с на ответ","+8 маны и −2 с к откату приёмов"]
const COUNT=[1,2,2,2,3]
const RADIUS=1.48
const BLAST=1.97
const FUSE=1.50
var g
var ui=TrialUI.new()
var cleared:=0
var selected:=-1
var record:Array=[]
var result:=""
var running:=-1
var opened:=0
var next_blast:=0.
var hazard:=Vector2.INF
var strike:=0.

func setup(world):
	g=world

func fresh():
	cleared=0
	selected=-1
	record=[]
	result=""
	running=-1
	opened=0
	hazard=Vector2.INF

func read_save(cfg:ConfigFile):
	fresh()
	var value=cfg.get_value("trials17","cleared",0)
	if value is int and value in range(6):cleared=mini(value,floori(g.town.level()/20.))
	var times=cfg.get_value("trials17","record",[])
	for i in cleared:
		var ms=times[i] if times is Array and i<times.size() else 0
		record.append(ms if ms is int and ms>=0 and ms<=60000 else 0)

func write(cfg:ConfigFile):
	cfg.set_value("trials17","cleared",cleared)
	cfg.set_value("trials17","record",record.duplicate())

func open():
	selected=-1
	result=""

func won()->int:return cleared
func level(i:int)->int:return 20*(i+1)
func pick()->int:return selected if selected>=0 else mini(cleared,4)
func prize(i:int)->int:return 15+5*i
func hunting()->bool:return running>=3

func summary()->String:
	return "Все пять побед" if cleared>=5 else "%d / 5   ·   Рубеж %d ур."%[cleared,level(cleared)]

func objective()->Dictionary:
	if cleared==5:
		return {"title":"Турнир Восточного замка","goal":"Одержаны пять побед","detail":"Все пять печатей эволюции получены. Улучшай время в повторных боях.","point":null,"done":true}
	var site=g.folio.allowed()
	var goal:="Победи в городе" if site else "Войди в город"
	if g.town.level()<level(cleared):goal="Достигни уровня %d"%level(cleared)
	elif g.paths.selected<0:goal="Выбери специализацию"
	elif site:goal=SHORT[g.build.job]
	var at=null if site else g.wild.center(g.locals.area())+g.locals.DOOR
	return {"title":TITLES[cleared],"goal":goal,"detail":"В городах открой испытания класса. %s За победу получишь печать эволюции."%RULES[cleared],"point":at,"done":false}

func deny(i:int)->String:
	if not g.has_save or g.hp<=0.:return "Сначала восстанови силы."
	if g.town.level()<level(i):return "Нужен %d-й уровень героя."%level(i)
	if i>cleared:return "Сначала пройди испытание «%s»."%TITLES[cleared]
	if g.paths.selected<0:return "В разделе «Умения» выбери специализацию."
	if not g.folio.allowed():return "Для записи войди в любой город и выйди из здания."
	return ""

func act(action:String):
	if g.page!="trials17" or running>=0 or g.arena14.active:return
	if action.begins_with("trials17:pick"):
		var key:=action.trim_prefix("trials17:pick")
		if key.is_valid_int() and int(key) in range(5):
			selected=int(key)
			result=""
	elif action=="trials17:skills":
		g.path_return="trials17"
		g.panel("talents")
	elif action=="trials17:go":
		var i:=pick()
		if deny(i).is_empty():g.arena14._start(g.paths.kit[g.paths.selected],i)
	g.hud.queue_redraw()

func begin(i:int):
	running=i
	opened=0
	result=""
	hazard=Vector2.INF
	next_blast=2.8
	strike=0.
	var a=g.arena14
	# Some opening salvos hit all three targets. Use a different formation
	# for each opponent's class and reserve time for movement and the torch.
	var bulk:float=(.66+.052*i)*[1.,1.23,1.06][g.build.job]
	a.total=0
	a.next_veil=2.7 if hunting() else a.LIMIT+1.
	for f in g.foes:
		if g.build.job==1 and f.kind=="knight":
			f.node.position.x*=1.35
		if g.build.job==2 and f.kind=="archer":f.node.position.z+=1.3
		f.hp=maxi(1,roundi(f.maximum*bulk))
		f.maximum=f.hp
		f.mult*=.84+.05*i
		a.total+=f.hp


func needs_light()->bool:
	return hunting() and g.arena14.reveals==0

func locked()->bool:
	return running>=0 and (opened<COUNT[running] or needs_light())

func finish(reason:String):
	var i:=running
	if i<0:return
	var ms:=clampi(roundi(g.arena14.seconds*1000.),1,60000)
	running=-1
	hazard=Vector2.INF
	result=reason+"  ·  Можно повторить без потерь"
	selected=i
	if reason!="Победа" or opened<COUNT[i] or (i>=3 and g.arena14.reveals==0):return
	if i==cleared and g.town.level()>=level(i):
		cleared+=1
		record.append(ms)
		g.town.data.silver+=prize(i)
		result="Победа  ·  +1 печать эволюции, +%d серебра"%prize(i)
	elif i<cleared and i<record.size():
		var best:bool=record[i]==0 or ms<record[i]
		if best:record[i]=ms
		result="Новый рекорд  ·  %.1f с"%(ms*.001) if best else "Победа  ·  Награда уже получена"

func rune()->Vector2:
	var p:Vector2=g.arena14.CENTER
	var t:float=g.arena14.seconds
	match running:
		1:return p+Vector2(-3. if opened==0 else 3.,1.44*sin(t*.98))
		2:return p+Vector2(1.7,-2.45)*(1. if opened==0 else -1.)
		3:return p+Vector2(-2.95,-1.14).rotated(t*.21+opened*PI)
		4:return p+Vector2.LEFT.rotated(-t*.35+opened*TAU/3.)*3.68
	return p

func _gift():
	var path=g.paths
	match path.active():
		path.BASTION:g.invulnerable=maxf(g.invulnerable,1.5)
		path.BREAKER,path.FROST:
			for f in g.foes:
				if f.dead or f.veiled:continue
				f.stun=maxf(f.stun,1.6 if path.active()==path.BREAKER else 2.)
				f.wind=0.
				g.sparks(g.xz(f.node.position),path.TINT[path.active()])
		path.STORM:g.mana=minf(g.max_mana,g.mana+24.)
		path.SHADE:g.cooldown[3]=0.
		path.BLOOD:g.hp=minf(g.max_hp,g.hp+.10*g.max_hp)
		path.DEMOLITION:g.powder_cd=0.
		path.BANNER:path._recover(3.)
		path.HUNTER:g.counter_time=4.
		path.SAGE:
			g.mana=minf(g.max_mana,g.mana+12.)
			g.hp=minf(g.max_hp,g.hp+.05*g.max_hp)
		path.RIPOSTE:
			g.cooldown[2]=0.
			g.counter_time=2.
		path.ALCHEMY:
			g.mana=minf(g.max_mana,g.mana+8.)
			path._recover(2.)

func _trigger(p:Vector2):
	if opened>=COUNT[running]:return
	var mark:=rune()
	if p.distance_squared_to(mark)>RADIUS*RADIUS:return
	match g.build.job:
		0:if g.state!="block":return
		1:
			# A staff wind-up can still be cancelled, so only accept a paid
			# projectile launched by the hero in this very simulation step.
			if g.history.is_empty():return
			var shot:Dictionary=g.history.back()
			if not shot.cast or shot.weak or shot.get("counted",false):return
		2:if g.state!="dodge":return
	opened+=1
	_gift()
	g.ring(mark,RADIUS,Color("91ffe3"),.62)
	g.sparks(mark,Color("ffdfa9"))
	g.sound.play("rune")
	g.note(GIFT[g.paths.active()],1.45)

func step():
	var p:Vector2=g.xz(g.hero.position)
	_trigger(p)
	if running not in [2,4]:return
	var t:float=g.arena14.seconds
	if hazard.is_finite():
		if t>=strike:
			if p.distance_to(hazard)<=BLAST:
				g.take_hit(g.max_hp*.23,null,true,p.direction_to(hazard))
			g.ring(hazard,BLAST,Color("ff8066"),.52)
			g.sparks(hazard,Color("ffbe73"))
			hazard=Vector2.INF
			next_blast=t+(1.75 if running==4 else 3.25)
	elif t>=next_blast:
		hazard=p
		strike=t+FUSE

func draw(h):ui.draw_trials(self,h)
