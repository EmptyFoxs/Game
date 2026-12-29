extends "res://delves/mason.gd"
# A separate collision grid keeps the optional detour outside every quest
# corridor. Both the wall mesh and collision rectangles use the same cells.
const NICHES=[Vector2i(-6,0),Vector2i(0,-6),Vector2i(6,0)]
const RAILS=[Vector2(-3,0),Vector2(0,-3),Vector2(3,0)]
const CONTROLS=["pressWest","pressEast"]
const RUBY=Color("ff5047")
const ICE=Color("75f8ff")
var clock:=false

func carve(p,chronos:bool):
	clock=chronos
	p.cells.fill(0)
	p.routes.clear()
	p.pools.clear()
	p.halls.clear()
	p._chamber(Vector2i.ZERO,4,false)
	p._tunnel(Vector2i.ZERO,Vector2i(0,5),1)
	var sites:=[]
	p._site(sites,"backdoor","Вернуться в зал" if clock else "Обратно на этаж",Vector2i(0,5))
	var title:="Сердце Хроноса" if clock else "Тайник Клопа"
	if clock:
		p._site(sites,"heart","Коснуться сердца",Vector2i.ZERO)
		for i in 3:
			p._chamber(NICHES[i],2,false)
			p._tunnel(Vector2i.ZERO,NICHES[i],1)
			p._site(sites,"gem"+str(i),"Кристалл "+["I","II","III"][i],NICHES[i])
	else:
		# A different end bay and lateral galleries for each descent.
		var alcove:=Vector2i((p.seed_value%3-1)*3,-5)
		p._chamber(alcove,2,false)
		p._tunnel(Vector2i.ZERO,alcove,1)
		p._site(sites,"lock","Осмотреть замок",alcove)
		for side in [-1,1]:
			var hall:=Vector2i(4*side,p.rng.randi_range(-1,1))
			p._chamber(hall,p.rng.randi_range(2,3),p.natural)
	# The two bearings sit beside existing weights. In a cache, the
	# stamps occupy the centre of each lateral gallery, never the lock.
	for i in 2:
		var caption:String=["Левый тормоз","Правый тормоз"][i] if clock else ["Печать жука","Печать ключа"][i]
		var point:=Vector2i((-2 if i==0 else 2),3) if clock else Vector2i((-4 if i==0 else 4),0)
		p._site(sites,CONTROLS[i],caption,point)
	p.result={"title":title,"layout":p.result.layout,"mode":0,"start":Vector2(0,2.3),"bounds":Rect2(-10,-10,20,20),
		"walls":p._walls(),"sites":sites,"traps":[],"enemies":[]}

func _arch(pos:Vector2,yaw:float,hue:Color):
	var old:=start(_at(pos),yaw)
	for v in S:
		box(1.13*v,1.36,0,.28,2.72,.45,wall)
		for y in [.22,1.02,2.25]:
			band(1.13*v,0,y,.26,.12,BRASS,METAL,8)
		rod(Vector3(1.13*v,2.63,0),Vector3(0,3.12,0),.25,wall,STONE)
		jewel(v*.82,2.67,.19,.095,hue,LIGHT)
	jewel(0,3.13,0,.22,hue,LIGHT)
	_hot(Vector3(0,1,0),hue,4.)
	frame=old

func draw(p):
	plan=p
	rng.seed=p.seed_value
	wall=p.colors[0]
	ground=p.colors[1]
	shine=p.colors[2]
	lake=p.colors[3]
	themed=p.theme
	weathered=p.natural or p.mine
	crypt=themed in ["bone","crypt"]
	frozen=themed in ["frost","rime"]
	red_coal=themed=="ember"
	face([Vector3(-50,-.8,50),Vector3(50,-.8,50),Vector3(50,-.8,-50),Vector3(-50,-.8,-50)],Color("101224"),SHADOW)
	_pave()
	_edges()
	var portal:=start(Vector3(0,0,5))
	_seal(1.17,BRIGHT)
	for step in 4:box(0,.04+step*.084,.81+.23*step,2.33,.13,.3,ground)
	frame=portal
	for side in S:
		var old:=start(Vector3(3.1*side,0,2.44),.37,.87)
		if clock:_pendulum(ICE)
		else:_fixture(true,1)
		frame=old
		p.result.walls.append(Rect2(Vector2(3.1*side,2.44)-Vector2(.54,.54),Vector2(1.08,1.08)))
	if clock:
		_seal(2.25,ICE)
		for i in 36:
			var a:=TAU*i/36.
			rod(polar(0,.042,0,2.38,a),polar(0,.048,0,2.53+float(i%3==0)*.22,a),.025,BRASS,METAL)
		band(0,0,.012,.46,.25,BRONZE,METAL)
		band(0,0,.26,.39,.05,RUBY,LIGHT)
		_hot(Vector3(0,.85,0),RUBY,3.1)
		for i in 3:
			var v:=Vector2(NICHES[i])
			_arch(v*1.26,PI*(i-1)*.5,ICE)
			var old:=start(_at(v))
			_seal(1.12,ICE)
			_reliquary()
			frame=old
			old=start(_at(RAILS[i]),PI*(i-1)*.5)
			box(0,.018,0,3.02,.068,.95,IRON,METAL)
			for n in 11:
				box((n-5)*.27,.059,0,.04,.028,.91,BRASS,METAL)
			for side in S:box(0,.068,side*.48,3.,.033,.043,RUBY,GLASS)
			frame=old
	else:
		var pos:Vector2=p.result.sites[1].pos
		_arch(pos+Vector2(0,-1.78),0,shine)
		for side in S:
			var old:=start(_at(pos+Vector2(side*1.14,-.67)),.16,.71)
			_brazier()
			frame=old
		var previous:=start(_at(pos),.49)
		box(0,.33,0,1.14,.56,.74,BEAM,WOOD)
		for x in [-.47,-.30,.30,.47]:box(x,.345,0,.064,.54,.79,BRASS,METAL)
		for y in [.11,.59]:box(0,y,0,1.18,.079,.77,BRONZE,METAL)
		_seal(1.3,BRIGHT)
		_hot(Vector3(.0,1.,.18),BRIGHT,3.6)
		frame=previous
		for i in 24:
			var at:=pos+Vector2.RIGHT.rotated(rng.randf()*TAU)*rng.randf_range(.9,1.48)
			band(at.x,at.y,.05,.069,rng.randf_range(.018,.09),BRASS,METAL,7)

func hatch()->ArrayMesh:
	band(0,0,.03,.88,.058,BEAM,WOOD,12)
	ring(0,0,.091,.92,.095,.77,BRASS,METAL,16)
	for i in 5:
		box(.27*(i-2),.102,0,.055,.034,1.16,BRONZE,METAL)
	for s in S:
		box(0,.123,.39*s,1.3,.036,.068,BRASS,METAL)
		jewel(.54*s,.16,.39*s,.072,ICE,LIGHT)
	return finish()
func shard()->ArrayMesh:
	ring(0,0,-.55,.03,0,.32,ICE,GLASS,5)
	ring(0,0,0,.32,.54,.01,ICE,LIGHT,5)
	for j in 3:
		var p:=polar(0,.04,0,.41,TAU*j/3)
		jewel(p.x,p.y,p.z,.075,BRIGHT,LIGHT)
	return finish()
func heart()->ArrayMesh:
	for signum in S:
		ring(.16*signum,0,-.14,.13,.16,.24,RUBY,LIGHT,8)
		ring(.16*signum,0,.16,.24,.33,.062,RUBY,LIGHT,8)
		rod(Vector3(.16*signum,.13,0),Vector3(0,-.43,0),.24,RUBY,LIGHT,8,.0)
	for i in 24:
		var p:=polar(0,0,0,.73,TAU*i/24.)
		var q:=polar(0,0,0,.73,TAU*(i+1)/24.)
		rod(p,q,.047,BRASS,METAL)
		rod(p,p*1.15,.047,BRASS,METAL)
	return finish()
func teeth()->ArrayMesh:
	for j in 2:
		for i in 11:
			var p:=Vector3(.27*(i-5),0,.39*(j-.5))
			rod(p,p+Vector3.UP*.65,.134,IVORY,METAL,5,0.)
	return finish()
