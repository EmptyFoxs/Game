extends RefCounted

const Figure=preload("res://portraits/figure.gd")
const CHAPTER:=77
const KEY:=308
const REGION:=13
const SAMPLE_KEYS:=["bagh77_shell","bagh77_bone"]
const SCREEN_KEYS:=["bagh77_reeds","bagh77_wall"]
const SAMPLES:=["Скорлупа в наносе","Кость с царапиной"]
const SCREENS:=["Ветки у нижней расщелины","Опоры вдоль стены"]
const AFTER:=["Ширма в расщелине","Ширма у стены"]
const REPORT:=[
	"Багира ушла через нижнюю щель. На ширме осталась меловая метка. Лаит может вывести людей через расщелину.",
	"Багира прошла вдоль стены. На ширме осталась подвязка с её шерстью. Лаит оставил тот же путь дозору."
]
const TALK:="Дай Багире скорлупу и кость. По запаху она узнает зверя. Потом выбери, где поставить ширму: в низкой расщелине или вдоль стены."

static func surveying(s)->bool:
	return s.active and s.current()==CHAPTER and not s.receipt and not s.tracing and not s.oath and not s.scout and not s.ready()

static func progress(s)->int:
	return int(s.witness.progress.get(KEY,0))&3

static func hint(s)->String:
	if progress(s)==3:return "Выбери место для ширмы. Нижняя расщелина скроет Багиру. Из-за ширмы вдоль стены дозор сможет наблюдать проход."
	return "У входа в пещеры Арха найди окаменевшую скорлупу и кость с царапинами. Их можно осмотреть в любом порядке."

static func route(l)->String:
	var s=l.g.saga
	for i in 2:
		if (progress(s)&(1<<i))==0 and l.sites.has(SAMPLE_KEYS[i]):return SAMPLE_KEYS[i]
	var side:int=s.answers[76]
	return SCREEN_KEYS[side] if l.sites.has(SCREEN_KEYS[side]) else ""

static func install(l):
	if not l.active or l.region!=REGION or l.kind!="dungeon" or l.level!=0 or l.annex or l.vault:return
	var s=l.g.saga
	var working:=surveying(s)
	var result:int=s.witness.history.get(KEY,[REGION,"dungeon",-1])[2]
	var anchors:Array[Vector2]=[]
	if working or result>=0:
		for i in 4:anchors.append(anchor(l,i,anchors))
	for i in 4:
		var sample:=i<2
		var index:=i%2
		var key:String=SAMPLE_KEYS[index] if sample else SCREEN_KEYS[index]
		var stage:=-2
		if working:
			stage=int((progress(s)&(1<<index))!=0) if sample else -1
		elif not sample and index==result:stage=2
		if l.sites.has(key):
			var old:Dictionary=l.sites[key]
			if old.stage==stage:continue
			if l.target==key:l.stop()
			old.node.queue_free()
			l.sites.erase(key)
		if stage==-2:continue
		var target:=anchors[i]
		var mesh:=MeshInstance3D.new()
		mesh.name=key
		mesh.mesh=Art.new().build(i,stage)
		mesh.material_override=l.hollows._material
		mesh.position=Vector3(target.x,0.,target.y)
		mesh.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		l.root.add_child(mesh)
		var title:String=SAMPLES[index] if sample else (AFTER[index] if stage==2 else SCREENS[index])
		l.sites[key]={"key":key,"node":mesh,"title":title,"pos":target,"stage":stage}
	place_cat(l,anchors,working)

static func place_cat(l,anchors:Array[Vector2],working:bool):
	var s=l.g.saga
	var found:=progress(s)
	var wanted:=0 if found==0 else (1 if found==1 else (0 if found==2 else 2+int(s.answers[76])))
	var cat=l.root.get_node_or_null("Cast_Багира")
	if not working:
		if cat!=null:cat.queue_free()
		return
	if cat==null:
		cat=Figure.new()
		cat.preview=l.g.quality>=2
		l.root.add_child(cat)
		cat.make("Багира")
		cat.scale*=.83
	var target:=anchors[wanted]
	var spot:=target
	for dir:Vector2 in [Vector2.RIGHT,Vector2.LEFT,Vector2.DOWN,Vector2.UP]:
		var p:=target+dir*1.14
		if l.valid(p,.32) and l.clear_path(p,target,.10):
			spot=p
			break
	cat.position=Vector3(spot.x,0.,spot.y)
	if spot!=target:cat.rotation.y=atan2(target.x-spot.x,target.y-spot.y)

static func anchor(l,index:int,chosen:Array[Vector2])->Vector2:
	var start:Vector2=l.data.start
	var bearing:float=TAU*index/4.+.38
	var best:=start
	var space:=-INF
	for offset:float in [0.,-.30,.30,-.60,.60,-.82,.82,-1.18,1.18,-1.52,1.52,-2.,2.]:
		for radius:float in [5.8,4.5,7.1,3.2,8.4,9.8,11.5,13.]:
			var p:=start+Vector2.RIGHT.rotated(bearing+offset)*radius
			if not l.valid(p,.54) or l.nav.plan(start,p).is_empty():continue
			var nearest:=p.distance_squared_to(start)
			for key in l.sites:
				if key.begins_with("bagh77_") or key in ["witness34","mirror75_passage"]:continue
				nearest=minf(nearest,p.distance_squared_to(l.sites[key].pos))
			for prior in chosen:nearest=minf(nearest,p.distance_squared_to(prior))
			for trap:Vector2 in l.data.traps:nearest=minf(nearest,p.distance_squared_to(trap))
			if nearest>9.:return p
			if nearest>space:
				best=p
				space=nearest
	return best

static func use(l,key:String)->bool:
	if not key in SAMPLE_KEYS and not key in SCREEN_KEYS:return false
	if not l.near(key):return true
	var s=l.g.saga
	var side:=SCREEN_KEYS.find(key)
	if l.sites[key].stage==2:
		l.g.note(REPORT[side],5.)
		return true
	if not surveying(s):return true
	var found:=progress(s)
	if side<0:
		var index:=SAMPLE_KEYS.find(key)
		if found==0:l.g.trail.speech.say(l.g.trail,TALK,"Лаит")
		s.witness.progress[KEY]=found|(1<<index)
		install(l)
		l.g.save_game()
		l.g.note(hint(s),4.)
		return true
	if found!=3:
		l.g.note("Сначала покажи Багире скорлупу и кость.",4.)
		return true
	s.witness.history[KEY]=[REGION,"dungeon",side]
	s.witness.progress.erase(KEY)
	s.signal_event("dungeon",REGION,str(l.level))
	install(l)
	l.g.trail.speech.say(l.g.trail,REPORT[side],"Лаит")
	l.g.note(REPORT[side],5.)
	if s.ready():s.open()
	return true

class Art extends "res://wild/places/atelier.gd":
	func build(index:int,stage:int)->Mesh:
		rng.seed=770+index
		if index<2:
			box(0,.09,0,.88,.18,.62,STONE_GREY)
			for j in 3:
				var x:float=.26*(j-1)
				if index==0:jewel(x,.205,.08*(j%2),.144,IVORY)
				else:rod(Vector3(x-.08,.21,-.15),Vector3(x+.07,.264,.14),.046,IVORY,STONE,7)
			if stage==1:rod(Vector3(-.37,.196,-.20),Vector3(.35,.196,-.20),.029,Color("698f81"),STONE,7)
		else:
			for x:float in [-.59,.59]:rod(Vector3(x,.05,0.),Vector3(x,1.09,0.),.047,BEAM,WOOD,8)
			var color:=Color("37544e") if index==2 else Color("836548")
			for i in 8:
				var x:float=-.49+i*.14
				if stage==2:
					box(x,.61,sin(i*1.4)*.035,.147,.83,.058,color,CLOTH)
				else:rod(Vector3(x,.07,-.26),Vector3(x,.19,.26),.027,OAK,WOOD,6)
			if stage==2:box(0,.92,0,1.23,.04,.10,BEAM,WOOD)
		return finish()
