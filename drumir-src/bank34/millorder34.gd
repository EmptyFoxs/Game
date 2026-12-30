extends RefCounted

# One commission per hero, separate from the wheel's original reward and
# from deliveries, parcel seals, local trade stock and campaign decisions.
const ID="wheel34_order"
const OPEN=0
const SUPPLY=1
const SHELTER=2
const NAME=["","Печные лопаты","Скобы для настила","Канатный двор","Метки на обходе"]
const RAW=[-1,1,0,3,1]
const CRAFT=[-1,0,0,1,1]
const PAY=[0,7,9,8,7]
const OFFER=["",
	"Мука пришла, а лопаты сгорели. Нужна доска на длинный черенок. Или выкупи у пекаря хлеб для тех, кто ищет лодку.",
	"Первую балку положили. Теперь нужны скобы, чтобы на них встали сходни. Можно оплатить и ночной перевоз для отставших.",
	"Лодочники ждут лён на новый трос. Если оплатишь вторую смену, в тёмное время смогут перевозить детей бесплатно.",
	"Писец рисует обход. На спуске до сих пор скользко. Нужна доска под указатель или деньги на ночлег поисковой партии."]
const WORK=["",
	"Новые лопаты уже у пекаря. Кузнец берёт слитки на железную окантовку.",
	"На сходнях больше не скрипит доска. Кузнец ищет металл для второго ряда скоб.",
	"По обеим сторонам вертушки сушится лён. Канатчики берут парусину на рукава.",
	"На развилке поставили стрелку с вырезанным рулём. Нужна парусина для сигнальных флажков."]
const BED=["",
	"Пекарь отправил к заставе корзину хлеба. Трактир оставил место возчику.",
	"Последний перевоз отходит после заката. У паромщика осталась свободная койка.",
	"Вторую смену отметили белым узлом. У причала больше не берут с детей за ночной рейс.",
	"Поисковики заняли две комнаты. Писец оставил у хозяина карту и ключ от третьей."]
var decision:=OPEN

func read_save(cfg,incident):
	var n=cfg.get_value("story",ID,0)
	decision=n if n is int and n in [SUPPLY,SHELTER] and incident.stage==incident.DONE else OPEN

func write(cfg):
	cfg.set_value("story",ID,decision)

func available(l)->bool:
	var g=l.g
	return l.city==0 and g.wheel34.stage==g.wheel34.DONE and g.locals.active and g.locals.region==0 and g.locals.kind=="market" and g.locals.near("market")

func fee(g)->int:return 3 if g.wheel34.guard(g) else 5

func premium(outcome:int,item:int)->int:
	return 1 if decision==SUPPLY and CRAFT[outcome]==item else 0

func memory(outcome:int)->String:
	if decision==SUPPLY:return WORK[outcome]
	if decision==SHELTER:return BED[outcome]
	return ""

func offer(l,v):
	var event=l.g.wheel34
	var id:int=event.outcome
	v.rows[6][0]="У мельницы"
	v.rows[6][1]=NAME[id] if decision==OPEN else "Заказ исполнен"
	if l.selected!=6:return
	v.heading=NAME[id]
	if decision!=OPEN:
		v.text=memory(id)
		v.facts=[("Надбавка скупщика   ·   "+l.Lore.GOODS[CRAFT[id]]+"  +1 серебро") if decision==SUPPLY else "Трактир   ·   скидка 1 серебро, минимум 1   ·   +1 к репутации","Заказ исполнен   ·   "+event.HEAD[id]]
		return
	var cost:=fee(l.g)
	var material:int=RAW[id]
	v.text=OFFER[id]
	v.facts=["%s   %d/1   ·   Скупщик даст +1 за товар «%s»"%[l.g.gear.label(material),l.g.gear.stock(material),l.Lore.GOODS[CRAFT[id]]],
		("Караул вносит 2   ·   " if event.guard(l.g) else "")+"Ночлег дешевле на 1, минимум 1. Репутация +1"]
	v.actions.append(["mill_supply","Сдать за %d"%PAY[id]])
	v.actions.append(["mill_sleep","Внести %d"%cost])

func trade(l,key:String):
	var g=l.g
	if decision!=OPEN or l.selected!=6 or l.page!="market" or g.page!="life" or not available(l) or not g.has_save or g.hp<=0:return
	var id:int=g.wheel34.outcome
	var report:String
	if key=="mill_supply":
		var material:int=RAW[id]
		if g.gear.stock(material)<1:
			l._notice("Нужен материал   ·   "+g.gear.label(material),true)
			return
		if g.town.data.silver>9223372036854775807-PAY[id] or g.town.data.silver<0:
			l._notice("Нет места в кошельке.",true)
			return
		g.gear.materials[material]-=1
		g.town.data.silver+=PAY[id]
		decision=SUPPLY
		report="Заказ принят   ·   +%d серебра"%PAY[id]
		l._emit("trade",g.gear.label(material))
	elif key=="mill_sleep":
		var cost:=fee(g)
		if not l._pay(cost):return
		decision=SHELTER
		l.reputation[0]=mini(l.reputation[0]+1,1000000000)
		report="Оплачено   ·   %d серебра"%cost
	else:return
	place(g.locals)
	l._commit(report)

# The original stock samples and all three actors keep their positions.
# A brass arm at the right corner lifts the board clear of the nameplate.
const BOARD:=Vector3(2.24,2.08,.19)
const TILT:=Vector3(-.56,.34,0)

func place(l):
	if l.g.wheel34.stage!=l.g.wheel34.DONE or l.region!=0 or l.kind!="market" or not l.active:return
	var desk=l.root.get_node_or_null("Specialty")
	if not desk:return
	var sign=desk.get_node_or_null("Mill34")
	if not sign:
		sign=MeshInstance3D.new()
		sign.name="Mill34"
		desk.add_child(sign)
		sign.material_override=desk.material_override
		sign.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		sign.position=BOARD
		sign.rotation=TILT
	sign.mesh=Sign.new().build(l.g.wheel34.outcome,decision)

class Sign extends "res://wild/places/atelier.gd":
	func build(id:int,sealed:int)->Mesh:
		# Bracket ends at (1.44, 1.09, .34) on the existing countertop.
		var orientation:=Basis.from_euler(TILT)
		var foot:=orientation.inverse()*(Vector3(1.44,1.09,.34)-BOARD)
		var joint:=foot+orientation.inverse()*Vector3.UP*.5
		rod(foot,joint,.061,BRONZE,METAL,6)
		rod(joint,Vector3(-.29,-.17,-.06),.052,BRASS,METAL,6)
		box(0,0,0,1.34,.94,.104,BRASS,METAL)
		box(0,0,.057,1.24,.84,.046,DARK,WOOD)
		for side:float in S:
			for y:float in S:jewel(.55*side,y*.35,.083,.045,BRASS)
		var gold:=Color("ffcf78")
		match id:
			1: # Bound sheaf, fanned out above the tie
				for i in range(-2,3):
					var p:=Vector3(i*.107,.059,.12)
					var q:=Vector3(i*.189,.332-.029*absf(i),.12)
					rod(Vector3(-i*.087,-.301,.12),p,.033,IVORY,METAL,5)
					rod(p,q,.074,gold,METAL,6,.028)
				box(0,-.114,.157,.353,.092,.079,ROSE,CLOTH)
			2: # Bright iron brackets, in contrast to the dark painted wood
				for side:float in S:
					box(.359*side,.0,.127,.137,.605,.109,SNOW,METAL)
					box(.185*side,-.23,.127,.213,.145,.109,SNOW,METAL)
					jewel(.359*side,.174,.189,.067,BRASS)
				box(0,.093,.132,.175,.175,.091,gold,METAL)
			3: # Rope on a turned frame
				for i in 14:
					var a:=TAU*i/14.
					var b:=TAU*(i+1)/14.
					rod(Vector3(cos(a)*.422,sin(a)*.254,.144),Vector3(cos(b)*.422,sin(b)*.254,.144),.076,gold if i%2 else IVORY,CLOTH,5)
				box(0,0,.204,.132,.684,.052,WATER_BLUE,CLOTH)
			4: # Broad chevron and a long stem
				var q:=Vector3(-.417,.0,.145)
				rod(q,Vector3(.466,0,.145),.087,IVORY,METAL,6)
				for s:float in S:rod(q,q+Vector3(.32,.291*s,.0),.083,IVORY,METAL,6)
		if sealed:
			# A blue forked ribbon for a shipment, one broad red tail for a bed.
			var c:=WATER_BLUE if sealed==1 else ROSE
			if sealed==1:
				for s:float in S:rod(Vector3(.548,-.321,.153),Vector3(.548+.114*s,-.64,.18),.061,c,CLOTH,5,.046)
			else:box(.548,-.495,.153,.157,.355,.064,c,CLOTH)
			jewel(.548,-.344,.169,.169,c,CLOTH)
		return finish()
