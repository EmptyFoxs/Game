extends RefCounted

# 047. Inside the Bastion only the closed Stone can change rooms. The
# shadow walks the chapel aisle under its own power. No cutscene clock,
# escort teleport, or reward for entering the building.
const Menu=preload("res://saga/watch16.gd")
const VOW="promise34_vow"
const DOOR="promise34_stone"
const ALTAR="promise34_altar"
const ASIDE="promise34_aside"
const DOG="Hound47"
const NAME="Priest47"
const AT=Vector2(-.81,3.97)
const END=Vector2(-.81,-1.18)
const SIDE=Vector2(1.49,2.63)
const TITLES=["Ошейник на ступени","Зарубка Гончей"]
const LORE=[
	"У порога Гончая выпустила ошейник из зубов. Лаит подставил ладонь. «Если снова позовёшь, я услышу». За ней сомкнулся багровый проход.",
	"Гончая сама шагнула в Инферно и оставила когтем глубокую зарубку. «Для следующего просителя», — прочёл Лаит, хотя букв не было."]
const TRACE=["Лаз для маленькой тени","Засечка на Инферно"]
const WORDS=[
	"У решётки я пообещал вынести её. Я нёс Камень и всё время думал, что она просится ко мне. А если она просто хочет домой?",
	"Она боится приказов. Дай ей идти за тобой. Если обернёшься, она ляжет и будет ждать.",
	"Снимем ошейник. Оставь ей всю дорожку до алтаря. Я подожду с тобой у правой скамьи."]
enum {PETITION, CARRIED, LOOSE, HOME}
var phase:=PETITION
var mode:=-1
var distance:=0.
var pace:=0.
var reason:=-1

func reset():
	phase=PETITION
	mode=-1
	distance=0.
	pace=0.
	reason=-1

func write(cfg):
	cfg.set_value("saga","promise47",[phase,mode,roundi(distance*1000.)])

func read_save(s,cfg):
	if s.current()!=47 or s.receipt or not s.field.step:return
	var a=cfg.get_value("saga","promise47",[])
	if not a is Array or a.size()!=3 or not a.all(func(x):return x is int):return
	if a[0] not in [CARRIED,LOOSE,HOME] or a[1] not in [0,1]:return
	var length:=roundi(AT.distance_to(END)*1000.)
	if a[2]<0 or a[2]>length or (a[0]==HOME and a[2]!=length) or (a[0]==CARRIED and a[2]!=0):return
	phase=a[0]
	mode=a[1]
	distance=.001*a[2]

func echo48(s)->String:
	var words:="С ошейника к порогу гнезда тянется дорожка крошек." if s.field.choice[47]==0 else "Бэрримор нащупал у порога зарубку когтя."
	match s.traces.get(47,-1):
		0:words+=" Рядом крошечный след."
		1:words+=" Отсюда тянет серой."
	return words

func _active(s)->bool:return s.current()==47 and s.field.playing(s)
func begin(s):
	s.plaza.decorate(s.g.locals)
	install(s.g.locals)
	s.g.note(hint(s),4.)

func route(l)->String:
	if l.g.in_city:return "gate"
	if l.w.active:return "door"
	if l.kind=="siege":return "battle"
	if l.annex:return "backdoor"
	if l.region!=27 or l.vault:return "exit"
	if l.kind=="city":return "landmark" if phase==PETITION else "temple"
	if l.kind!="temple" or phase==PETITION:return "exit"
	if phase==CARRIED:return DOOR
	if phase==LOOSE and mode==1:return ASIDE
	return ALTAR

func hint(s)->String:
	match phase:
		PETITION:return "Бастион · Лаит у реликвии"
		CARRIED:return "Храм · положи Камень у двери"
		HOME:return "Храм · отпусти Гончую у алтаря"
	if mode==0:return "Иди к алтарю спиной к Гончей"
	return "К правой скамье · оставь проход"

func _clear(l,key:String):
	if l.target==key:l.stop()
	l.g.saga.field.cup._clear(l,key)

func _place(l,key:String,title:String,at:Vector2,model:Mesh):
	l.g.saga.field.cup._prop(l,key,title,at,Vector2.ZERO,model)

func _pos()->Vector2:return AT+Vector2.UP*distance

func install(l):
	if not l.active or l.region!=27 or l.kind not in ["temple","city"]:return
	var s=l.g.saga
	var live:=_active(s)
	var prev:int=s.field.choice.get(47,-1)
	var city:bool=l.kind=="city"
	var meeting:bool=live and city==(phase==PETITION)
	var stage:=Vector3i(phase if live else -1,mode if live else prev,s.decision if live else s.traces.get(47,-1))
	if l.root.get_meta("vow47",Vector3i(-2,-2,-2))==stage:return
	l.root.set_meta("vow47",stage)
	for key in [VOW,DOOR,ALTAR,ASIDE,DOG,NAME]:
		if l.sites.has(key) or l.root.has_node(key):_clear(l,key)
	if meeting:
		var priest:Vector2=Vector2(-1.09,1.93) if city else Vector2(-1.45,2.84)
		if not l.valid(priest,.41):priest=s.witness.spot(l)
		var who=l.g.castbook.spawn(l.root,"Лаит",priest)
		who.name=NAME
		who.rotation.y=.64 if city else 1.77
	if city:
		if meeting:_place(l,VOW,"Просьба Гончей",Vector2(-.17,2.42),Art.new().petition(s.field.choice.get(46,-1)))
		return
	if prev>=0:
		_place(l,ALTAR,TITLES[prev],END,Art.new().threshold(prev,s.traces.get(47,-1)))
		return
	if not live or phase==PETITION:return
	if phase==CARRIED:
		_place(l,DOOR,"Камень Душ",AT,Art.new().gem(mode))
		return
	_place(l,ALTAR,"Багровый порог",END,Art.new().threshold(-1,s.decision))
	if mode==1 and phase==LOOSE:_place(l,ASIDE,"Уступить дорогу",SIDE,Art.new().seat())
	var node:=MeshInstance3D.new()
	node.name=DOG
	node.mesh=Art.new().spirit(mode)
	node.material_override=l.streets._material._material
	node.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	node.rotation.y=PI
	node.position=l.g.floor_pos(_pos())
	for pair in 2:
		var legs:=MeshInstance3D.new()
		legs.name="Legs"+str(pair)
		legs.material_override=node.material_override
		legs.mesh=Art.new().legs(pair)
		legs.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		legs.position.y=.509
		node.add_child(legs)
	l.root.add_child(node)
	pace=0.
	reason=-1

func _near(l)->bool:
	if not l.active or l.region!=27 or not _active(l.g.saga):return false
	if phase==PETITION:return l.kind=="city" and (l.near("landmark") or l.near(VOW))
	if l.kind!="temple":return false
	return l.near(DOOR) if phase==CARRIED else l.near(ALTAR)

func use(l,key:String)->bool:
	var s=l.g.saga
	if key==ALTAR and s.field.choice.has(47):
		s.g.note(LORE[s.field.choice[47]],5.)
		return true
	if not _active(s) or key not in ["landmark",VOW,DOOR,ALTAR,ASIDE]:return false
	if key=="landmark" and phase!=PETITION:return false
	if phase==LOOSE or not _near(l):
		s.g.note("Подожди у правой скамьи" if key==ASIDE else hint(s),3.)
		return true
	s.field.note=""
	s.open()
	s.g.trail.speech.say(s.g.trail,WORDS[0 if phase==PETITION else mode+1] if phase!=HOME else "Отпусти её. Я останусь здесь.","Лаит")
	return true

func _walk(s,to:int):
	phase=to
	install(s.g.locals)
	s.g.save_game()
	s.g.panel("")
	s.g.note(hint(s),4.)

func act(s,key:String):
	if key=="map":
		s.field.briar.preview(s)
		return
	if key=="battle" and phase==PETITION:
		s.field.reset()
		s._locate()
		s.g.save_game()
		s.g.panel("")
		return
	var l=s.g.locals
	if not _near(l):return
	if phase==PETITION and key in ["lead","release"]:
		mode=int(key=="release")
		_walk(s,CARRIED)
	elif phase==CARRIED and key=="open":
		_walk(s,LOOSE)
	elif phase==HOME and key=="home":
		s.field.choice[47]=mode
		s.plaza.stages.erase(47)
		s.field.reset()
		s._resolve()
		install(l)
		l.g.ring(END,.96,Color("eb8063"),.41)
		l.g.sound.play("rune")

func _why(g,p:Vector2)->int:
	if mode==1:
		# Give the hound space at either end. A diagonal walk through the
		# centre is not a free pass to the altar.
		return 1 if p.distance_to(SIDE)>1.37 or p.x<.59 else 0
	var offset:=_pos()-p
	if absf(p.x)>(2. if g.saga.decision==1 else 1.82) or (offset.y<.18 and p.y>=.25):return 2
	if (g.face.y>.14 if p.y<.25 else g.face.dot(offset.normalized())>.14):return 3
	return 0

# Distance, not wall time, drives the trot. A planted diagonal travels
# backwards exactly as far as the body moves. The other clears the carpet.
func paws(node:MeshInstance3D,moving:bool,dt:float):
	var beat:=fposmod(distance/.82,1.)
	var rise:=.024*absf(sin(TAU*beat)) if moving else 0.
	for pair in 2:
		var leg:MeshInstance3D=node.get_child(pair)
		var t:=fposmod(beat+.5*pair,1.)*2.
		var stride:=.205-.41*t if t<=1. else lerpf(-.205,.205,smoothstep(1.,2.,t))
		var lift:=.105*sin(PI*(t-1.)) if t>1. else 0.
		var target:=Vector3(0,.509+lift-rise,0) if moving else Vector3(0,.509,0)
		var slope:=-stride/.421
		# Avoid tilting around the common centre between the limbs. Shear
		# around the shoulder instead, so both toes keep the same height.
		leg.position=target if moving else leg.position.lerp(target,minf(1.,dt*16.))
		leg.basis=Basis(Vector3.RIGHT,Vector3(0,1.,slope if moving else lerpf(leg.basis.y.z,0.,minf(1.,dt*16.))),Vector3.BACK)

func tick(l,p:Vector2,dt:float):
	if phase!=LOOSE or not _active(l.g.saga) or not l.root.has_node(DOG):return
	var g=l.g
	var node:MeshInstance3D=l.root.get_node(DOG)
	var block:=_why(g,p)
	if reason!=block:
		reason=block
		if block!=0:g.note(["","Отойди вправо, к вышитой лапе","Иди чуть впереди, вдоль ковра","Она замерла. Повернись к алтарю."][block],3.)
		elif distance<.12:g.note("Гончая подняла уши",2.)
	var last:=distance
	if block==0:
		var span:=AT.distance_to(END)
		# Let her reach the lip once the guide is at its side. Carrying
		# the collar never requires walking through the masonry behind it.
		var limit:=span if mode==1 or p.y<.25 else minf(span-.6,AT.y-p.y-.67)
		var ease:bool=g.saga.field.choice.get(46)==mode or g.saga.decision==0
		distance=minf(span,maxf(last,minf(limit,last+dt*(2.64 if ease else 2.19))))
		if distance>=span-.0001:
			distance=span
			phase=HOME
			g.save_game()
			install(l)
			g.note(hint(g.saga),4.)
			return
	var moving:=distance>last
	pace=TAU*distance/.82
	node.position=g.floor_pos(_pos(),.024*absf(sin(pace)) if moving else .0)
	paws(node,moving,dt)
	if int(last)!=int(distance):g.save_game()

func draw(h,s,p:Vector2):
	var m:=p+Vector2(329,0)
	var line:=""
	var present:=_near(s.g.locals)
	var advice:=""
	var heading:=hint(s)
	match phase:
		PETITION:
			line="На площади Серого Бастиона найди Лаита у тюремной реликвии. С ним Камень Душ. Сквозь обёртку слышен скрежет."
			if present:
				line="Лаит гладит свёрток. «"+WORDS[0]+"»"
				Menu.button(h,m,"lead","Взять ошейник",-154,292)
				Menu.button(h,m,"release","Оставить свободу",154,292)
				var mark:int=s.field.choice.get(46,-1)
				if mark>=0:advice=["Лаит первым попросил за неё. Она помнит его запах.","На воске след лапы. Без ошейника она пойдёт смелее."][mark]
			Menu.button(h,m,"battle","Обычный путь",182,224,416,false)
		CARRIED:
			line="Лаит разворачивает свёрток. «"+WORDS[1+mode]+"»"
			if present:Menu.button(h,m,"open","Раскрыть Камень",0,326)
			else:line+=" Войди в храм и прикоснись к Камню слева от двери."
		LOOSE:
			line="Гончая ждёт твоего движения. "+("Пройди по ковру до самого алтаря. Если обернёшься, она встанет. Чтобы продолжить, повернись к алтарю и иди вперёд." if mode==0 else "Дай ей самой перейти порог. Встань на вышитую лапу у скамьи справа от входа. Если вернуться на ковёр, она замрёт.")
			advice="Пройдено %.1f из %.1f м"%[distance,AT.distance_to(END)]
		HOME:
			line="Гончая положила ошейник у края ступени. Лаит отпустил ремешок. «Он всё это время был у меня в руке. Я мог отпустить её раньше»." if mode==0 else "Лаит отходит ещё на шаг. «Не зови её. Посмотри, она сама показала, куда идти дальше». Гончая проводит когтем по камню."
			if present:Menu.button(h,m,"home","Отпустить домой",0,320)
			else:line+=" Подойди к багровому порогу."
	s.reader._fit(h,heading,m.x,p.y+38,601,h.HIGHLIGHT,h.TITLE,28)
	s.reader._paragraph(h,line,p+Vector2(34,66),590,174)
	s.reader._fit(h,advice,m.x,p.y+352,607,h.GOLD,h.BODY,18)
	Menu.button(h,m,"resume","К герою",-184,218,416,false)
	if s.g.wild.active and not s.g.wild.danger():Menu.button(h,m,"map","К цели",0,138,416)

# Side lead. Each loose strip reveals only its local draught. Combine
# the two directions to identify the hidden channel before opening it.
func _crack(s)->int:
	var prev:int=s.field.choice.get(46,-1)
	return 1 if prev<0 else 2*prev

func inspect_act(w,s,cmd:String):
	var bits:int=w.progress.get(189,0)&3
	w.notice=""
	if cmd=="silk":bits|=1
	elif cmd=="flour":bits|=2
	elif cmd in ["0","1","2"]:
		if bits!=3:w.notice="По одной примете не понять. Проверь обе."
		elif int(cmd)!=_crack(s):w.notice="Кирпич глухой. Где встречаются оба следа?"
		else:
			w.Night.close(w,s,0)
			return
	else:return
	w.progress[189]=bits
	s.g.save_game()
	s.g.hud.queue_redraw()

func inspect_draw(w,h,s,p:Vector2):
	var m:=p+Vector2(329,0)
	var bits:int=w.progress.get(189,0)&3
	var gap:=_crack(s)
	s.reader._fit(h,"Подвал · След серы",m.x,p.y+38,610,h.HIGHLIGHT,h.TITLE,28)
	s.reader._paragraph(h,"За кирпичом скулит тень. Сквозняк тянет шёлк в две щели. Мука сыплется ещё в две. Надломи кирпич, где совпадут следы.",p+Vector2(32,66),598,98)
	for i in 3:
		var at:=m+Vector2(185*(i-1),192)
		h.draw_rect(Rect2(at-Vector2(76,24),Vector2(152,49)),Color("53443f"))
		if bits&1 and i!=(gap+1)%3:
			h.draw_polyline(PackedVector2Array([at-Vector2(58,11),at-Vector2(11,8),at+Vector2(7,7),at+Vector2(57,0)]),Color("84ecd1"),5.,true)
		if bits&2 and i!=(gap+2)%3:
			for j in 8:h.draw_circle(at+Vector2(-49+13*j,11+3*(j%2)),3.,h.IVORY)
		w.button(h,m,str(i),["Левый","Средний","Правый"][i],185*(i-1),261,169)
	w.button(h,m,"silk","Шёлк",-148,338,280,bits&1!=0)
	w.button(h,m,"flour","Мука",148,338,280,bits&2!=0)
	s.reader._fit(h,w.notice,m.x,p.y+411,615,h.GOLD,h.BODY,19)

class Art extends "res://saga/ironwork34.gd":
	func petition(prev:int)->Mesh:
		rng.seed=4701
		platform()
		box(0,.751,0,.635,.033,.44,IVORY,CLOTH)
		if prev==1:paw(Vector3(0,.789,.071),BRONZE)
		else:rod(Vector3(-.19,.783,.085),Vector3(.204,.783,-.102),.028,BRONZE,METAL)
		return finish()

	func gem(side:int)->Mesh:
		band(0,0,.039,.389,.17,IRON,METAL,12)
		band(0,0,.216,.364,.046,BRASS,METAL,12)
		jewel(0,.509,0,.316,ROSE,GLASS)
		if side==0:band(.0,.0,.375,.294,.071,BRONZE,METAL,12)
		return finish()

	func legs(pair:int)->Mesh:
		# Pair diagonal limbs in one draw. The upper leg pivots inside
		# the chest while the toes travel on a flat stance arc.
		rng.seed=4712+pair
		for foot:float in S:
			var c:=Vector3(foot*(1 if pair else -1)*.134,0.,foot*.224)
			var pad:=c+Vector3(0,-.421,.0)
			var knee:=pad+Vector3(0,.219,-.051*foot)
			stem([pad,knee,c],[.037,.067,.107],FUR,CLOTH,6)
			stone(pad+Z*.047,Vector3(.073,.054,.105),SOOT,CLOTH,7,.012)
			for toe in [-1.,0.,1.]:
				stone(pad+Vector3(toe*.038,-.017,.122-.009*absf(toe)),Vector3(.023,.029,.048),IRON,CLOTH,5,.005)
		return finish()

	func spirit(side:int)->Mesh:
		rng.seed=4704
		# The Bastion knows this hound from chapter 021. Reuse her
		# silhouette with a loose collar in the mouth or a bare neck.
		stone(Vector3(0,.515,-.017),Vector3(.206,.273,.431),FUR,CLOTH,10,.032)
		stone(Vector3(0,.806,.281),Vector3(.217,.221,.231),FUR,CLOTH,10,.027)
		stone(Vector3(0,.721,.457),Vector3(.133,.091,.157),IRON,CLOTH,8,.023)
		stone(Vector3(0,.772,.593),Vector3(.073,.04,.062),DARK,CLOTH,7,.016)
		for side_sign:float in S:
			var ear:=Vector3(.124*side_sign,.925,.243)
			rod(ear,ear+U*.216+X*.058*side_sign-Z*.082,.098,FUR,CLOTH,6,.005)
			jewel(.089*side_sign,.847,.475,.031,FIRE,GLASS)
		stem([Vector3(0,.584,-.271),Vector3(.254,.366,-.511),Vector3(.391,.503,-.579),Vector3(.382,.62,-.68)],[.08,.068,.047,.017],FUR,CLOTH,7)
		if side==0:
			link(Vector3(0,.621,.551),BRASS)
			for s:float in S:rod(Vector3(.092*s,.628,.55),Vector3(.145*s,.281,.52),.037,ROSE,CLOTH)
		return finish()

	func threshold(side:int,trail:int)->Mesh:
		rng.seed=4703
		var hue:=Color("cf443f")
		band(0,0,.043,.43,.104,STONE_GREY,TILE,12)
		band(0,0,.144,.431,.032,BRASS,METAL,12)
		if side<0:
			for i in 12:
				var a:=i*PI/12
				var b:=a+PI/12
				rod(Vector3(cos(a)*.599,.895+sin(a)*.724,-.315),Vector3(cos(b)*.599,.895+sin(b)*.724,-.315),.058,hue,GLASS,6)
			for s:float in S:rod(Vector3(.599*s,.084,-.315),Vector3(.599*s,.901,-.315),.05,BRONZE,METAL,7)
		elif side==0:
			band(0,0,.19,.293,.122,ROSE,CLOTH,14)
			box(.0,.253,.293,.141,.089,.072,BRASS,METAL)
		else:
			for j in range(-1,2):
				rod(Vector3(.102*j-.04,.186,-.219),Vector3(.103*j+.05,.187,.211),.032,SOOT,STONE,5,.009)
		if trail==0:
			for j in 3:paw(Vector3(-.39+.106*j,.056,.701+.28*j),TEAL)
		elif trail==1:
			rod(Vector3(.0,.062,.511),Vector3(-.26,.062,1.32),.033,BRASS,METAL)
		return finish()

	func seat()->Mesh:
		box(.0,.043,0,.831,.028,.726,PINE,CLOTH)
		paw(Vector3(0,.074,.088),IVORY)
		return finish()

	func duct(side:int)->Mesh:
		for i in 3:
			if side==0 and i==1:continue
			box(.323*(i-1),.238,0,.315,.459,.36,STONE_GREY,TILE)
		box(0,.516,0,1.12,.102,.432,BEAM,WOOD)
		if side==0:paw(Vector3(.0,.104,.319),TEAL)
		elif side==1:flag(.337,1.131,.08,.325,.529,ROSE)
		else:
			for i in 3:jewel(.323*(i-1),.216,.193,.057,BRASS,METAL)
		return finish()
