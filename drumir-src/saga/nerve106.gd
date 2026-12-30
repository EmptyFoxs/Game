extends RefCounted

const ID:=106
const REGION:=30
const MASK:=213
const OUTPOSTS:=[Vector2(22.,25.),Vector2(-23.,27.)]
const TITLES:=["Тропа связного у восточного откоса","Заслон у западного склона"]
const END:=[
	"Лаит отвёл стражу от тропы. Связной дошёл до бойцов «Кимхэ» с именем освобождённого.",
	"Лаит дал разведчикам время выйти из-под удара. Они принесли Андрею координаты западного склона."
]
const SEAT:=[
	"На маске разболтался нижний ремешок. Завяжи его у подбородка, чтобы раненый мог говорить.",
	"У края маски застыл воск. Отогни наружную складку, чтобы связной различал голоса впереди."
]
const TRACE:=[
	"Войлок у носилок приглушил чужую боль. Раненый сам заговорил с Андреем.",
	"Связной обошёл чудовище в войлочной маске. В штабе успели прочесть координаты."
]

static func live(s)->bool:
	return s.current()==ID and s.active and not s.tracing and not s.receipt and not s.ready()

static func hand(s)->int:return clampi(s.answers[105],0,1) if s.answers.size()>105 else 0

static func trace_hand(s)->int:return s.traces.get(105,hand(s))

static func anchor(w,idx:int)->Vector2:
	var center:Vector2=w.center(REGION)
	var base:Vector2=OUTPOSTS[idx]
	for offset:Vector2 in [base,base+Vector2(0.,6.),Vector2(base.x*.84,22.),Vector2(base.x,-19.)]:
		var at:=center+offset
		if w.region(at)==REGION and w.data.land(at) and at.distance_to(w.packs.lair(REGION))>14.:return at
	return center+Vector2(base.x,0.)

static func deploy(s):
	var w=s.g.wild
	var at:=anchor(w,hand(s))
	if w.pos().distance_squared_to(at)>900.:return
	var party:=["scout","guard"] if hand(s)==0 else ["shaman","stalker"]
	w.packs.ambush(at,party.slice(0,s.needed()-s.count))

static func credit(s,group:String):
	if not live(s) or not s.g.wild.active:return
	var w=s.g.wild
	if group==w.packs._quest_key(anchor(w,hand(s))):s.signal_event("kill",REGION,TITLES[hand(s)])

static func adjust(f,s,a:Array,cmd:String):
	f.notice=""
	match cmd:
		"inspect":a[1]=1
		"strap","pleat":
			if a[1]>0:a[1]=2+int(cmd=="pleat")
			else:f.notice="Сначала осмотри шов и ремешок."
		"seat":
			if a[1]==2+trace_hand(s):
				f.finish(s,s.g.locals,a)
				s.g.trail.speech.say(s.g.trail,SEAT[trace_hand(s)],"Лаит")
				return
			f.notice="Маска давит на щёку. Проверь ещё раз."
		_:return
	f.work[MASK]=a
	s.g.save_game()
	s.g.hud.queue_redraw()

static func draw(f,h,s,o:Vector2,a:Array):
	var m:=o+Vector2(329,0)
	var r=s.reader
	r._fit(h,"Войлочная маска",m.x,m.y+40,576,h.GOLD,h.TITLE,30)
	r._paragraph(h,"На подкладке два шва. По тому, что отделили в храме, понятно, кому понадобится маска у выхода.",o+Vector2(43,78),575,94)
	r._paragraph(h,SEAT[trace_hand(s)] if a[1]>0 else "Швы ещё не проверены.",o+Vector2(43,178),575,78)
	f.btn(h,m,0,3,"inspect","Проверить швы")
	f.btn(h,m,1,3,"strap","Подтянуть ремешок")
	f.btn(h,m,2,3,"pleat","Отогнуть складку")
	f.btn(h,m,0,1,"seat","Примерить маску",364)
	r._fit(h,f.notice,m.x,m.y+428,582,h.GOLD,h.BODY,18)

class Art extends "res://craft24/geometry.gd":
	func mask_frame(side:int,done:bool)->Mesh:
		rng.seed=1063
		for x:float in [-.51,.51]:box(x,.39,-.02,.16,.78,.63,BEAM,WOOD)
		ashlar(Vector3(0.,.79,.04),Vector3(1.32,.18,.68),.043,Color("69635a"),STONE)
		var rim:=Vector3(0.,.901,.075)
		stone(rim,Vector3(.57,.19,.41),Color("8e7765"),CLOTH,12,.015)
		for x:float in [-.21,.21]:
			rod(Vector3(x,.98,.24),Vector3(x*.56,1.14,.36),.025,Color("bab0a0") if done else BEAM,CLOTH,9)
		if done:
			if side==0:rod(Vector3(-.41,.915,.14),Vector3(-.14,1.06,.21),.028,Color("649d8a"),CLOTH,8)
			else:band(.04,.23,1.04,.126,.051,Color("aaa088"),CLOTH,12)
		return finish()
