extends RefCounted

const KEY:=320
const REGION:=35
const SITES:=["palms80_hand","palms80_stone","palms80_voice","palms80_heart"]
const NAMES:=["Ладонь с зарубкой","Ладонь каменщика","Ладонь у певчей ниши","Тёплая ладонь"]
const WORDS:=[
	"На ладони зарубка. От неё тянется линия к запястью: «Рука держит камень».",
	"Ступня статуи зажала камень. На рукаве надпись: «Из камня выходит голос».",
	"В нише отзывается твой шаг. Последнее слово на ладони: «Голос».",
	"Камень чуть теплее вокруг трещины. Над ней осталась первая строка: «Сначала сердце»."
]
const NOTES:=["Рука держит камень","Из камня выходит голос","Голос звучит последним","Сначала сердце"]
const TITLE:="Доска у дороги во дворец"
const AFTER:=["Платок Даны у арки","Копия знака над аркой"]
const REPORT:=[
	"Анунах привязал платок Даны к доске у тёплой ладони. По нему можно найти тихий подход к дворцовой арке.",
	"Анунах показал дозору оттиск герба. Копия с тремя листьями висит у доски и указывает на дворцовую арку."
]

static func live(s)->bool:
	return s.current()==80 and s.active and not s.receipt and not s.tracing and not s.ready()

static func mask(w)->int:return int(w.progress.get(KEY,0))&15

static func hint(w)->String:
	return "Осмотри четыре каменные ладони на площади, затем вернись к доске. Собранные строки подскажут порядок." if mask(w)!=15 else "Вернись к доске Анунаха. Порядок действий записан на четырёх ладонях."

static func install(l):
	if not l.active or l.region!=REGION or l.kind!="city":return
	var s=l.g.saga
	var open:=live(s)
	var center:Vector2=l.sites.landmark.pos
	var taken:Array[Vector2]=[]
	if open:
		for i in 4:taken.append(place(l,center,i,taken))
	for i in 4:
		var key:String=SITES[i]
		var seen:=bool(mask(s.witness)&(1<<i))
		if l.sites.has(key):
			var old:Dictionary=l.sites[key]
			if open and old.seen==seen:continue
			if l.target==key:l.stop()
			l.sites.erase(key)
			old.node.queue_free()
		if not open:continue
		var at:=taken[i]
		var mesh:=MeshInstance3D.new()
		mesh.name=key
		mesh.mesh=Art.new().hand(i,seen)
		mesh.material_override=l.streets._material._material
		mesh.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		mesh.position=Vector3(at.x,0.,at.y)
		l.root.add_child(mesh)
		l.sites[key]={"key":key,"title":NAMES[i],"node":mesh,"pos":at,"seen":seen}

static func place(l,center:Vector2,i:int,taken:Array[Vector2],excluded:=SITES)->Vector2:
	var start:Vector2=l.data.start
	var best:=start
	var gap:=0.
	for radius:float in [6.,8.2,5.,10.2]:
		for delta:float in [0.,.35,-.35,.75,-.75,1.1,-1.1]:
			var p:=center+Vector2.RIGHT.rotated(i*TAU/4.+.6+delta)*radius
			if not l.valid(p,.66) or not l.clear_path(start,p,.44):continue
			var space:=p.distance_squared_to(start)
			for key in l.sites:
				if key not in excluded and key!="witness34":space=minf(space,p.distance_squared_to(l.sites[key].pos))
			for q in taken:space=minf(space,p.distance_squared_to(q))
			if space>=9.:return p
			if space>gap:
				gap=space
				best=p
	return best

static func use(l,key:String)->bool:
	var index:=SITES.find(key)
	if index<0:return false
	var s=l.g.saga
	if not live(s) or not l.near(key):return true
	s.witness.progress[KEY]=mask(s.witness)|(1<<index)
	l.g.note(WORDS[index],6.)
	l.g.save_game()
	install(l)
	return true

static func act(w,s,cmd:String):
	if cmd!="arrange":return
	if mask(w)!=15:
		w.notice="На доске пока не хватает строк с ладоней."
		s.g.hud.queue_redraw()
		return
	var outcome:int=s.traces.get(79,0)
	w.history[KEY]=[REGION,"city",outcome]
	w.progress.erase(KEY)
	s.signal_event("city",REGION,"")
	s.g.trail.speech.say(s.g.trail,"Дана. Повтори её имя, если услышишь его здесь ещё раз.","Анунах")
	w.install(s.g.locals)
	s.g.hud.queue_redraw()

static func draw(w,h,s,p:Vector2):
	var m:=p+Vector2(329,0)
	s.reader._fit(h,TITLE,m.x,m.y+40,591,h.HIGHLIGHT,h.TITLE,27)
	s.reader._paragraph(h,hint(w),p+Vector2(42,68),572,94)
	for i in 4:
		var found:=bool(mask(w)&(1<<i))
		var c:Color=h.IVORY if found else Color("a9a69a")
		s.reader._fit(h,NOTES[i] if found else NAMES[i]+" · ещё не осмотрена",m.x,m.y+193.+i*39,580,c,h.BODY,22)
	w.button(h,m,"arrange","Собрать послание",0,389,350,mask(w)==15)
	s.reader._fit(h,w.notice,m.x,m.y+450,580,h.GOLD,h.BODY,19)

class Art extends "res://craft24/geometry.gd":
	func hand(i:int,seen:bool)->Mesh:
		rng.seed=800+i
		var tone:=Color("85899b") if i!=3 else Color("a29a89")
		ashlar(Vector3(0,.23,0.),Vector3(.55,.44,.51),.075,tone,STONE)
		var wrist:=Vector3(0.,.64,.05)
		stone(wrist,Vector3(.16,.23,.09),tone,STONE,10,.026)
		for j in 4:
			var x:float=-.12+j*.076
			rod(wrist+Vector3(x,.09,.02),wrist+Vector3(x,.28+.034*(j%2),.06),.042,tone,STONE,8)
		rod(wrist+Vector3(.08,-.086,.03),wrist+Vector3(.212,.06,.07),.045,tone,STONE,8)
		if seen:
			rod(wrist+Vector3(-.125,.02,.13),wrist+Vector3(.12,.10,.13),.018,Color("e2cb97"),STONE,7)
		return finish()
	func board(result:int)->Mesh:
		rng.seed=809
		for x:float in [-.5,.5]:box(x,.57,0.,.103,1.13,.15,BEAM,WOOD)
		ashlar(Vector3(0.,.98,.032),Vector3(1.24,.55,.14),.045,OAK,WOOD)
		if result>=0:
			box(.08,1.03,.117,.57,.37,.027,IVORY,CLOTH)
			for i in (1 if result==0 else 3):
				jewel(-.12+i*.19,1.08,.15,.077,BRASS if result else Color("6d8b70"))
		return finish()
