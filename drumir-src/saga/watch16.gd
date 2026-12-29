extends RefCounted

# 017. The siege keeps its own fort, armies and loss rules. Only its ordinary
# victory event unlocks the cache in the castle. A menu never awards a win.
const COFFER="watch16_coffer"
const TITLES=["Ключи по рукам","Лицо на воске"]
const LORE=[
	"Клоп пропал из виду. Под аркой зазвенело железо. Из-за левой двери высунулась ладонь с рыбьим браслетом. Ключи дошли до узников.",
	"На воске отпечатались зубцы и две тонкие губы. «Я кусала ключ, чтобы не кричать», — скажет Руата. Клоп унёс оттиск к правой двери."
]
var captured:=false
var helped:=false
var vents:=[0,0,0]
var open:=false

func reset():
	captured=false
	helped=false
	vents=[0,0,0]
	open=false

func write(cfg):
	cfg.set_value("saga","watch16",[captured,helped,vents.duplicate(),open])

func read_save(s,cfg):
	if s.current()!=17 or not s.field.step or s.receipt:return
	var a=cfg.get_value("saga","watch16",[])
	if not a is Array or a.size()!=4 or not is_same(a[0],true):return
	captured=true
	helped=is_same(a[1],true)
	if not a[2] is Array or a[2].size()!=3:return
	for v in a[2]:
		if not v is int or v not in range(4):return
	if (a[2][0]+a[2][1]+a[2][2])%4!=0:return
	vents=a[2].duplicate()
	open=is_same(a[3],true) and fits(s)

func victory(s):
	var battle=s.g.siege
	if captured or not battle.active or not battle.won or battle.defending or battle.region!=1:return
	captured=true
	helped=battle.support.used and battle.support.speaker=="Клоп"
	# world._settle writes the result while paying for this very victory.
	# Never replace any live siege site while the old battlefield unloads.

func hint(_s)->String:
	if not captured:return "Клоп · штурм с площади"
	return "Под аркой · связка Клопа" if open else "Замок · сундук под аркой"

func target(s)->Vector2:
	return s.g.wild.center(1)+s.g.locals.DOOR

func route(l)->String:
	if l.g.in_city:return "gate"
	if l.w.active:return "door"
	if l.kind=="siege":return "battle"
	if l.annex:return "backdoor"
	if l.region!=1:return "exit"
	if l.kind=="city":return "castle" if captured else "companion"
	if captured and l.kind=="castle":return COFFER
	return "exit"

func install(l):
	if not l.active or l.kind!="castle" or l.region!=1:return
	var s=l.g.saga
	var done:int=s.field.choice.get(17,-1)
	var has_cache:bool=done>=0 or (captured and s.current()==17 and s.field.step>0)
	var node=l.root.get_node_or_null(COFFER)
	if not has_cache:
		if node:node.free()
		l.sites.erase(COFFER)
		return
	var at:=Vector2(-2.42,.95)
	if not node:
		node=MeshInstance3D.new()
		node.name=COFFER
		l.root.add_child(node)
		node.material_override=l.streets._material._material
		node.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		node.position=Vector3(at.x,0,at.y)
	if done<0 and not l.root.has_node("Cast_Клоп"):l.g.castbook.spawn(l.root,"Клоп",at+Vector2(-.23,-1.03))
	if done>=0 and l.root.has_node("Cast_Клоп"):l.root.get_node("Cast_Клоп").free()
	node.mesh=Art.new().cache(done,open,vents)
	l.sites[COFFER]={"key":COFFER,"title":TITLES[done] if done>=0 else ("Связка Клопа" if open else "Схрон под аркой"),"pos":at}

func _near(l)->bool:
	return captured and l.active and l.kind=="castle" and l.region==1 and l.near(COFFER)

func use(l):
	var s=l.g.saga
	if s.field.choice.has(17):
		l.g.note(LORE[s.field.choice[17]],5.)
		return
	if not s.field.playing(s) or s.current()!=17 or not _near(l):return
	s.field.note=""
	s.open()

func stops(s)->Array:
	# A blanket keeps the left ratchet one tooth off the stop. A loosened
	# gate shifts the right one as well. The sum stays zero on the closed chain.
	var a:=1 if s.field.choice.get(16)==0 else 2
	var b:=1 if helped else 2
	return [a,posmod(b-a,4),4-b]

func fits(s)->bool:
	return vents==stops(s)

func act(s,cmd:String):
	var l=s.g.locals
	if not _near(l):return
	s.field.note=""
	if not open:
		if cmd in ["left","right"]:
			var n:=int(cmd=="right")
			vents[n]=(vents[n]+1)%4
			vents[n+1]=posmod(vents[n+1]-1,4)
		elif cmd=="release":
			if not fits(s):
				s.field.note="Цепь звенит. На каждой щели совмести скобу и метку."
				return
			open=true
			s.g.sound.play("loot")
			s.g.sparks(l.sites[COFFER].pos,Color("ffce71"))
		else:return
		install(l)
		s.g.save_game()
		return
	if cmd not in ["give","wax"]:return
	var decision:=int(cmd=="wax")
	if s.decision not in [-1,decision]:return
	s.g.emit_event("talk",1,"Клоп")
	s.field.choice[17]=decision
	s.trace_count=s.trace_needed()
	s.decision=decision
	s.field.reset()
	s._resolve()
	install(l)

static func button(h,m:Vector2,key:String,label:String,x:int,width:int,y:=286,bright:=true):
	h.button("saga_field_"+key,label,m+Vector2(x,y),width,bright,66)

func _chain(h,s,m:Vector2):
	var goal:=stops(s)
	for n in 3:
		var at:=m+Vector2((n-1)*151,186)
		if n<2:
			var u:=at+Vector2(43,0)
			h.draw_line(u,u+Vector2(65,0),h.GOLD,4.,true)
			for j in 4:h.draw_circle(u+Vector2(9.+15*j,0),6.,h.GOLD,false,2.,true)
		h.draw_circle(at,37.,Color("352d29"))
		for i in 4:
			var offset:=Vector2.UP.rotated(i*PI*.5)
			h.draw_line(at+offset*32.,at+offset*37.,Color("bcae91"),3.,true)
			var mark:=at+offset*42.
			if i==goal[n]:h.gem(mark,8.,h.GOLD)
			if i==vents[n]:
				var c:Color=Color("92e7c4") if i==goal[n] else h.IVORY
				h.draw_line(at,at+offset*26.,c,6.,true)
				h.gem(at+offset*26.,7.,c)
		if goal[n]==vents[n]:h.draw_circle(at,33.,Color("92e7c4"),false,2.,true)
	button(h,m,"left","Левая тяга",-195,182)
	button(h,m,"release","Поднять",0,182)
	button(h,m,"right","Правая тяга",195,182)

func draw(h,s,p:Vector2):
	var m:=p+Vector2(329,0)
	var text:=""
	var height:=160
	if not captured:
		text="Клоп  ·  Встретимся на площади Холма Гнолов. Ударь тараном и зови меня к засову. Когда падёт комендант, удержи круг у знамени. Потом поищем ключи в замке."
		if s.field.choice.get(16)==0:text+=" Семьи спрятали у арки одеяло."
		elif s.field.choice.get(16)==1:text+=" Рыбу в списке я помню."
		button(h,m,"battle","Обычный путь",186,218,416,false)
	elif not _near(s.g.locals):
		text="Клоп  ·  Загляни в замок. От входа налево, под аркой, стоит обитый железом сундук. Я сорвал с него печать вместе с засовом." if helped else "Клоп  ·  Стены ещё дрожат от тарана! Заходи в замок и сверни к арке слева. Сундук цел, а цепь на крышке перекосило."
	elif not open:
		text="Подтяни стрелки к золотым меткам. Каждая тяга крутит два соседних колеса. Левое идёт по часовой, правое против."
		height=76
		_chain(h,s,m)
	else:
		text="Клоп  ·  Тяжёлые. Сунем в щель под дверью Инериона? Или я вдавлю главный ключ в воск. Дроу умеют читать след. Только бы не пришлось снова запирать этих двоих."
		for n in 2:
			if s.decision in [-1,n]:button(h,m,"wax" if n else "give","Снять оттиск" if n else "Раздать ключи",290*n-145,278)
	s.reader._fit(h,hint(s),m.x,p.y+37,609,h.HIGHLIGHT,h.TITLE,29)
	s.reader._paragraph(h,text,p+Vector2(34,62),590,height)
	if s.field.note!="":s.reader._fit(h,s.field.note,m.x,m.y+354,607,h.GOLD,h.BODY,18)
	button(h,m,"resume","К герою",-202,176,416,false)
	if s.g.wild.active and not s.g.wild.danger():button(h,m,"map","К цели",-14,166,416)

class Art extends "res://wild/places/atelier.gd":
	func cache(done:int,opened:bool,turn:Array)->Mesh:
		rng.seed=34170
		var raised:=done>=0 or opened
		for j in 5:box(0,.157+.12*j,0,1.57,.116,.823,vary(OAK),WOOD)
		for x in [-.69,.69]:
			box(x,.38,0,.13,.62,.87,IRON,METAL)
			for y in [.17,.45,.64]:jewel(x,y,.441,.045,BRASS,METAL)
		for j in 13:
			var angle:=PI*(j+.5)/13.
			var from:=frame
			frame=Transform3D(Basis(Vector3.RIGHT,-PI*.43 if raised else 0.),Vector3(0,.69,-.43))*Transform3D(Basis(Vector3.RIGHT,-angle),Vector3(0,.43*sin(angle),.43+.43*cos(angle)))
			box(0,0,0,1.59,.115,.066,BEAM if j%2 else OAK,WOOD)
			for x in [-.69,.69]:box(x,0,0,.13,.119,.091,BRONZE,METAL)
			frame=from
		for j in 3:
			var x:=(j-1)*.36
			rod(Vector3(x,.48,.414),Vector3(x,.48,.47),.135,BRONZE,METAL,12)
			rod(Vector3(x,.48,.48),Vector3(x,.48,.48)+Vector3(0,.102,0).rotated(Vector3.BACK,-turn[j]*PI*.5),.021,BRASS,METAL,6)
		if raised:
			box(0,.713,.0,1.31,.044,.661,ROSE,CLOTH)
			if done!=0:
				for j in 4:
					var x:=(j-1.5)*.25
					band(x,-.181,.748,.083,.046,BRASS,METAL,9)
					rod(Vector3(x,.77,-.164),Vector3(x,.77,.172),.027,BRASS,METAL,7)
					box(x+.034,.771,.154,.107,.053,.064,BRASS,METAL)
			if done==1:jewel(.501,.783,.195,.114,ROSE,CLOTH)
			if done==0:box(.14,.757,.01,.56,.035,.34,IVORY,CLOTH)
		return finish()
