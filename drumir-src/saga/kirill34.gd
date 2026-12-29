extends RefCounted

# Kirill's two field paths. Use independent field state: neither counting an
# arbitrary kill nor changing the tracked job moves the rope or a footprint.
const Erik=preload("res://saga/erik34.gd")
var erik:=Erik.new()
const Lait=preload("res://saga/lait34.gd")
var lait:=Lait.new()
const Briar=preload("res://saga/briar34.gd")
var briar:=Briar.new()
const Grym=preload("res://saga/grym34.gd")
var grym:=Grym.new()
const Tuzik=preload("res://saga/tuzik34.gd")
var tuzik:=Tuzik.new()
const Gunar=preload("res://saga/gunar34.gd")
var gunar:=Gunar.new()
const Taali=preload("res://saga/taali34.gd")
var taali:=Taali.new()
const Beaters=preload("res://saga/beaters34.gd")
var beaters:=Beaters.new()
const Roar=preload("res://saga/roar34.gd")
var roar:=Roar.new()
const Clasp=preload("res://saga/clasp34.gd")
const Cup=preload("res://saga/cup34.gd")
var clasp:=Clasp.new()
var cup:=Cup.new()
const Watch=preload("res://saga/watch16.gd")
const Chair=preload("res://saga/chair34.gd")
var chair:=Chair.new()
const Silver=preload("res://saga/silver34.gd")
var silver:=Silver.new()
const Keep=preload("res://saga/keep34.gd")
var keep:=Keep.new()
const Assay=preload("res://saga/assay34.gd")
var assay:=Assay.new()
const Fang=preload("res://saga/fang34.gd")
var fang:=Fang.new()
const Valley=preload("res://saga/valley34.gd")
var valley:=Valley.new()
const Claw=preload("res://saga/claw34.gd")
var claw:=Claw.new()
const Promise47=preload("res://saga/promise34.gd")
var promise47:=Promise47.new()
const Drop=preload("res://saga/drop34.gd")
var drop:=Drop.new()
const Cats=preload("res://saga/cats34.gd")
var cats:=Cats.new()
const Draw27=preload("res://saga/draw27.gd")
var draw27:=Draw27.new()
const Pack=preload("res://saga/pack34.gd")
var pack:=Pack.new()
const Ruata=preload("res://saga/ruata34.gd")
var watch:=Watch.new()
var ruata:=Ruata.new()
const Older=preload("res://saga/older34.gd")
var older:=Older.new()
const Lilim=preload("res://saga/lilim34.gd")
var lilim:=Lilim.new()
var ribbon=preload("res://saga/ribbon34.gd").new()
const Wardrobe=preload("res://saga/wardrobe34.gd")
var wardrobe:=Wardrobe.new()
const Nest=preload("res://saga/nest34.gd")
var nest:=Nest.new()
const Lun=preload("res://saga/lun34.gd")
var lun:=Lun.new()
const Makaria=preload("res://saga/makaria34.gd")
var makaria:=Makaria.new()
const Lena=preload("res://saga/lena34.gd")
var lena:=Lena.new()
const Loom=preload("res://saga/loom34.gd")
const Blade=preload("res://saga/blade34.gd")
var blade:=Blade.new()
const Needle=preload("res://saga/needle34.gd")
var needle:=Needle.new()
const Heart=preload("res://saga/heart34.gd")
var loom:=Loom.new()
var heart:=Heart.new()
const Wing=preload("res://saga/wing34.gd")
var wing:=Wing.new()
const Doc=preload("res://saga/doc34.gd")
var doc:=Doc.new()
const Silk=preload("res://saga/silk34.gd")
var silk:=Silk.new()
const Satchel=preload("res://saga/satchel34.gd")
var satchel:=Satchel.new()
const Agate=preload("res://saga/agate34.gd")
var agate:=Agate.new()
var dome=preload("res://saga/dome34.gd").new()
const Sap=preload("res://saga/sap34.gd")
var sap:=Sap.new()
const Bridle=preload("res://saga/bridle34.gd")
var bridle:=Bridle.new()
const PLACES:={66:29,65:29,64:4,63:0,62:16,61:15,60:15,59:15,57:17,51:12,56:19,55:19,54:17,49:18,50:18,48:17,46:18,44:2,45:11,42:6,43:6,47:27,40:6,41:6,38:16,39:14,36:28,37:19,33:28,34:28,30:28,27:31,1:0,2:0,7:4,10:1,11:1,3:4,4:4,5:0,6:4,8:1,9:0,12:4,13:4,14:4,15:4,16:1,17:1,18:1,22:0,23:0,24:8,25:0,28:31,31:28}
const OFFER:={66:"По зову Зены",65:"Заказ Оксаны",64:"Вернуть вьюк",63:"Найти Грыма",62:"Под оплёткой",61:"Освободить Лаита",60:"Хрупкий шёлк",59:"Спасти семью",57:"Накормить голема",51:"Пробы Эрика",56:"Проводник в небе",55:"Погасить зверинец",54:"След за стеклом",49:"Порог присяги",50:"Две колыбели",48:"Голос крепости",46:"Третья строка",44:"Драконьи врата",45:"Полевой огонь",42:"Клеть Пухи",43:"Вместе с Бомбой",47:"Доверие Гончей",40:"Снять засечки",41:"Освободить тропу",38:"Защитить осколок",39:"Походный строй",36:"Найти владельцев",37:"Голос матери",33:"Промер берега",34:"Подъёмник",30:"У стены Котов",27:"Седьмая башня",1:"Поговорить с Лаитом",2:"Приготовить обед",7:"Сплести петлю",10:"Читать следы",11:"Вскрыть корзину",3:"Кроить перевязи",4:"Под корнями",5:"Клятва Грыму",6:"Костяная игла",8:"Найти Тузика",9:"Кружка Гунара",12:"Силки Таали",13:"Разомкнуть цепь",14:"Засов у ручья",15:"Камень Гумунгуса",16:"Караульная",17:"Связка Клопа",18:"Две решётки",22:"Слабый свист",23:"Третье кресло",24:"У костра",25:"Ожог Лилим",28:"Изнанка портрета",31:"Семь вдохов"}
const MARKS:={64:Bridle.STOPS,51:Assay.STOPS,48:Keep.SITES,44:Fang.TEETH,45:Fang.LODE,40:Valley.SIGHTS,41:Valley.POSTS,38:Silver.TABLE,39:Silver.STOPS,37:Nest.STOPS,33:[Vector2.ZERO],30:Cats.STOPS,27:Draw27.STOPS,24:Pack.STOPS,7:[Vector2(-6,8),Vector2(9,7)],10:[Vector2(-10,3),Vector2(2,10),Vector2(10,-4)],11:[Erik.ANCHOR,Erik.END],3:Briar.STRAPS,4:Briar.GROVE,6:Grym.PATCHES,8:Tuzik.STOPS,12:Taali.STOPS,13:Beaters.STOPS,14:Roar.STOPS,15:Clasp.STOPS}
const WORDS:={64:Bridle.LABELS,51:Assay.LABELS,48:Keep.LABELS,44:Fang.PASS,45:Fang.MILL,40:["Западная труба","Южная труба","Полевой лист Зены"],41:["Вжик у завала","Столб с зарубкой","Ворот с тремя скобами"],38:["Станок ювелира"],39:["Укладка Строптивых","Перевязочный пункт","Страховочный крюк"],37:Nest.LABELS,30:Cats.LABELS,27:Draw27.LABELS,24:Pack.LABELS,15:Clasp.LABELS,14:Roar.LABELS,13:Beaters.LABELS,12:Taali.LABELS,8:Tuzik.LABELS,6:Grym.LABELS,3:Briar.LABELS[3],4:Briar.LABELS[4],7:["Кирилл · на откосе","Корень у просеки"],10:["Смятый мох","След колеса","Шерсть у норы"]}
var step:=0
var bits:=0
var order:=0
var choice:={}
var note:=""

func reset():
	erik.reset()
	lait.reset()
	briar.reset()
	grym.reset()
	tuzik.reset()
	gunar.reset()
	taali.reset()
	beaters.reset()
	roar.reset()
	clasp.reset()
	cup.reset()
	watch.reset()
	ruata.reset()
	chair.reset()
	silver.reset()
	keep.reset()
	bridle.reset()
	assay.reset()
	fang.reset()
	valley.reset()
	claw.reset()
	promise47.reset()
	drop.reset()
	cats.reset()
	draw27.reset()
	pack.reset()
	older.reset()
	lilim.reset()
	ribbon.reset()
	wardrobe.reset()
	nest.reset()
	lun.reset()
	makaria.reset()
	lena.reset()
	loom.reset()
	heart.reset()
	wing.reset()
	doc.reset()
	silk.reset()
	satchel.reset()
	agate.reset()
	dome.reset()
	step=0
	bits=0
	order=0
	note=""

func write(cfg):
	erik.write(cfg)
	lait.write(cfg)
	briar.write(cfg)
	grym.write(cfg)
	tuzik.write(cfg)
	gunar.write(cfg)
	taali.write(cfg)
	beaters.write(cfg)
	roar.write(cfg)
	clasp.write(cfg)
	cup.write(cfg)
	watch.write(cfg)
	ruata.write(cfg)
	chair.write(cfg)
	silver.write(cfg)
	keep.write(cfg)
	bridle.write(cfg)
	assay.write(cfg)
	fang.write(cfg)
	valley.write(cfg)
	claw.write(cfg)
	promise47.write(cfg)
	drop.write(cfg)
	cats.write(cfg)
	draw27.write(cfg)
	pack.write(cfg)
	older.write(cfg)
	lilim.write(cfg)
	ribbon.write(cfg)
	wardrobe.write(cfg)
	nest.write(cfg)
	lun.write(cfg)
	makaria.write(cfg)
	lena.write(cfg)
	loom.write(cfg)
	heart.write(cfg)
	wing.write(cfg)
	doc.write(cfg)
	silk.write(cfg)
	satchel.write(cfg)
	agate.write(cfg)
	dome.write(cfg)
	cfg.set_value("saga","kirill34",[step,bits,order,choice.duplicate()])

func read_save(s,cfg):
	var a=cfg.get_value("saga","kirill34",[])
	if not a is Array or a.size()!=4 or not a[3] is Dictionary:return
	for i in PLACES:
		if (i<s.answers.size() or (i==62 and i==s.current() and s.main_count>0) or (i==61 and i==s.current() and (s.main_count>0 or s.oath_count>0)) or (i in [33,34,36,38,39,43,44,45,48,55,63,66] and i==s.current() and s.main_count>0)) and a[3].get(i) is int and a[3][i] in [0,1]:choice[i]=int(a[3][i])
	silver.restore_camp(s,cfg)
	if s.receipt or not PLACES.has(s.current()):return
	if a[0] is int and a[0] in [1,2,3] and (not s.oath or s.current() in [5,14,61,65]) and s.scout==0:step=a[0]
	if a[1] is int and a[1] in range(24 if s.current()==65 else 4 if s.current()==7 else 16 if s.current()==37 else 8):bits=a[1]
	if a[2] is int and a[2] in [0,1,2]:order=a[2]
	erik.load_path(s,cfg)
	lait.read_save(s,cfg)
	briar.load_path(s,cfg)
	grym.read_save(s,cfg)
	tuzik.read_save(s,cfg)
	gunar.read_save(s,cfg)
	taali.read_save(s,cfg)
	beaters.read_save(s,cfg)
	roar.read_save(s,cfg)
	clasp.read_save(s,cfg)
	cup.read_save(s,cfg)
	watch.read_save(s,cfg)
	ruata.read_save(s,cfg)
	chair.read_save(s,cfg)
	silver.read_save(s,cfg)
	keep.read_save(s,cfg)
	bridle.read_save(s,cfg)
	assay.read_save(s,cfg)
	fang.read_save(s,cfg)
	valley.read_save(s,cfg)
	claw.read_save(s,cfg)
	promise47.read_save(s,cfg)
	drop.read_save(s,cfg)
	cats.read_save(s,cfg)
	draw27.read_save(s,cfg)
	pack.read_save(s,cfg)
	older.read_save(s,cfg)
	lilim.read_save(s,cfg)
	ribbon.read_save(s,cfg)
	wardrobe.read_save(s,cfg)
	nest.read_save(s,cfg)
	lun.read_save(s,cfg)
	makaria.read_save(s,cfg)
	lena.read_save(s,cfg)
	loom.read_save(s,cfg)
	heart.read_save(s,cfg)
	wing.read_save(s,cfg)
	doc.read_save(s,cfg)
	silk.read_save(s,cfg)
	satchel.read_save(s,cfg)
	agate.read_save(s,cfg)
	dome.read_save(s,cfg)
	sap.restore(s)

func playing(s)->bool:
	return step>0 and s.active and not s.receipt and not s.tracing and PLACES.has(s.current())

func begin(s):
	if s.current()==36:
		wardrobe.begin(s)
		return
	if step!=0 or not PLACES.has(s.current()) or s.tracing or s.receipt or s.ready() or (s.oath and s.current() not in [5,14,61,65]) or s.scout!=0:return
	step=1
	if s.current()==23:chair.begin(s)
	if s.current()==25:
		lilim.install(s.g.locals)
		s.g.note(lilim.hint(s),3.)
	if s.current()==28:ribbon.start(s)
	if s.current()==37:nest.begin(s)
	if s.current()==46:lun.begin(s)
	if s.current() in Makaria.IDS:makaria.begin(s)
	if s.current()==54:lena.begin(s)
	if s.current()==59:loom.begin(s)
	if s.current()==55:heart.begin(s)
	if s.current()==61:needle.begin(s)
	if s.current()==62:blade.begin(s)
	if s.current()==56:wing.begin(s)
	if s.current()==57:doc.begin(s)
	if s.current()==60:silk.begin(s)
	if s.current()==63:satchel.begin(s)
	if s.current()==66:agate.begin(s)
	if s.current()==31:dome.start(s)
	if s.current() in [38,39]:silver.begin(s)
	if s.current()==48:keep.begin(s)
	if s.current()==64:bridle.begin(s)
	if s.current()==65:sap.begin(s)
	if s.current()==51:assay.begin(s)
	if s.current() in [44,45]:fang.begin(s)
	if s.current() in [40,41]:valley.begin(s)
	if s.current()==47:promise47.begin(s)
	if s.current() in [42,43]:claw.begin(s)
	if s.current() in [33,34]:drop.begin(s)
	if s.current()==30:cats.begin(s)
	if s.current()==27:draw27.begin(s)
	if s.current()==24:pack.begin(s)
	if s.current()==22:
		s.g.note(older.hint(s),3.)
		if s.g.locals.active:s.witness.install(s.g.locals)
	if s.current() in [17,18]:
		if s.current()==17:s.g.locals.refresh_speaker()
		else:ruata.install(s.g.locals)
		s.g.note(hint(s),3.)
	if s.current() in [15,16]:
		if s.current()==16:cup.install(s.g.locals)
		if s.g.wild.active:s.g.wild.refresh()
		s.g.note(hint(s),3.)
	if s.current()==14:
		roar.install(s.g.locals)
		s.g.note(roar.hint(s),3.)
	if s.current()==13:s.g.note(beaters.hint(),3.)
	if s.current()==12:s.g.note(taali.hint(),3.)
	if s.current()==9:
		gunar.install(s.g.locals)
		s.g.note(gunar.hint(),3.)
	if s.current() in Grym.IDS:
		grym.install(s.g.locals)
		s.g.note(grym.hint(s),3.)
	if s.current() in Lait.IDS:
		lait.install(s.g.locals)
		s.g.locals.refresh_speaker()
		s.g.note(lait.hint(s.current()),3.)
	s.g.save_game()
	s.g.panel("")

func id(i:int,j:int)->String:
	return "kirill%d_%d"%[i,j]

func install(w,k:Vector2i,region:int):
	for i in PLACES:
		if i==33:continue # A true shoreline in the Green Forest, not the castle hub.
		if PLACES[i]!=region or not MARKS.has(i):continue
		if i==48:
			keep.install(self,w,k)
			continue
		if i in [44,45]:
			fang.install(self,w,k,i)
			continue
		if i==24:
			pack.install(self,w,k)
			continue
		if i==Erik.INDEX:
			erik.install(self,w,k)
			continue
		for j in MARKS[i].size():
			# Resolve a collision-free place on the same roadside after
			# buildings, resources and rocks have been created. No RNG.
			var origin:Vector2=w.center(region)+MARKS[i][j]
			var best:=Vector2.INF
			for n in 97:
				var candidate:=origin+Vector2.from_angle(n*2.39996)*sqrt(float(n))*.44
				if i in [8,13] and j!=0 and (w.cell(candidate)!=k or candidate.distance_to(w.center(region))<26.):continue
				if not w.valid(candidate,.58) or not w.data.land(candidate):continue
				var spare:=true
				for existing in w.objs.values():
					if existing.pos.distance_squared_to(candidate)<8.42:
						spare=false
						break
				if spare:
					best=candidate
					break
			if not best.is_finite():continue
			w.spawn_site(k,{"key":id(i,j),"kind":"kirill34","pos":best,"title":WORDS[i][j],"chapter":i,"mark":j})

func _beam(root:Node3D,a:Vector3,b:Vector3,width:float,tone:Color):
	var n:=MeshInstance3D.new()
	var box:=BoxMesh.new()
	box.size=Vector3(width,width,a.distance_to(b))
	var mat:=StandardMaterial3D.new()
	mat.albedo_color=tone
	box.material=mat
	n.mesh=box
	root.add_child(n)
	n.position=(a+b)*.5
	n.look_at(root.to_global(b),Vector3.FORWARD if absf((b-a).normalized().y)>.96 else Vector3.UP)

func visible(s,item:Dictionary)->bool:
	if item.get("key")==Silver.CAMP:return silver.visible(s,item,-1)
	var i:int=item.chapter
	var j:int=item.mark
	var done:=choice.has(i)
	if not done and (not playing(s) or s.current()!=i):return false
	var resolved:int=choice.get(i,-1)
	if i in [38,39]:return silver.visible(s,item,resolved)
	if i==48:return keep.visible(s,item,resolved)
	if i==64:return bridle.visible(s,item,resolved)
	if i==51:return assay.visible(s,item,resolved)
	if i in [44,45]:return fang.visible(s,item,resolved)
	if i in [40,41]:return valley.visible(s,item,resolved)
	if i==33:return drop.visible(s,item,resolved)
	if i==37:return nest.visible(s,item,resolved)
	if i==30:return cats.visible(s,item,resolved)
	if i==27:return draw27.visible(s,item,resolved)
	if i==24:return pack.visible(s,item,resolved)
	if i==15:return clasp.visible(s,item,resolved)
	if i==14:return roar.visible(s,item,resolved)
	if i==13:return beaters.visible(s,item,resolved)
	if i==12:
		if resolved<0 and not taali.string_taken:return false
		taali.visible(s,item,resolved)
		# Taali has walked down to the river. Leave the old snare and
		# the rescued hares visible, without a second actor beside them.
		if j==2 and resolved>=0:
			item.node.get_node("Cast_Таали").visible=not (s.current()==15 and playing(s))
		return true
	if i==8:
		tuzik.visible(s,item,resolved)
		return true
	if i==6:
		grym.visible(s.g.wild,item,resolved)
		return true
	if i in Briar.IDS:
		briar.visible(s.g.wild,item,resolved)
		return true
	if i==Erik.INDEX:
		erik.visible(s.g.wild,item,resolved)
		return true
	if item.get("revision",-2)==resolved:return true
	item.revision=resolved
	var root:Node3D=item.node
	for child in root.get_children():child.free()
	var pole:=Vector3(.07,1.1,0.)
	var left:=Vector3(-.19,.04,-.1)
	var wood:=Color("78422b")
	var shade:=Color("eca642") if not done else Color("56b6b7") if resolved==0 else Color("a63d25")
	_beam(root,left,pole,.095,wood)
	_beam(root,pole,pole+Vector3(.42,-.17,.15),.18,shade)
	if i==7:
		if j==0 and not done:
			var unit=s.g.wild.Npc.new()
			root.add_child(unit)
			unit.position.x=-.53
			unit.setup("citizen")
			unit.walking(false)
		if j==1 or done:
			var far:=Vector3(.53,.61,.19)
			_beam(root,Vector3(.6,0.,.23),far,.112,wood)
			_beam(root,pole*.56,far,.047,shade)
			if done and resolved==0:_beam(root,pole*.87,far,.046,shade)
	else:
		for n in 4:
			var a:=Vector3((n%2)*.32-.28,.069,n*.29-.44)
			_beam(root,a,a+Vector3(.04,.03,.18),.122,shade if j==2 else wood)
	item.title=WORDS[i][j] if not done else result(i)[0]
	return true

func result(i:int)->Array:
	if i==65:return [Sap.TITLES[choice[i]],Sap.LORE[choice[i]]]
	if i==64:return [Bridle.TITLES[choice[i]],Bridle.LORE[choice[i]]]
	if i==51:return [Assay.TITLES[choice[i]],Assay.LORE[choice[i]]]
	if i==28:return [ribbon.TITLES[choice[i]],ribbon.LORE[choice[i]]]
	if i==36:return [Wardrobe.TITLES[choice[i]],Wardrobe.LORE[choice[i]]]
	if i==37:return [Nest.TITLES[choice[i]],Nest.LORE[choice[i]]]
	if i==46:return [Lun.TITLES[choice[i]],Lun.LORE[choice[i]]]
	if i in Makaria.IDS:return [Makaria.TITLES[i][choice[i]],Makaria.LORE[i][choice[i]]]
	if i==54:return [Lena.TITLES[choice[i]],Lena.LORE[choice[i]]]
	if i==59:return [Loom.TITLES[choice[i]],Loom.LORE[choice[i]]]
	if i==62:return [Blade.TITLES[choice[i]],Blade.LORE[choice[i]]]
	if i==61:return [Needle.TITLES[choice[i]],Needle.LORE[choice[i]]]
	if i==55:return [Heart.TITLES[choice[i]],Heart.LORE[choice[i]]]
	if i==56:return [Wing.TITLES[choice[i]],Wing.LORE[choice[i]]]
	if i==57:return [Doc.TITLES[choice[i]],Doc.LORE[choice[i]]]
	if i==60:return [Silk.TITLES[choice[i]],Silk.LORE[choice[i]]]
	if i==63:return [Satchel.TITLES[choice[i]],Satchel.LORE[choice[i]]]
	if i==66:return [Agate.TITLES[choice[i]],Agate.LORE[choice[i]]]
	if i==31:return [dome.TITLES[choice[i]],dome.LORE[choice[i]]]
	if i==25:return [Lilim.TITLES[choice[i]],Lilim.LORE[choice[i]]]
	if i==22:return [Older.TITLES[choice[i]],Older.LORE[choice[i]]]
	if i==23:return [Chair.TITLES[choice[i]],Chair.LORE[choice[i]]]
	if i in [38,39]:return [Silver.TITLES[i][choice[i]],Silver.LORE[i][choice[i]]]
	if i==48:return [Keep.TITLES[choice[i]],Keep.LORE[choice[i]]]
	if i in [44,45]:return [Fang.TITLES[i][choice[i]],Fang.LORE[i][choice[i]]]
	if i in [40,41]:return [Valley.TITLES[i][choice[i]],Valley.LORE[i][choice[i]]]
	if i==47:return [Promise47.TITLES[choice[i]],Promise47.LORE[choice[i]]]
	if i in [42,43]:return [Claw.TITLES[i][choice[i]],Claw.LORE[i][choice[i]]]
	if i in [33,34]:return [Drop.TITLES[i][choice[i]],Drop.LORE[i][choice[i]]]
	if i==30:return [Cats.TITLES[choice[i]],Cats.LORE[choice[i]]]
	if i==27:return [Draw27.TITLES[choice[i]],Draw27.LORE[choice[i]]]
	if i==24:return [Pack.TITLES[choice[i]],Pack.LORE[choice[i]]]
	if i==18:return [Ruata.TITLES[choice[i]],Ruata.LORE[choice[i]]]
	if i==17:return [Watch.TITLES[choice[i]],Watch.LORE[choice[i]]]
	if i==16:return [Cup.TITLES[choice[i]],Cup.LORE[choice[i]]]
	if i==15:return [Clasp.TITLES[choice[i]],Clasp.LORE[choice[i]]]
	if i==14:return [Roar.TITLES[choice[i]],Roar.LORE[choice[i]]]
	if i==13:return [Beaters.TITLES[choice[i]],Beaters.LORE[choice[i]]]
	if i==12:return [Taali.TITLES[choice[i]],Taali.LORE[choice[i]]]
	if i==9:return [Gunar.TITLES[choice[i]],Gunar.LORE[choice[i]]]
	if i==8:return [Tuzik.TITLES[choice[i]],Tuzik.LORE[choice[i]]]
	if i in Grym.IDS:return [Grym.TITLES[i][choice[i]],Grym.LORE[i][choice[i]]]
	if i in Briar.IDS:return [Briar.TITLES[i][choice[i]],Briar.LORE[i][choice[i]]]
	if i in Lait.IDS:return [Lait.TITLES[i][choice[i]],Lait.WORDS[i][choice[i]]]
	if i==Erik.INDEX:return [Erik.TITLES[choice[i]],Erik.LORE[choice[i]]]
	if i==7:
		return ["Верёвка на откосе","Кирилл спустил верёвку следующему беглецу. У лагеря её теперь держат двое."] if choice[i]==0 else ["Растяжка","Дозорные перехватили стаю у просеки. Соскользнувшая петля оставила на руке Кирилла белый шрам."]
	return ["След Медведя","Тузик увёл погоню в чащу. На ветке осталась синяя лента Кирилла."] if choice[i]==0 else ["Ложный след","На тропе растянули красную шерсть. Гнолы ушли за пустой телегой, оставив тайник открытым."]

func nearby(s)->int:
	var w=s.g.wild
	if not playing(s) or not w.active or w.sail():return -1
	var i:int=s.current()
	if not MARKS.has(i):return -1
	var limit:float=w.DIST
	var selected:=-1
	for j in MARKS[i].size():
		if not w.objs.has(id(i,j)):continue
		var dist:float=w.objs[id(i,j)].pos.distance_to(w.pos())
		if dist<=limit:
			limit=dist
			selected=j
	return selected

func next(s)->int:
	var i:int=s.current()
	if i==48:return keep.goal(s)
	if i==64:return bridle.goal()
	if i==51:return 0
	if i in [44,45]:return fang.goal(s)
	if i==37:return nest.goal()
	if i==30:return cats.goal()
	if i==27:return draw27.goal()
	if i==24:return pack.goal()
	if i==13:return beaters.goal()
	if i==12:return taali.goal()
	if i==8:return tuzik.goal()
	if i in Briar.IDS:return briar.goal(i)
	if i==Erik.INDEX:return int(erik.phase==Erik.THERE)
	if i==7:return 0 if bits==0 else 1 if bits==1 else 0
	for j in 3:
		if (bits&(1<<j))==0:return j
	return 2

func target(s)->Vector2:
	if s.current()==48:return keep.target(s)
	if s.current()==65:return sap.target(s)
	if s.current()==64:return bridle.target(s)
	if s.current()==51:return assay.target(s)
	if s.current()==45 and fang.finished:return s.g.wild.center(11)+s.g.locals.DOOR
	if s.current() in [38,39]:return silver.target(s)
	if s.current() in [40,41]:return valley.target(s)
	if s.current()==47:return s.g.wild.center(27)+s.g.locals.DOOR
	if s.current() in [42,43]:return claw.target(s)
	if s.current() in [33,34]:return drop.target(s)
	if s.current()==30:return cats.target(s)
	if s.current() in [46,49,50]:return s.g.wild.center(18)+s.g.locals.DOOR
	if s.current() in [54,57]:return s.g.wild.center(17)+s.g.locals.DOOR
	if s.current()==59:return s.g.wild.center(15)+s.g.locals.DEPTH
	if s.current()==62:return s.g.wild.center(16)+s.g.locals.DOOR
	if s.current()==61:return needle.target(s)
	if s.current()==55:return s.g.wild.center(19)+s.g.locals.DEPTH
	if s.current()==56:return s.g.wild.center(19)+s.g.locals.DOOR
	if s.current()==60:return s.g.wild.center(15)+s.g.locals.DOOR
	if s.current()==63:return s.g.wild.center(0)+s.g.locals.DEPTH
	if s.current()==66:return s.g.wild.center(29)+s.g.locals.DOOR
	if s.current() in [31,36]:return s.g.wild.center(28)+s.g.locals.DOOR
	if s.current()==28:return s.g.wild.center(31)+s.g.locals.DOOR
	if s.current()==25:return lilim.target(s)
	if s.current()==22:return s.g.wild.center(0)+s.g.locals.DOOR
	if s.current()==23:return chair.target(s)
	if s.current()==18:return ruata.target(s)
	if s.current()==17:return watch.target(s)
	var i:int=s.current()
	if i==16:return cup.target(s)
	if i==15:return clasp.target(s)
	if i==14:return roar.target(s)
	if i==12 and not taali.string_taken:return s.g.wild.center(4)+s.g.locals.DEPTH
	if i in Grym.IDS:return grym.target(s)
	if i==9 or i in Lait.IDS:return s.g.wild.center(0)+s.g.locals.DOOR
	var j:=next(s)
	var w=s.g.wild
	var key:=id(i,j)
	if w.objs.has(key):
		if i==27:return draw27.target(s,w.objs[key].pos)
		if i==Erik.INDEX:return erik.goal(w,w.objs[key])
		return w.objs[key].pos
	return w.center(PLACES[i])+MARKS[i][j]

func hint(s)->String:
	if s.current()==28:return ribbon.hint(s)
	if s.current()==36:return wardrobe.hint(s)
	if s.current()==37:return nest.hint(s)
	if s.current()==46:return lun.hint(s)
	if s.current() in Makaria.IDS:return makaria.hint(s)
	if s.current()==54:return lena.hint(s)
	if s.current()==59:return loom.hint(s)
	if s.current()==62:return blade.hint(s)
	if s.current()==61:return needle.hint(s)
	if s.current()==55:return heart.hint(s)
	if s.current()==56:return wing.hint(s)
	if s.current()==57:return doc.hint(s)
	if s.current()==60:return silk.hint(s)
	if s.current()==63:return satchel.hint(s)
	if s.current()==66:return agate.hint(s)
	if s.current()==31:return dome.hint(s)
	if s.current()==25:return lilim.hint(s)
	if s.current()==22:return older.hint(s)
	if s.current()==23:return chair.hint(s)
	if s.current() in [38,39]:return silver.hint(s)
	if s.current()==48:return keep.hint(s)
	if s.current()==65:return sap.hint(s)
	if s.current()==64:return bridle.hint(s)
	if s.current()==51:return assay.hint()
	if s.current() in [44,45]:return fang.hint(s)
	if s.current() in [40,41]:return valley.hint(s)
	if s.current()==47:return promise47.hint(s)
	if s.current() in [42,43]:return claw.hint(s)
	if s.current() in [33,34]:return drop.hint(s)
	if s.current()==30:return cats.hint(s)
	if s.current()==27:return draw27.hint(s)
	if s.current()==24:return pack.hint(s)
	if s.current()==18:return ruata.hint(s)
	if s.current()==17:return watch.hint(s)
	if s.current()==16:return cup.hint(s)
	if s.current()==15:return clasp.hint(s)
	if s.current()==14:return roar.hint(s)
	if s.current()==13:return beaters.hint()
	if s.current()==12:return taali.hint()
	if s.current()==9:return gunar.hint()
	if s.current()==8:return tuzik.hint()
	if s.current() in Grym.IDS:return grym.hint(s)
	if s.current() in Briar.IDS:return briar.hint(s.current())
	if s.current() in Lait.IDS:return lait.hint(s.current())
	if s.current()==Erik.INDEX:return erik.hint()
	var i:int=s.current()
	if i==7:
		if bits==3:return "Вернись к Кириллу и натяни петлю"
		if bits==2:return "Проверь второй конец у Кирилла"
		if bits==1:return "Закрепи петлю у корня на востоке"
		return "Свяжи откос и корень в Зелёном лесу"
	if bits==7:return "Сверь следы у норы на востоке"
	return "Холм Гнолов · следы %d/3"%((bits&1)+((bits>>1)&1)+((bits>>2)&1))

func use(s,item:Dictionary):
	if item.get("key")==Silver.CAMP:
		silver.collect(s,item)
		return
	if choice.has(item.chapter):
		s.g.note(result(item.chapter)[1],5.)
		return
	if item.chapter!=s.current() or nearby(s)!=item.mark:return
	var i:int=s.current()
	if i==37 and item.mark!=nest.goal():return
	if bits==0:order=item.mark
	bits|=1<<int(item.mark)
	note=""
	s.g.save_game()
	s.open()
	if i==48:s.g.trail.speech.say(s.g.trail,keep.line(s),s.speaker())
	if i==51:s.g.trail.speech.say(s.g.trail,assay.line(s),s.speaker())
	if i in [44,45]:s.g.trail.speech.say(s.g.trail,fang.say(s),s.speaker())
	if i==37:s.g.trail.speech.say(s.g.trail,nest.say(s),"Лаит")

func act(s,a:String):
	if a=="begin":
		begin(s)
		return
	if not playing(s):return
	if a=="resume":
		s.g.panel("")
		return
	if s.current()==65:
		sap.act(s,a)
		return
	if s.current()==64:
		bridle.act(s,a)
		return
	if s.current()==28:
		ribbon.act(s,a)
		return
	if s.current()==36:
		wardrobe.act(s,a)
		return
	if s.current()==37:
		nest.act(s,a)
		return
	if s.current()==46:
		lun.act(s,a)
		return
	if s.current() in Makaria.IDS:
		makaria.act(s,a)
		return
	if s.current()==54:
		lena.act(s,a)
		return
	if s.current()==59:
		loom.act(s,a)
		return
	if s.current()==62:
		blade.act(s,a)
		return
	if s.current()==61:
		needle.act(s,a)
		return
	if s.current()==55:
		heart.act(s,a)
		return
	if s.current()==56:
		wing.act(s,a)
		return
	if s.current()==57:
		doc.act(s,a)
		return
	if s.current()==60:
		silk.act(s,a)
		return
	if s.current()==63:
		satchel.act(s,a)
		return
	if s.current()==66:
		agate.act(s,a)
		return
	if s.current()==31:
		dome.act(s,a)
		return
	if s.current()==25:
		lilim.act(s,a)
		return
	if s.current()==23:
		chair.act(s,a)
		return
	if s.current() in [38,39]:
		silver.act(s,a)
		return
	if s.current()==48:
		keep.act(s,a)
		return
	if s.current()==51:
		assay.act(s,a)
		return
	if s.current() in [44,45]:
		fang.act(s,a)
		return
	if s.current() in [40,41]:
		valley.act(s,a)
		return
	if s.current()==47:
		promise47.act(s,a)
		return
	if s.current() in [42,43]:
		claw.act(s,a)
		return
	if s.current() in [33,34]:
		drop.act(s,a)
		return
	if s.current()==30:
		cats.act(s,a)
		return
	if s.current()==27:
		draw27.act(s,a)
		return
	if s.current()==24:
		pack.act(s,a)
		return
	if a=="battle":
		if s.current()==22 and older.phase!=Older.WEIGH:return
		if (s.current()==17 and watch.captured) or (s.current()==18 and (ruata.ring or ruata.cloak>=0)):return
		if (s.current()==15 and clasp.lifted) or (s.current()==16 and cup.spoken):return
		if s.current()==14 and (roar.witness or roar.opened):return
		if (s.current()==8 and tuzik.started) or (s.current()==13 and beaters.started) or (s.current()==12 and taali.string_taken):return
		reset()
		if s.current()==18:ruata.install(s.g.locals)
		if s.current()==16:cup.install(s.g.locals)
		if s.current()==15 and s.g.wild.active:s.g.wild.refresh()
		if s.current()==14:roar.install(s.g.locals)
		if s.current()==9:gunar.install(s.g.locals)
		if s.current() in Lait.IDS:lait.install(s.g.locals)
		if s.current() in Grym.IDS:grym.install(s.g.locals)
		s.g.save_game()
		return
	if (s.current() in [8,9,12,13,14,15,16,17,18,22] or s.current() in Briar.IDS or s.current() in Grym.IDS) and a=="map":
		briar.preview(s)
		return
	if s.current()==22:
		older.act(s,a)
		return
	if s.current()==18:
		ruata.act(s,a)
		return
	if s.current()==17:
		watch.act(s,a)
		return
	if s.current()==16:
		cup.act(s,a)
		return
	if s.current()==15:
		clasp.act(s,a)
		return
	if s.current()==14:
		roar.act(s,a)
		return
	if s.current()==9:
		gunar.act(s,a)
		return
	if s.current() in Grym.IDS:
		grym.act(s,a)
		return
	if s.current() in Lait.IDS:
		lait.act(s,a)
		return
	var j:=nearby(s)
	if j<0:return
	var i:int=s.current()
	if i==13:
		beaters.act(s,j,a)
		return
	if i==12:
		taali.act(s,j,a)
		return
	if i==8:
		tuzik.act(s,j,a)
		return
	if i in Briar.IDS:
		briar.act(s,j,a)
		return
	if i==Erik.INDEX:
		erik.act(s,self,j,a)
		return
	var side:=-1
	if i==7:
		if bits!=3 or j!=0:return
		if a=="pull":step=mini(3,step+1)
		elif a=="slack":step=maxi(1,step-1)
		elif a=="rope":
			if step==1:note="Провиснет до земли. Выбери слабину."
			elif s.decision not in [-1,step-2]:note="Помни о слове у круга. Нужна "+("одна риска." if s.decision==0 else "вторая риска.")
			else:side=step-2
	elif bits==7 and j==2:
		if a=="wheel":note="На ободе старая грязь. Свежая шерсть зацепилась за корень."
		elif a=="bear":side=0
		elif a=="bait":side=1
	if side>=0:
		if i==7:
			s.trace_count=s.trace_needed()
			s.decision=side
		choice[i]=side
		reset()
		s._resolve()
		s.g.wild.refresh()
	else:s.g.save_game()

func draw(h,s,p:Vector2):
	var i:int=s.current()
	if i==65:
		sap.draw(h,s,p)
		return
	if i==64:
		bridle.draw(h,s,p)
		return
	if i==28:
		ribbon.draw(h,s,p)
		return
	if i==36:
		wardrobe.draw(h,s,p)
		return
	if i==37:
		nest.draw(h,s,p)
		return
	if i==46:
		lun.draw(h,s,p)
		return
	if i in Makaria.IDS:
		makaria.draw(h,s,p)
		return
	if i==54:
		lena.draw(h,s,p)
		return
	if i==59:
		loom.draw(h,s,p)
		return
	if i==62:
		blade.draw(h,s,p)
		return
	if i==61:
		needle.draw(h,s,p)
		return
	if i==55:
		heart.draw(h,s,p)
		return
	if i==56:
		wing.draw(h,s,p)
		return
	if i==57:
		doc.draw(h,s,p)
		return
	if i==60:
		silk.draw(h,s,p)
		return
	if i==63:
		satchel.draw(h,s,p)
		return
	if i==66:
		agate.draw(h,s,p)
		return
	if i==31:
		dome.draw(h,s,p)
		return
	if i==25:
		lilim.draw(h,s,p)
		return
	if i==22:
		older.draw(h,s,p)
		return
	if i==23:
		chair.draw(h,s,p)
		return
	if i in [38,39]:
		silver.draw(h,s,p)
		return
	if i==48:
		keep.draw(h,s,p)
		return
	if i==51:
		assay.draw(h,s,p)
		return
	if i in [44,45]:
		fang.draw(h,s,p)
		return
	if i in [40,41]:
		valley.draw(h,s,p)
		return
	if i==47:
		promise47.draw(h,s,p)
		return
	if i in [42,43]:
		claw.draw(h,s,p)
		return
	if i in [33,34]:
		drop.draw(h,s,p)
		return
	if i==30:
		cats.draw(h,s,p)
		return
	if i==27:
		draw27.draw(h,s,p)
		return
	if i==24:
		pack.draw(h,s,p)
		return
	if i==18:
		ruata.draw(h,s,p)
		return
	if i==17:
		watch.draw(h,s,p)
		return
	if i==16:
		cup.draw(h,s,p)
		return
	if i==15:
		clasp.draw(h,s,p)
		return
	if i==14:
		roar.draw(h,s,p)
		return
	if i==9:
		gunar.draw(h,s,p)
		return
	if i in Grym.IDS:
		grym.draw(h,s,p)
		return
	if i in Lait.IDS:
		lait.draw(h,s,p)
		return
	var j:=nearby(s)
	if i==13:
		beaters.draw(h,s,p,j)
		return
	if i==12:
		taali.draw(h,s,p,j)
		return
	if i==8:
		tuzik.draw(h,s,p,j)
		return
	if i in Briar.IDS:
		briar.draw(h,s,p,j)
		return
	if i==Erik.INDEX:
		erik.draw(h,s,self,p,j)
		return
	var m:=p+Vector2(329,0)
	h.words("Кирилл · "+("Петля" if i==7 else "След Тузика"),m+Vector2(0,44),31,h.HIGHLIGHT,h.TITLE)
	s.reader._fit(h,hint(s),m.x,m.y+96,606,Color("89dece"),h.BODY,23)
	var line:="За стенами ищи жёлтые лоскуты. Сперва выбери любой из них. У каждого есть действие."
	if j>=0 and bits&(1<<j):
		if i==7:
			line="«Не за пояс! Вчера так вытащили одного. Ноги остались внизу»." if j==0 else "Корень крепче веток. Кирилл подаёт второй конец с западного откоса."
			if bits==3 and j==0:
				line="Удержи одно деление, чтобы поднять Кирилла. Два — чтобы петля перехватила стаю."
				for n in 3:
					var a:=m+Vector2((n-1)*89,216)
					h.draw_rect(Rect2(a-Vector2(34,6),Vector2(68,12)),h.GOLD if n<step-1 else Color("324350"))
				for n in 3:h.button("saga_field_"+["slack","rope","pull"][n],["Ослабить","Держать","Натянуть"][n],m+Vector2((n-1)*196,280),184,n==1,61)
		else:
			line=["Мох примят к лесу. Лапа шире ладони.","Следы колеса старше дождя. Вода заполнила колею.","Красная шерсть на корне ещё тёплая. Тузик тянет к лесу."][j]
			if bits==7 and j==2:
				for n in 3:h.button("saga_field_"+["wheel","bear","bait"][n],["К телеге","За лапой","Подменить след"][n],m+Vector2((n-1)*198,274),191,n==1,67)
	s.reader._paragraph(h,line,p+Vector2(36,121),586,86)
	if note!="":s.reader._fit(h,note,m.x,m.y+345,613,h.GOLD,h.BODY,19)
	h.button("saga_field_resume","Продолжить пешком",m+Vector2(-129,412),334,true,64)
	h.button("saga_field_battle","Вернуть бой",m+Vector2(177,412),226,false,64)
