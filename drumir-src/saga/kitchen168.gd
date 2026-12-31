extends RefCounted

const ID:=168
const REGION:=16
const KEY:=672
const TRACE:=673
const SITES:=["kitchen168_plate","kitchen168_soup","kitchen168_bell","kitchen168_kettle","kitchen168_sieve","kitchen168_brine"]
const SPOTS:={
	"castle":[Vector2(-2.3,1.),Vector2(2.3,1.),Vector2(4.,-5.)],
	"cellar":[Vector2(0.,1.),Vector2(6.,-3.),Vector2(-6.,-5.)]
}
const AFTER:=[
	"Повариха вывела своих по лестнице и отдала ключ Черепу. У затвора берегись обратного течения.",
	"Сытый караул запер нижний вход. На связке у вертела остался ключ от затвора."
]
const SIGNS:=[
	"Малый ключ открыл слив. В жилом крыле уже сушат одеяла.",
	"Большой ключ повернулся. Подход к королевскому залу ушёл под воду."
]
const KEYS:=[
	"Связка в горячем сале. Неси сито с востока или рассол с запада.",
	"Процеди сало у котла. Малый ключ останется в сетке.",
	"Отведи воду от жилья. Поверни ключ у сита справа.",
	"Влей рассол в котёл. Большой ключ вмёрзнет в корку.",
	"Неси корку к затвору слева, чтобы залить ход к трону."
]
# Progress counts tenths spent holding the plate or heating the broth.
const SAFE:=31
const FIRE_ON:=40
const STIR:=60
const SERVE:=91
const FROZEN:=103

static func valid(k:int,n:int)->bool:
	if k==TRACE:return n>=0 and n<=FROZEN
	return k==KEY and ((n>=0 and n<=SAFE) or (n>=FIRE_ON and n<=SERVE))

static func stage(s,k:int=KEY)->int:return s.witness.progress.get(k,0)
static func job(s)->int:return TRACE if s.tracing else KEY
static func live(s)->bool:
	return s.active and s.current()==ID and not s.receipt and not s.oath and not s.scout and not s.ready() and not s.witness.history.has(job(s))

static func in_room(l)->bool:
	return l.active and l.region==REGION and SPOTS.has(l.kind) and l.sites.has("exit")

static func hint(s)->String:
	if s.tracing:
		var cold:=stage(s,TRACE)
		if cold>=4:return KEYS[4]+" Осталось %d с."%ceili((cold-3)*.1)
		return KEYS[cold]
	var n:=stage(s)
	if n==SAFE:return "Повариха в укрытии. Звони у вертела, чтобы запереть лестницу."
	if n==SERVE:return "Обед готов. Позови караул звонком у вертела."
	if n>=STIR:return "Зелёный пар! Помешай суп сейчас, пока не пригорел."
	if n>=FIRE_ON:return "Подожди у котла. Когда пар станет зелёным, помешай суп."
	if n:return "Держи плиту, пока повариха бежит к лестнице."
	return "В замке удерживай плиту слева для побега поваров или свари суп справа для караула."

static func route(l)->String:
	var s=l.g.saga
	if not l.active or l.region!=REGION or not live(s):return ""
	var room:="cellar" if s.tracing else "castle"
	if l.kind=="city":return room
	if l.kind!=room:return "exit"
	var n:=stage(s,job(s))
	if s.tracing:return SITES[5] if n>=4 else SITES[[4,3,4,3][n]]
	if n in [SAFE,SERVE]:return SITES[2]
	return SITES[1 if n>=FIRE_ON else 0]

static func pose(item:Dictionary,n:int,side:int):
	var done:=side==0 or n==SAFE
	var running:=n>0 and n<SAFE
	item.cook.visible=not done
	item.cook.walking(running)
	item.cook.position.x=lerpf(3.3,-2.48,(n-1)/30.) if running else 3.3
	item.grille.position.y=2.1 if done or running else 0.

static func install(l):
	if not in_room(l):return
	var s=l.g.saga
	var cellar:bool=l.kind=="cellar"
	var k:=TRACE if cellar else KEY
	var side:int=s.witness.history.get(k,[REGION,l.kind,-1])[2]
	var n:=stage(s,k)
	for j in 3:
		var i:int=j+3 if cellar else j
		var key:String=SITES[i]
		if side<0 and (job(s)!=k or not live(s)):
			if l.sites.has(key):
				if l.target==key:l.stop()
				l.sites[key].node.queue_free()
				l.sites.erase(key)
			continue
		if not l.sites.has(key):
			var p:Vector2=SPOTS[l.kind][j]
			var node:=MeshInstance3D.new()
			node.name=key
			node.position=Vector3(p.x,0.,p.y)
			node.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			node.material_override=l.streets._material._material
			l.root.add_child(node)
			l.sites[key]={"key":key,"pos":p,"node":node,"state":-1,"elapsed":0.}
			if i==0:
				var cook:Node3D=l.streets._actor("citizen",Vector2(1.,2.04),-PI*.5)
				cook.reparent(node)
				l.sites[key].cook=cook
				var grille:=MeshInstance3D.new()
				grille.material_override=node.material_override
				grille.mesh=Art.new().gate()
				grille.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
				node.add_child(grille)
				l.sites[key].grille=grille
		var item:Dictionary=l.sites[key]
		var mark:=side+1
		if i==0:
			pose(item,n,side)
			if n>0 and n<=SAFE:mark=3
		if i==1:
			if n>=FIRE_ON:mark=5 if n==SERVE else (4 if n>=STIR else 3)
			if side==1 and not item.has("watch"):
				item.watch=l.streets._actor("guard",Vector2(3.6,2.14))
				item.watch.reparent(item.node)
		if cellar and n>0:mark=mini(n,4)+2
		if item.state!=mark:
			item.state=mark
			item.node.mesh=Art.new().build(i,n,side)
			item.title=["Нажимная плита","Котёл караула","Звонок у вертела","Котёл с ключами","Сито у слива","Рассол у затвора"][i]
			if i==1 and mark==4:item.title="Помешать суп!"
			if i==4 and (n==2 or side==0):item.title="Слив жилого крыла"
			if i==5 and (n>=4 or side==1):item.title="Затвор королевского зала"

static func tell(l,msg:String):
	l.g.note(msg,6.)
	l.g.trail.speech.say(l.g.trail,msg,"Череп")

static func advance(l,n:int,msg:=""):
	var s=l.g.saga
	var k:=job(s)
	if n:s.witness.progress[k]=n
	else:s.witness.progress.erase(k)
	install(l)
	tell(l,hint(s) if msg.is_empty() else msg)
	l.g.save_game()

static func finish_job(l,side:int):
	var s=l.g.saga
	var k:=job(s)
	s.witness.progress.erase(k)
	s.witness.history[k]=[REGION,l.kind,side]
	s.signal_event("room",REGION,l.kind)
	install(l)
	tell(l,SIGNS[side] if k==TRACE else AFTER[side])
	l.g.save_game()
	if s.ready():s.open()

static func use(l,key:String):
	var i:=SITES.find(key)
	if i<0 or not in_room(l) or not l.near(key) or l.g.hp<=0:return
	var s=l.g.saga
	var k:=TRACE if i>=3 else KEY
	if (k==TRACE)!=(l.kind=="cellar"):return
	if s.witness.history.has(k):
		var side:int=s.witness.history[k][2]
		l.g.note(SIGNS[side] if k==TRACE else AFTER[side],6.)
		return
	if not live(s) or job(s)!=k:return
	var n:=stage(s,k)
	if k==TRACE:
		if i==3 and n==1:advance(l,2)
		elif i==3 and n==3:
			l.sites[key].elapsed=0.
			advance(l,FROZEN)
		elif (i==4 and n==2) or (i==5 and n>=4):finish_job(l,i-4)
		elif i in [4,5] and n in [0,1,3]:advance(l,1 if i==4 else 3)
		else:tell(l,hint(s))
		return
	if i==2 and n in [SAFE,SERVE]:
		finish_job(l,0 if n==SAFE else 1)
	elif not n and i<2:
		l.sites[key].elapsed=0.
		advance(l,1 if i==0 else FIRE_ON)
	elif i==1 and n>=STIR and n<SERVE:advance(l,SERVE)
	else:tell(l,hint(s))

static func tick(l,dt:float):
	if not in_room(l):return
	var s=l.g.saga
	var k:=job(s)
	var n:=stage(s,k)
	var cellar:=k==TRACE
	if cellar:
		if l.kind!="cellar" or n<4 or not l.sites.has(SITES[3]):return
	elif l.kind!="castle" or n in [0,SAFE,SERVE] or not l.sites.has(SITES[0]):return
	if not live(s):return
	var holding:=not cellar and n<SAFE
	var item:Dictionary=l.sites[SITES[3 if cellar else (0 if holding else 1)]]
	if holding and not l.near(SITES[0],1.62):
		advance(l,0,"Плита поднялась. Повариха вернулась. Удерживай плиту до конца.")
		return
	item.elapsed+=dt
	if holding:
		item.cook.position.x=lerpf(3.3,-2.48,clampf((n-1+item.elapsed*10.)/30.,0.,1.))
	var ticks:=floori(item.elapsed*10.)
	if not ticks:return
	item.elapsed-=ticks*.1
	if cellar:
		if n-ticks<=3:
			advance(l,0,"Ключ смыло. Повтори с рассолом или возьми сито.")
			return
		s.witness.progress[TRACE]=n-ticks
		if n>33 and n-ticks<=33:l.g.note("Корка тает! Беги налево к затвору.",3.)
		return
	var next:=n+ticks
	if holding:
		if next>=SAFE:
			advance(l,SAFE)
			return
	elif next>=SERVE:
		advance(l,0,"Суп пригорел. Подлей воды и разожги огонь заново.")
		return
	elif n<STIR and next>=STIR:
		advance(l,next)
		return
	s.witness.progress[KEY]=next

class Art extends "res://craft24/geometry.gd":
	func gate()->Mesh:
		for j in 7:
			var z:=.32+j*.24
			rod(Vector3(-2.48,.06,z),Vector3(-2.48,2.1,z),.051,IRON,METAL,6)
		for h in [.32,1.72]:box(-2.48,h,1.04,.14,.14,1.69,BRONZE,METAL)
		return finish()

	func build(i:int,n:int,side:int)->Mesh:
		rng.seed=1680+i
		if i==0:
			band(0.,0.,.034,1.58,.036,BRONZE,METAL,20)
			band(0.,0.,.072,1.42,.034,STONE_GREY,TILE,20)
			for j in 4:box(0.,.117,-.68+j*.45,1.-.17*j,.025,.14,Color("69eac9") if side==0 or (n>0 and n<=SAFE) else BRASS,LIGHT if side==0 or (n>0 and n<=SAFE) else METAL)
			for d:float in S:box(-2.48,1.1,1.04+d*.85,.23,2.2,.23,BEAM,WOOD)
			box(-2.48,2.25,1.04,.31,.23,1.95,OAK,WOOD)
		elif i==2:
			for d:float in S:box(d*.59,.84,0.,.14,1.68,.14,BEAM,WOOD)
			box(0.,1.62,0.,1.51,.13,.15,OAK,WOOD)
			rod(U*.85,U*1.59,.042,BRONZE,METAL)
			ring(0.,0.,.97,.35,1.46,.17,BRASS,METAL,16)
			band(0.,0.,.91,.39,.1,BRONZE,METAL,16)
			rod(U*.79,U*.91,.094,BRASS,METAL,8)
			rod(X*-.81+U*.52,X*.81+U*.52,.04,IRON,METAL)
		else:
			band(0.,0.,.03,.57,.24,STONE_GREY,STONE,12)
			ring(0.,0.,.25,.34,.84,.59,IRON if i!=5 else OAK,METAL if i!=5 else WOOD,16)
			band(0.,0.,.84,.61,.08,BRONZE,METAL,16)
			var c:=WATER_BLUE if i==5 else (FIRE if i==1 else IVORY)
			band(0.,0.,.913,.53,.035,c,WATER if i==5 else TILE,16)
			if i==1:
				rod(U*.93,U*1.61+X*.65,.035,OAK,WOOD)
				if n>=FIRE_ON and n<SERVE:
					for j in 3:
						var p:=U*(1.12+j*.23)-X*(.11+.17*(j%2))
						stone(p,Vector3(.21,.27,.21),Color("4ce277") if n>=STIR else FIRE,LIGHT,7)
			if i==4:
				for j in 5:
					var q:=Vector3(0.,.98,(j-2)*.16)
					rod(q-X*.41,q+X*.41,.023,IRON,METAL)
			if i>=4 and (side==i-4 or (i==4 and n==2) or (i==5 and n>=4)):
				rod(U*1.06,U*1.6,.049,BRASS,METAL)
				box(.11,1.16,0.,.21,.091,.081,BRASS,METAL)
				band(0.,0.,1.58,.14,.14,BRASS,METAL,8)
		return finish()
