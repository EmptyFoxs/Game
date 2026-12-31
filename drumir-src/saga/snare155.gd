extends RefCounted

const ID:=155
const REGION:=3
const KEY:=620
const SITES:=["snare155_horn","snare155_winch","snare155_gate"]
const OFFSETS:=[Vector2(-7,-18),Vector2(5,-18),Vector2(0,-10)]
const AFTER:=["Саблезуб ушёл к воде. На прутьях осталась шерсть.","Ловчие в собственной сети. Зверь ушёл за стену."]
const QUIET:=1
const RAISED:=2
const ALARM:=4
const NET:=8

static func valid(n:int)->bool:return n in [0,QUIET,RAISED,QUIET|RAISED,ALARM,ALARM|RAISED,ALARM|NET]
static func stage(s)->int:return s.witness.progress.get(KEY,0)
static func applies(s)->bool:return s.current()==ID and not s.tracing and not s.oath and not s.scout
static func live(s)->bool:return applies(s) and s.active and not s.receipt and not s.ready()

static func target(w)->Vector2:
	var n:=stage(w.g.saga)
	var j:=0
	if n in [QUIET,ALARM,ALARM|RAISED]:j=1
	elif n==(QUIET|RAISED) or n==(ALARM|NET):j=2
	return w.center(REGION)+OFFSETS[j]+(Vector2(0,-1.5) if n&ALARM and j==1 else Vector2.ZERO)

static func hint(s)->String:
	var n:=stage(s)
	if n&NET:return "Сеть упала на ловчих. Открой клетку к югу."
	if n&ALARM:return "Обойди ворот с севера. Сбрось сеть на ловчих."
	if n==(QUIET|RAISED):return "Крадись к клетке на юг. Сними кольцо без шума."
	if n==QUIET:return "Рог заткнут. Подними решётку воротом справа."
	if n==RAISED:return "У рога слева крадись для тишины или труби."
	return "На севере рог и ворот. Крадись у рога или труби."

static func install(w,k:Vector2i,c:Vector2):
	for j in SITES.size():
		w.spawn_site(k,{"key":SITES[j],"kind":"snare155","title":"Последний зверолов","pos":c+OFFSETS[j],"job":j})

static func visible(s,_item:Dictionary)->bool:return live(s) or s.witness.history.has(KEY)

static func create(w,_item:Dictionary,holder:Node3D):
	var mark:=MeshInstance3D.new()
	mark.name="Trap"
	mark.material_override=w.scenery._style(false)
	mark.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	holder.add_child(mark)

static func refresh(s,item:Dictionary):
	var n:int=16+s.witness.history[KEY][2] if s.witness.history.has(KEY) else stage(s)
	if item.get("snare_state",-1)==n:return
	item.snare_state=n
	var j:int=item.job
	item.title=["Охотничий рог","Поднять решётку","Снять кольцо"][j]
	if n>=16:item.title=["Рог ловчих","Пустой ворот" if n==16 else "Сеть ловчих","След у клетки"][j]
	elif j==1 and n&NET:item.title="Ловчие в сети"
	elif j==1 and n&ALARM:item.title="Сбросить сеть"
	elif j==0 and n&QUIET:item.title="Заткнутый рог"
	item.node.get_node("Trap").mesh=Art.new().model(j,n)

static func use(w,item:Dictionary):
	var s=w.g.saga
	if not live(s):
		if s.witness.history.has(KEY):w.g.note(AFTER[s.witness.history[KEY][2]],5.)
		return
	var n:=stage(s)
	if item.job==0 and not n&NET:
		n=(n&RAISED)|(QUIET if w.g.watch.sneaking else ALARM)
	elif item.job==1:
		if n&ALARM:
			if w.pos().y<item.pos.y-.3:n=ALARM|NET
		else:n|=RAISED
	elif item.job==2:
		if n==(QUIET|RAISED) and not w.g.watch.sneaking:
			w.g.note("Саблезуб рычит. Нажми «Красться» у клетки.",5.)
			return
		if n==(QUIET|RAISED) or n&NET:
			var side:=int(bool(n&NET))
			s.witness.progress.erase(KEY)
			s.witness.history[KEY]=[REGION,"city",side]
			s.signal_event("kill",REGION,item.key)
			w.g.trail.speech.say(w.g.trail,AFTER[side],"Багира")
			if s.ready():s.open()
			w.g.save_game()
			return
	if n!=stage(s):
		s.witness.progress[KEY]=n
		if item.job==0 and n&ALARM:w.g.sound.play("signal")
		if item.job==1:w.g.sound.play("heavy")
		w.g.ring(item.pos,1.1,Color("ffc57b"),.7)
		w.g.save_game()
	w.g.note(hint(s),5.)

class Art extends "res://craft24/geometry.gd":
	func model(j:int,n:int)->Mesh:
		rng.seed=155+j
		var brass:=Color("d89442")
		var dark:=Color("412b20")
		var bone:=Color("fce0a1")
		if j==0:
			rod(Vector3.ZERO,U*1.25,.095,OAK,2,8)
			rod(U*1.34-X*.57,U*1.16,.065,brass,2,9,.14)
			rod(U*1.16,U*1.41+X*.65,.14,bone,2,12,.38)
			rod(U*1.39+X*.62,U*1.43+X*.68,.32,dark,2,12)
			if n==16 or (n<16 and n&QUIET):stone(U*1.44+X*.71,Vector3(.25,.31,.3),Color("938562"),STONE,9)
		elif j==1:
			for side in S:
				var foot:Vector3=X*.49*side
				rod(foot,foot+U*1.27,.105,OAK,2,7)
			rod(U-X*.84,U+X*.84,.135,dark,2,9)
			for k in range(-4,5):
				var a:Vector3=U+X*.083*k
				rod(a,a+X*.07,.26,bone,2,10)
			var end:=U+X*.81
			rod(end,end+Z*(.49 if n&RAISED else -.49),.068,brass,2,7)
			rod(-Z*.55,-Z*1.35,.065,brass,2,6)
			for side in S:rod(-Z*1.35,X*.31*side-Z,.056,brass,2,6)
		else:
			for side in S:
				for z in S:
					var corner:Vector3=X*.97*side+Z*.61*z
					rod(corner,corner+U*1.82,.075,OAK,2,7)
					rod(corner+U*1.76,Vector3(0,1.76,.61*z),.06,OAK,2,6)
					rod(corner+U*1.76,Vector3(.97*side,1.76,0),.06,OAK,2,6)
				for k in range(-2,3):
					var a:Vector3=X*.37*k+Z*.61*side
					if side>0 and (n>=16 or n&RAISED):a.y=1.37
					rod(a,Vector3(a.x,1.75,a.z),.032,dark,2,5)
			if n<16:
				stone(U*.52-X*.16,Vector3(.65,.44,.38),brass,STONE,11)
				stone(U*.91+X*.4,Vector3(.36,.36,.34),brass,STONE,10)
				for side in S:
					var p:Vector3=U*.92+X*(.4+.14*side)
					rod(p+U*.25,p+U*.49,.108,dark,2,6,.015)
					rod(p+Z*.3,p+Z*.32-U*.31,.059,bone,2,6,.008)
					stone(p+Z*.3+U*.078,Vector3.ONE*.05,dark,STONE,6)
					for k in 3:
						var a:Vector3=U*.95-X*.29*k
						rod(a,a+Z*.39*side-U*.41,.057,dark,2,6,.018)
			elif n==16:
				for k in 5:stone(Vector3(.19*(k%2),.042,.35*k),Vector3(.1,.045,.14),bone,STONE,6)
		if j==1 and (n==17 or n&NET):
			# The net falls south of the winch, clear of the cage and the handle.
			for side in S:
				var boot:Vector3=X*.56*side+Z*1.18
				stone(boot+U*.39,Vector3(.35,.4,.32),Color("7e3430"),STONE,9)
				stone(boot+U*.81,Vector3(.23,.26,.23),Color("bb8050"),STONE,9)
				stone(boot+U*.94,Vector3(.26,.18,.25),dark,STONE,9)
				for hand in S:
					var arm:Vector3=boot+X*.26*hand+U*.52
					rod(arm,arm+Z*.31-U*.25,.09,dark,2,6)
					rod(boot+X*.17*hand+U*.17,boot+X*.21*hand+Z*.58,.105,dark,2,6)
			for k in range(-5,6):
				var a:Vector3=X*.23*k+Z*1.18
				var b:Vector3=Z*(1.18+.155*k)
				for side in S:
					rod(a+Z*.82*side,a+U*1.21,.024,bone,2,5)
					rod(b+X*1.24*side,b+U*(1.2-.12*absf(k)),.024,bone,2,5)
		return finish()
