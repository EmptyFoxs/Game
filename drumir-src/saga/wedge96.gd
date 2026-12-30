extends RefCounted

const ID:=96
const REGION:=15
const KEY:=384
const SITES:=["wedge96_run","wedge96_brace"]
const TITLES:=["Тревожный шнур у прохода","Запасная опора ворот"]
const BUTTONS:=["Дать знак клину","Заклинить опору"]
const REPORT:=["Посланный клин забрал раненых из прохода. У стены лежит свёрнутый тревожный шнур.","Створку удержала запасная опора. Рядом осталось клеймо мелом, поставленное Анунахом."]

static func live(s)->bool:return s.current()==ID and s.active and not s.tracing and not s.receipt and not s.ready()
static func branch(s)->int:return s.traces.get(95,0)
static func record(s)->int:return s.witness.history.get(KEY,[REGION,"city",-1])[2]

static func deploy(battle):
	var l=battle.g.locals
	var s=battle.g.saga
	if not battle.defending or battle.region!=REGION or not live(s):return
	s.witness.progress.erase(KEY)
	var at:Vector2=battle.fort.flag
	var used:Array[Vector2]=[]
	for i in SITES.size():
		var seed:=i*2+branch(s)
		var site:=at+Vector2(-4.+i*8.,1.88+branch(s)*.62)
		if not l.valid(site,.56) or l.nav.plan(l.data.start,site).is_empty():site=s.witness.Palms80.place(l,at,seed,used)
		used.append(site)
		show(l,i,site,battle.fort.material,false)

static func show(l,i:int,at:Vector2,material:Material,saved:bool):
	var node:=MeshInstance3D.new()
	node.name=SITES[i]
	node.mesh=Art.new().build(i,saved)
	node.material_override=material
	node.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	node.position=Vector3(at.x,0.,at.y)
	l.root.add_child(node)
	l.sites[SITES[i]]={"key":SITES[i],"title":TITLES[i],"pos":at,"node":node}

static func usable(battle,key:String)->bool:
	return battle.defending and battle.region==REGION and live(battle.g.saga) and battle.g.locals.sites.has(key) and not battle.g.saga.witness.progress.has(KEY)

static func work(battle,key:String):
	var i:=SITES.find(key)
	if i<0 or not usable(battle,key):return
	var s=battle.g.saga
	s.witness.progress[KEY]=1+i
	battle.g.locals.sites[key].node.mesh=Art.new().build(i,true)
	if i==0:
		var here:Vector2=battle.hero_pos()
		battle._ally(here+Vector2(-1.28,-.74))
		if branch(s)==0:battle._ally(here+Vector2(.93,-1.12))
		battle.g.note("По знаку открыли проход. К знамени подошли люди Оркуса.",4.)
	else:
		battle.gate_hp=minf(battle.gate_max,battle.gate_hp+battle.gate_max*(.18 if branch(s)==0 else .27))
		battle.fort.hit(battle.gate_hp/battle.gate_max)
		battle.g.note("Ворота держатся на упоре, который вывели разведчики.",4.)
	s.g.save_game()

static func finish(battle,won:bool):
	if battle.region!=REGION or not battle.defending:return
	var s=battle.g.saga
	if not live(s):return
	var used:int=s.witness.progress.get(KEY,0)
	if won:s.witness.history[KEY]=[REGION,"city",used-1 if used in [1,2] else branch(s)]
	s.witness.progress.erase(KEY)
	s.g.save_game()

static func after(l):
	if not l.active or l.region!=REGION or l.kind!="city" or not l.sites.has("landmark"):return
	var picked:=record(l.g.saga)
	if picked<0 or l.g.saga.answers.size()<=ID or l.sites.has(SITES[picked]):return
	var used:Array[Vector2]=[]
	var at:Vector2=l.g.saga.witness.Palms80.place(l,l.sites.landmark.pos,1+picked*2,used,SITES)
	show(l,picked,at,l.streets._material._material,true)

static func use_after(l,key:String)->bool:
	var i:=SITES.find(key)
	if i<0 or l.kind!="city":return false
	l.g.note(REPORT[i],5.)
	return true

static func tabs(battle,h):
	for i in SITES.size():
		if usable(battle,SITES[i]):
			var pos:=Vector2(h.size.x*.5+240.*(i-.5),204.)
			h.button("siege_"+SITES[i],BUTTONS[i],pos,219,battle.g.locals.near(SITES[i]),54)

class Art extends "res://craft24/geometry.gd":
	func build(i:int,saved:bool)->Mesh:
		rng.seed=960+i
		ashlar(Vector3(0.,.14,.02),Vector3(1.08,.28,.56),.042,STONE_GREY,STONE)
		if i==0:
			for x:float in [-.48,.48]:rod(Vector3(x,.16,0.),Vector3(x,1.17,.07),.058,BEAM,WOOD,10)
			var count:=9 if saved else 5
			for k in count:
				var a:=k*TAU/count
				var b:=(k+1)*TAU/count
				rod(Vector3(.22*cos(a),.83+.22*sin(a),.11),Vector3(.22*cos(b),.83+.22*sin(b),.11),.033,IVORY,CLOTH,7)
			if not saved:flag(-.41,1.19,.075,.47,.249,Color("ad6a52"))
		else:
			rod(Vector3(-.58,.28,.13),Vector3(.39,1.22,.06),.091,OAK,WOOD,12)
			rod(Vector3(.29,.25,-.17),Vector3(.39,1.22,.06),.069,IRON,METAL,10)
			if saved:jewel(.31,.86,.261,.087,IVORY,CLOTH)
		return finish()
