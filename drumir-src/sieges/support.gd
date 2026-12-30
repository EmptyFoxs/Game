extends RefCounted

const Price145=preload("res://saga/price145.gd")

# A single tactical intervention is available in each book battle. The
# player chooses when to call it. Regular council battles use clan ranks.
const SCENES={
	"Удар в тронный зал":["Засов","lock","Клоп добрался до засова. Один раз можно ослабить ворота."],
	"Контрольный зал":["Тёмный круг","binding","Череп может на три секунды связать врагов у героя."],
	"Путь для крыльев":["Живая искра","mend","Лаит восстановит здоровье тебе и раненым союзникам."],
	"Надвратная башня":["Резерв","reserve","Алексей держит в резерве бойца. Позови его в нужный момент."],
	"Калёный дождь":["Ледяной щит","shelter","Умка укроет тебя от урона на восемь секунд."],
	"Клин к воротам":["Преграда","repair","Анунах укрепит повреждённые ворота."],
	"По следу Тузика":["Удар звезды","strike","Оркус ударит по ближайшей к тебе группе противников."],
	"Стена без тени":["Залп","volley","Оркус распорядится дать залп по сапёрам за стеной."],
	"Высота насыпи":["Каменная кладка","repair","Дурин восстановит большую часть прочности ворот."],
	"Лестницы Шо":["Засада","reserve","Череп даст знак бойцу у восточной лестницы."],
	"Девяносто секунд":["Стоп-время","time","Тянь-Лун задержит всех противников на три секунды."],
	"Ниже парапета":["Купол","shelter","Младкор прикроет тебя куполом на восемь секунд."],
	"За воротами Хаоса":["Два хлыста","strike","Лилим поразит врагов в радиусе семи шагов от тебя."],
	"До последнего борта":["Воздушный бой","volley","Зена ударит с воздуха по отряду за воротами."],
	"Пока держится купол":["Знак жизни","mend","Сиреневый исцелит тебя и бойцов отряда."],
	"Тени на зубцах":["Остановка","time","Стоединый замедлит время для врагов на три секунды."]
}
var plan:=[]
var speaker:=""
var used:=false
var post:=Vector2.ZERO

func deploy(s):
	plan=[]
	used=false
	speaker=""
	var g=s.g
	if not g.saga.targets("siege",s.region) or (g.saga.detail()=="defend")!=s.defending:return
	var title:String=g.saga.BOOK.CHAPTERS[g.saga.current()][0]
	if not SCENES.has(title):return
	plan=SCENES[title]
	# The 146 siege carries the choice made in the two-scribe agreement.
	# The infirmary route sends medical support, while the banner route calls
	# a crossfire. Both remain a one-use player action, but they change the
	# actual combat state instead of sharing the generic reserve helper.
	if title=="Лестницы Шо":
		match Price145.result(g.saga):
			0:plan=["Лазарет","mend","Сай передал бинты в общий лазарет. Подними здоровье раненых защитников."]
			1:plan=["Два сигнала","volley","Сай поставил два знамени. Дай перекрёстный залп по лестницам между башнями."]
	speaker=g.saga.speaker()
	post=s.hero_pos()+Vector2(-2.87,.94)
	if not g.locals.valid(post,.39):post=s.hero_pos()+Vector2(2.87,.94)
	g.castbook.spawn(g.locals.root,speaker,post)
	g.castbook.tick(1.,s.hero_pos())
	g.note(speaker+"   ·   "+plan[0]+"   ·   Один раз за бой",4.)

func paint(s,h):
	if plan.is_empty():return
	var caption:String=plan[0] if not used else "Помощь оказана"
	h.button("siege_support",caption,Vector2(140,393),232,false,57)
	if used:h.zones.erase("siege_support")
	s.g.wild.atlas._fit(h,speaker,Vector2(140,438),240,18,h.GOLD)

func use(s):
	if plan.is_empty() or used:return
	var g=s.g
	var p:Vector2=s.hero_pos()
	match plan[1]:
		"lock":
			if s.gate_hp>0.:s._gate_hit(s.gate_max*.57)
			else:
				g.note("Засов уже сломан")
				return
		"repair":
			if s.gate_hp<=0. or s.gate_hp==s.gate_max:
				g.note("Укрепить можно только повреждённые ворота")
				return
			s.gate_hp=minf(s.gate_max,s.gate_hp+s.gate_max*.66)
			s.fort.hit(s.gate_hp/s.gate_max)
			g.ring(s.fort.control,2.1,s.GREEN,.81)
		"shelter":g.invulnerable=maxf(8.,g.invulnerable)
		"mend":
			if s.ladder146.live(s) and g.hp>=g.max_hp:
				var wounded:=false
				for ally in s.squad:
					if not ally.dead and ally.hp<ally.maximum:wounded=true
				if not wounded:
					g.note("Раненых пока нет. Сохрани бинты.")
					return
			g.hp=minf(g.max_hp,g.hp+g.max_hp*.55)
			for ally in s.squad:
				if not ally.dead:ally.hp=ally.maximum
		"reserve":
			var spot:=post+Vector2(1.33,-1.23)
			s._ally(spot)
		_:
			var targets:=0
			for enemy in g.foes:
				if enemy.dead:continue
				var at:Vector2=s._pos(enemy)
				if plan[1]=="volley" and at.y<0.:continue
				if plan[1] in ["binding","strike"] and at.distance_to(p)>7.:continue
				if plan[1] in ["time","binding"]:
					enemy.stun=3.
					enemy.wind=.0
				else:s._wound(enemy,65.*s._scale)
				g.ring(at,1.35,s.AMBER,.78)
				targets+=1
			if targets==0:
				g.note("За стеной нет целей" if plan[1]=="volley" else "Рядом нет противников")
				return
	used=true
	g.sound.play("rune")
	g.ring(p,2.6,s.GREEN,.9)
	g.note(speaker+"   ·   "+plan[0],2.75)
