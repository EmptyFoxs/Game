extends RefCounted

const ID:=170
const REGION:=7
const KEY:=680
const SITES:=["tide170_west","tide170_east","tide170_bow","tide170_tower"]
const OFFSETS:=[Vector2(-2.5,-21.5),Vector2(5.,-21.5),Vector2(1.,-22.),Vector2(1.,-18.)]
const AFTER:=["Баржа у берега. Матросы приняли линь.","Башня ответила. Путь к проливу открыт."]
const WEST:=1
const EAST:=2
const FLAGS:=3
const LOAD:=4
const HOOK:=8
const MOORED:=32
const TOWED:=64
const SIGNAL:=65

# A hooked line uses bits 6–7 for any pennants already recovered.
# Leaving the winch after a reload must give those pennants back.
static func valid(n:int)->bool:
	return (n>=0 and n<HOOK) or (n>=HOOK and n<=255 and (n&63)>=HOOK and (n&63)<=MOORED)
static func stage(s)->int:return int(s.witness.progress.get(KEY,0))&63
static func _kept(s)->int:return int(s.witness.progress.get(KEY,0))>>6
static func applies(s)->bool:return s.current()==ID and not s.tracing and not s.oath and not s.scout
static func live(s)->bool:
	return applies(s) and s.active and not s.receipt and not s.ready() and not s.witness.history.has(KEY)

static func dry(s)->bool:return s.witness.history.get(676)==[7,"city",0]
static func names(s)->bool:return s.witness.history.get(681)==[7,"city",0]
static func opening(s)->float:return 1.22 if s.witness.history.get(681)==[7,"city",1] else .78
static func bearing(s)->String:return "слева" if dry(s) else "справа"

static func hint(s)->String:
	var n:=stage(s)
	if n==MOORED:return "Закрепи линь у баллисты."
	if n>=HOOK:return "Держись у баллисты, пока лебёдка тянет баржу."
	if (n&FLAGS)==FLAGS:
		if names(s):return "Список уцелел. Передай оба вымпела на башне."
		return "У башни встань "+bearing(s)+" от мачты и подними вымпелы."
	if n&LOAD:return "Когда баржа между столбами, стреляй линём!"
	if n&WEST:return "Сними синий вымпел с обломка восточнее баллисты."
	if n&EAST:return "Сними алый вымпел с обломка западнее баллисты."
	return "На севере заряди баллисту или сними вымпелы по бокам."

static func target(w)->Vector2:
	var s=w.g.saga
	var n:=stage(s)
	var c:Vector2=w.center(REGION)
	if n>=HOOK:return c+OFFSETS[2]
	if (n&FLAGS)==FLAGS:return c+OFFSETS[3]+Vector2(-1.3 if dry(s) else 1.3,0.)
	if n&WEST:return c+OFFSETS[1]
	if n&EAST:return c+OFFSETS[0]
	return c+OFFSETS[2]

static func install(w,k:Vector2i,c:Vector2):
	for j in SITES.size():
		w.spawn_site(k,{"key":SITES[j],"kind":"tide170","title":"Чужое море","pos":c+OFFSETS[j],"job":j})

static func visible(s,_item:Dictionary)->bool:return live(s) or s.witness.history.has(KEY)

static func _part(w,node:Node3D,label:String,mesh:Mesh)->MeshInstance3D:
	var mark:=MeshInstance3D.new()
	mark.name=label
	mark.material_override=w.places._material
	mark.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	mark.mesh=mesh
	node.add_child(mark)
	return mark

static func create(w,item:Dictionary,holder:Node3D):
	_part(w,holder,"Wreck",null)
	if item.job==2:
		item.barge=_part(w,holder,"Barge",Art.new().hull())
		item.line=_part(w,holder,"Line",Art.new().rope())
		item.line.visible=false
		item.phase=0.
		item.aim=false

# The exposed shoal after a successful diversion slows the passing barge.
# This motion is local. A restored catch keeps its remaining length of line.
static func _pose(s,item:Dictionary,n:int):
	if n<HOOK:
		item.barge.position=Vector3(cos(item.phase)*3.5,.1+.072*sin(item.phase*2.),-3.7)
		item.aim=absf(item.barge.position.x)<=opening(s)
		item.line.visible=false
	elif n==SIGNAL:
		item.barge.position=Vector3(3.3,.12,-4.1)
		item.line.visible=false
	else:
		var f:=clampf(float(n-HOOK)/(MOORED-HOOK),0.,1.)
		item.barge.position=Vector3(0.,.12,lerpf(-3.7,-1.7,f))
		item.line.visible=true
		item.line.scale.z=-item.barge.position.z-.44

static func refresh(s,item:Dictionary):
	var n:int=TOWED+s.witness.history[KEY][2] if s.witness.history.has(KEY) else stage(s)
	var j:int=item.job
	if j==2:_pose(s,item,n)
	var state:=HOOK if n>=HOOK and n<MOORED else n
	if item.get("state",-1)==state:return
	item.state=state
	if n>=TOWED:item.title=["Обломки","Обломки","Баржа у мели" if n==TOWED else "Баллиста","Сигнальная башня"][j]
	elif j<2:item.title="Герб на борту" if n>=HOOK or n&(1<<j) else ["Алый вымпел","Синий вымпел"][j]
	elif j==2:
		item.title="Зарядить линь"
		if n==MOORED:item.title="Закрепить линь"
		elif n>=HOOK:item.title="Лебёдка"
		elif n&LOAD:item.title="Стрелять"
	else:item.title="Поднять вымпелы" if n<HOOK and (n&FLAGS)==FLAGS else "Мачта башни"
	item.node.get_node("Wreck").mesh=Art.new().model(j,n,dry(s),opening(s))

static func _change(w,n:int,msg:String):
	var s=w.g.saga
	if n:s.witness.progress[KEY]=n
	else:s.witness.progress.erase(KEY)
	w.refresh()
	w.g.note(msg,5.)
	w.g.save_game()

static func tick(w,p:Vector2):
	var s=w.g.saga
	if not w.objs.has(SITES[2]) or w.g.page!="" or not live(s):return
	var gun:Dictionary=w.objs[SITES[2]]
	var dt:float=maxf(0.,w.travel_time-gun.get("time",w.travel_time))
	gun.time=w.travel_time
	var n:=stage(s)
	if n<HOOK:
		gun.phase=fmod(gun.phase+dt*(.52 if dry(s) else .75),TAU)
		var lined:bool=gun.aim
		_pose(s,gun,n)
		if lined!=gun.aim and n&LOAD:
			gun.title="Сейчас! Стрелять" if gun.aim else "Стрелять"
			if gun.aim and p.distance_to(gun.pos)<w.DIST:w.g.ring(gun.pos,1.,Color("7aedd0"),.45)
	elif n<MOORED:
		if p.distance_to(gun.pos)>w.DIST:
			_change(w,_kept(s),"Линь выскользнул. Заряди баллисту снова.")
			return
		gun.elapsed=gun.get("elapsed",0.)+dt
		var steps:=floori(gun.elapsed*10.)
		if steps<=0:return
		gun.elapsed-=steps*.1
		var next:=mini(MOORED,n+steps)
		s.witness.progress[KEY]=next|(_kept(s)<<6)
		refresh(s,gun)
		if next==MOORED:
			w.g.note(hint(s),5.)
			w.g.save_game()

static func use(w,item:Dictionary):
	var s=w.g.saga
	if not w.active or w.pos().distance_to(item.pos)>w.DIST:return
	if s.witness.history.has(KEY):
		w.g.note(AFTER[s.witness.history[KEY][2]],5.)
		return
	if not live(s):return
	var n:=stage(s)
	var j:int=item.job
	if n>=HOOK and (n!=MOORED or j!=2):
		w.g.note(hint(s),5.)
		return
	if j<2:
		var mark:=n|(1<<j)
		var flag:="Алый" if dry(s) else "Синий"
		var line:=flag+" герб головной. На башне встань "+bearing(s)+"."
		if names(s):line="По списку видны обе команды. Неси флаги к башне."
		_change(w,mark,line if mark&FLAGS==FLAGS else "Вымпел снят. Ещё один за баллистой.")
		return
	if j==2 and n!=MOORED:
		if not n&LOAD:
			_change(w,n|LOAD,"Поймай баржу между столбами и стреляй!")
			return
		w.g.sound.play("heavy")
		if not item.aim:
			_change(w,n&FLAGS,"Промах! Заряди линь и дождись баржи.")
			return
		item.elapsed=0.
		_change(w,HOOK|((n&FLAGS)<<6),"Держись у лебёдки, пока баржа подходит.")
		return
	if j==3:
		if (n&FLAGS)!=FLAGS:
			w.g.note(hint(s),5.)
			return
		if not names(s) and (w.pos().x-item.pos.x)*(-1. if dry(s) else 1.)<.65:
			w.g.note("Головной герб должен быть "+bearing(s)+" от мачты.",5.)
			return
	var side:=int(j==3)
	s.witness.progress.erase(KEY)
	s.witness.history[KEY]=[REGION,"city",side]
	s.signal_event("gather",REGION,"tide170")
	w.refresh()
	w.g.note(AFTER[side],6.)
	w.g.trail.speech.say(w.g.trail,AFTER[side],"Оркус")
	w.g.save_game()
	if s.ready():s.open()

class Art extends "res://craft24/geometry.gd":
	const RED:=Color("e04430")
	const BLUE:=Color("36a1ff")

	func hull()->Mesh:
		for i in 4:box(0.,.21+i*.12,0.,1.76+i*.23,.13,.66+i*.16,OAK,WOOD)
		for d:float in S:
			box(d*1.17,.76,0.,.14,.39,1.1,BEAM,WOOD)
			rod(X*.75*d+U*.59,X*.75*d+U*1.31,.058,BEAM,WOOD,6)
			flag(.75*d,1.27,0.,.46,.56,RED if d<0 else BLUE)
		barrel(0.,0.,.64,.64)
		return finish()

	func rope()->Mesh:
		rod(U*.74,U*.74-Z,.04,IVORY,CLOTH,6)
		return finish()

	func model(j:int,n:int,west:bool,gap:float)->Mesh:
		rng.seed=170+j
		if j<2:
			for i in 4:
				var x:=i*.28-.43
				rod(X*x-Z*.69+U*.08,X*x+Z*.66+U*rng.randf_range(.1,.36),.13,OAK,WOOD,5)
			rod(Z*.15,Z*.15+U*1.85,.059,BEAM,WOOD,6)
			if n<HOOK and not n&(1<<j):flag(0.,1.82,.15,.85,.93,RED if j==0 else BLUE)
			if west==(j==0):jewel(0.,.57,.45,.19,BRASS)
		elif j==2:
			box(0.,.076,-3.15,10.,.15,3.95,Color("217baf"),WATER)
			for d:float in S:
				var post:=X*gap*d-Z*2.31
				rod(post,post+U*1.12,.096,BEAM,WOOD,7)
				band(post.x,post.z,1.11,.13,.19,IVORY,CLOTH,7)
				rod(X*.84*d+U*.84,U*.84-Z*.26,.091,OAK,WOOD,6)
				rod(X*.84*d+U*.84,U*.84+Z*.56,.021,IVORY,CLOTH,5)
				rod(X*.45*d,U*.8+X*.3*d,.1,BEAM,WOOD,6)
			box(0.,.76,.05,.26,.22,1.58,OAK,WOOD)
			if n<HOOK and n&LOAD:rod(U*.93+Z*.52,U*.93-Z*.85,.06,BRASS,METAL,6)
		else:
			for d:float in S:
				box(.61*d,.95,0.,.14,1.9,.21,BEAM,WOOD)
				rod(X*.61*d,U*1.55-X*.61*d,.067,OAK,WOOD,6)
			box(0.,1.84,0.,1.8,.21,.76,OAK,WOOD)
			rod(U*1.92,U*3.15,.069,BEAM,WOOD,6)
			if n==SIGNAL:
				for d:float in S:flag(d*.58,3.,0.,.81,.93,RED if (d<0)==west else BLUE)
		return finish()
