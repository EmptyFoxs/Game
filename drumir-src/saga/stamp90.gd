extends RefCounted

const ID:=90
const REGION:=12
const WORK:=360
const HAMMER:=361
# WORK held a two-bit sample mask in older saves. Keep those samples.
const LEVER:=4
const SIEVE:=8
const FINISHED:=16
const PRESERVE:=32
const ARMED:=64
const SHIFT:=128
const SITES:=["stamp90_seam","stamp90_waste"]
const OFFSETS:=[Vector2(-9.6,16.8),Vector2(10.8,14.1)]
const NAMES:=["Разлом у подпорки","Старая проба в отвале"]
const AFTER:=["Перебранные кирки","Образец под слюдой"]
const RETURN:=["Ауле отдал проходчикам склёпанные кирки. Одну оставили у подпорки для дежурной смены.","Ауле укрыл целую жилу слюдой. Запасные кирки ждут ремонта, зато под стеклом сохранился рисунок искры."]
const HAMMER_TITLE:="Молот без рукояти"
const HAMMER_AFTER:=["Молот с каменной рукоятью","Молот у испытательной наковальни"]
const HAMMER_REPORT:=["Ауле снял обугленную рукоять и надел каменную. Молот оставили в кузнице вместе с починенным инструментом.","Ауле не стал бить по жиле. Он оставил образец под слюдой и проверяет искру через деревянный упор."]

static func live(s)->bool:
	return s.active and s.current()==ID and not s.receipt and not s.tracing and not s.oath and not s.ready()

static func mask(s)->int:return s.witness.progress.get(WORK,0)&3

static func route(s)->int:
	var work:int=s.witness.progress.get(WORK,0)
	if work&LEVER:return 0
	if work&SIEVE:return 1
	if mask(s)==3:return int(using_rod(s))
	return int(bool(mask(s)&1))

static func result(s)->int:
	var work:int=s.witness.progress.get(WORK,0)
	return int(bool(work&PRESERVE)) if work&FINISHED and mask(s)==3 else -1

static func hint(s)->String:
	var work:int=s.witness.progress.get(WORK,0)
	if work&LEVER:return "Встань у подпорки со стороны жилы и оттяни рычаг на себя. Иди от камня к концу рукояти."
	if work&SIEVE:return "Пройди вдоль сита. Сначала к левой скобе, затем к правой." if not work&SHIFT else "Вернись к левой скобе сита, чтобы отделить искру."
	if mask(s)==3:return "Закрепи кирки у подпорки или укрой искру в отвале. Реши на месте, куда пойдёт металл."
	if mask(s)==1:return "У отвала справа просей щебень. Пластина уже снята."
	if mask(s)==2:return "Искра у тебя. Слева у подпорки отожми пластину рычагом."
	return "Сравни две пробы за воротами рудника. Слева у подпорки есть рычаг, справа в отвале осталось сито."

static func title(s,i:int)->String:
	var work:int=s.witness.progress.get(WORK,0)
	if mask(s)==3:return ["Склепать кирки","Укрыть искру"][i]
	if mask(s)&(1<<i):return ["Пластина снята","Искра найдена"][i]
	if i==0 and work&LEVER:return "Потянуть рычаг" if work&ARMED else "К началу рычага"
	if i==1 and work&SIEVE:return "Вправо по ситу" if work&ARMED and not work&SHIFT else "Влево по ситу"
	return ["Зацепить рычаг","Взяться за сито"][i]

static func anchors(w,k:Vector2i,c:Vector2,spots:Array,objects:Array):
	if k!=w.data.CELLS[REGION]:return
	for i in 2:
		spots.append(OFFSETS[i])
		objects.append({"key":SITES[i],"kind":"stamp90","title":NAMES[i],"pos":c+OFFSETS[i],"job":i})

static func visible(s,item:Dictionary)->bool:
	return live(s) or (s.answers.size()>ID and s.answers[ID]==item.job)

static func create(w,item:Dictionary,node:Node3D):
	var model:=MeshInstance3D.new()
	model.name="Assay90"
	model.mesh=Art.new().bench(item.job,-1)
	model.material_override=w.scenery._style(false)
	model.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	node.add_child(model)

static func refresh(s,item:Dictionary):
	var stage:=2 if s.answers.size()>ID and s.answers[ID]==item.job else int(bool(mask(s)&(1<<item.job)))
	item.title=AFTER[item.job] if stage==2 else title(s,item.job)
	if stage==0 and s.witness.progress.get(WORK,0)&(LEVER<<item.job):stage=3
	if item.get("stamp_stage",-1)==stage:return
	item.stamp_stage=stage
	item.node.get_node("Assay90").mesh=Art.new().bench(item.job,stage)

static func use(w,item:Dictionary):
	var g=w.g
	var s=g.saga
	if not live(s):
		if s.answers.size()>ID and s.answers[ID]==item.job:g.note(RETURN[item.job],6.)
		return
	var i:int=item.job
	if mask(s)==3:
		s.witness.progress[WORK]=3|FINISHED|(PRESERVE if i else 0)
		for j in s.needed():s.signal_event("gather",REGION,item.key)
		s.open()
	elif mask(s)&(1<<i):
		g.note(hint(s),5.)
		return
	else:
		var tool:=SIEVE if i else LEVER
		if not s.witness.progress.get(WORK,0)&tool:
			s.witness.progress[WORK]=mask(s)|tool
		g.note(hint(s),6.)
	g.save_game()

# Actual movement along the handle or across the sieve. The guide can
# bring the hero to a tool, but cannot do either stroke on arrival.
static func tick(w,p:Vector2):
	var s=w.g.saga
	var work:int=s.witness.progress.get(WORK,0)
	if not work&(LEVER|SIEVE) or not live(s) or w.g.page!="" or w.g.hp<=0:return
	var i:=int(bool(work&SIEVE))
	var key:String=SITES[i]
	if not w.objs.has(key):return
	var d:Vector2=p-w.objs[key].pos
	var along:float=d.x if i else d.y-1.23
	var offset:float=d.y-1.13 if i else d.x
	if absf(offset)>.56 or absf(along)>1.5:
		if work&ARMED:s.witness.progress[WORK]=mask(s)|(SIEVE if i else LEVER)
		return
	if along<-.57 and not work&ARMED:
		s.witness.progress[WORK]=work|ARMED
		w.g.note("Сдвинь сито вправо" if i else "Отступи от жилы",4.)
		return
	if not work&ARMED:return
	if work&SHIFT:
		if along>-.57:return
	elif along<.57:return
	elif i:
		s.witness.progress[WORK]=work|SHIFT
		w.g.note("Теперь влево до скобы",4.)
		return
	s.witness.progress[WORK]=mask(s)|(1<<i)
	w.g.trail.speech.say(w.g.trail,"В сите осталась живая искра." if i else "Пластина сошла целиком.","Ауле")
	w.g.note(hint(s),6.)
	w.refresh()
	w.g.save_game()

static func using_rod(s)->bool:
	return s.witness.history.get(s.witness.Heart89.KEY,[10,"dungeon",0])[2]==1

static func hammer(w,s,cmd:String):
	var stage:int=w.progress.get(HAMMER,0)
	w.notice=""
	match cmd:
		"inspect":
			stage=1
		"stone","wedge":
			if stage==0:
				w.notice="Сначала посмотри на рукоять и упор."
			elif (cmd=="wedge")==using_rod(s):
				w.Night.close(w,s,int(using_rod(s)))
				return
			else:w.notice="Головка ходит. Ещё раз сверь след осколка."
		_:return
	w.progress[HAMMER]=stage
	s.g.save_game()
	s.g.hud.queue_redraw()

static func draw(w,h,s,p:Vector2):
	var m:=p+Vector2(329,0)
	var r=s.reader
	var seen:bool=w.progress.get(HAMMER,0)==1
	r._fit(h,HAMMER_TITLE,m.x,m.y+42,586,h.GOLD,h.TITLE,31)
	r._paragraph(h,"Ауле ждёт пробу крепления. Он может заменить рукоять каменной или поджать головку косым клином на наковальне.",p+Vector2(44,74),575,113)
	var note:="Под головкой след косой тяги от Сердца." if using_rod(s) else "На головке насечка от короткой распорки."
	r._fit(h,note if seen else "Насечка ещё под копотью",m.x,m.y+238,585,h.IVORY,h.BODY,21)
	w.button(h,m,"inspect","Протереть головку",0,296,410,seen)
	w.button(h,m,"stone","Каменная рукоять",-146,381,270)
	w.button(h,m,"wedge","Косой клин",146,381,270)
	r._fit(h,w.notice,m.x,m.y+435,579,h.GOLD,h.BODY,20)

class Art extends "res://craft24/geometry.gd":
	func bench(i:int,state:int)->Mesh:
		rng.seed=907+i
		ashlar(Vector3(0.,.257,0.),Vector3(.99,.51,.62),.071,STONE_GREY,STONE)
		if i<2:
			for j in 5:
				var x:float=-.41+.20*j
				var split:=.0 if i==0 else .069*j
				stone(Vector3(x,.462+.063*j,-.052+split),Vector3(.194,.166,.19),Color("928582") if i==1 else Color("79634e"),STONE,12,.018)
				jewel(x,.538+.065*j,.043+split,.041,BRASS,METAL)
			if state==3:
				if i==0:
					rod(Vector3(0.,.87,.18),Vector3(0.,.42,1.95),.069,OAK,WOOD,10)
					rod(Vector3(-.33,.42,1.95),Vector3(.33,.42,1.95),.086,BRASS,METAL,10)
					ashlar(Vector3(0.,.36,.74),Vector3(.26,.31,.15),.04,IRON,METAL)
				else:
					for z:float in [.74,1.52]:
						rod(Vector3(-.98,.33,z),Vector3(.98,.33,z),.046,BRASS,METAL)
					for x:float in [-.94,.94]:
						rod(Vector3(x,.33,.71),Vector3(x,.33,1.55),.069,OAK,WOOD)
					for n in 9:
						var x:float=-.8+.2*n
						rod(Vector3(x,.32,.74),Vector3(x,.32,1.52),.024,IRON,METAL)
			if state==1:jewel(.0,1.07,.27,.14,Color("f5c252"),LIGHT)
			if state==2 and i==0:
				for x:float in [-.39,.25]:
					rod(Vector3(x,.49,-.31),Vector3(x,.61,.23),.043,OAK,WOOD,10)
					ashlar(Vector3(x,.639,.181),Vector3(.36,.09,.128),.043,IRON,METAL)
			if state==2 and i==1:
				ashlar(Vector3(.09,.873,.029),Vector3(.68,.037,.46),.018,Color("789080"),GLASS)
		else:
			ashlar(Vector3(.0,.609,.02),Vector3(.81,.22,.41),.052,IRON,METAL)
			var from:=Vector3(-.51,.726,.218)
			var to:=Vector3(.17,.83,.069)
			if state!=1:rod(from,to,.047,STONE_GREY if state==0 else OAK,STONE if state==0 else WOOD,12)
			ashlar(Vector3(.26,.847,.052),Vector3(.39,.22,.287),.045,BRASS,METAL)
			if state==1:box(.24,.712,.18,.28,.061,.13,BEAM,WOOD)
		return finish()
