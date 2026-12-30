extends RefCounted

const ID:=131
const REGION:=13
const FIT:=262
const KEY:=524
const REPLY:=[
	"Работники сняли стальной засов. За камнем щёлкнула цепь и открылся путь к Очагу.",
	"Мастер повторил ритм. Под приводом выдвинулась дощечка с линией старого Очага."
]
const PATTERNS:=[["tap131","hold131","tap131"],["hold131","tap131","tap131"]]
const MARKS:=["Короткий, длинный, короткий.","Длинный, короткий, короткий."]

static func side(s)->int:
	return s.witness.history.get(s.witness.Echo130.WATCH,[REGION,"dungeon",0])[2]

static func adjust(f,s,a:Array,cmd:String):
	f.notice=""
	if cmd=="listen131":a[1]=maxi(1,a[1])
	elif cmd in ["tap131","hold131"]:
		if a[1]==0:f.notice="Прислушайся к рычагу. Привод повторяет ответ с паузой."
		elif cmd!=PATTERNS[side(s)][a[1]-1]:
			a[1]=1
			f.notice="Работники опустили рычаг. Повтори ритм с начала."
		elif a[1]==3:
			var mode:=side(s)
			s.witness.history[KEY]=[REGION,"dungeon",mode]
			f.finish(s,s.g.locals,a)
			s.g.trail.speech.say(s.g.trail,REPLY[mode],"Приблуда")
			return
		else:a[1]+=1
	else:return
	f.work[FIT]=a
	s.g.save_game()
	s.g.hud.queue_redraw()

static func draw(f,h,s,o:Vector2,a:Array):
	var m:=o+Vector2(329,0)
	var r=s.reader
	r._fit(h,"Ответ снизу",m.x,m.y+40,576,h.GOLD,h.TITLE,31)
	r._paragraph(h,"Рычаг ходит в такт стуку. Мастер услышит ритм только после того, как механизм затихнет.",o+Vector2(43,75),575,95)
	r._paragraph(h,MARKS[side(s)] if a[1]>0 else "Прислушайся к паузе между ударами.",o+Vector2(43,176),575,78)
	f.btn(h,m,0,1,"listen131","Выслушать ритм",276)
	f.btn(h,m,0,2,"tap131","Короткий нажим",358)
	f.btn(h,m,1,2,"hold131","Длинный нажим",358)
	var status:String=f.notice if not f.notice.is_empty() else "Передано %d из 3"%maxi(0,a[1]-1)
	r._fit(h,status,m.x,m.y+433,575,h.GOLD,h.BODY,18)

class Art extends "res://craft24/geometry.gd":
	func drive(result:int)->Mesh:
		rng.seed=1310
		ashlar(Vector3(0.,.18,0.),Vector3(.72,.23,.46),.05,STONE_GREY,STONE)
		for z:float in [-.25,.25]:box(0.,.46,z,1.21,.23,.09,BEAM,WOOD)
		for i in 8:
			var x:=-.49+i*.14
			rod(Vector3(x,.57,-.22),Vector3(x,.65,.26),.047,BRASS if i%2 else IRON,METAL,8)
		rod(Vector3(.0,.41,.09),Vector3(-.32 if result==0 else .37,1.01,.297),.066,IRON,METAL,9)
		if result==1:box(.35,.45,-.28,.39,.036,.25,IVORY,CLOTH)
		return finish()
