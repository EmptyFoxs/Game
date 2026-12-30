extends RefCounted

const ID:=88
const KEY:=353
const TITLE:="Беззвучный колокол"
const AFTER:=["Войлок у раненых","Отведённый канат в приделе"]
const REPORT:=[
	"Под бронзу у раненых подложили войлок. Лекари слышат дыхание больных, а дрожь уходит в каменный пол.",
	"Канат закрепили в пустом приделе. Когда колокол отзывается на зов, люди могут остаться у главного входа."
]
const VISUAL:=["Кромка дрожит слева, над носилками.","Кромка дрожит справа, под аркой с белой нитью."]

static func side(s)->int:
	return int(s.answers.size()>87 and s.answers[87]==1)

static func act(w,s,cmd:String):
	var stage:int=w.progress.get(KEY,0)
	w.notice=""
	match cmd:
		"watch":
			stage=1
			w.notice=VISUAL[side(s)]
		"cloth","rope":
			if stage==0:
				w.notice="Сначала придержи неподвижный язык. Посмотри, где дрожит кромка."
			elif int(cmd=="rope")==side(s):
				w.Night.close(w,s,side(s))
				return
			else:w.notice="Дрожь не стихла. Убери натяжение и сверь кромку снова."
		_:return
	w.progress[KEY]=stage
	s.g.save_game()
	s.g.hud.queue_redraw()

static func draw(w,h,s,p:Vector2):
	var m:=p+Vector2(329,0)
	var watched:bool=w.progress.get(KEY,0)==1
	var r=s.reader
	r._fit(h,TITLE,m.x,m.y+40,586,h.GOLD,h.TITLE,31)
	r._paragraph(h,"Звук пропал, но колокол отвечает на зов. Найди, куда уходит дрожь. У раненых можно подложить войлок. Под аркой можно натянуть отводной канат.",p+Vector2(42,71),579,110)
	var y:=m.y+222
	var accent:=Color("edc581")
	h.draw_arc(Vector2(m.x,y),39.,PI,TAU,24,Color("8c6948"),7.,true)
	h.draw_line(Vector2(m.x-38.,y),Vector2(m.x+38.,y),accent,5.,true)
	if watched:
		var x:=m.x+38.*(2*side(s)-1)
		for i in 3:h.draw_line(Vector2(x-6.,y+10.+6.*i),Vector2(x+6.,y+10.+6.*i),accent,2.,true)
	r._fit(h,VISUAL[side(s)] if watched else "Кромку пока не проверяли",m.x,m.y+269,580,h.IVORY,h.BODY,21)
	w.button(h,m,"watch","Придержать язык",0,322,419,watched)
	w.button(h,m,"cloth","Подложить войлок",-144,398,270)
	w.button(h,m,"rope","Натянуть канат",144,398,270)
	r._fit(h,w.notice,m.x,m.y+452,591,h.GOLD,h.BODY,19)

class Art extends "res://craft24/geometry.gd":
	func build(result:int)->Mesh:
		rng.seed=880
		for x:float in [-.64,.64]:
			ashlar(Vector3(x,.67,.04),Vector3(.22,1.33,.27),.045,STONE_GREY,STONE)
		box(0.,1.43,.04,1.51,.21,.31,BEAM,WOOD)
		rod(Vector3(0.,1.20,.04),Vector3(0.,1.42,.04),.06,Color("70747c"),METAL,10)
		rod(Vector3(0.,.56,.04),Vector3(0.,.708,.04),.395,Color("97744c"),METAL,28)
		rod(Vector3(0.,.696,.04),Vector3(0.,.88,.04),.324,Color("a38157"),METAL,28)
		rod(Vector3(0.,.863,.04),Vector3(0.,1.15,.04),.247,Color("a88759"),METAL,28)
		stone(Vector3(0.,1.155,.04),Vector3(.24,.13,.24),Color("a88759"),METAL,17,.01)
		if result<1:
			box(-.54,.24,.08,.34,.16,.46,Color("648374"),CLOTH)
			if result==0:box(-.246,.585,.22,.2,.124,.26,Color("82a192"),CLOTH)
		if result!=0:
			rod(Vector3(.06,.551,.081),Vector3(.60,.27,.26),.029,IVORY,CLOTH,7)
		return finish()
