extends RefCounted

const ID:=90
const REGION:=12
const WORK:=360
const HAMMER:=361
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

static func next(s)->int:return int(bool(mask(s)&1))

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
	if item.get("stamp_stage",-1)==stage:return
	item.stamp_stage=stage
	item.title=AFTER[item.job] if stage==2 else NAMES[item.job]
	item.node.get_node("Assay90").mesh=Art.new().bench(item.job,stage)

static func use(w,item:Dictionary):
	var g=w.g
	var s=g.saga
	if not live(s):
		if s.answers.size()>ID and s.answers[ID]==item.job:g.note(RETURN[item.job],6.)
		return
	var mark:=1<<int(item.job)
	if mask(s)&mark:return
	s.witness.progress[WORK]=mask(s)|mark
	g.trail.speech.say(g.trail,"У подпорки жила отошла цельной пластиной." if item.job==0 else "Проба из отвала искрит, но расколота поперёк.","Ауле")
	g.note("Цельная пластина с малой искрой." if item.job==0 else "Яркая искра и продольный излом.",5.)
	if mask(s)==3:
		for j in s.needed():s.signal_event("gather",REGION,item.key)
		s.open()
	g.save_game()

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
