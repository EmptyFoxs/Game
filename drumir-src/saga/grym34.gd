extends RefCounted

# The cave entrance hall, the promise from the first letter and the tailor's
# forge share no route coordinates. All saves store observations, not nodes.
const IDS=[5,6]
const PATCHES=[Vector2(14,13),Vector2(15,4)]
const LABELS=["Куст с бахромой","Упавшая палатка"]
const TITLES={5:["Клятва на воске","Знак Гильдии"],6:["Детский капюшон","Письмо в вороте"]}
const LORE={
	5:["На воске остался отпечаток целой ладони. Грым завернул кинжал и показал записку Миры о караване гнолов. «Вот этому я хотел научить Лаита».","Грым сложил два пальца в знак Гильдии. На обратной стороне ножен оказалась записка Миры о караване гнолов. «Покажи этот знак у ворот»."],
	6:["Ученик уснул в плаще. У очага осталась крошечная выкройка. Грым сделал её по мерке самого первого ученика, Лаита.","Грым протянул письмо Миры под двойной строчкой. «С оборота оставил петлю. Рванёшь за неё, и шов распустится»."]
}
const KEY="grym34_key"
const MASTER="grym34_master"
const BLADE="grym34_blade"
const BENCH="grym34_work"
var pick:=0
var filed:=false
var name:=-1
var pledge:=-1
var edge:=-1
var scraps:=0
var stitch:=-1
var heat:=0
var bent:=false
var cold:=false
var note:=""

func reset():
	pick=0
	filed=false
	name=-1
	pledge=-1
	edge=-1
	scraps=0
	stitch=-1
	heat=0
	bent=false
	cold=false
	note=""

func write(cfg):
	cfg.set_value("saga","grym34",[pick,filed,name,pledge,edge,scraps,stitch,heat,bent,cold])

func read_save(s,cfg):
	if not s.field.step or s.receipt or s.current() not in IDS:return
	var a=cfg.get_value("saga","grym34",[])
	if not a is Array or a.size()!=10:return
	if s.current()==5:
		if s.oath:
			if a[0] is int:pick=clampi(a[0],0,3)
			filed=is_same(a[1],true) and pick==teeth(s)
			if not filed:return
		if a[2] is int and a[2] in [0,1]:name=a[2]
		if name>=0 and a[3] is int and a[3] in [0,1] and s.decision in [-1,a[3]]:pledge=a[3]
		if pledge>=0 and a[4] is int and a[4] in [0,1]:edge=a[4]
	else:
		if a[5] is int and a[5] in [0,1,2,3]:scraps=a[5]
		if scraps!=3:return
		if a[6] is int and a[6] in [0,1]:stitch=a[6]
		if stitch<0:return
		if a[7] is int:heat=clampi(a[7],0,4)
		bent=is_same(a[8],true) and heat==3
		cold=bent and is_same(a[9],true)

func teeth(s)->int:
	return 1 if s.promise(5)==0 else 3

func task(s)->String:
	if s.current()==5:
		if s.oath and not filed:return KEY
		return MASTER if pledge<0 else BLADE
	return BENCH if scraps==3 else ""

func hint(s)->String:
	match task(s):
		KEY:return "Дом · синий шнур" if s.promise(5)==0 else "Кузница · стальной волосок"
		MASTER:return "Колодцы · Грым у входа"
		BLADE:return "Колодцы · кинжал в песке"
		BENCH:return "Лесная кузница · игла Грыма"
	return LABELS[int(scraps==1)]+" · Зелёный лес"

func target(s)->Vector2:
	var w=s.g.wild
	var l=s.g.locals
	if s.current()==5:return w.center(0)+(l.DOOR if task(s)==KEY else l.DEPTH)
	if scraps==3:return w.center(4)+l.DOOR
	var index:=int(scraps==1)
	var id:String=s.field.id(6,index)
	return w.objs[id].pos if w.objs.has(id) else w.center(4)+PATCHES[index]

func route(l)->String:
	var s=l.g.saga
	var site:=task(s)
	if l.g.in_city:return "quarter" if s.current()==5 else "gate"
	if l.w.active:return "depth" if site in [MASTER,BLADE] else "door" if site in [KEY,BENCH] else "forest34"
	if l.kind=="siege":return "battle"
	if l.annex:return "backdoor"
	if l.sites.has(site):return site
	if l.region!=s.goal()[1] or l.kind!="city":return "exit"
	if site==KEY:return "house" if s.promise(5)==0 else "forge"
	if site==BENCH:return "forge"
	return "dungeon" if site!="" else "exit"

func _near(s,k:String)->bool:
	var l=s.g.locals
	return l.active and task(s)==k and l.near(k) and not l.danger()

func _mesh(root:Node3D,at:Vector2,mat:Material,label:String,model:Mesh):
	var part=root.get_node_or_null(label)
	if not part:
		part=MeshInstance3D.new()
		part.name=label
		root.add_child(part)
		part.material_override=mat
		part.position=Vector3(at.x,0.,at.y)
	part.mesh=model

func _put(l,k:String,label:String,at:Vector2):
	l.sites[k]={"key":k,"title":label,"pos":at}

# Mason places both pedestals at (±2, -2) in the stair room. On
# repeated expeditions, keep the oath and knife inside the centre lane,
# beyond the landing and clear of the optional expedition stand.
static func station(data:Dictionary,side:int)->Vector2:
	if data.mode==0:return data.start+(Vector2(-2.56,-.97) if side<0 else Vector2(2.45,-.94))
	return data.start+Vector2(.93*side,-2.48)

func install(l):
	if not l.active or l.annex or l.vault or l.level!=0:return
	var s=l.g.saga
	var i:=5 if l.region==0 else 6
	if l.region not in [0,4] or l.kind not in ["dungeon","house","forge"]:return
	var active:bool=s.current()==i and s.field.playing(s)
	var done:bool=s.field.choice.has(i)
	if not active and not done:
		for k in [KEY,MASTER,BLADE,BENCH]:
			if not l.sites.has(k):continue
			l.sites.erase(k)
			var item=l.root.get_node_or_null(k)
			if item:item.free()
		return
	var mat:Material=l.w.places._material
	if i==5 and l.kind=="dungeon":
		var p:=station(l.data,-1)
		var q:=station(l.data,1)
		_put(l,MASTER,"Грым · вторая клятва" if not done else TITLES[5][s.field.choice[5]],p)
		_put(l,BLADE,"Кинжал в песке" if not done else "Записка Миры",q)
		if not l.root.has_node(MASTER):
			var actor=l.g.castbook.spawn(l.root,"Грым",p)
			actor.name=MASTER
			l.sites[MASTER].node=actor
		_mesh(l.root,q,mat,BLADE,Art.new().knife(done))
	elif i==5 and ((s.oath and active) or (done and s.used_paths.has(5))):
		if l.kind!=("house" if s.promise(5)==0 else "forge"):return
		_put(l,KEY,"Синий шнур" if l.kind=="house" else "Стальной волосок",Vector2(2.65,-1.72))
		_mesh(l.root,Vector2(3.42,-1.73),mat,KEY,Art.new().keybox(l.kind=="house",filed or done))
	elif i==6 and l.kind=="forge" and (scraps==3 or done):
		_put(l,BENCH,"Костяная игла" if not done else TITLES[6][s.field.choice[6]],Vector2(2.65,-1.72))
		_mesh(l.root,Vector2(3.42,-1.73),mat,BENCH,Art.new().bench(s.field.choice.get(6,-1),s.traces.get(6,-1),heat))

func use(l,k:String):
	var s=l.g.saga
	var i:=6 if k==BENCH else 5
	if s.field.choice.has(i):
		l.g.note(LORE[i][s.field.choice[i]],5.)
		return
	if not s.field.playing(s) or s.current()!=i:return
	if not _near(s,k):
		l.g.note(hint(s))
		return
	note=""
	if k==MASTER:l.g.emit_event("talk",0,"Грым")
	s.open()

func visible(w,item:Dictionary,done:int):
	var j:int=item.mark
	var version:=done+2 if done>=0 else int(scraps&(1<<j)!=0)
	if item.get("revision",-1)==version:return
	item.revision=version
	item.title=LABELS[j] if done<0 else TITLES[6][done]
	_mesh(item.node,Vector2.ZERO,w.places._material,"Remnant",Art.new().rag(j,version))

func _finish(s,side:int):
	if side not in [0,1] or s.decision not in [-1,side]:return
	var i:int=s.current()
	s.decision=side
	s.trace_count=s.trace_needed()
	var answer:=-1 if i==5 else stitch
	s.field.choice[i]=side if i==5 else stitch
	s.field.reset()
	s._resolve(answer)
	install(s.g.locals)

func _close(s):
	s.g.panel("")
	s.g.note(hint(s),3.5)

func act(s,key:String):
	var l=s.g.locals
	var k:=task(s)
	note=""
	if k=="":
		var j:int=s.field.nearby(s)
		if j<0 or not s.field.bits&(1<<j) or scraps&(1<<j):return
		if key not in ["warp","weft"]:return
		if j!=int(key=="weft"):note="Ткань трещит. Освободи целую нить вдоль полос."
		else:
			scraps|=1<<j
			_close(s)
			s.g.wild.refresh()
		s.g.save_game()
		return
	if not _near(s,k):return
	match k:
		KEY:
			if key=="slide":pick=(pick+1)%4
			elif key=="file":
				if pick!=teeth(s):note="Край упрётся в зубец. Проверь выемку."
				else:
					filed=true
					_close(s)
			else:return
		MASTER:
			if name<0 and key in ["first","elf"]:
				name=int(key=="elf")
				note="Грым  ·  Имя останется у меня. Ладонь покажи."
			elif name>=0 and key in ["wax","mark"]:
				var side:=int(key=="mark")
				if s.decision not in [-1,side]:return
				pledge=side
				_close(s)
			else:return
		BLADE:
			if key in ["heel","point"]:edge=int(key=="point")
			elif key=="seal":
				if edge<0:note="Сначала подними кинжал."
				elif edge!=pledge:note="Не тот конец. Грым убрал печать."
				else:
					_finish(s,pledge)
					return
			else:return
		BENCH:
			if stitch<0 and key in ["cloak","letter"]:stitch=int(key=="letter")
			elif stitch<0:return
			elif not bent and key=="fire":
				heat=mini(4,heat+1)
				note="Металл побелел. Дай ему чуть остыть." if heat==4 else ""
			elif not bent and key=="air":heat=maxi(0,heat-1)
			elif not bent and key=="hammer":
				if heat==3:
					bent=true
					s.g.sound.play("hit")
				else:note="Разогрей ушко до третьей риски."
			elif bent and not cold and key=="water":cold=true
			elif cold and key in ["hood","pocket"]:
				_finish(s,int(key=="pocket"))
				return
			else:return
	install(l)
	s.g.save_game()

func _button(h,p:Vector2,key:String,label:String,x:float,y:float,w:float,bright:=false):
	h.button("saga_field_"+key,label,p+Vector2(x,y),w,bright,62)

func _pair(h,p:Vector2,a:String,b:String,first:String,second:String,lock:=-1):
	if lock!=1:_button(h,p,a,first,0,220,527,true)
	if lock!=0:_button(h,p,b,second,0,298,527)

func _teeth(h,p:Vector2,to:int):
	for n in 4:
		var q:=p+Vector2((n-1.5)*97.,0)
		h.draw_rect(Rect2(q-Vector2(43,54),Vector2(86,28 if n==to else 57)),Color("c0aa7c"))
		h.draw_rect(Rect2(q-Vector2(49,-32),Vector2(98,17)),Color("64a6a2"))
		if n==pick:h.draw_rect(Rect2(q-Vector2(24,19),Vector2(48,52)),Color("91dcca"))

func _thread(h,p:Vector2,across:bool):
	for n in 9:
		var a:=Vector2(-119,(n-4)*9.)
		var b:=Vector2(119,a.y)
		h.draw_line(p+a,p+b,Color("649082"),6.,true)
	for n in 25:
		var a:=Vector2((n-12)*10.,-44)
		h.draw_line(p+a,p+Vector2(a.x,44),Color("b07e53"),4.,true)
	for n in [-1,0,1]:
		var a:=Vector2(-155,n*26.) if across else Vector2(n*51.,-49)
		var b:=Vector2(155,n*26.) if across else Vector2(n*51.,49)
		h.draw_line(p+a,p+b,Color("272321"),11.,true)
		h.draw_line(p+a,p+b,Color("ffc26f"),6.,true)

func _temperature(h,p:Vector2):
	for n in 4:
		var r:=Rect2(p+Vector2((n-2)*93.,-23),Vector2(84,46))
		h.draw_rect(r,[Color("7f4032"),Color("b44b27"),Color("f69b47"),Color("ffedba")][n] if heat>n else Color("343633"))
		if n==2:h.draw_rect(r.grow(4),Color("8bf4d2"),false,4.)
		h.words(str(n+1),r.get_center(),23,Color("171313") if heat>n and n>=2 else Color("fff4d7"))

func draw(h,s,p:Vector2):
	var m:=p+Vector2(329,0)
	var k:=task(s)
	var l=s.g.locals
	var j:int=s.field.nearby(s) if k=="" else -1
	var title:=hint(s)
	var line:=""
	var height:=118
	if k=="" and j>=0 and s.field.bits&(1<<j) and not scraps&(1<<j):
		title=LABELS[j]
		line="Петля держит лоскут за край. Вытяни нить по длинным светлым полосам, чтобы не порвать ткань."
		_thread(h,m+Vector2(0,205),j==1)
		_button(h,m,"warp","Сверху вниз",-135,300,257,true)
		_button(h,m,"weft","Слева направо",135,300,257)
		height=85
	elif k=="" or not _near(s,k):
		if k==KEY:line="На этой двери метка Миры. Отправляйся в Ясный город к тому, кому показал её записку."
		elif k==BENCH:line="Два лоскута у тебя. За воротами Зелёного леса найди в кузнице верстак с поломанной иглой."
		elif k=="":line="Лоскуты зацепились за куст и колышек палатки у восточной дороги Зелёного леса. Сними оба."
		elif k==MASTER:line="Грым ждёт на первом ярусе Колодцев Ясного города, слева от входа. Заговори с ним."
		else:line="Перейди к песку справа от входа в Колодцы. До клятвы клинок нельзя было трогать."
	elif k==KEY:
		line="Соседка  ·  Синий узел застрял в замке. Проведи его через выемку, получишь отмычку." if s.promise(5)==0 else "Мастер  ·  Зубец на волоске цепляется за пластину. Смести его к выемке. Вот тебе ключ."
		_teeth(h,m+Vector2(0,208),teeth(s))
		_button(h,m,"slide","Сдвинуть",-138,301,248)
		_button(h,m,"file","Вытянуть",138,301,248,true)
		height=84
	elif k==MASTER:
		if name<0:
			line="Грым  ·  Мальчишка рассказывал про подпорку у дуба." if s.traces.get(4)==0 else "Грым  ·  Мальчишка ещё вчера боялся собственного эха."
			line+=" Ты назовёшь того, за кого ручаешься?"
			_pair(h,m,"first","elf","Глеб. Так его зовут дома","Лаит. Так он назвался здесь")
		else:
			line="Грым  ·  Вот мой шрам. В Гильдии клялись на крови. "+("Глеб просил не оставлять следов." if name==0 else "Лаит запомнил знак, а шрам не захотел.")
			_pair(h,m,"wax","mark","Обойтись воском","Выучить знак Гильдии",s.decision)
	elif k==BLADE:
		line="Грым  ·  Для воска нужен плоский торец рукояти. Подними клинок и поставь печать." if pledge==0 else "Грым  ·  Знак Гильдии чертят остриём по мягкой глине. Последней ставь печать."
		_button(h,m,"heel","Рукоять",-132,218,247,edge==0)
		_button(h,m,"point","Остриё",132,218,247,edge==1)
		_button(h,m,"seal","Поставить печать",0,297,515,true)
	elif stitch<0:
		line="Грым  ·  Кому плащ? Ученик мёрзнет, а Мирино письмо ищет вся застава. Подкладка одна."
		_pair(h,m,"cloak","letter","Укрыть ученика","Спрятать письмо в шве")
	elif not bent:
		line="Кузнец  ·  Кость не трогай. Нагрей стальное ушко до третьей риски и загни крючок."
		_temperature(h,m+Vector2(0,201))
		_button(h,m,"air","Остудить",-190,286,178)
		_button(h,m,"hammer","Согнуть",0,286,178,true)
		_button(h,m,"fire","Греть",190,286,178)
		height=94
	elif not cold:
		line="Кузнец  ·  Крючок поддался. Пока не остыл, опусти в воду."
		_button(h,m,"water","Закалить в воде",0,262,425,true)
	else:
		line="Грым  ·  Ушла вся игла. Из крючка выйдет одна застёжка. Где её пришить?"
		_pair(h,m,"hood","pocket","К капюшону от ветра","К карману для Камня Души",s.decision)
	s.reader._fit(h,title,m.x,p.y+38,598,h.HIGHLIGHT,h.TITLE,29)
	s.reader._paragraph(h,line,p+Vector2(35,65),588,height)
	if note!="":s.reader._fit(h,note,m.x,p.y+352,595,h.GOLD,h.BODY,19)
	if s.g.wild.active and not s.g.wild.sail() and not s.g.wild.danger():
		_button(h,m,"resume","К герою",-206,415,172)
		_button(h,m,"map","К цели",-18,415,175,true)
		_button(h,m,"battle","Обычный путь",191,415,223)
	else:
		_button(h,m,"resume","К герою",-133,415,249,true)
		_button(h,m,"battle","Обычный путь",133,415,249)

class Art extends "res://wild/places/atelier.gd":
	func _table():
		for a:float in S:
			for b:float in S:box(a*.527,.402,b*.275,.127,.824,.117,BEAM,WOOD)
		for n in 4:box(0,.813,.193*(n-1.5),1.331,.093,.184,vary(OAK),WOOD)

	func keybox(blue:bool,open:bool)->Mesh:
		rng.seed=34005
		_table()
		box(0,1.032,-.093,1.14,.354,.428,IRON,METAL)
		for n in 4:
			var x:=(n-1.5)*.26
			box(x,1.211,.031,.196,.135,.365,BRASS,METAL)
		rod(Vector3(-.457,1.141,.178),Vector3(.519,1.064 if not open else .895,.238),.042,WATER_BLUE if blue else IVORY,CLOTH,8)
		trim(0,1.029,.244,.178,.256,BRASS)
		return finish()

	func knife(done:bool)->Mesh:
		rng.seed=34006
		ring(0,0,.012,.816,.144,.604,Color("ac7d4e"),STONE,18)
		band(0,0,.144,.604,.011,Color("b88e59"),STONE,18)
		if done:
			box(0,.178,0,.61,.031,.46,IVORY,WOOD)
			for n in 4:box(0,.198,(n-1.5)*.076,.407,.011,.019,SOOT)
		else:
			rod(Vector3(-.53,.25,0),Vector3(-.15,.25,0),.079,IRON,METAL,8)
			rod(Vector3(-.18,.25,-.227),Vector3(-.18,.25,.227),.057,BRASS,METAL,7)
			rod(Vector3(-.136,.259,0),Vector3(.333,.253,.056),.107,SNOW,METAL,6,.071)
			rod(Vector3(.333,.253,.056),Vector3(.564,.229,-.132),.071,SNOW,METAL,6,0.)
			jewel(-.533,.251,0,.091,WATER_BLUE)
		return finish()

	func rag(j:int,mode:int)->Mesh:
		rng.seed=340060+j
		if j==0:
			for n in 11:
				var t:=n*TAU/11.
				var tip:=polar(0,.78+sin(t*4)*.269,0,.46,t)
				rod(Vector3.ZERO,tip,.062,vary(BEAM),WOOD,6,.027)
				for y in 4:
					var p:=tip*(.57+y*.129)
					rod(p,p+Vector3(cos(t+y)*.247,.118,sin(t+y)*.263),.133,vary(PINE),CLOTH,5,0.)
		else:
			for a:float in S:
				rod(Vector3(a*.78,0,-.59),Vector3(a*.593,1.232,.195),.086,BEAM,WOOD,7)
				rod(Vector3(a*.74,0,.634),Vector3(a*.593,1.232,.195),.069,OAK,WOOD,7)
			rod(Vector3(-.804,1.219,.194),Vector3(.804,1.219,.194),.069,BRASS)
			for n in 9:
				var x:=(n-4)*.133
				rod(Vector3(x,1.238,.141),Vector3(x,.104,-.817),.084,vary(IVORY),CLOTH)
		if mode==0:flag(0,1.232,.313,.725,.813,ROSE if j else WATER_BLUE)
		elif mode>=2:
			if mode==2:flag(0,1.16,.329,.425,.519,IVORY)
			else:box(0,.312,.274,.318,.059,.214,IVORY,WOOD)
		return finish()

	func bench(side:int,hook:int,heat:int)->Mesh:
		rng.seed=340061
		_table()
		if side>=0:
			flag(-.146,1.71,-.149,.907,.825,WATER_BLUE if side==0 else ROSE)
			for a:float in S:box(.336*a-.146,1.223,-.166,.075,.941,.087,BEAM,WOOD)
			trim(-.146,1.493 if hook==0 else 1.039,-.041,.188,.163,BRASS)
			if hook==1:jewel(.385,.995,.107,.128,WATER_BLUE)
		else:
			band(0,0,.869,.314,.113,IRON,METAL,12)
			rod(Vector3(-.541,1.072,0),Vector3(.268,1.072,0),.052,IVORY,WOOD,8,.021)
			jewel(.269,1.072,0,.112,FIRE if heat>=3 else BRASS,LIGHT if heat>=3 else METAL)
		return finish()
