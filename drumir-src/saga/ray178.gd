extends RefCounted

const ID:=178
const REGION:=21
const KEY:=712
const TRACE:=713
const SITES:=["ray178_screw","ray178_cast","ray178_stand"]
const STANDS:=["ray178_east","ray178_west","ray178_sail"]
const PLACES:=[Vector2(-460,246),Vector2(-466,251),Vector2(-466,246)]
const AFTER:=[
	"На парусе сошлись два блика. Серафим узнал позывной Оркуса.",
	"Мокрая ткань рассеяла луч. Шлюпка и второй плот ответили из тумана."
]
const SIGNS:=[
	"Кузнец закрепил оправу. Теперь блики дольше держатся на парусе.",
	"Противовес тянет полотно вниз. Его можно намочить у самой мачты."
]

static func valid(k:int,n:int)->bool:
	return (k==KEY and n>=0 and n<=6) or (k==TRACE and n>=0 and n<=4)

static func stage(s,k:int=KEY)->int:return s.witness.progress.get(k,0)
static func applies(s)->bool:return s.current()==ID and not s.oath and not s.scout
static func live(s)->bool:
	return applies(s) and s.active and not s.receipt and not s.ready() and not s.witness.history.has(TRACE if s.tracing else KEY)

# Independent positions leave room for Astra's buckle, basket and weights.
const BENCHES:=[Vector2(-2.74,1.84),Vector2(2.73,.51),Vector2(-2.36,-1.79)]

static func forged(s)->int:return s.witness.history.get(TRACE,[21,"forge",-1])[2]
static func width(s)->float:return .55 if forged(s)==0 else .31
static func hint(s)->String:
	if s.tracing:
		return ["В кузнице возьми ключ для оправы или залей свинец в форму.",
			"На стойке выровняй оправу ключом.",
			"Проверь натяжение у тисков, иначе стекло лопнет.",
			"Охлади отливку у формы.",
			"Подвесь груз на стойке."][stage(s,TRACE)]
	return ["К югу от западной дороги разверни осколки к мачте в любом порядке.",
		"У южного обломка подними зеркало.",
		"Восточный осколок ещё лежит в песке.",
		"Рядом с мачтой подними парус или зайди с юга, чтобы спустить его в воду.",
		"Подай знак при совпадении бликов. Для рассеянного света подойди с юга.",
		"Натяни мокрый парус у южного осколка.",
		"У мачты раскрой мокрое полотно навстречу шлюпке."][stage(s)]

static func route(l)->String:
	var s=l.g.saga
	if not live(s) or not s.tracing or l.region!=REGION or l.kind!="forge" or not l.sites.has_all(SITES):return ""
	return SITES[[0,2,0,1,2][stage(s,TRACE)]]

static func target(w)->Vector2:
	return PLACES[[0,1,0,2,2,1,2][stage(w.g.saga)]]

static func install(w,k=null,_c=null):
	if k==null:
		install_local(w)
		return
	for j in STANDS.size():
		w.spawn_site(k,{"key":STANDS[j],"kind":"ray178","title":"Частота спасателей","pos":PLACES[j],"job":j})

static func visible(s,_item:Dictionary)->bool:return live(s) or s.witness.history.has(KEY)

static func create(w,item:Dictionary,holder:Node3D):
	var art=w.g.saga.witness.Sand176
	art.piece(w,holder,"Mirror")
	if item.job==2:
		item.phase=0.
		item.matched=false
		item.spots=[]
		for i in 2:
			var glint:MeshInstance3D=art.piece(w,holder,"Flash"+str(i))
			glint.mesh=Art.new().flash(i)
			glint.visible=false
			item.spots.append(glint)

static func refresh(s,item:Dictionary):
	var n:int=7+s.witness.history[KEY][2] if s.witness.history.has(KEY) else stage(s)
	var j:int=item.job
	var mark:=[n,forged(s),live(s),s.tracing]
	if item.get("mark",[])==mark:return
	item.mark=mark
	item.node.get_node("Mirror").mesh=Art.new().make(j,n,forged(s))
	if j==2:
		for spot in item.spots:spot.visible=false
		item.title=["Мачта","Мачта","Мачта","Поднять парус","Ждать бликов","Слабина","Раскрыть парус","Позывной","Два ответа"][n]
	else:
		var fixed_piece:bool=n>=3 or (n&(1<<j))!=0
		item.title="Повернуть осколок" if not fixed_piece else "Зеркало"
		if j==1 and n==5:item.title="Выбрать слабину"

static func tick(w,p:Vector2):
	var s=w.g.saga
	if not w.objs.has(STANDS[2]) or not live(s) or s.tracing or w.g.page!="" or stage(s) not in [3,4]:return
	var mast:Dictionary=w.objs[STANDS[2]]
	if p.distance_to(mast.pos)>w.DIST:return
	if p.y-mast.pos.y>1.:
		mast.title="Намочить парус"
		mast.matched=false
		for spot in mast.spots:spot.visible=false
		return
	if stage(s)==3:
		mast.title="Поднять парус"
		return
	var dt:float=clampf(w.travel_time-mast.get("time",w.travel_time),0.,.12)
	mast.time=w.travel_time
	mast.phase=fmod(mast.phase+dt,4.)
	var x:=cos(float(mast.phase)*PI*.5)
	var aligned:=absf(x)<width(s)
	if aligned and not mast.matched:
		w.g.note("Один блик! Сейчас!",.75)
		w.g.ring(mast.pos,.9,Color("ffcf70"),.5)
	mast.matched=aligned
	mast.title="Подать знак!" if aligned else "Ждать бликов"
	for i in 2:
		mast.spots[i].visible=true
		mast.spots[i].position=Vector3(.75*x*(1-2*i),1.76,.13)

static func install_local(l):
	if not l.active or l.region!=REGION or l.kind!="forge":return
	var s=l.g.saga
	var side:=forged(s)
	if side<0 and (s.current()!=ID or not s.active):return
	var n:=stage(s,TRACE) if side<0 else 5+side
	var labels:=["Взять ключ","Отлить груз","Стойка"]
	if n==1:labels[2]="Выровнять обод"
	if n==2:labels[0]="Проверить натяжение"
	if n==3:labels[1]="Закалить груз"
	if n==4:labels[2]="Подвесить груз"
	if n>=5:labels=["Ключ кузнеца","Форма","Оправа" if n==5 else "Противовес"]
	for j in 3:
		var key:String=SITES[j]
		if not l.sites.has(key):
			var part:=MeshInstance3D.new()
			part.name=key
			part.position=Vector3(BENCHES[j].x,0.,BENCHES[j].y)
			part.material_override=l.streets._material._material
			part.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			l.root.add_child(part)
			l.sites[key]={"node":part,"key":key,"pos":BENCHES[j]}
		var item:Dictionary=l.sites[key]
		if item.get("state",-1)==n:continue
		item.state=n
		item.title=labels[j]
		item.node.mesh=Art.new().make(3+j,n,side)

static func advance_job(g,k:int,n:int,side:int=-1):
	var s=g.saga
	var text:String
	if side>=0:
		s.witness.progress.erase(k)
		s.witness.history[k]=[REGION,"city" if k==KEY else "forge",side]
		text=(AFTER if k==KEY else SIGNS)[side]
		if k==KEY:s.signal_event("gather",REGION,"ray178")
		else:s.signal_event("room",REGION,"forge")
		g.trail.speech.say(g.trail,text,"Оркус")
	else:
		s.witness.progress[k]=n
		text=hint(s)
	if k==KEY:g.wild.refresh()
	else:install_local(g.locals)
	g.note(text,6.)
	g.save_game()
	if side>=0 and s.ready():s.open()

static func use_local(l,key:String):
	if not l.active or l.region!=REGION or l.kind!="forge" or not l.near(key) or l.g.hp<=0. or l.danger():return
	var s=l.g.saga
	if forged(s)>=0:
		l.g.note(SIGNS[forged(s)],5.)
		return
	if not live(s) or not s.tracing:return
	var j:=SITES.find(key)
	var n:=stage(s,TRACE)
	if j==0 and n==2:advance_job(l.g,TRACE,0,0)
	elif j==2 and n==4:advance_job(l.g,TRACE,0,1)
	elif j==2 and n==1:advance_job(l.g,TRACE,2)
	elif j==1 and n==3:advance_job(l.g,TRACE,4)
	elif j==0 and n!=1:advance_job(l.g,TRACE,1)
	elif j==1 and n!=4:advance_job(l.g,TRACE,3)
	else:l.g.note(hint(s),4.)

static func use(w,item):
	if item is String:
		use_local(w,item)
		return
	if not w.active or w.g.hp<=0. or w.pos().distance_to(item.pos)>w.DIST:return
	var s=w.g.saga
	if s.witness.history.has(KEY):
		w.g.note(AFTER[s.witness.history[KEY][2]],5.)
		return
	if not live(s) or s.tracing:return
	var n:=stage(s)
	var j:int=item.job
	if j<2:
		if n<3 and not (n&(1<<j)):advance_job(w.g,KEY,n|(1<<j))
		elif n==5 and j==1:advance_job(w.g,KEY,6)
		else:w.g.note(hint(s),5.)
	elif n==6:advance_job(w.g,KEY,0,1)
	elif n in [3,4] and w.pos().y-item.pos.y>1.:
		advance_job(w.g,KEY,6 if forged(s)==1 else 5)
	elif n==3:
		item.phase=0.
		item.time=w.travel_time
		item.matched=false
		advance_job(w.g,KEY,4)
	elif n==4 and item.matched:advance_job(w.g,KEY,0,0)
	else:w.g.note(hint(s),5.)

class Art extends "res://craft24/geometry.gd":
	func flash(j:int)->Mesh:
		jewel(0.,0.,0.,.135,IVORY if j else Color("ffad39"))
		return finish()

	func make(j:int,n:int,side:int)->Mesh:
		rng.seed=1780+j
		var sea:=Color("44a9bd")
		var sun:=Color("ffce66")
		if j<2:
			var height:=1.2 if n>=3 or n&(1<<j) else .24
			for d:float in S:rod(X*d*.43,U*height,.07,BEAM,WOOD,6)
			rod(U*height-Z*.06,U*height+Z*.03,.52,BRASS,METAL,9)
			rod(U*height+Z*.03,U*height+Z*.07,.43,sea if height<1. else IVORY,METAL,9)
			if n>=3:rod(U*height,U*1.76+(X*(-6.) if not j else Z*(-5.)),.023,sun,METAL,5)
		elif j==2:
			for d:float in S:rod(X*d,U*2.4+X*d,.07,OAK,WOOD,6)
			rod(U*2.4-X*1.12,U*2.4+X*1.12,.065,BRASS,METAL,7)
			var h:=1.76 if n in [4,6,7,8] else .57
			box(0.,h,0.,1.9,1.07,.07,sea if n in [5,6,8] else IVORY,CLOTH)
			if side==1:band(.99,.1,.19,.17,.41,IRON,METAL,7)
			if n>=7:
				for i in n-6:flag(-1.+1.8*i,2.94,0.,.69,.47,ROSE if not i else sun)
		else:
			band(0.,0.,0.,.5,.84,OAK,WOOD,9)
			if j==3:
				rod(-X*.39+U*.91,X*.39+U*.91,.07,IRON,METAL,7)
				for d:float in S:rod(X*.25+U*.91,X*.5+U*.91+Z*d*.18,.06,BRASS,METAL,6)
			if j==4:
				band(0.,0.,.84,.42,.28,BRONZE,METAL,10)
				band(0.,0.,1.12,.32,.05,ROSE if n==3 else sea,WATER,10)
			if j==5:
				rod(U*.84,U*1.6,.064,BEAM,WOOD,7)
				rod(U*1.5-Z*.06,U*1.5+Z*.03,.5,BRASS,METAL,9)
				rod(U*1.5+Z*.03,U*1.5+Z*.07,.38,IVORY,METAL,9)
				if n in [4,6]:band(.34,.16,.84,.17,.34,IRON,METAL,7)
		return finish()
