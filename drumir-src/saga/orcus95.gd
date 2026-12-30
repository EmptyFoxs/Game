extends RefCounted

const ID:=95
const REGION:=17
const LATCH:=191
const OUTPOSTS:=[Vector2(27.,18.),Vector2(-26.,12.)]
const SIDES:=["Подход к носилкам Оркуса","Разведчики под мостом"]
const WORDS:=["Оркус перетянул ремень, чтобы двоим раненым хватило опоры у спуска.","Оркус отметил скрытый ход и перекрыл дальний подход к балке."]

static func live(s)->bool:
	return s.current()==ID and s.active and not s.receipt and not s.tracing and not s.oath and not s.scout and not s.ready()

static func district(s)->int:
	return s.witness.history.get(s.witness.Charter94.KEY,[16,"castle",0])[2]

static func anchor(w,index:int)->Vector2:
	var town:Vector2=w.center(REGION)
	for offset:Vector2 in [OUTPOSTS[index],Vector2(OUTPOSTS[index].x,22.),Vector2(OUTPOSTS[index].x*.85,29.),Vector2(OUTPOSTS[index].x,-18.)]:
		var at:=town+offset
		if w.region(at)==REGION and w.data.land(at) and at.distance_to(w.packs.lair(REGION))>16.:return at
	return town+Vector2(OUTPOSTS[index].x,0.)

static func deploy(s):
	if not live(s):return
	var w=s.g.wild
	var at:=anchor(w,district(s))
	if w.pos().distance_squared_to(at)>30.*30.:return
	var party:=["guard","scout","shaman"] if district(s)==0 else ["stalker","archer","guard"]
	var rest:int=s.needed()-s.count
	w.packs.ambush(at,party.slice(0,rest))

static func credit(s,group:String):
	if not live(s) or not s.g.wild.active:return
	var w=s.g.wild
	if group==w.packs._quest_key(anchor(w,district(s))):s.signal_event("kill",REGION,"")

static func hook(f,s,a:Array,cmd:String):
	f.notice=""
	match cmd:
		"trace":
			a[1]=1
		"strap","latch":
			if a[1]>0:
				a[1]=2+int(cmd=="latch")
				f.notice="Натяжение держится." if a[1]==2+district(s) else "Створка дрожит. Уточни, какой знак остался на ремне."
			else:f.notice="Осмотри узлы перед выбором."
		"release":
			if a[1]==2+district(s):
				f.finish(s,s.g.locals,a)
				return
			f.notice="Слишком рано. Нужно разгрузить одну из двух точек."
		_:return
	f.work[LATCH]=a
	s.g.save_game()
	s.g.hud.queue_redraw()

static func hook_draw(f,h,s,p:Vector2,a:Array):
	var m:=p+Vector2(329,0)
	var r=s.reader
	r._fit(h,"Пятое место",m.x,m.y+42,585,h.GOLD,h.TITLE,31)
	r._paragraph(h,"На ремне пять узлов. Один разрезан. Посмотри, куда тянутся нити, прежде чем снимать копьё с балки.",p+Vector2(42,74),574,91)
	r._fit(h,(["Разрезан узел на широком ремне","Разрезан узел у малого крюка"][district(s)] if a[1]>0 else "Оборванный узел ещё не осмотрен"),m.x,m.y+212,580,h.IVORY,h.BODY,20)
	f.btn(h,m,0,3,"trace","Проверить узлы")
	f.btn(h,m,1,3,"strap","Поддержать ремень")
	f.btn(h,m,2,3,"latch","Выправить крюк")
	f.btn(h,m,0,1,"release","Снять копьё",362)
	r._fit(h,f.notice,m.x,m.y+426,586,h.GOLD,h.BODY,20)

class Art extends "res://craft24/geometry.gd":
	func build(at:int)->Mesh:
		rng.seed=957
		ashlar(Vector3(0.,.381,.035),Vector3(1.37,.76,.42),.051,STONE_GREY,STONE)
		rod(Vector3(-.63,.702,-.14),Vector3(.56,.956,.142),.067,BEAM,WOOD,11)
		rod(Vector3(-.52,.375,.29),Vector3(.37,1.12,.22),.04,OAK,WOOD,9)
		for i in 5:
			var x:=-.45+.21*i
			var c:=Color("ac8459") if i!=3 else Color("886259")
			rod(Vector3(x,.86+.03*i,.21),Vector3(x-.015,.692+.025*i,.301),.029,c,CLOTH,7)
			if i==3:jewel(x,.724+.025*i,.31,.055,IVORY,CLOTH)
		if at>=0:
			ashlar(Vector3(.31,.73,.327),Vector3(.26,.38,.10),.023,BRASS,METAL)
			if at==1:rod(Vector3(.36,.932,.303),Vector3(.50,1.127,.257),.034,IRON,METAL,7)
		return finish()
