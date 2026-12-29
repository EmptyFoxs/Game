extends RefCounted

# The hook shares the guard room with the normal chest, on the opposite
# side. Never reopen or move a chest the player already emptied in 010.
const CELL="cup34_cell"
const HOOK="cup34_hook"
const CUP="cup34_bowl"
const FAMILY="cup34_hand"
const SCOUT="companion"
const TITLES=["Посылки для родных","Очередь у алтаря"]
const LORE=[
	"Посыльные унесли браслеты. У арки три семьи ждут с одеялами. На каждом вышит свой знак, чтобы узнать друг друга в темноте.",
	"Клоп обвёл имена углём. Первым вели Инериона с рыбьим знаком. Теперь разведчик знает, у какой двери его перехватить."
]
const NAMES=["Ветвь","Рыба","Месяц"]
const ASH=[3,1,2]
const CRATES=[2,3,1]
var spoken:=false
var examined:=0
var unlocked:=false
var plan:=-1
var bands:=[]
var packed:=false

func reset():
	spoken=false
	examined=0
	unlocked=false
	plan=-1
	bands=[]
	packed=false

func write(cfg):
	cfg.set_value("saga","cup34",[spoken,examined,unlocked,plan,bands.duplicate(),packed])

func read_save(s,cfg):
	if s.current()!=16 or not s.field.step or s.receipt:return
	var a=cfg.get_value("saga","cup34",[])
	if not a is Array or a.size()!=6 or not is_same(a[0],true):return
	spoken=true
	if not a[1] is int or a[1] not in range(4):return
	examined=a[1]
	if examined!=3 or not is_same(a[2],true):return
	unlocked=true
	if not a[3] is int or a[3] not in [0,1] or s.decision not in [-1,a[3]]:return
	plan=a[3]
	if not a[4] is Array or a[4].size()>3:return
	for n in a[4]:
		if not n is int or n not in range(3) or rank_of(n)!=bands.size()+1:break
		bands.append(n)
	packed=bands.size()==3 and is_same(a[5],true)

func rank_of(n:int)->int:
	return ASH[n] if plan==1 else CRATES[n]

func expects_scout(s)->bool:
	return packed and plan==1 and s.current()==16 and s.field.playing(s)

func task()->String:
	if packed:return FAMILY if plan==0 else SCOUT
	return CELL if not spoken else HOOK if not unlocked else CUP

func hint(_s)->String:
	if not spoken:return "Холм Гнолов · узник у входа"
	if not unlocked:return "Караульная · крюк с ключами"
	if packed:return "Дом · сын Инериона" if plan==0 else "Площадь · отыщи Клопа"
	if plan<0:return "Храм · у красной чаши"
	if bands.size()==3:return "Храм · перевяжи узел" if plan==0 else "Храм · перепиши список"
	return ("Посылки %d/3" if plan==0 else "Список %d/3")%bands.size()

func target(s)->Vector2:
	return s.g.wild.center(1)+(s.g.locals.DOOR if unlocked else s.g.locals.DEPTH)

func route(l)->String:
	if l.g.in_city:return "gate"
	if l.w.active:return "door" if unlocked else "depth"
	if l.kind=="siege":return "battle"
	if l.annex:return "backdoor"
	if l.region!=1 or l.level!=0 or l.vault:return "exit"
	if l.sites.has(task()):return task()
	if l.kind=="city":
		if task()==FAMILY:return "house"
		return "temple" if unlocked else "dungeon"
	return "exit"

func _near(s)->bool:
	var l=s.g.locals
	if task()==SCOUT and (l.kind!="city" or l.visitor!="Клоп"):return false
	return l.active and l.region==1 and l.level==0 and not l.annex and not l.vault and l.near(task()) and not l.danger()

func _prop(l,key:String,title:String,p:Vector2,offset:Vector2,mesh:Mesh):
	var part=l.root.get_node_or_null(key)
	if not part:
		part=MeshInstance3D.new()
		part.name=key
		l.root.add_child(part)
		part.material_override=l.hollows._material if l.kind=="dungeon" else l.streets._material._material
		part.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		part.position=Vector3(p.x+offset.x,0,p.y+offset.y)
	part.mesh=mesh
	l.sites[key]={"key":key,"title":title,"pos":p}

func _clear(l,key:String):
	l.sites.erase(key)
	var old=l.root.get_node_or_null(key)
	if old:old.free()

# Stair fixtures occupy the two rear corners after Landmarks.draw. On a
# repeat descent, a third prop alternates sides. Recess the door on that side.
static func recess(data:Dictionary,side:int)->bool:
	return data.mode!=0 and (1 if data.layout%2 else -1)==side

static func door_pos(data:Dictionary,side:int)->Vector2:
	return data.start+(Vector2(.67*side,-2.25) if recess(data,side) else Vector2(2.22*side,-.19))

static func cell_pos(data:Dictionary)->Vector2:
	return door_pos(data,-1)

func put_bars(l,title:String,released:bool):
	var p:=cell_pos(l.data)
	_prop(l,CELL,title,p,Vector2(0,-.32),Art.new().bars(released))
	l.root.get_node(CELL).scale.x=.66 if recess(l.data,-1) else 1.
	if not released and not l.root.has_node("Cast_Инерион"):l.g.castbook.spawn(l.root,"Инерион",p+Vector2(0,-.77))
	if released and l.root.has_node("Cast_Инерион"):l.root.get_node("Cast_Инерион").free()

static func hook_pos(chest:Vector2)->Vector2:
	return chest+Vector2(2.,0.)

func install(l):
	if not l.active or l.region!=1 or l.level!=0 or l.annex or l.vault:return
	var s=l.g.saga
	var done:int=s.field.choice.get(16,-1)
	if l.kind=="house":
		if done!=0 and task()!=FAMILY:return
		if not l.root.has_node("CupApprentice"):
			var son=l.w.Npc.new()
			son.name="CupApprentice"
			l.root.add_child(son)
			son.setup("smith")
			son.position=Vector3(-2.64,0,-.865)
			son.scale=Vector3.ONE*.89
			son.rotation.y=.9
		_prop(l,FAMILY,"Браслет с рыбой" if done==0 else "Сын Инериона",Vector2(-1.83,-.27),Vector2(-1.43,.515),Art.new().packet(done==0))
		return
	if l.kind=="temple":
		if done<0 and not unlocked:return
		_prop(l,CUP,TITLES[done] if done>=0 else "Красная чаша",Vector2(-2.36,-1.45),Vector2(-1.12,-.12),Art.new().bowl(done,bands))
		return
	if l.kind!="dungeon":return
	if done<0 and (not s.field.playing(s) or s.current()!=16):
		for key in [CELL,HOOK,"Cast_Инерион"]:_clear(l,key)
		return
	var released:bool=s.answers.size()>18
	put_bars(l,"Пустая клетка" if released else "Инерион · у решётки",released)
	if spoken or done>=0:
		var q:=hook_pos(l.sites.chest.pos)
		_prop(l,HOOK,"Проход к алтарю" if unlocked or done>=0 else "Караульная · две связки",q,Vector2(.33,-.38),Art.new().rack(unlocked or done>=0,ash_key(s)))

func use(l,key:String):
	var s=l.g.saga
	if s.field.choice.has(16):
		var after:String=LORE[s.field.choice[16]]
		if key==CELL and s.answers.size()>18:after="Цепь лежит на полу. На пруте осталась нитка с рукава Инериона."
		l.g.note(after,5.)
		return
	if s.current()!=16 or not s.field.playing(s):return
	if key!=task() or not _near(s):
		l.g.note(hint(s),3.)
		return
	s.field.note=""
	s.open()

func ash_key(s)->int:
	return int(s.field.choice.get(15)==1)

func act(s,key:String):
	if not _near(s):return
	var f=s.field
	f.note=""
	match task():
		CELL:
			if key!="promise":return
			spoken=true
			s.g.emit_event("talk",1,"Инерион")
		HOOK:
			if key not in ["key0","key1"]:return
			var n:=int(key.right(1))
			if examined!=3:
				examined|=1<<n
				s.g.save_game()
				return
			if n!=ash_key(s):
				f.note="Под ногтями осталась глина. Это ключ от караульной."
				return
			unlocked=true
		FAMILY,SCOUT:
			if not packed or s.decision not in [-1,plan]:return
			if plan==0 and key!="one":
				if key=="two":f.note="«Тогда этот браслет чужой. Посмотри ещё раз»."
				return
			if plan==1 and key!="fish":
				if key in ["branch","moon"]:f.note="Клоп  ·  Проверь первый удар. За кем придут?"
				return
			s.g.emit_event("talk",1,"Сын Инериона" if plan==0 else "Клоп")
			f.choice[16]=plan
			s.trace_count=s.trace_needed()
			s.decision=plan
			f.reset()
			s._resolve()
			install(s.g.locals)
			return
		CUP:
			if plan<0:
				if key not in ["family","order"]:return
				var mode:=int(key=="order")
				if s.decision not in [-1,mode]:return
				plan=mode
			elif key=="undo":
				if bands.is_empty():plan=-1
				else:bands.pop_back()
			elif bands.size()<3:
				if key not in ["band0","band1","band2"]:return
				var n:=int(key.right(1))
				if rank_of(n)!=bands.size()+1:
					f.note="Шнур короче. Не хватит оборота." if plan==0 else "Между ними пропущен удар колокола."
					return
				bands.append(n)
			else:
				if key!="pack" or s.decision not in [-1,plan]:return
				packed=true
			if not packed:
				install(s.g.locals)
				s.g.save_game()
				return
		_:return
	install(s.g.locals)
	s.g.panel("")
	s.g.note(hint(s),4.)
	s.g.save_game()

func _button(h,m:Vector2,key:String,label:String,x:int,width:int,y:=286,bright:=true):
	h.button("saga_field_"+key,label,m+Vector2(x,y),width,bright,66)

func _keys(h,s,m:Vector2):
	for n in 2:
		var known:bool=(examined&(1<<n))!=0
		var x:=290*n-145
		var at:=m+Vector2(x-43,173)
		var ash:=n==ash_key(s)
		var color:Color=Color("a5bac1") if ash else Color("ce825f")
		h.draw_arc(at,15,0.,TAU,23,h.GOLD,6.,true)
		h.draw_line(at+Vector2(15,0),at+Vector2(81,0),h.GOLD,6.,true)
		for j in [0,1,2]:
			var k:=at+Vector2(51+13*j,0)
			h.draw_line(k,k+Vector2(0,9+6*int(j==1)),color if known else h.GOLD,7.,true)
		var trace:="Серый пепел" if ash else "Рыжая глина"
		s.reader._fit(h,trace if known else "Под коркой",m.x+x,m.y+223,253,color if known else h.IVORY,h.BODY,21)
		if not known or examined==3:
			var label:="Левая" if n==0 else "Правая"
			_button(h,m,"key"+str(n),label+" · "+("в замок" if examined==3 else "очистить"),x,276)

func _bracelets(h,s,m:Vector2):
	for n in 3:
		var x:=196*(n-1)
		var at:=m+Vector2(x,182)
		var col:Color=Color("82d6c2") if n in bands else h.GOLD
		h.draw_arc(at,32,0.,TAU,32,col,7.,true)
		h.draw_arc(at,23,0.,TAU,32,col,2.,true)
		for j in rank_of(n):
			var k:=at+Vector2(11*j-5.5*(rank_of(n)-1),0)
			if plan==0:h.draw_circle(k,4.,col)
			else:h.draw_line(k+Vector2(0,-8),k+Vector2(0,8),col,4.,true)
		if n not in bands:_button(h,m,"band"+str(n),NAMES[n]+" · "+str(rank_of(n)),x,185)
		else:s.reader._fit(h,NAMES[n]+" ✓",at.x,m.y+287,184,col,h.BODY,21)
	_button(h,m,"undo","Шаг назад",186,218,416,false)

func draw(h,s,p:Vector2):
	var r=s.reader
	var m:=p+Vector2(329,0)
	var body:=""
	var height:=162
	if not _near(s):
		match task():
			CELL:body="Войди в Норы падальщиков на Холме Гнолов. С левой стороны от лестницы в камень вбиты прутья. За ними кто-то ждёт."
			HOOK:body="В караульной напротив сундука две связки. Найди крюк на первом ярусе, отбейся от охраны. Замок у алтаря покрыт пеплом."
			FAMILY:body="Сын Инериона ждёт в доме на площади Холма Гнолов. На свёртке проступил силуэт рыбы. Вспомни, что сказал его отец."
			SCOUT:body="Клоп уже на площади Холма Гнолов. Отнеси ему список и назови первый знак, пока часовой у арки не сменился."
			CUP:body="За засовом открылся путь для Клопа. Поднимись в храм на площади Холма Гнолов. У левого алтаря стоит красная чаша."
	elif not spoken:
		body="Инерион  ·  Мой сын выточил мне браслет. На нём рыба с одним плавником. Если увидишь в чаше, скажи ему, что я ещё жив. Там, за крюком с ключами, алтарь."
		_button(h,m,"promise","Запомнить рыбу",0,420)
	elif not unlocked:
		height=86
		body="Ключом с каким следом открыть алтарь Зверобога?" if examined==3 else "Открой защёлку Таали и соскреби налёт с обоих ключей." if s.field.choice.get(15)==0 else "Дунь в канал. Сдуй грязь с обоих ключей." if s.field.choice.get(15)==1 else "Сними налёт с обеих связок."
		_keys(h,s,m)
	elif task()==FAMILY:
		body="Сын Инериона  ·  Кузнец говорил, что никто не прошёл за решётку. Как мне знать, что ты видел отца живым? Сколько плавников у рыбы на его браслете?"
		_button(h,m,"two","Два плавника",-145,279)
		_button(h,m,"one","Один плавник",145,279)
	elif task()==SCOUT:
		body="Клоп  ·  Два часа карабкался по стене, а тут вон сколько дверей. До первого удара успею только к одной. Что за знак мне искать?"
		for n in 3:_button(h,m,["branch","fish","moon"][n],NAMES[n],196*(n-1),184)
	elif plan<0:
		body="Под пеплом три браслета. Инерион узнал бы каждый. Можно передать их семьям. Или оставить здесь и по зарубкам узнать, кого ведут первым."
		for n in 2:
			if s.decision in [-1,n]:_button(h,m,"order" if n else "family","Вычислить очередь" if n else "Разнести по семьям",290*n-145,279)
	elif bands.size()<3:
		height=81
		body="Нанижи браслеты по длине шнуров. Сначала один узелок, затем два и три." if plan==0 else "Прочти зарубки. Одну оставили на первом ударе, две на втором, три на третьем."
		_bracelets(h,s,m)
	else:
		body="Ветвь оставляет на ладони след. Месяц цепляется за ткань. К рыбе привязана ложка, сточенная с одного бока. Отнеси узел в дом, где собрались семьи." if plan==0 else "Первой в списке стоит рыба. Инерион говорил о сыне, а сам уже на очереди. Если передать список Клопу на площади, он начнёт с этой двери."
		_button(h,m,"pack","Перевязать узел" if plan==0 else "Переписать список",0,400)
		_button(h,m,"undo","Шаг назад",186,218,416,false)
	r._fit(h,hint(s),m.x,p.y+37,609,h.HIGHLIGHT,h.TITLE,29)
	r._paragraph(h,body,p+Vector2(34,62),590,height)
	if s.field.note!="":r._fit(h,s.field.note,m.x,m.y+354,607,h.GOLD,h.BODY,18)
	_button(h,m,"resume","К герою",-202,176,416,false)
	if s.g.wild.active and not s.g.wild.danger():_button(h,m,"map","К цели",-14,166,416)
	if not spoken:_button(h,m,"battle","Обычный путь",186,218,416,false)

class Art extends "res://wild/places/atelier.gd":
	func packet(delivered:bool)->Mesh:
		rng.seed=34163
		box(0,.16,0,.83,.296,.593,BEAM,WOOD)
		box(0,.312,0,.895,.048,.64,OAK,WOOD)
		for j in 3:
			var tint:Color=[IVORY,PINE,ROSE][j]
			box(0,.393+j*.135,0,.731,.134,.53,tint,CLOTH)
			box(.249,.395+j*.135,0,.059,.14,.546,BRASS,CLOTH)
			if delivered:
				var x:=(j-1)*.211
				band(x,.01,.762,.085,.045,BRASS,METAL,13)
				band(x,.01,.807,.058,.005,ROSE,CLOTH,13)
		return finish()
	func bars(open:bool)->Mesh:
		for j in 2:
			box(0,.13+j*1.66,.0,1.99,.139,.13,BEAM,WOOD)
			box((2*j-1)*.946,.96,.0,.146,1.95,.16,BEAM,WOOD)
		for j in 9:
			if open and j in [3,4,5]:continue
			var x:=(j-4)*.2
			band(x,0.,.19,.029,1.53,IRON,METAL,7)
			band(x,0.,1.61,.047,.068,BRASS,METAL,7)
		box(.59,1.02,.0,.23,.255,.123,BRONZE,METAL)
		rod(Vector3(.554,1.04,.06),Vector3(.594,.96,.183),.032,BRASS,METAL,7)
		return finish()
	func rack(open:bool,missing:int)->Mesh:
		for side in S:
			box(side*.566,.72,.0,.123,1.44,.154,BEAM,WOOD)
			box(side*.566,.096,.0,.19,.2,.54,IRON,METAL)
		box(0,1.34,.0,1.36,.211,.133,OAK,WOOD)
		for j in 2:
			var x:=(2*j-1)*.29
			rod(Vector3(x,1.36,0.),Vector3(x,1.32,.207),.039,IRON,METAL,7)
			if j==missing and open:continue
			for n in 9:
				var a:=TAU*n/9.
				var b:=TAU*(n+1)/9.
				rod(Vector3(x+.12*cos(a),1.208+.12*sin(a),.162),Vector3(x+.12*cos(b),1.208+.12*sin(b),.162),.019,BRASS,METAL,6)
			for n in 3:
				var q:=Vector3(x+.144*(n-1),.74-.064*(n%2),.166)
				rod(Vector3(x,1.08,.166),q,.021,BRASS,METAL,6)
				box(q.x+.036,q.y,.166,.09,.071,.037,IRON,METAL)
		return finish()
	func bowl(done:int,bands:Array)->Mesh:
		rng.seed=3416
		band(0,0,.03,.43,.101,IRON,METAL,12)
		ring(0,0,.131,.34,.549,.213,BRONZE,METAL,12)
		ring(0,0,.549,.213,.822,.472,ROSE,METAL,16)
		ring(0,0,.822,.472,.822,.426,BRASS,METAL,16)
		ring(0,0,.822,.426,.696,.336,DARK,METAL,16)
		band(0,0,.686,.34,.011,SOOT,STONE,16)
		if done==0:
			for j in 3:
				var p:=polar(0,.694,0,.195,TAU*j/3.)
				band(p.x,p.z,p.y,.041,.244,IVORY,CLOTH,8)
				jewel(p.x,p.y+.274,p.z,.056,FIRE,LIGHT)
		else:
			for j in 3:
				var p:=polar(0,.747,0,.191,TAU*j/3.)
				var c:=WATER_BLUE if j in bands else BRASS
				if done==1:c=IVORY
				ring(p.x,p.z,p.y,.135,p.y+.04,.135,c,METAL,13)
				ring(p.x,p.z,p.y+.04,.135,p.y+.04,.099,c,METAL,13)
				for n in j+1:box(p.x+(n-j*.5)*.045,p.y+.051,p.z+.111,.015,.025,.038,IRON,METAL)
		if done==1:
			box(.427,.854,.017,.24,.021,.52,IVORY,CLOTH)
			for j in 5:box(.427,.869,-.123+j*.069,.147,.014,.019,IRON,CLOTH)
		return finish()
