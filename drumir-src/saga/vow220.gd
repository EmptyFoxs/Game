extends RefCounted

const ID:=220
const REGION:=8
const KEY:=882
const SITES:=["vow220_camp","vow220_bundle","vow220_stone"]
const AFTER:=[
	"В узелке от тени хватило еды на троих. На привале стоят три полные миски.",
	"В отражении читается «Яр». Указатель у дерева теперь виден из-за поворота."
]
const PLACES:=[Vector2(-.94,-.35),Vector2(.94,-.35),Vector2(0.,.94)]
const ANGLES:=[Vector2(-.87,.56),Vector2(.87,.56)]

# 1 + the mask of served bowls, or 8 + the number of reflected letters.
# The third bowl completes the promise immediately, so mask 7 is never saved.
static func valid(k:int,n:int)->bool:return k==KEY and n>=0 and n<=10
static func stage(s,k:int=KEY)->int:
	var n:int=s.witness.progress.get(k,0)
	if n and (not valid(k,n) or int(n>=8)!=s.promise(ID)):return 0
	return n
static func result(s,k:int=KEY)->int:return s.witness.history.get(k,[REGION,"",-1])[2]
static func applies(s)->bool:return s.current()==ID and s.oath and not s.tracing and not s.scout and s.promise(ID)>=0
static func live(s)->bool:return applies(s) and s.active and not s.receipt and not s.ready() and result(s)<0

static func hint(s)->String:
	var n:=stage(s)
	if s.promise(ID):
		if not n:return "На площади у камня найди перевёрнутые буквы из списка."
		return [
			"Слева на синей плитке совмести отражение с чертой. Прочти первую букву.",
			"Похоже на «Я». На правой плитке поймай вторую букву в воде.",
			"Две буквы сложились в «Яр». Отнеси указатель к привалу."
		][n-8]
	if not n:return "В храме на скамье тень оставила узелок. Забери его."
	if n==1:return "Раздай припасы на привале. Встань у любой пустой миски."
	return "Осталась одна миска. Положи в неё последнюю порцию." if n in [4,6,7] else "Наполни две пустые миски. У каждой своя подставка."

static func route(l)->String:
	var s=l.g.saga
	if not l.active or not live(s) or l.region!=REGION:return ""
	var n:=stage(s)
	if not n and not s.promise(ID):
		if l.kind=="city":return "temple"
		return SITES[1] if l.kind=="temple" else "exit"
	if l.kind!="city":return "exit"
	return SITES[2 if s.promise(ID) and n!=10 else 0]

static func install(l):
	if not l.active or l.region!=REGION or l.kind not in ["city","temple"] or not l.sites.has("exit"):return
	var s=l.g.saga
	var done:=result(s)>=0
	var side:=result(s) if done else int(s.promise(ID))
	var n:=stage(s)
	for i in ([0,2] if l.kind=="city" else [1]):
		var key:String=SITES[i]
		if (not done and not live(s)) or (i and (done or i!=side+1)):
			if l.sites.has(key):
				if l.target==key:l.stop()
				l.sites[key].node.queue_free()
				l.sites.erase(key)
			continue
		if not l.sites.has(key):
			var p:Vector2=Vector2(-2.95,3.95) if i==1 else s.witness.Ribbon190.place(l,4 if i==0 else 5)
			if not p.is_finite():continue
			var node:=MeshInstance3D.new()
			node.name=key
			node.position=Vector3(p.x,0.,p.y)
			node.material_override=l.streets._material._material
			node.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			l.root.add_child(node)
			l.sites[key]={"key":key,"pos":p,"node":node,"state":-1}
			if i==2:
				var letter:=MeshInstance3D.new()
				letter.material_override=node.material_override
				letter.cast_shadow=node.cast_shadow
				node.add_child(letter)
				l.sites[key].letter=letter
		var a:Dictionary=l.sites[key]
		var mark:=n+11*side+22*int(done)
		if a.state==mark:continue
		a.state=mark
		a.node.mesh=Art.new().build(i,n,side,done)
		a.bowl=-1
		a.aligned=false
		match i:
			0:
				if done:a.title="Веха «Яр»" if side else "Три порции"
				elif side:a.title="Поставить веху" if n==10 else "Привал"
				else:a.title="К пустой миске" if n else "Привал"
			1:a.title="Скамья" if n else "Взять узелок"
			2:
				a.title="Яр" if n==10 else ("К воде" if n else "Сверить список")
				a.letter.visible=n in [8,9]
				if a.letter.visible:
					a.letter.mesh=Art.new().letter(n-8)
					a.letter.position=Vector3(0.,.53,.12)

static func tick_local(l,_dt:float):
	if not l.active or l.region!=REGION or l.kind!="city" or l.g.hp<=0. or l.g.page!="" or l.danger():return
	var s=l.g.saga
	if not live(s):return
	var n:=stage(s)
	if n in [8,9] and l.sites.has(SITES[2]):
		var stone:Dictionary=l.sites[SITES[2]]
		var offset:Vector2=l._pos()-stone.pos-ANGLES[n-8]
		stone.letter.position.x=clampf(.73*offset.x,-.68,.68)
		stone.letter.rotation.y=clampf(offset.y,-1.,1.)
		stone.aligned=offset.length()<.29
		stone.title="Прочесть" if stone.aligned else ("Слева" if n==8 else "Справа")
	elif n>0 and n<8 and l.sites.has(SITES[0]):
		var camp:Dictionary=l.sites[SITES[0]]
		camp.bowl=-1
		camp.title="К пустой миске"
		for j in 3:
			if l._pos().distance_to(camp.pos+PLACES[j])<.42:
				camp.bowl=j
				camp.title="Уже полна" if ((n-1)&(1<<j)) else "Наполнить"
				break

static func advance(l,n:int):
	var s=l.g.saga
	s.witness.progress[KEY]=n
	install(l)
	l.g.note(hint(s),6.)
	l.g.save_game()

static func use(l,key:String):
	if not l.active or l.region!=REGION or not l.near(key) or l.g.hp<=0. or l.danger() or key not in SITES:return
	var s=l.g.saga
	if result(s)>=0:
		l.g.note(AFTER[result(s)],6.)
		return
	if not live(s):return
	var n:=stage(s)
	var side:int=s.promise(ID)
	var a:Dictionary=l.sites[key]
	if key!=route(l):
		l.g.note(hint(s),6.)
		return
	if not n:
		advance(l,8 if side else 1)
		return
	if side and n<10:
		if not a.aligned:l.g.note(hint(s),6.)
		else:advance(l,n+1)
		return
	if not side:
		if a.bowl<0:
			l.g.note(hint(s),6.)
			return
		var bit:=1<<int(a.bowl)
		if (n-1)&bit:
			l.g.note("Эта миска полна. Прибереги остаток для других.",5.)
			return
		var mask:=(n-1)|bit
		if mask!=7:
			advance(l,1+mask)
			return
	s.witness.progress.erase(KEY)
	s.witness.history[KEY]=[REGION,"city",side]
	install(l)
	if side:s.signal_event("landmark",REGION,"")
	else:s.signal_event("room",REGION,"temple")
	l.g.note(AFTER[side],6.)
	l.g.trail.speech.say(l.g.trail,AFTER[side],"Диа")
	l.g.save_game()
	if s.ready():s.open()

class Art extends "res://craft24/geometry.gd":
	func glyph(index:int,origin:Vector3):
		var d:=1. if index else -1.
		var stem:Vector3=origin-X*.15*d
		rod(stem,stem+U*.53,.037,IVORY,LIGHT)
		rod(stem+U*.53,stem+U*.53+X*.3*d,.037,IVORY,LIGHT)
		rod(stem+U*.53+X*.3*d,stem+U*.25+X*.3*d,.037,IVORY,LIGHT)
		rod(stem+U*.25+X*.3*d,stem+U*.25,.037,IVORY,LIGHT)
		if not index:rod(stem+U*.25+X*.16*d,stem+X*.33*d,.037,IVORY,LIGHT)

	func letter(index:int)->Mesh:
		glyph(index,Vector3.ZERO)
		return finish()

	func build(i:int,n:int,side:int,done:bool)->Mesh:
		rng.seed=2200+i
		match i:
			0:
				if side:
					band(0.,0.,0.,.38,.31,STONE_GREY,STONE)
					if done:
						rod(Vector3.ZERO,U*1.87,.074,OAK,WOOD)
						box(0.,1.38,0.,1.25,.78,.17,BEAM,WOOD)
						for j in 2:glyph(j,Vector3(-.25+.5*j,1.11,.105))
						flag(0.,1.91,0.,.69,.36,ROSE)
				else:
					for j in 3:
						var p:Vector2=PLACES[j]
						var full:=done or (n>0 and ((n-1)&(1<<j))!=0)
						band(p.x,p.y,0.,.38,.35,BEAM,WOOD)
						ring(p.x,p.y,.36,.17,.57,.32,BRASS if full else IVORY,METAL)
						if full:
							band(p.x,p.y,.55,.29,.035,ROSE,CLOTH)
							for k in 3:jewel(p.x+.137*cos(k*2.),.62,p.y+.134*sin(k*2.),.089,BRASS)
			1:
				box(0.,.51,0.,1.57,.12,.83,OAK,WOOD)
				for d:float in S:box(.63*d,.25,0.,.13,.51,.71,BEAM,WOOD)
				if not n:
					stone(U*.88,Vector3(.45,.35,.37),ROSE,CLOTH,9)
					for d:float in S:rod(U*1.12,U*1.46+X*.29*d,.087,IVORY,CLOTH,6,.17)
					band(0.,0.,1.16,.19,.09,BRASS,METAL)
			2:
				ashlar(Vector3(0.,.71,-.41),Vector3(.66,.71,.24),.13,STONE_GREY,STONE)
				band(0.,.07,.02,.68,.39,IRON,METAL)
				band(0.,.07,.41,.63,.035,WATER_BLUE,GLASS)
				box(0.,.47,.19,.045,.05,.81,BRASS,METAL)
				for j in 2:
					var p:Vector2=ANGLES[j]
					band(p.x,p.y,.033,.29,.096,WATER_BLUE if n==8+j else STONE_GREY,GLASS)
					if n>8+j:glyph(j,Vector3(-.26+.52*j,.73,-.14))
		return finish()
