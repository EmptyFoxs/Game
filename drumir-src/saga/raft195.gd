extends RefCounted

const ID:=195
const REGION:=25
const KEY:=780
const TRACE:=781
const SITES:=["raft195_dog","raft195_beast","raft195_sack","raft195_ferry","raft195_hammer","raft195_ring","raft195_pin"]
const SMITH:=[Vector2(-2.74,1.84),Vector2(2.73,.51),Vector2(-2.36,-1.79)]
const NAMES:=["Пёс","Химера","Мешок"]
const AFTER:=[
	"Пёс соскочил с платформы последним. На дальнем краю Зена заперла Химеру в клетке. Провизия цела.",
	"Люлька миновала пробоину. Химера осталась за прутьями, пёс улёгся на мешок у ног Зены."
]
const SIGNS:=[
	"Поперечный штырь сел в паз. Зена сможет вернуть пустую платформу за тебя.",
	"Кузнец посадил втулку на горячую ось. Трос больше не рыщет под ногами."
]
# Bits 0..2 are the dog, chimera and sack on the far side, bit 3 the pilot.
# The freight cradle uses independent ratchet stops after the ferry states.
const NEAR:=[0,1,2,4,6]
const FAR:=[9,11,13,14,15]
const HELP:={0:0,9:3,1:1,11:0,2:2,13:0,4:1,14:3,6:0,15:3,16:3,17:3,18:3}
static func valid(k:int,n:int)->bool:return (k==KEY and (n in NEAR or n in FAR or n in [16,17,18])) or (k==TRACE and n>=0 and n<=4)
static func stage(s,k:int=KEY)->int:return s.witness.progress.get(k,0)
static func result(s,k:int)->int:return s.witness.history.get(k,[REGION,"",-1])[2]
static func applies(s)->bool:return s.current()==ID and not s.oath and not s.scout
static func live(s)->bool:
	return applies(s) and s.active and not s.receipt and not s.ready() and result(s,TRACE if s.tracing else KEY)<0

static func hint(s)->String:
	if s.tracing:
		return ["В кузнице возьми молот или сними запасную втулку справа.",
			"У штыря ударь, когда боёк в верхней точке. Дождись золотого блеска.",
			"Штырь наполовину в пазу. Повтори удар на следующем подъёме.",
			"Надень втулку на горячую ось у штыря.",
			"Вернись к стойке справа и остуди втулку в воде."][stage(s,TRACE)]
	var n:=stage(s)
	match n:
		0:return "Пёс рвёт мешок, Химера хватает пса. Перевози по одному за поводья или запри Химеру в люльке у троса."
		9,14:return "Вернись налегке у троса. Сами пассажиры на этом берегу друг другу не повредят."
		1:return "Переправь Химеру или мешок. Оставшийся груз можно ненадолго оставить одного."
		11,13:return "На краю двое, вместе их не оставишь. Верни пса на ближний берег."
		2:return "Перевези мешок к Химере. Пёс подождёт."
		4:return "Отправь Химеру к мешку. Пёс подождёт."
		6:return "Теперь забери пса последним рейсом."
		16:return "У люльки прижми левую педаль. Стой на золотой пластине до щелчка. У поводка пса можно отменить погрузку."
		17:return "Пройди от левой педали к правой по медной перекладине. Не сойди с неё, пока груз на весу."
		_:return "Все трое на дальнем краю. У троса передай платформу Зене."

static func route(l)->String:
	var s=l.g.saga
	if not live(s) or l.region!=REGION or not l.active:return ""
	if s.tracing:
		if l.kind=="city":return "forge"
		return SITES[[4,6,6,6,5][stage(s,TRACE)]] if l.kind=="forge" else "exit"
	return SITES[HELP[stage(s)]] if l.kind=="city" else "exit"

static func title(i:int,n:int,side:int)->String:
	if i<3:
		if side>=0 or n>=16:return "Снять клеть" if n==16 and i==0 else NAMES[i]
		return NAMES[i]+(" · там" if n&(1<<i) else " · здесь")
	match i:
		3:
			if side>=0:return "Ладья Зены"
			if n in [15,18]:return "Сдать ладью"
			if n==0:return "Запереть клеть"
			return "Люлька" if n>=16 else "Пустой рейс"
		4:return "Молот"
		5:return "Остудить" if n==4 else "Втулка"
		_:return "Посадить втулку" if n==3 else "Штырь"

static func install(l):
	if not l.active or l.region!=REGION or l.kind not in ["city","forge"] or not l.sites.has("exit"):return
	var s=l.g.saga
	var k:=KEY if l.kind=="city" else TRACE
	var side:=result(s,k)
	var n:=stage(s,k)
	for i in ([3,0,1,2] if k==KEY else [4,5,6]):
		var key:String=SITES[i]
		if side<0 and (not applies(s) or not s.active):
			if l.sites.has(key):
				if l.target==key:l.stop()
				l.sites[key].node.queue_free()
				l.sites.erase(key)
			continue
		if not l.sites.has(key):
			var p:Vector2=s.witness.Ribbon190.place(l,4 if i==3 else i) if i<=3 else SMITH[i-4]
			if not p.is_finite():continue
			var node:=MeshInstance3D.new()
			node.name=key
			node.position=Vector3(p.x,0.,p.y)
			if i in [3,6]:
				# These are cues, not roofs. Keep the ropes and hammer visible
				# when the camera looks through them towards the hero.
				var paint:=StandardMaterial3D.new()
				paint.vertex_color_use_as_albedo=true
				paint.roughness=.62
				node.material_override=paint
			else:node.material_override=l.streets._material._material
			node.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			l.root.add_child(node)
			l.sites[key]={"node":node,"pos":p,"key":key,"state":-1}
			if i in [3,6]:
				var movable:=MeshInstance3D.new()
				movable.material_override=node.material_override
				movable.cast_shadow=node.cast_shadow
				node.add_child(movable)
				l.sites[key].moving=movable
		var item:Dictionary=l.sites[key]
		var mark:=n+32*(side+1)
		if item.state==mark:continue
		item.state=mark
		item.age=0.
		item.lit=false
		item.title=title(i,n,side)
		item.node.mesh=Art.new().build(i,n,side)
		if i==3:
			item.moving.mesh=Art.new().platform(n,side)
			item.moving.position.x=1.08 if side>=0 or n==18 or n in FAR else -1.08
		if i==6:
			item.moving.visible=n in [1,2]
			if item.moving.visible:
				item.moving.mesh=Art.new().hammer()
				item.moving.position.y=1.26

static func change(l,n:int):
	var s=l.g.saga
	s.witness.progress[TRACE if s.tracing else KEY]=n
	install(l)
	l.g.note(hint(s),6.)
	l.g.save_game()

static func finish_job(l,side:int):
	var s=l.g.saga
	var k:=TRACE if s.tracing else KEY
	s.witness.progress.erase(k)
	s.witness.history[k]=[REGION,l.kind,side]
	if k==KEY:s.signal_event("city",REGION,"")
	else:s.signal_event("room",REGION,"forge")
	install(l)
	var line:String=AFTER[side] if k==KEY else SIGNS[side]
	l.g.note(line,6.)
	l.g.trail.speech.say(l.g.trail,line,"Зена")
	l.g.save_game()
	if s.ready():s.open()

static func tick(l,dt:float):
	if not l.active or l.region!=REGION or l.g.page!="" or l.g.hp<=0.:return
	var s=l.g.saga
	if not live(s):return
	if s.tracing:
		if l.kind!="forge" or stage(s,TRACE) not in [1,2] or not l.sites.has(SITES[6]):return
		var pin:Dictionary=l.sites[SITES[6]]
		pin.age=pin.age+dt if l.near(pin.key) else 0.
		var height:float=-cos(pin.age*3.3)
		pin.moving.position.y=1.51+.39*height
		pin.lit=height>.38
		pin.title="Удар!" if pin.lit else "Ждать подъём"
		return
	if l.kind!="city" or stage(s) not in [16,17] or not l.sites.has(SITES[3]):return
	var raft:Dictionary=l.sites[SITES[3]]
	var feet:Vector2=l._pos()-raft.pos
	var on_bar:=absf(feet.y-1.03)<(.87 if result(s,TRACE)==1 else .49) and absf(feet.x)<1.62
	if stage(s)==16:
		raft.age=raft.age+dt if on_bar and feet.x<-.74 else 0.
		if raft.age>.55:
			l.g.sound.play("heavy")
			change(l,17)
	elif not on_bar:change(l,16)
	else:
		raft.moving.position.x=clampf(feet.x,-1.08,1.08)
		if feet.x>.9:change(l,18)

static func use(l,key:String):
	var i:=SITES.find(key)
	if i<0 or not l.active or l.region!=REGION or l.kind!=("city" if i<4 else "forge") or not l.near(key) or l.danger() or l.g.hp<=0.:return
	var s=l.g.saga
	var k:=KEY if i<4 else TRACE
	var side:=result(s,k)
	if side>=0:
		l.g.note(AFTER[side] if k==KEY else SIGNS[side],6.)
		return
	if not live(s) or s.tracing!=(k==TRACE):return
	var n:=stage(s,k)
	if k==TRACE:
		if i==4 and n in [0,3]:change(l,1)
		elif i==5 and n==4:finish_job(l,1)
		elif i==5 and n in [0,1]:change(l,3)
		elif i==6 and n==3:change(l,4)
		elif i==6 and n in [1,2] and l.sites[key].lit:
			l.g.sound.play("heavy")
			if n==1:change(l,2)
			else:finish_job(l,0)
		else:l.g.note(hint(s),5.)
		return
	if i==3 and n in [15,18]:
		finish_job(l,int(n==18))
		return
	if i==3 and n==0:
		change(l,16)
		return
	if n>=15:
		if n==16 and i==0:change(l,0)
		else:l.g.note(hint(s),5.)
		return
	# Both banks remain usable. An empty crossing is legal only if the
	# unattended bank can safely wait. Refuse dangerous moves without reset.
	var bit:=0 if i==3 else 1<<i
	if bit and bool(n&bit)!=bool(n&8):
		l.g.note("Этот пассажир на другом берегу.",4.)
		return
	var next:=n^8^bit
	var alone:=next&7 if n&8 else (~next)&7
	if alone&1 and alone&6:
		l.g.note("Химера схватит пса!" if alone&2 else "Пёс разорвёт мешок!",5.)
		return
	if next in [9,14] and result(s,TRACE)==0:next-=8
	l.g.sound.play("reply")
	change(l,next)

class Art extends "res://craft24/geometry.gd":
	func cargo(i:int):
		if i==2:
			stone(U*.34,Vector3(.29,.36,.28),IVORY,CLOTH,9)
			band(0.,0.,.56,.17,.08,ROSE,CLOTH)
			return
		var coat:=OAK if i==0 else SOOT
		stone(U*.36,Vector3(.37,.19,.2),coat,CLOTH,9)
		stone(U*.56+X*.26,Vector3(.21,.19,.19),coat,CLOTH,9)
		box(.43,.49,0.,.18,.13,.18,BRONZE,WOOD)
		rod(-X*.29+U*.38,-X*.48+U*.6,.046,coat,CLOTH,6,.02)
		for d:float in S:
			for e:float in S:rod(Vector3(.21*d,.34,.11*e),Vector3(.26*d,.04,.13*e),.056,coat,CLOTH)
			rod(Vector3(.22,.67,.11*d),Vector3(.12,.86,.16*d),.075,IVORY if i else BEAM,CLOTH,6,.008)
			jewel(.37,.59,.134*d,.036,FIRE if i else SOOT,LIGHT if i else STONE)
			if i:
				rod(Vector3(.06,.48,.11*d),Vector3(-.35,.84,.38*d),.14,ROSE,CLOTH,5,.018)
				rod(Vector3(-.04,.45,.13*d),Vector3(-.48,.7,.37*d),.095,BRONZE,CLOTH,5,.013)

	func hammer()->Mesh:
		box(0.,0.,0.,.48,.23,.23,IRON,METAL)
		rod(U*.07,U*.67,.047,BEAM,WOOD)
		return finish()

	func platform(n:int,side:int)->Mesh:
		box(0.,.27,0.,1.22,.16,1.47,BRONZE,WOOD)
		for d:float in S:
			rod(X*.52*d+U*.36,U*1.62,.034,BRASS,METAL)
			if side==1 or n>=16:
				for j in 5:box(.56*d,.86,.29*j-.58,.038,1.1,.039,IRON,METAL)
				box(.56*d,1.4,0.,.065,.065,1.41,BRASS,METAL)
		for i in 3:
			if side<0 and n<16 and bool(n&(1<<i))!=bool(n&8):continue
			frame=Transform3D(Basis.IDENTITY.scaled(Vector3.ONE*.68),Vector3(.05,.37,.48*(i-1)))
			cargo(i)
		return finish()

	func build(i:int,n:int,side:int)->Mesh:
		rng.seed=1950+i
		if i<3:
			band(0.,0.,0.,.69,.12,BEAM,WOOD)
			rod(X*-.58,X*-.58+U*1.27,.053,BRONZE,METAL)
			var far:=side>=0 or n==18 or (n<16 and n&(1<<i)!=0)
			jewel(-.58,1.32,0.,.148,WATER_BLUE if far else BRASS,LIGHT)
			if side<0 and n<16 and bool(n&(1<<i))!=bool(n&8):
				frame.origin=U*.13
				cargo(i)
			elif side>=0 and i==1:
				for j in 4:box(0.,.54,.26*j-.39,.043,.85,.04,IRON,METAL)
			else:band(0.,0.,.14,.23,.08,BRASS,METAL)
		elif i==3:
			box(0.,.043,0.,3.77,.06,1.58,WATER_BLUE,WATER)
			for j in 9:
				box(.36*(j-4),.08,.54*sin(j*4.),.24,.017,.041,SNOW,GLASS)
			for d:float in S:
				box(1.78*d,.96,0.,.13,1.92,.18,BEAM,WOOD)
				box(1.09*d,.11,1.03,.71,.09,.49,BRASS if (n==16 and d<0) or (n==17 and d>0) else IRON,METAL)
			box(0.,1.63,0.,3.64,.065,.066,BRASS,METAL)
			box(0.,.06,1.03,2.45,.065,.09,BRONZE,METAL)
		else:
			band(0.,0.,0.,.48,.66,BEAM,WOOD)
			band(0.,0.,.66,.54,.11,IRON,METAL)
			if i==4:
				box(-.17,.93,0.,.26,.3,.44,IRON,METAL)
				box(.21,.92,0.,.54,.1,.1,OAK,WOOD)
			elif i==5:
				band(0.,0.,.77,.44,.09,WATER_BLUE,WATER)
				band(0.,0.,.86,.23,.09,BRASS,METAL)
				band(0.,0.,.95,.14,.01,SOOT,STONE)
			else:
				box(0.,.89,0.,1.12,.23,.31,BRONZE,METAL)
				band(0.,0.,.96,.095,.12 if side>=0 else (.21 if n==2 else .32),BRASS,METAL)
				if n==4 or side==1:band(0.,0.,.97,.19,.088,FIRE if n==4 else IRON,METAL)
		return finish()
