extends RefCounted

const KEY:=302
const REGION:=13
const OUTCOMES:=[
	"Шёлковая петля остаётся у лампы. Отряд придерживает щиты за неё, когда фонарь идёт к полу.",
	"Под чертежом лежит матовая оправа. Кузнец расширил паз для ремня, чтобы край щита больше не блестел."
]
const LABELS:=["Проверенная шёлковая петля","Оправа по чертежу Руаты"]
const SCENE:=[
	["read","Оставить петлю у лампы","Шёлк лёг по краю щита и перестал задевать стекло. Багира уводит отряд за тёмный угол."],
	["read","Передать оправу отряду","Мастер повернул оправу матовой стороной к фонарю. Багира первой проверяет свободный проход."]
]

static func side(s)->int:return maxi(0,s.promise(75))

static func act(w,s,command:String):
	var state:int=w.progress.get(KEY,0)
	w.notice=""
	match command:
		"rim":
			state|=1
		"fold","turn":
			if state&1:state=3+(4*int(command=="turn"))
			else:w.notice="Сначала найди выемку на краю."
		"fasten":
			if state==3+4*side(s):
				w.Night.close(w,s,side(s))
				return
			w.notice="Отблеск остался. Сверь крепление с выемкой."
		_:return
	w.progress[KEY]=state
	s.g.save_game()
	s.g.hud.queue_redraw()

static func draw(w,h,s,p:Vector2):
	var m:=p+Vector2(329,0)
	var r=s.reader
	var state:int=w.progress.get(KEY,0)
	var title:String=["Страховка в храме","Оправа по чертежу"][side(s)]
	r._fit(h,title,m.x,m.y+43,573,h.GOLD,h.TITLE,31)
	var hint:String=["Алтарник держит шёлк Руаты. На щите узкая выемка, в которую входит сложенная ткань.",
		"Кузнец уже снял фаску. Сопоставь её с чертежом и поверни оправу шероховатой стороной наружу."][side(s)]
	r._paragraph(h,hint,p+Vector2(42,75),575,105)
	var clue:String=["В паз помещается двойная петля.","Снаружи нужна матовая сторона."][side(s)]
	r._fit(h,clue if state&1 else "Край щита ещё не осмотрен",m.x,m.y+220,572,h.IVORY,h.BODY,20)
	w.button(h,m,"rim","Осмотреть выемку",0,275,430,state&1!=0)
	w.button(h,m,"fold","Сложить шёлк",-147,351,276,state==3)
	w.button(h,m,"turn","Повернуть оправу",147,351,276,state==7)
	w.button(h,m,"fasten","Проверить у лампы",0,414,434)
	r._fit(h,w.notice,m.x,m.y+453,573,h.GOLD,h.BODY,19)

class Art extends "res://craft24/geometry.gd":
	func frame75(side:int,closed:bool)->Mesh:
		rng.seed=752+side
		for x:float in [-.46,.46]:rod(Vector3(x,.08,-.02),Vector3(x,.79,.02),.061,OAK,WOOD,11)
		ashlar(Vector3(0.,.75,.026),Vector3(1.12,.14,.75),.047,BEAM,WOOD)
		if side==0:
			for j in 5:box(-.13+.04*j,.83+.013*j,.11,.51,.02,.35,IVORY,CLOTH)
			if closed:rod(Vector3(-.51,.89,.14),Vector3(.38,.89,.14),.033,Color("a393af"),CLOTH,11)
		else:
			for x:float in [-.27,.27]:rod(Vector3(x,.85,-.18),Vector3(x,.85,.22),.062,IRON,METAL,10)
			box(.01,.86,.23,.61,.077,.11,BRASS,METAL)
			if closed:rod(Vector3(-.29,.916,.11),Vector3(.32,.916,.11),.066,Color("71756f"),METAL,11)
		return finish()
