extends RefCounted

const ID:=104
const REGION:=30
const OUTPOSTS:=[Vector2(22.,14.),Vector2(-23.,18.)]
const TITLES:=["Восточная тропа носильщиков","Западный виток строя"]
const RESULT:=[
	"Зена вывела носильщиков через восточную ложбину. Спасённых можно встретить у её караула.",
	"Внешний виток прикрыл западную дорогу. Верену пришлось увести резерв за дальний склон."
]

static func live(s)->bool:
	return s.active and s.current()==ID and s.tracing and not s.receipt and not s.ready()

static func side(s)->int:return s.traces.get(103,0)

static func anchor(w,i:int)->Vector2:
	var center:Vector2=w.center(REGION)
	var base:Vector2=OUTPOSTS[i]
	for offset:Vector2 in [base,base+Vector2(0.,6.),Vector2(base.x*.85,27.),Vector2(base.x,-16.)]:
		var at:=center+offset
		if w.region(at)==REGION and w.data.land(at) and at.distance_to(w.packs.lair(REGION))>14.:return at
	return center+Vector2(base.x,0.)

static func deploy(s):
	var w=s.g.wild
	var at:=anchor(w,side(s))
	if w.pos().distance_squared_to(at)>900.:return
	var party:=["guard","archer"] if side(s)==0 else ["stalker","shaman"]
	w.packs.ambush(at,party.slice(0,s.needed()-s.count))

static func credit(s,group:String):
	if not live(s) or not s.g.wild.active:return
	var w=s.g.wild
	if group==w.packs._quest_key(anchor(w,side(s))):s.signal_event("kill",REGION,TITLES[side(s)])
