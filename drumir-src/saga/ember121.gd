extends RefCounted

const ID:=121
const REGION:=18
const CUP:=485
const TITLE:="Крошка с посоха"
const TRACE:=[
	"Крошка затвердела в холодной чаше. Умка сможет донести её до Лаита.",
	"На тёплом серебре остались два кольца. Дозорный знает, на сколько хватит защиты."
]
const AFTER:=[
	"Умка оставил лепёшку для Лаита. Дозор просит сверить свитки Грыма у дверей Первохрама.",
	"Крупинку принял дозорный. Посох Лаита молчит, и Грым приносит отдельный свиток защиты."
]

static func act(w,s,cmd:String):
	var stage:int=w.progress.get(CUP,0)&3
	w.notice=""
	match cmd:
		"cold":stage|=1
		"warm":stage|=2
		"preserve","compare":
			if stage!=3:w.notice="Приложи чашу к обеим меткам и сравни следы."
			else:
				var side:=int(cmd=="compare")
				w.Night.close(w,s,side)
				s.g.trail.speech.say(s.g.trail,TRACE[side],"Умка")
				return
		_:return
	w.progress[CUP]=stage
	s.g.save_game()
	s.g.hud.queue_redraw()

static func draw(w,h,s,o:Vector2):
	var m:=o+Vector2(329,0)
	var r=s.reader
	var state:int=w.progress.get(CUP,0)&3
	r._fit(h,TITLE,m.x,m.y+40,576,h.GOLD,h.TITLE,31)
	r._paragraph(h,"Умка держит посох над серебряной чашей. Холод сохраняет крошку, тепло показывает след действия чар. Сравни оба следа, прежде чем выбрать.",o+Vector2(43,74),572,109)
	r._paragraph(h,TRACE[0] if state&1 else "Холодный край ещё не проверен.",o+Vector2(43,187),571,58)
	r._paragraph(h,TRACE[1] if state&2 else "На тёплом краю ещё нет оттиска.",o+Vector2(43,249),571,58)
	w.button(h,m,"cold","Приложить к холодному краю",-145,315,273,bool(state&1))
	w.button(h,m,"warm","Приложить к тёплому краю",145,315,273,bool(state&2))
	w.button(h,m,"preserve","Сберечь для Лаита",-145,393,273)
	w.button(h,m,"compare","Оставить пробу дозору",145,393,273)
	r._fit(h,w.notice,m.x,m.y+453,575,h.GOLD,h.BODY,18)

class Art extends "res://craft24/geometry.gd":
	func shell(result:int)->Mesh:
		rng.seed=1210
		ashlar(Vector3(0.,.17,0.),Vector3(.60,.24,.40),.05,STONE_GREY,STONE)
		box(0.,.48,0.,1.24,.15,.82,OAK,WOOD)
		var metal_color:=Color("9daeb0")
		band(0.,.06,.57,.28,.16,metal_color,METAL,16)
		ring(0.,.06,.74,.30,.28,.052,metal_color,METAL,16)
		rod(Vector3(-.54,.59,-.27),Vector3(.46,.62,-.29),.043,BEAM,WOOD,10)
		if result==0:stone(Vector3(-.09,.77,.06),Vector3(.067,.041,.053),Color("813d35"),STONE,8)
		if result==1:
			for x:float in [-.36,.36]:band(x,.05,.59,.08,.042,BRASS,METAL,12)
		return finish()
