extends RefCounted

const ID:=97
const KEY:=388
const PLATE:=195
const TITLE:="Заслонка княжеской защиты"
const AFTER:=["Открытый свод при личном поручительстве","Открытый свод с журналом караула"]
const REPORT:=[
	"Кремень увидел свод. Анунах подписал поручительство в присутствии людей Оркуса.",
	"Кремень увидел свод. Караул оставил сроки доступа в журнале и никому не передал ключ."
]
const SIGNS:=[
	"За заслонкой виден знак клина: широкий паз с двумя зарубками.",
	"За заслонкой виден знак опоры: узкий паз с одной зарубкой."
]

static func side(s)->int:
	return maxi(0,s.witness.Wedge96.record(s))

static func act(w,s,cmd:String):
	var state:int=w.progress.get(KEY,0)
	w.notice=""
	match cmd:
		"uncover":
			state=maxi(1,state)
		"wedge","brace":
			if state==0:
				w.notice="Сначала подними заслонку и осмотри паз."
			else:
				state=2+int(cmd=="brace")
		"test":
			if state==2+side(s):
				w.Night.close(w,s,side(s))
				s.g.trail.speech.say(s.g.trail,REPORT[side(s)],"Кремень")
				return
			w.notice="Защита молчит. Проверь метку под заслонкой."
		_:return
	w.progress[KEY]=state
	s.g.save_game()
	s.g.hud.queue_redraw()

static func draw(w,h,s,p:Vector2):
	var m:=p+Vector2(329,0)
	var state:int=w.progress.get(KEY,0)
	var r=s.reader
	r._fit(h,TITLE,m.x,m.y+42,582,h.GOLD,h.TITLE,29)
	r._paragraph(h,"Кремень хочет видеть защиту двора. Князь отдаёт тебе два упора и просит проверить свод, пока ключ остаётся у него.",p+Vector2(42,74),574,110)
	r._fit(h,SIGNS[side(s)] if state>0 else "Княжеская заслонка опущена",m.x,m.y+208,574,h.IVORY,h.BODY,20)
	w.button(h,m,"uncover","Поднять заслонку",0,269,419,state>0)
	w.button(h,m,"wedge","Широкий упор", -145,336,273,state==2)
	w.button(h,m,"brace","Узкий упор",145,336,273,state==3)
	w.button(h,m,"test","Проверить свод",0,411,419)
	r._fit(h,w.notice,m.x,m.y+450,584,h.GOLD,h.BODY,18)

static func plate_side(s)->int:
	return s.traces.get(96,side(s))

static func plate(f,s,a:Array,cmd:String):
	f.notice=""
	match cmd:
		"warm":
			a[1]=1
		"house","gate":
			if a[1]>0:a[1]=2+int(cmd=="gate")
			else:f.notice="Сначала согрей пластину, чтобы проступила метка."
		"engrave":
			if a[1]==2+plate_side(s):
				f.finish(s,s.g.locals,a)
				return
			f.notice="Упор оставляет чужую метку. Сверь назначение пластины."
		_:return
	f.work[PLATE]=a
	s.g.save_game()
	s.g.hud.queue_redraw()

static func plate_draw(f,h,s,p:Vector2,a:Array):
	var m:=p+Vector2(329,0)
	var r=s.reader
	r._fit(h,"Пароль пустого замка",m.x,m.y+42,585,h.GOLD,h.TITLE,31)
	r._paragraph(h,"Одна чистая пластина уцелела. Над огнём проступает черта прежнего писца. По ней можно выбрать держатель и нанести новую запись.",p+Vector2(42,73),574,97)
	var trace:String=["Метка отведена жильцам у стены.","Метка отведена воротному караулу."][plate_side(s)]
	r._fit(h,trace if a[1]>0 else "Метка ещё под воском",m.x,m.y+215,582,h.IVORY,h.BODY,20)
	f.btn(h,m,0,3,"warm","Согреть воск")
	f.btn(h,m,1,3,"house","Упор для дома")
	f.btn(h,m,2,3,"gate","Упор для ворот")
	f.btn(h,m,0,1,"engrave","Вырезать запись",362)
	r._fit(h,f.notice,m.x,m.y+426,584,h.GOLD,h.BODY,19)

class Art extends "res://craft24/geometry.gd":
	func shield(result:int)->Mesh:
		rng.seed=974
		ashlar(Vector3(0.,.29,.06),Vector3(1.19,.57,.72),.071,STONE_GREY,STONE)
		ashlar(Vector3(0.,.62,.06),Vector3(1.12,.13,.72),.048,IRON,METAL)
		for side_x:float in [-.46,.46]:
			rod(Vector3(side_x,.61,-.23),Vector3(side_x,1.28,-.23),.064,BRASS,METAL,10)
		var bottom:=.68 if result<0 else .94
		ashlar(Vector3(0.,bottom+.17,-.242),Vector3(.76,.34,.13),.052,OAK,WOOD)
		if result>=0:
			var width:=.45 if result==0 else .26
			ashlar(Vector3(0.,.77,-.60),Vector3(width,.16,.35),.036,BRASS,METAL)
			var plank_color:=Color("598d89") if result==0 else Color("96564b")
			flag(-.57,1.29,-.24,.38,.35,plank_color)
			jewel(.03,bottom+.20,-.157,.08,IVORY,CLOTH)
		return finish()


	func plate(result:int)->Mesh:
		rng.seed=979
		ashlar(Vector3(0.,.255,.04),Vector3(1.14,.51,.72),.047,STONE_GREY,STONE)
		ashlar(Vector3(0.,.54,.04),Vector3(1.19,.14,.75),.052,BEAM,WOOD)
		ashlar(Vector3(-.20,.66,.13),Vector3(.52,.10,.46),.032,IRON,METAL)
		ashlar(Vector3(.32,.68,.126),Vector3(.24,.14,.35),.04,OAK,WOOD)
		if result>=0:
			for j in 2+result:
				rod(Vector3(-.36+.14*j,.737,-.03),Vector3(-.30+.14*j,.738,.23),.029,BRASS,METAL,7)
			jewel(-.20,.745,.253,.045,IVORY,CLOTH)
		return finish()
