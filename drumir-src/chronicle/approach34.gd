extends RefCounted

# What the player can recognise on the road, before entering a close-up.
# Only the tracked location is streamed in. Never start a real room to
# preview it. In particular, no evidence, snapshot or spoken greeting.
const Pieces=preload("res://cinema23/pieces.gd")
const LANDMARKS=[
	"Разбитые рельсы","Подвода на весовой","Стол мастера","Касса у ворот",
	"Брошенные корзины","Осколки на алтаре","Затопленный шлюз","Бочки на разгрузке",
	"Рваные щиты","Алтарь присяги","Барабаны на плацу","Сломанное древко",
	"Окно прошений","Лавка менялы","Медный обод","Боковая створка",
	"Берёзы у брода","Ствол с зарубкой","Сети в излучине","Рама колокола",
	"Остывший очаг","Окна казначея","Дом с двумя ключами","Двор для двух семей",
	"Киль под порогом","Повозка у воды","Спальные места","Книга под сводом",
	"Литейная печь","Две половины жетона","Сбор свидетелей","Рог над заставой",
	"Оставленная лодка","Парные жетоны","Скамьи совета","Корма Ивы",
	"Лодка на крыше","Гири в соляной лавке","Колокольня в воде","Затвор у пристани",
	"Сопло печи","Остановленный голем","Наковальня мастера","Ворота смены",
	"Следы на потолке","Звёздная линза","Разлом на льду","Мост Тени"
]

func site(t,i:int,n:Node3D):
	var tool=t.weigh.scenery
	var r=t.mines.rooms.get(i)
	if i<12:
		var p:=Pieces.new()
		p.rng.seed=9284+i
		p.start(Vector3.ZERO,0.,.62)
		p.build("wagon" if i==1 else "set"+str(i))
		tool.part(n,p,"Ruins"+str(i))
	elif i<16:
		r._piece(t,n,"table24","Desk")
		if i==12:r._piece(t,n,"pages24","Paper",Vector3(0,.97,0))
		else:tool.actor(n,r.ROLES[i-12],"Witness",-.881,-.426)
	else:
		match i:
			16:r.stream(n,tool)
			17:r._trunk(n,tool)
			18:
				r.stream(n,tool)
				r._net(n,tool)
			19:r._gallows(n,tool,true)
			20:r.porch(n,tool)
			21:r.porch(n,tool,true)
			22:
				r.porch(n,tool)
				r.speaker(n,"courier","Mother",Vector3(-.84,.06,.31),.48)
			23:r._plan(n,tool)
			24:r._bridge(n,tool)
			25:r.wagon(t,n,tool)
			26:
				r.porch(n,tool)
				for j in 2:r._bed(n,tool,j,false)
			27:r._book(n,tool,t.house.copy)
			28:r._mold(n,tool,true,false)
			29:r._whole(n,tool,false)
			30:
				r.wall(n,tool)
				r._paper(n,tool,true)
			31:
				r.wall(n,tool)
				r._horn(n,tool)
			32:r.stern(n,tool,false)
			33:r._tokens(n,tool,true)
			34:
				r.speaker(n,"gravekeeper","Scribe",Vector3(.52,0,.43),2.44)
				r.mel(n,Vector3(-.68,0,.28))
			35:r.stern(n,tool,false)
			36:r.roof(n,tool,false)
			37:r.weigh_house(n,tool)
			38:r.belfry(n,tool)
			39:r.lock(n,tool,0)
			40:r._furnace(n,tool,false)
			41:r._golem(n,tool)
			42:r._anvil(n,tool)
			43:r._door(n,tool,0)
			44:r.canopy(n,tool)
			45:r.disk(n,tool,0,false)
			46:r.ice(n,tool,true)
			47:r._bridge(n,tool)
