extends RefCounted

const ID:=122
const FIT:=244
const RECORD:=488
const REPORT:=[
	"На сером воске осталась фиолетовая краска. Грым подтвердил, что это его защитный свиток.",
	"На сером краю виден оттиск правой руки. Другой рукой писарь подписал приказ о сдаче."
]

static func inspect(f,s,a:Array,cmd:String):
	f.notice=""
	match cmd:
		"stroke":a[1]|=1
		"wax":a[1]|=2
		"scarlet","blue","gray":
			if a[1]!=3:f.notice="Посмотри, как высохли чернила и какой воск на печати."
			elif cmd=="gray":
				var proof:=int(s.accounts.told.get(ID,0)==1)
				s.witness.history[RECORD]=[18,"dungeon",proof]
				f.finish(s,s.g.locals,a)
				s.g.trail.speech.say(s.g.trail,REPORT[proof],"Грым")
				return
			else:f.notice="В этом пакете не совпадает цвет чернил или воска."
		_:return
	f.work[FIT]=a
	s.g.save_game()
	s.g.hud.queue_redraw()

static func draw(f,h,s,o:Vector2,a:Array):
	var m:=o+Vector2(329,0)
	var r=s.reader
	r._fit(h,"Свитки Грыма",m.x,m.y+40,576,h.GOLD,h.TITLE,31)
	r._paragraph(h,"Внизу лежат три пакета. Грым заказал защитные свитки той же длины, что и приказы о сдаче.",o+Vector2(43,76),575,81)
	if a[1]&1:r._paragraph(h,"На листе Грыма остались фиолетовые чернила. Синие относятся к другой руке.",o+Vector2(43,162),575,54)
	if a[1]&2:r._paragraph(h,"Складку Грыма скрепляет серый воск. Алый воск оставили для приказов.",o+Vector2(43,217),575,53)
	f.btn(h,m,0,2,"stroke","Осмотреть чернила",291)
	f.btn(h,m,1,2,"wax","Проверить воск",291)
	f.btn(h,m,0,3,"scarlet","Фиолетовый, алый",372)
	f.btn(h,m,1,3,"blue","Синий, серый",372)
	f.btn(h,m,2,3,"gray","Фиолетовый, серый",372)
	r._fit(h,f.notice,m.x,m.y+432,582,h.GOLD,h.BODY,18)

class Art extends "res://craft24/geometry.gd":
	func rack(result:int)->Mesh:
		rng.seed=1220
		for x:float in [-.52,.52]:
			for z:float in [-.25,.25]:box(x,.39,z,.13,.78,.13,BEAM,WOOD)
		ashlar(Vector3(0.,.79,0.),Vector3(.65,.075,.41),.036,OAK,WOOD)
		for i in 3:
			if i==2 and result>=0:continue
			var x:=-.39+i*.37
			box(x,.88,0.,.29,.046,.53,IVORY,CLOTH)
			box(x,.904,0.,.28,.028,.087,Color("56416e") if i!=1 else Color("464d73"),CLOTH)
			band(x,.11,.927,.06,.039,Color("802d35") if i==0 else STONE_GREY,STONE,8)
		return finish()
