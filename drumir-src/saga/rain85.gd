extends RefCounted

const ID:=85
const REGION:=10
const KEY:=340
const MATS:=341
# The first step when diverting water is a pickup. Only the drop-off
# commits the survivor, so the carrier may still turn back.
const CARRY:=3
const MAT_SITES:=["rain85_mat_a","rain85_mat_b"]
const MAT_LABELS:=["Циновка с верблюжьим знаком","Циновка со знаком баллисты"]
const MAT_LOCATIONS:=[Vector2(-12.4,14.1),Vector2(12.9,12.6)]
const MATS_RESULT:=[
	"Караванный знак остался на мокрой циновке. Её забрали водоносы.",
	"Метка орудия на полотне сохранилась. Циновку привязали к щиту расчёта."
]
const SITES:=["rain85_civilians","rain85_ballista"]
const LABELS:=["Водоносы у стены","Расчёт у баллисты"]
const ACTIONS:=["Накрыть водоносов","Укрыть расчёт"]
const RETURN:=[
	"Последние водоносы дошли под мокрыми циновками. Они ждут у повозки, где встречают отставших.",
	"Расчёт остался у орудия. Он отвёл последний обстрел и оставил у стены знак безопасного прохода."
]

static func live(s)->bool:
	return s.current()==ID and s.active and not s.receipt and not s.tracing and not s.oath and s.goal()[0]=="siege"

static func outcome(s)->int:return s.witness.history.get(KEY,[REGION,"city",-1])[2]

static func remembered(s)->int:
	return s.witness.history.get(s.witness.Well84.KEY,[7,"city",0])[2]

static func tracing(s)->bool:
	return s.current()==ID and s.active and s.tracing and not s.receipt and not s.ready()

static func next_mat(s)->String:
	return MAT_SITES[0 if not int(s.witness.progress.get(MATS,0))&1 else 1]

static func mat_hint()->String:
	return "За воротами каньона осмотри циновки с караванным знаком и со знаком орудия. Они сохнут по разные стороны дороги."

static func mat_anchors(w,k:Vector2i,c:Vector2,special:Array,things:Array):
	if k!=w.data.CELLS[REGION]:return
	for i in MAT_SITES.size():
		var at:Vector2=MAT_LOCATIONS[i]
		special.append(at)
		things.append({"key":MAT_SITES[i],"kind":"rain85_mat","title":MAT_LABELS[i],"pos":c+at,"index":i})

static func mat_mesh(w,item:Dictionary,root:Node3D):
	var prop:=MeshInstance3D.new()
	prop.mesh=Art.new().cover(item.index,true)
	prop.material_override=w.scenery._style(false)
	prop.scale=Vector3(.73,.61,.79)
	prop.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	root.add_child(prop)

static func mat_use(w,item:Dictionary):
	var s=w.g.saga
	var i:int=item.index
	var prior:Array=s.witness.history.get(MATS,[])
	if not prior.is_empty() and prior[2]==i:
		w.g.note(MATS_RESULT[i],4.)
		return
	if not tracing(s):return
	var mask:int=s.witness.progress.get(MATS,0)
	if mask&(1<<i):return
	s.witness.progress[MATS]=mask|(1<<i)
	w.g.note("На мокром полотне сохранилось клеймо. "+MAT_LABELS[i]+".",4.)
	s.signal_event("gather",REGION,MAT_SITES[i])
	if s.ready():s.open()
	w.g.save_game()

static func briefing(s)->String:
	var extra:=" Циновки уже на месте." if s.decision>=0 else ""
	return "Вода у "+("водоносов." if remembered(s)==0 else "баллисты.")+" Укрой их сразу или забери бурдюки и перенеси на другую сторону знамени."+extra

static func place(battle):
	var l=battle.g.locals
	var s=battle.g.saga
	if not battle.defending or battle.region!=REGION or not live(s) or outcome(s)>=0:return
	var home:Vector2=battle.fort.flag
	var origin:Vector2=l.data.start
	var positions:Array[Vector2]=[]
	for i in SITES.size():
		var at:=home+Vector2((-4. if i==0 else 4.),1.7+remembered(s)*.69)
		if not l.valid(at,.48) or l.nav.plan(origin,at).is_empty():
			at=s.witness.Palms80.place(l,home,i*2+1,positions)
		positions.append(at)
		var node:=MeshInstance3D.new()
		node.name=SITES[i]
		node.mesh=Art.new().cover(i,false,i==remembered(s))
		node.material_override=battle.fort.material
		node.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		node.position=Vector3(at.x,0.,at.y)
		l.root.add_child(node)
		l.sites[SITES[i]]={"key":SITES[i],"title":LABELS[i],"pos":at,"node":node}

static func usable(battle,key:String)->bool:
	return battle.defending and battle.region==REGION and live(battle.g.saga) and key in SITES and battle.g.locals.sites.has(key) and battle.g.saga.witness.progress.get(KEY,0) in [0,CARRY]

static func use(battle,key:String):
	var s=battle.g.saga
	var i:=SITES.find(key)
	if i<0 or not usable(battle,key) or not battle.g.locals.near(key):return
	var supply:=remembered(s)
	if i!=supply and s.witness.progress.get(KEY,0)!=CARRY:
		battle.g.note("Циновки сухие. Забери воду у "+("водоносов." if supply==0 else "баллисты."),3.)
		return
	s.witness.progress[KEY]=i+1
	var node:MeshInstance3D=battle.g.locals.sites[key].node
	node.mesh=Art.new().cover(i,true)
	if i==0:
		battle._ally(battle.hero_pos()+Vector2(-1.05,-.75))
		battle.g.note("Водонос спрятался под циновкой. К знамени пришёл караульный.",4.)
	else:
		battle.fire_wait=0.
		# A loaded engine should actually fire, even on a fresh cooldown.
		var distance:=INF
		var target:=Vector2.ZERO
		for foe in battle.g.foes:
			if foe.dead or not foe.active:continue
			var pos:Vector2=battle._pos(foe)
			var d:=pos.distance_squared_to(battle.fort.flag)
			if d<distance:
				distance=d
				target=pos
		if distance<INF:
			battle.fort.fire(target)
			battle._shot(battle.g.floor_pos(battle.fort.engine,1.69),target,false)
		battle.g.note("Расчёт под мокрой циновкой прикрыл знамя. Баллиста снова заряжена.",4.)
	s.g.save_game()

static func divert(battle):
	var s=battle.g.saga
	var origin:=remembered(s)
	var key:String=SITES[origin]
	if not usable(battle,key) or s.witness.progress.has(KEY):return
	var l=battle.g.locals
	if not l.near(key):
		l.walk(l.sites[key].pos)
		battle.g.note("Подойди к бурдюкам и забери воду.",2.)
		return
	l.stop()
	s.witness.progress[KEY]=CARRY
	l.sites[key].node.mesh=Art.new().cover(origin,false)
	battle.g.note("Вода у тебя. Накрой людей у стены или расчёт у орудия.",4.)

static func finish(battle):
	if not battle.defending or battle.region!=REGION:return
	var s=battle.g.saga
	if not live(s):return
	if s.decision>=0:s.witness.history[MATS]=[REGION,"city",s.decision]
	var used:int=s.witness.progress.get(KEY,0)
	s.witness.history[KEY]=[REGION,"city",used-1 if used in [1,2] else remembered(s)]
	s.witness.progress.erase(KEY)
	s.g.save_game()

static func after(l):
	if not l.active or l.region!=REGION or l.kind!="city":return
	var s=l.g.saga
	var selected:=outcome(s)
	if selected<0 or s.answers.size()<=ID:return
	var key:String=SITES[selected]
	if l.sites.has(key):return
	var positions:Array[Vector2]=[]
	var at:Vector2=s.witness.Palms80.place(l,l.sites.landmark.pos,selected,positions)
	var node:=MeshInstance3D.new()
	node.name=key
	node.mesh=Art.new().cover(selected,true)
	node.material_override=l.streets._material._material
	node.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	node.position=Vector3(at.x,0.,at.y)
	l.root.add_child(node)
	l.sites[key]={"key":key,"title":LABELS[selected],"pos":at,"node":node}

static func revisit(l,key:String)->bool:
	var i:=SITES.find(key)
	if i<0:return false
	l.g.note(RETURN[i],5.)
	return true

static func tabs(battle,h):
	if battle.region!=REGION or not battle.defending or not live(battle.g.saga):return
	var s=battle.g.saga
	var carrying:bool=s.witness.progress.get(KEY,0)==CARRY
	for i in SITES.size():
		if not usable(battle,SITES[i]):continue
		var pos:=Vector2(h.size.x*.5+240.*(i-.5),204.)
		if not carrying and i!=remembered(s):
			h.button("siege_divert85","Взять воду",pos,219,battle.g.locals.near(SITES[1-i]),54)
		else:
			h.button("siege_"+SITES[i],ACTIONS[i],pos,219,battle.g.locals.near(SITES[i]),54)

class Art extends "res://craft24/geometry.gd":
	func cover(i:int,saved:bool,water:=false)->Mesh:
		rng.seed=850+i
		if water:
			for x:float in [-.33,.33]:
				stone(Vector3(x,.33,.46),Vector3(.23,.30,.23),Color("a9794e"),CLOTH,10,.023)
				rod(Vector3(x,.52,.46),Vector3(x,.72,.46),.069,IVORY,CLOTH,8)
		if i==0:
			for x:float in [-.79,.79]:
				rod(Vector3(x,.0,-.22),Vector3(x,1.44,.09),.073,OAK,WOOD,8)
			box(0.,1.32,.105,1.77,.107,.21,BEAM,WOOD)
			for j in 7:
				var x:=-.693+.231*j
				box(x,.94,.176,.23,.70,.078,Color("80745d") if not saved else Color("5b776d"),CLOTH)
			for z:float in [-.19,.11]:band(-.46,z,.20,.154,.34,BEAM,WOOD,10)
		else:
			for x:float in [-.66,.66]:
				rod(Vector3(x,.0,-.17),Vector3(x,1.19,.07),.064,BRONZE,METAL,8)
				rod(Vector3(x,.03,.41),Vector3(x,1.19,.07),.056,IRON,METAL,8)
			box(0.,1.12,.085,1.51,.105,.38,BEAM,WOOD)
			for j in 5:
				var y:=.99-.085*j
				box(0.,y,.244,1.39,.076,.060,Color("575a71") if saved else Color("766b5e"),CLOTH)
			if saved:jewel(.58,1.24,.158,.07,BRASS,METAL)
		return finish()
