extends RefCounted

const ID:=154
const REGION:=3
const KEY:=616
const SITES:=["trail154_hoof","trail154_claw","trail154_ribbon","trail154_bait"]
const OFFSETS:=[Vector2(10,19),Vector2(-1,11),Vector2(-17,18),Vector2(-5,18)]
const AFTER:=["Стая ушла за плащом. Дома в безопасности.","В смоле след каблука. Зверолов вёл стаю к домам."]
const TORN:="Полоса порвалась. Начни с любого конца террасы."
const BOTH:=3
const CLOAK:=7
const RESIN:=11

static func valid(n:int)->bool:return n in [0,1,2,BOTH,CLOAK,RESIN]

static func applies(s)->bool:
	return s.current()==ID and not s.tracing and not s.oath and not s.scout

static func live(s)->bool:
	return applies(s) and s.active and not s.receipt and not s.ready()

static func stage(s)->int:return s.witness.progress.get(KEY,0)

static func target(w)->Vector2:
	var n:=stage(w.g.saga)
	var j:=0
	if n==1:j=1
	elif n==BOTH or n==RESIN:j=2
	elif n==CLOAK:j=3
	return w.center(REGION)+OFFSETS[j]

static func hint(s)->String:
	match stage(s):
		1:return "Когти поверх копыт. Ищи второй след у стены слева."
		2:return "Сапог под лапой. Ищи копыта к востоку от стены."
		BOTH:return "Плащ вправо — увести стаю. Смолу влево — найти след."
		CLOAK:return "Тяни плащ прямо к кадке справа, иначе его сорвёт."
		RESIN:return "Веди ленту к столбу слева. На повороте она треснет."
	return "На юге сравни следы когтей и копыт в любом порядке."

static func install(w,k:Vector2i,c:Vector2):
	for j in SITES.size():
		w.spawn_site(k,{"key":SITES[j],"kind":"trail154","title":"Пять сотен следов","pos":c+OFFSETS[j],"job":j})

static func visible(s,_item:Dictionary)->bool:
	return live(s) or s.witness.history.has(KEY)

static func create(w,_item:Dictionary,holder:Node3D):
	var mark:=MeshInstance3D.new()
	mark.name="Track"
	mark.material_override=w.scenery._style(false)
	mark.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	holder.add_child(mark)

static func refresh(s,item:Dictionary):
	var n:int=16+s.witness.history[KEY][2] if s.witness.history.has(KEY) else stage(s)
	if item.get("track_state",-1)==n:return
	item.track_state=n
	var j:int=item.job
	item.title=["След копыт","Когти на глине","Растянуть плащ","Раскатать смолу"][j]
	if n>=16 and j<2:item.title="Копыта в мелу" if j==0 else "Метки когтей"
	elif n==16:item.title="Клочья плаща" if j==2 else "Пустой плащ"
	elif n==17:item.title="Слепок каблука"
	elif j<2 and n&(1<<j):item.title="Сверить след"
	elif n==CLOAK and j==3:item.title="Закрепить плащ"
	elif n==RESIN and j==2:item.title="Снять слепок"
	item.node.get_node("Track").mesh=Art.new().model(j,n)

# The strip stays under tension only on the straight terrace between the posts.
static func tick(w,p:Vector2):
	var s=w.g.saga
	if stage(s)<=BOTH or s.current()!=ID or s.receipt:return
	var q:Vector2=p-w.center(REGION)
	if q.distance_to(Geometry2D.get_closest_point_to_segment(q,OFFSETS[2],OFFSETS[3]))>3.6:
		s.witness.progress[KEY]=BOTH
		w.g.note(TORN,4.)
		w.g.save_game()

static func use(w,item:Dictionary):
	var s=w.g.saga
	if not live(s):
		if s.witness.history.has(KEY):w.g.note(AFTER[s.witness.history[KEY][2]],5.)
		return
	var n:=stage(s)
	var j:int=item.job
	if j<2:n|=1<<j
	elif n==BOTH:n=CLOAK if j==2 else RESIN
	elif (n==CLOAK and j==3) or (n==RESIN and j==2):
		var side:=int(n==RESIN)
		s.witness.progress.erase(KEY)
		s.witness.history[KEY]=[REGION,"city",side]
		s.signal_event("gather",REGION,item.key)
		w.g.trail.speech.say(w.g.trail,AFTER[side],"Аналитик")
		if s.ready():s.open()
		w.g.save_game()
		return
	if n!=stage(s):
		s.witness.progress[KEY]=n
		w.g.save_game()
	w.g.note(hint(s),5.)

class Art extends "res://craft24/geometry.gd":
	func model(j:int,n:int)->Mesh:
		rng.seed=154+j
		var chalk:=Color("f6deb7")
		var pitch:=Color("37201e")
		if j<2:
			# The eastern approach places the hero over the centre of the
			# scratches. Keep the same use point and expose the western end.
			var offset:Vector3=-X*.63+Z*.18 if j==1 else Vector3.ZERO
			stone(offset+U*.035,Vector3(.87,.09,.64),Color("b37a49"),STONE,12)
			for side in S:
				var p:Vector3=offset+U*.14+(X*.34+Z*.12)*side
				if j==0:
					for dx in S:stone(p+X*dx*.096,Vector3(.085,.04,.18),pitch,STONE,7)
				else:
					for k in [-1,0,1]:
						var a:Vector3=p+X*.135*k
						var tip:=a+Z*.28+X*.14
						rod(a-Z*.26,tip,.054,pitch,STONE,5,.014)
						rod(a-Z*.26-X*.057,tip-X*.035,.024,chalk,STONE,4,.009)
				if n>=16 or n&(1<<j):
					# Chalk goes around the clue, leaving the grooves exposed.
					for k in 12:
						var rim:Vector3=p+X.rotated(U,k*TAU/12.)*.34
						var next:Vector3=p+X.rotated(U,(k+1)*TAU/12.)*.34
						rod(rim,next,.019,chalk,STONE,4)
		else:
			rod(Vector3.ZERO,U*1.25,.073,OAK,2,7)
			if j==3:band(0.,0.,.28,.37,.38,pitch,2,11)
			if n==16 and j==2:
				# Only the torn fastening remains here. The decoy is at the vat.
				rod(U*1.18-X*.25,U*1.18+X*.16,.043,BEAM,2,6)
				for sign_x in S:
					var pin:Vector3=U*1.2+X*.12*sign_x
					rod(pin,pin+X*.29*sign_x-U*.28+Z*.11,.079,chalk,10,5,.022)
				band(0.,0.,1.07,.104,.15,BRASS,6,8)
			elif (j==2 and n!=CLOAK) or n==16:
				rod(U*1.18,U*1.18+X*.81,.046,BEAM,2,6)
				for i in 7:
					var a:=U*1.15+X*(.12*i)
					rod(a,a-U*(.71+.13*sin(2.*i))+Z*.18,.086,chalk,10,5,.059)
			if n==17 or (j==3 and n!=RESIN):
				for k in 3:band(.33,0.,.08+.12*k,.25,.11,Color("c46524"),6,11)
				if n==17:stone(X*.33+U*.43,Vector3(.13,.045,.19),pitch,STONE,9)
		return finish()
