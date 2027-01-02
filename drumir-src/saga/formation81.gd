extends RefCounted

const ID:=81
const KEY:=324
const CITY:=35
const SITES:=["formation81_water","formation81_stand"]
const TITLES:=["Отражение щитов","Зарубка живого дозорного"]
const RUNES:=["Роза","Корона","Башня","Меч"]
const ORDERS:=["1302","2301"]
const MISSING:="Осмотри отражение в воде и отметку на стойке. Затем подойди к зеркалу у памятника."
const AFTER:=["Щиты у тихой лестницы","Открытый караульный створ"]
const WORDS:=[
	"У щитов остался платок Даны. Дозор ведёт Анунаха по тихой лестнице, мимо охотников.",
	"Открыт караульный створ. Дозорный впустил Анунаха по печати, а охотникам велел ждать снаружи."
]

static func live(s)->bool:
	return s.current()==ID and s.active and not s.receipt and not s.tracing and not s.oath and not s.ready()

static func side(s)->int:
	var record:Array=s.witness.history.get(KEY,s.witness.history.get(s.witness.Palms80.KEY,[]))
	return record[2] if not record.is_empty() else int(s.traces.get(79,0)==1)

static func found(s)->int:return int(s.witness.progress.get(KEY,0))&3

static func order(s)->String:
	var record:Array=s.witness.history.get(KEY,[])
	return ORDERS[record[2]] if not record.is_empty() else ORDERS[0]

static func hint(s)->String:
	return MISSING if found(s)!=3 else "У памятника сравни зарубку с отражением. Затем назови щиты от настоящего левого края."

static func reflection(s)->String:
	var arrangement:String=ORDERS[side(s)]
	var names:=PackedStringArray()
	for i in range(arrangement.length()-1,-1,-1):names.append(RUNES[int(arrangement[i])])
	return "В воде слева направо: "+" · ".join(names)+"."

static func install(l):
	if not l.active or l.kind!="city" or l.region!=CITY:return
	var s=l.g.saga
	posts(l)
	var opened:=live(s)
	var result:int=s.witness.history.get(KEY,[CITY,"city",-1])[2] if s.answers.size()>ID else -1
	var taken:Array[Vector2]=[]
	for i in SITES.size():
		var key:String=SITES[i]
		var stage:=int(bool(found(s)&(1<<i))) if opened else (2 if result==i else -1)
		var at:=Vector2.ZERO
		if opened or result>=0:
			at=s.witness.Palms80.place(l,l.sites.landmark.pos,1+i*2,taken,SITES)
			taken.append(at)
		if l.sites.has(key):
			var old:Dictionary=l.sites[key]
			if old.stage==stage and old.pos.is_equal_approx(at):continue
			if l.target==key:l.stop()
			old.node.free()
			l.sites.erase(key)
		if stage<0:continue
		var prop:=MeshInstance3D.new()
		prop.name=key
		prop.mesh=Art.new().panel(i,stage,side(s))
		prop.material_override=l.streets._material._material
		prop.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		prop.position=Vector3(at.x,0.,at.y)
		l.root.add_child(prop)
		l.sites[key]={"key":key,"title":TITLES[i] if stage<2 else AFTER[i],"stage":stage,"pos":at,"node":prop}

static func use(l,key:String)->bool:
	if key in POSTS:
		cross(l,key)
		return true
	var i:=SITES.find(key)
	if i<0:return false
	var s=l.g.saga
	if l.sites[key].stage==2:
		l.g.note(WORDS[i],6.)
	elif live(s):
		s.witness.progress[KEY]=found(s)|(1<<i)
		l.g.note(reflection(s) if i==0 else "Зарубка стоит на живом левом щите. В зеркале она будет справа.",6.)
		l.g.save_game()
		install(l)
	return true

static func act(p,s,cmd:String):
	if cmd!="set":return
	if found(s)!=3:
		p.problem="Здесь ещё не хватает отметок с площади."
		s.g.hud.queue_redraw()
		return
	s.witness.history[KEY]=[CITY,"city",side(s)]
	s.witness.progress.erase(KEY)
	s.signal_event("landmark",CITY,"")
	p.decorate(s.g.locals)
	s.g.trail.speech.say(s.g.trail,"Я помню, когда она впервые прошла между этими щитами.","Анунах")
	s.g.hud.queue_redraw()

static func draw(p,h,s,origin:Vector2):
	var center:=origin+Vector2(329,0)
	var mask:=found(s)
	var r=s.reader
	r._fit(h,"Строй в зеркале",center.x,center.y+40,590,h.GOLD,h.TITLE,31)
	r._paragraph(h,hint(s),origin+Vector2(42,73),575,101)
	r._paragraph(h,reflection(s) if mask&1 else "У воды ещё остался след строя.",origin+Vector2(42,181),575,69)
	r._paragraph(h,"Зарубка слева на стойке, справа в отражении." if mask&2 else "Найди зарубку у живого дозорного.",origin+Vector2(42,248),575,64)
	p.button(h,center,"set","Сопоставить щиты",0,345,410.,mask==3)
	r._fit(h,p.problem,center.x,center.y+418,582,h.GOLD,h.BODY,21)

class Art extends "res://craft24/geometry.gd":
	func panel(i:int,stage:int,path:int)->Mesh:
		rng.seed=810+i
		ashlar(Vector3(0.,.17,0.),Vector3(.92,.32,.51),.073,Color("777c88"),STONE)
		if i==0:
			box(0.,.45,.02,1.59,.07,.64,Color("264b52"),GLASS)
			for j in 4:
				var x:=-.57+.38*j
				seal(Vector3(x,.53,-.061),int(ORDERS[path][3-j]),Color("80b6b4") if stage>0 else Color("506e78"),true)
				rod(Vector3(x-.09,.50,.08),Vector3(x+.15,.50,.12),.013,Color("9ac1b4"),GLASS,6)
			if stage==2:flag(.62,1.42,.033,.36,.46,Color("3d7c82"))
		else:
			for x:float in [-.69,.69]:box(x,.64,-.16,.12,.98,.14,OAK,WOOD)
			box(0.,.91,-.145,1.59,.082,.15,BEAM,WOOD)
			for j in 4:
				var x:=-.56+.37*j
				ashlar(Vector3(x,.76,-.052),Vector3(.14,.21,.075),.033,Color("57626f"),METAL)
				seal(Vector3(x,.78,.04),int(ORDERS[path][j]),BRASS,false)
			if stage>0:
				rod(Vector3(-.62,.67,.021),Vector3(-.51,.83,.046),.019,IVORY,STONE,6)
			if stage==2:jewel(.63,1.11,.09,.109,BRASS,METAL)
		return finish()

	func seal(at:Vector3,kind:int,tone:Color,flat:bool):
		var a:=Vector3.RIGHT*.077
		var b:=Vector3.BACK*.072 if flat else Vector3.UP*.072
		match kind:
			0:
				for j in 5:
					var v:=TAU*j/5.
					var petal:=at+a*sin(v)*.74+b*cos(v)*.74
					stone(petal,Vector3.ONE*.032,tone,METAL,7,.01)
			1:
				rod(at-a-b*.51,at+a-b*.51,.012,tone,METAL,7)
				for j in [-1.,0.,1.]:rod(at+a*j-b*.5,at+a*j+b,.015,tone,METAL,7)
			2:
				rod(at-b,at+b,.035,tone,METAL,7)
				for j in [-1.,0.,1.]:rod(at+a*j*.62+b*.53,at+a*j*.62+b*1.13,.012,tone,METAL,7)
			3:
				rod(at-b,at+b,.018,tone,METAL,7)
				rod(at-a-b*.35,at+a-b*.35,.011,tone,METAL,7)

# Follow the moving shadow before crossing the swords. Crossing first
# makes the blades fall, but never spends the mark or awards a kill.
const SHADOW:=325
const POSTS:=["formation81_decoy","formation81_chain","formation81_walk"]
const POST_NAMES:=["Плащ на стойке","Цепь у мечей","Проход под клинками"]
const GUARD_WORDS:=["Под мечами протянут шнур. Ночью по нему пройдут заблудившиеся.","На цепи висит плащ охотника. Теперь стражи бьют в сторону засады."]

static func tracing(s)->bool:
	return s.current()==ID and s.active and s.tracing and not s.receipt

static func first(s)->int:
	return s.traces.get(80,side(s))

static func phase(s)->int:
	var n:int=s.witness.progress.get(SHADOW,0)
	return n if n in [1,2] else 0

static func route(s)->String:
	return POSTS[2] if phase(s)==2 or s.ready() else POSTS[first(s) if not phase(s) else 1-first(s)]

static func instructions(s)->String:
	if phase(s)==2:return "Клинки сошлись на плаще. Пройди под ними, пока цепь держит."
	if phase(s)==1:return "Перекинь цепь через плащ у мечей." if first(s)==0 else "Отведи удар плащом на стойке."
	return "Тень упала на плащ. Сначала сдвинь стойку, затем натяни цепь." if first(s)==0 else "Тень легла на цепь. Сперва зацепи её за мечи, затем набрось плащ."

static func posts(l):
	var s=l.g.saga
	var result:int=s.traces.get(ID,s.decision if s.current()==ID else -1)
	var open:bool=tracing(s)
	var occupied:Array[Vector2]=[]
	for i in 3:
		var key:String=POSTS[i]
		var keep:bool=open or (i==2 and result>=0)
		var state:=3+result if result>=0 else (2 if s.ready() else phase(s))
		if l.sites.has(key):
			var old:Dictionary=l.sites[key]
			if keep and old.phase==state:
				occupied.append(old.pos)
				continue
			if l.target==key:l.stop()
			old.node.queue_free()
			l.sites.erase(key)
		if not keep:continue
		var pos:Vector2=s.witness.Palms80.place(l,l.sites.landmark.pos,i*2,occupied,POSTS)
		occupied.append(pos)
		var node:=MeshInstance3D.new()
		node.name=key
		node.mesh=Guard.new().make(i,state,first(s))
		node.material_override=l.streets._material._material
		node.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		node.position=Vector3(pos.x,0,pos.y)
		l.root.add_child(node)
		var caption:String=POST_NAMES[i] if result<0 else ["Путевой шнур","Плащ охотника"][result]
		l.sites[key]={"key":key,"title":caption,"node":node,"pos":pos,"phase":state}

static func cross(l,key:String):
	if not l.sites.has(key) or not l.near(key):return
	var s=l.g.saga
	var state:int=l.sites[key].phase
	if state>=3:
		l.g.note(GUARD_WORDS[state-3],6.)
		return
	if not tracing(s) or s.ready():return
	if key!=route(s):
		l.g.note("Клинки преградили путь. "+instructions(s),6.)
		return
	if state==2:
		s.witness.progress.erase(SHADOW)
		s.signal_event("kill",CITY,key)
		posts(l)
		if s.ready():s.open()
		return
	s.witness.progress[SHADOW]=state+1
	if state==0:s.signal_event("kill",CITY,key)
	l.g.note(instructions(s),5.)
	l.g.trail.speech.say(l.g.trail,instructions(s),"Анунах")
	posts(l)
	l.g.save_game()

class Guard extends "res://craft24/geometry.gd":
	func make(i:int,stage:int,lead:int)->Mesh:
		rng.seed=818+i
		var raised:=stage>=2 or (stage==1 and lead==i)
		for sign_x:float in [-1.,1.]:
			var x:=.61*sign_x
			ashlar(Vector3(x,.36,0.),Vector3(.37,.72,.52),.048,Color("727887"),STONE)
			rod(Vector3(x,.7,0),Vector3(x,1.13,0),.08,BRASS,METAL,8)
			if i==2:
				rod(Vector3(x,1.12,0),Vector3(-x*.37,1.72 if raised else .53,.06*sign_x),.079,IVORY,METAL,6)
		if i==0 or stage==4:flag(-.61,1.33,0.,.68,.73,Color("ae5541") if raised else Color("79675e"))
		if i==1 or stage==3:
			for j in 10:
				var t:=j/9.
				stone(Vector3(lerpf(-.6,.6,t),1.-(.07 if raised else .46)*sin(PI*t),0),Vector3(.085,.057,.06),BRASS,METAL,6)
		return finish()
