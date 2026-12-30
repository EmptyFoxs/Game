extends RefCounted

const ID:=125
const REGION:=31
const LIST:=500
const FORGE:=501
const TITLES:=["Обоз Ветеранов","Шплинт последней оси"]
const PROOF:=[
	["Четыре подводы берут по шесть ящиков. На каждой уже стоит бочка на два места.","Запасные мешки можно подвесить снаружи. Они не займут место четырёх ящиков на площадке."],
	["Во втулке не хватает одной шайбы. Если подогнать новую ось, она войдёт только в одну повозку.","Бочки с водой тяжелее платформы лучников. Для них мастер оставил толстый шплинт."]
]
const RESULT:=[
	"Мастер отдал ось водоносам. На месте старой втулки осталась низкая телега для пустых бочек.",
	"Лучники получили платформу. В кузнице оставили отметку, где будут ждать второй обоз."
]
const AFTER:=[
	"В подвале Младкор оставил заряд у бочек. Водоносы возьмут его вместе с первым куполом.",
	"Младкор отложил заряд у стрелковых щитов. Стража поставит купол рядом с платформой."
]

static func act(w,s,cmd:String):
	var id:int=w.key(s)
	var bits:int=w.progress.get(id,0)&3
	w.notice=""
	match cmd:
		"count_axle":bits|=1
		"weight_axle":bits|=2
		"read_axle","water_axle","archer_axle":
			if bits!=3:w.notice="Проверь обе записи, прежде чем распоряжаться обозом."
			elif cmd=="read_axle" and id==LIST:
				s.signal_event("room",REGION,"castle")
				w.install(s.g.locals)
				s.g.hud.queue_redraw()
				return
			elif id==FORGE and cmd in ["water_axle","archer_axle"]:
				var mode:=int(cmd=="archer_axle")
				w.Night.close(w,s,mode)
				s.g.trail.speech.say(s.g.trail,RESULT[mode],"Кузнец")
				return
			else:return
		_:return
	w.progress[id]=bits
	s.g.save_game()
	s.g.hud.queue_redraw()

static func draw(w,h,s,o:Vector2):
	var m:=o+Vector2(329,0)
	var r=s.reader
	var id:int=w.key(s)
	var forge:=int(id==FORGE)
	var bits:int=w.progress.get(id,0)&3
	r._fit(h,TITLES[forge],m.x,m.y+40,576,h.GOLD,h.TITLE,31)
	var text:String=s.echo(ID)
	if text.is_empty():text="У мастера осталась одна ось. В штабе считают, сколько можно увезти."
	r._paragraph(h,text,o+Vector2(43,73),572,94)
	for i in 2:
		r._paragraph(h,PROOF[forge][i] if bits&(1<<i) else ["Первая запись ещё не осмотрена.","Вторая запись ещё не осмотрена."][i],o+Vector2(43,171+64*i),571,61)
	w.button(h,m,"count_axle","Осмотреть втулку" if forge else "Посчитать подводы",-145,305,269,bool(bits&1))
	w.button(h,m,"weight_axle","Измерить шплинты" if forge else "Проверить бочки",145,305,269,bool(bits&2))
	if forge:
		w.button(h,m,"water_axle","Укрепить телегу с водой",-145,385,271)
		w.button(h,m,"archer_axle","Укрепить платформу",145,385,271)
	else:w.button(h,m,"read_axle","Назвать число Черепу",0,385,421,bits==3)
	r._fit(h,w.notice,m.x,m.y+445,575,h.GOLD,h.BODY,18)

class Art extends "res://craft24/geometry.gd":
	func wagon(forge:bool,mode:int)->Mesh:
		rng.seed=1250+int(forge)
		ashlar(Vector3(0.,.28,0.),Vector3(.64,.16,.43),.055,STONE_GREY,STONE)
		for z:float in [-.33,.33]:box(0.,.58,z,1.28,.22,.11,OAK,WOOD)
		rod(Vector3(-.7,.53,0.),Vector3(.72,.53,0.),.088,BEAM,WOOD,10)
		if forge:
			for x:float in [-.38,.38]:band(x,.13,.68,.124,.096,IRON,METAL,10)
			if mode>=0:box(-.42+mode*.84,.78,.13,.19,.07,.37,BRASS,METAL)
		else:
			for x:float in [-.38,.38]:box(x,.73,0.,.42,.24,.55,Color("948066"),WOOD)
		return finish()
