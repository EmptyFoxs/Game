extends RefCounted

# The testimony at the scales and the voluntary job in the forge are
# separate records. Only the job actually made in the canyon equips us.
const REGION:=32
const ORDER:=633
const LOAD:=58.
var vow:=-1
var job:=-1
var called:=false
var treated:=false
var volleys:=0
var brace:=.0
var timber:MeshInstance3D

func live(b)->bool:
	if b.region!=REGION or not b.defending or not b.active or b._ended:return false
	var s=b.g.saga
	return s.current()==159 and not s.tracing and not s.oath and not s.scout and s.targets("siege",REGION) and s.detail()=="defend"

func mount(b):
	if not live(b):return
	var s=b.g.saga
	vow=s.answers[158]
	var proof=s.witness.history.get(ORDER)
	if proof==[10,"forge",0]:job=0
	elif proof==[10,"forge",1]:job=1
	if job==1:
		var lens:=MeshInstance3D.new()
		lens.name="Дальномер Ауле"
		lens.mesh=Art.new().scope()
		lens.material_override=b.fort.material
		lens.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		b.fort.machine.add_child(lens)

func relief(b):
	if called or not live(b) or b.g.hp<=0:return
	if vow==0:
		# Both guards use the normal squad orders, travel and combat AI.
		for side in [-1.,1.]:
			b._ally(b.fort.flag+Vector2(1.85*side,-2.24))
		b.g.note("Двое в латах Ауле спустились к знамени.",2.7)
	elif vow==1 and b.phase==0 and b.gate_hp>0.:
		brace=LOAD
		timber=b.fort._piece(Art.new().strut(),Vector2(0.,-.98),"Распорка Ауле")
		b.g.ring(b.fort.control,1.9,b.GREEN,.7)
		b.g.note("По устою спустили брус. Защита ворот +58.",2.7)
	else:return
	called=true
	b.g.sound.play("heavy")

func absorb(b,damage:float)->float:
	if brace<=0. or b.phase!=0 or not live(b):return damage
	var spent:=minf(damage,brace)
	brace-=spent
	if brace<=0.:
		timber.hide()
		b.g.note("Брус треснул. Укрепи ворота!",2.4)
	return damage-spent

func splint(b):
	if job!=0 or treated or not live(b) or b.g.hp<=0.:return
	var casualty:Dictionary={}
	var ratio:=1.
	for ally in b.squad:
		if ally.dead:
			casualty=ally
			break
		var health:float=ally.hp/ally.maximum
		if health<ratio:
			ratio=health
			casualty=ally
	var spot:Vector2
	if not casualty.is_empty():
		if casualty.dead:
			casualty.dead=false
			casualty.hp=ceilf(casualty.maximum*.65)
			casualty.age=.0
			casualty.wind=.0
			casualty.target={}
			# A fallen guard was skipped when the flood moved the living.
			if b.tide.remain>0.:b.tide._bank(b,casualty.node)
			casualty.node.show()
			b.g.note("Лекари наложили шину. Боец снова в строю.",2.6)
		else:
			casualty.hp=casualty.maximum
			b.g.note("Лекари перевязали самого тяжёлого бойца.",2.6)
		spot=b._pos(casualty)
	elif b.g.hp<b.g.max_hp:
		spot=b.hero_pos()
		b.g.hp=minf(b.g.max_hp,b.g.hp+b.g.max_hp*.35)
		b.g.note("Лекари наложили шину на твою руку.",2.6)
	else:
		b.g.note("Пока все целы. Прибереги шины.",2.2)
		return
	treated=true
	b.g.sound.play("rune")
	b.g.ring(spot,1.6,b.GREEN,.88)

func crossfire(b,aim:Vector2):
	if job!=1 or not live(b):return
	# Range the second target independently. Prefer a distant group,
	# never duplicate the bolt when only one target is left.
	var gap:=.0
	var other:=Vector2.ZERO
	for foe in b.g.foes:
		if foe.dead:continue
		var p:Vector2=b._pos(foe)
		var distance:=p.distance_squared_to(aim)
		if distance>gap:
			gap=distance
			other=p
	if gap<=0.:return
	b._shot(b.g.floor_pos(b.fort.engine,1.97),other,false)
	volleys+=1
	b.g.note("Дальномер Ауле. Залп по двум целям.",2.2)

func tabs(b,h):
	if not live(b):return
	# Keep both commands left of clan orders, even with a 1280-wide HUD.
	var center:=minf(h.size.x*.5,h.size.x-694.)
	if not called and (vow==0 or (vow==1 and b.phase==0 and b.gate_hp>0.)):
		h.button("siege_relief159","Позвать латников" if vow==0 else "Спустить брус",Vector2(center-119.,204.),226,false,54.)
	elif brace>0. and b.phase==0:
		b.g.wild.atlas._fit(h,"Брус · %d"%ceili(brace),Vector2(center-119.,204.),212.,19,h.IVORY)
	if job==0 and not treated:
		h.button("siege_splint159","Наложить шину",Vector2(center+119.,204.),226,false,54.)

class Art extends "res://craft24/geometry.gd":
	func scope()->Mesh:
		rod(U*1.37-Z*.52,U*2.-Z*.52,.065,BRASS,METAL,7)
		rod(U*2.-Z*.52-X*.84,U*2.-Z*.52+X*.84,.087,IRON,METAL,8)
		for side in S:
			var p:Vector3=U*2.-Z*.52+X*(side*.71)
			rod(p-Z*.19,p+Z*.26,.148,BRASS,METAL,8)
			rod(p+Z*.26,p+Z*.29,.12,WATER_BLUE,LIGHT,8)
		return finish()
	func strut()->Mesh:
		for y in [1.21,1.66]:
			box(.0,y,.0,5.91,.37,.4,OAK,WOOD)
		for i in [-2.41,-.64,.64,2.41]:
			box(i,1.435,.0,.18,.87,.48,IRON,METAL)
			for y in [1.2,1.67]:jewel(i,y,-.25,.075,BRASS)
		return finish()
