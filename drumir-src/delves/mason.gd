extends "res://wild/places/atelier.gd"

const DECK=7
const SHADOW=9
const CARDINALS=[Vector2i.UP,Vector2i.RIGHT,Vector2i.DOWN,Vector2i.LEFT]
const BRIGHT=Color("f7c979")
var plan
var wall:Color
var ground:Color
var shine:Color
var lake:Color
var lights:Array=[]
var contact:Array[Vector2]=[]
var weathered:=false
var frozen:=false
var nautical:=false
var red_coal:=false
var crypt:=false
var themed:=""

func draw(p):
	plan=p
	rng.seed=p.seed_value*1237
	wall=p.colors[0]
	ground=p.colors[1]
	shine=p.colors[2]
	lake=p.colors[3]
	themed=p.theme
	frozen=themed in ["rime","frost"]
	nautical=themed in ["wreck","canal"]
	crypt=themed in ["bone","crypt"]
	red_coal=themed=="ember"
	weathered=p.natural or p.mine
	# Unreachable pockets are completely dark. All lit terrain, including
	# surface water, is generated from the same cells as collision geometry.
	face([Vector3(-80,-.7,80),Vector3(80,-.7,80),Vector3(80,-.7,-80),Vector3(-80,-.7,-80)],Color("101224"),SHADOW)
	_pave()
	_edges()
	_colonnades()
	_decorate()
	_portal()
	_treasures()

func _at(p:Vector2,y:=.0)->Vector3:return Vector3(p.x,y,p.y)
func _hot(p:Vector3,c:Color,radius:float):
	var global_point:=frame*p
	lights.append([Vector2(global_point.x,global_point.z),c,radius,global_point.y])

func _pave():
	for z in range(1-plan.half,plan.half):
		var x:int=1-plan.half
		while x<plan.half:
			var start_x:=x
			var key:=Vector2i(x,z)
			var dry:bool=plan.open(key)
			var wet:bool=not plan.pools.is_empty()
			if not dry and not wet:
				x+=1
				continue
			while x<plan.half and plan.open(Vector2i(x,z))==dry:x+=1
			var h:=0. if dry else -.26
			var a:=start_x-.5
			var b:=x-.5
			face([Vector3(a,h,z+.5),Vector3(b,h,z+.5),Vector3(b,h,z-.5),Vector3(a,h,z-.5)],ground if dry else lake,DECK if dry else WATER)
			if dry and rng.randf()<.52:
				var count:=mini(4,x-start_x)
				for n in count:
					var f:=rng.randf_range(a,b)
					var g:=z+rng.randf_range(-.38,.38)
					var w:=rng.randf_range(.04,.13)
					var c:=vary(wall)
					face([Vector3(f-w,.015,g),Vector3(f,.024,g+w),Vector3(f+.81*w,.04,g-.53*w)],c,TILE)
					face([Vector3(f-w,.015,g),Vector3(f+.81*w,.04,g-.53*w),Vector3(f-w*.34,.02,g-w)],c,TILE)

func _edges():
	var coast:={}
	for z in range(1-plan.half,plan.half):
		for x in range(1-plan.half,plan.half):
			var p:=Vector2i(x,z)
			if not plan.open(p):continue
			for d in CARDINALS:
				var q:Vector2i=p+d
				if plan.open(q):continue
				var wet:bool=plan.pools.has(q)
				var front:float=d.x*.53+d.y*.85
				var center:=Vector2(p)+Vector2(d)*.5
				var old:=start(_at(center),atan2(-float(d.x),-float(d.y)))
				if wet:
					face([Vector3(-.5,-.4,0),Vector3(.5,-.4,0),Vector3(.5,0,0),Vector3(-.5,0,0)],wall,TILE)
					if rng.randf()<.67:
						_rock(.0,-.055,-.035,.52,rng.randf_range(.11,.38),vary(wall))
					if not red_coal and rng.randf()<.14:
						for k in 4:
							var dx:=rng.randf_range(-.31,.31)
							rod(Vector3(dx,-.22,-.11),Vector3(dx+.09,rng.randf_range(.19,.62),-.16),.024,PINE,CLOTH,3,0.)
				elif weathered:
					if not coast.has(q):
						coast[q]=true
						var height:float=rng.randf_range(3.9,6.1) if front<0 else rng.randf_range(1.42,3.55)
						if absf(front)>.71 and front>0.:height*=.79
						_wall_rock(height)
						if rng.randf()<.63:_rock(.0,.0,-.045,.52,rng.randf_range(.71,1.65),vary(wall))
						if rng.randf()<.35:_columns(height)
						if rng.randf()<.14:_clump(rng.randf_range(.72,1.35))
				else:
					var height:float=4.2 if front<0 else 2.24
					box(0,height*.5-.19,-.48,1.,height+.38,.96,wall)
					box(0,.15,-.026,1.01,.31,.23,wall.lightened(.1))
					box(0,height-.13,-.45,1.01,.18,1.1,wall.lightened(.08))
					if (x+z)%4==0:
						var a:=Vector3(0,0,.03)
						rod(a,a+Vector3.UP*(height-.15),.246,wall.lightened(.18),STONE,8)
						for y in [.01,.43,height-.54,height-.33]:
							band(0,.03,y,.31,.15,BRONZE if y==.43 else wall.lightened(.24),METAL if y==.43 else STONE,8)
					elif (x+z)%5==0 and front<0.:
						if crypt:_niche()
						elif themed=="clock":_dial(.0,1.63,.045,.58)
						else:flag(.0,2.52,.092,.73,1.21,ROSE if themed in ["keep","shrine"] else shine.darkened(.5))
				if front<0. and not wet and not weathered and rng.randf()<.075:
					_torch(0.,1.61,.14)
				if not wet and rng.randf()<.24:_rock(.0,.0,.08,.28,rng.randf_range(.18,.46),vary(wall))
				frame=old

func _wall_rock(h:float):
	var prev:=PackedVector3Array()
	var hue:=vary(wall,.79,1.17)
	var angle:=rng.randf_range(-.33,.33)
	var lean:=rng.randf_range(-.27,.25)
	for k in range(4):
		var row:=PackedVector3Array()
		var z:float=[.0,.03,.095,.17][k]
		var y:float=[-.36,.28*h,.68*h,h][k]
		var r:float=[.91,.854,.83,.76][k]
		for n in 6:
			var t:=angle+n*TAU/6.
			var rad:=r*rng.randf_range(.91,1.07)
			var next:=Vector3(lean*k*.36+sin(t)*rad,y+(.0 if k==0 else .082*h*cos(3*t+k)),cos(t)*rad-.5+z)
			row.append(next)
		if k>0:
			for n in 6:
				var j:=(n+1)%6
				var c:=vary(hue,.9,1.06)
				face([prev[n],prev[j],row[j]],c,TILE)
				face([prev[n],row[j],row[n]],c.lightened(.026),TILE)
			if k==3:
				for n in 6:
					face([row[n],row[(n+1)%6],Vector3(lean,h+.12,z-.5)],hue.darkened(.39),TILE)
		prev=row

func _rock(x:float,y:float,z:float,r:float,h:float,col:Color):
	var a:=rng.randf_range(0.,PI)
	ring(x,z,y-.14,r,y+h*.63,r*.82,col,TILE,5,a)
	ring(x,z,y+h*.63,r*.82,y+h,.0,col.lightened(.09),TILE,5,a)
func _columns(height:float):
	for j in 2:
		var x:=rng.randf_range(-.4,.4)
		var base:=Vector3(x,.0,.21)
		var tip:=base+Vector3(.04,height*rng.randf_range(.19,.65),.14)
		rod(base,tip,.22,wall.lightened(.18),TILE,5,.004)
		var p:=Vector3(x,height,.25)
		rod(p,p+Vector3(-.15,-height*.4,.26),.23,wall.lightened(.11),TILE,5,.005)
func _clump(s:float):
	var old:=start(Vector3(0,0,.29),0,s)
	if themed=="grove":
		for k in 4:
			var at:=Vector3(rng.randf_range(-.27,.24),.025,rng.randf_range(-.11,.12))
			var peak:=at+Vector3(0,rng.randf_range(.25,.62),.13)
			rod(at,peak,.039,IVORY,WOOD,5,.021)
			ring(peak.x,peak.z,peak.y-.077,.18,peak.y+.031,.09,shine,GLASS,7)
			ring(peak.x,peak.z,peak.y+.031,.09,peak.y+.055,0.,shine,LIGHT,7)
	elif plan.mine:
		_rock(.0,.0,-.09,.38,.76,wall)
		for j in 5:
			jewel(rng.randf_range(-.17,.17),rng.randf_range(.25,.68),.113,rng.randf_range(.067,.149),shine,METAL)
	else:
		for k in 3:
			var base:=Vector3(.22*(k-1),0,0)
			var upper:=base+Vector3(rng.randf_range(-.13,.14),.7+.51*float(k==1)+rng.randf_range(-.11,.27),.16)
			var color:=shine.lerp(IVORY,rng.randf()*.46)
			rod(base,upper,.14,color,GLASS,5,.093)
			rod(upper,upper+Vector3.UP*.23,.093,color,LIGHT if k==1 else GLASS,5,.0)
	_hot(Vector3(.0,.82,.0),shine,1.8*s)
	frame=old

func _torch(x:float,y:float,z:float):
	var pivot:=Vector3(x,y,z)
	var q:=pivot+Vector3.UP*.42+Vector3.BACK*.13
	rod(pivot,q,.048,BEAM)
	rod(q-Vector3.UP*.12,q,.075,BRONZE,METAL,6,.145)
	var fire:Color=shine if themed in ["drow","void","crypt","ember"] else FIRE
	jewel(q.x,q.y+.12,q.z,.133,fire,LIGHT)
	rod(q,q+Vector3(.04,.42,.0),.107,BRIGHT,LIGHT,5,.0)
	_hot(q,fire,3.4)
func _niche():
	box(0,1.46,.029,.74,1.82,.043,SOOT)
	for y in [.52,1.15,1.84,2.52]:
		box(0,y,.051,.77,.081,.29,wall.lightened(.28))
		if y>2.45:continue
		for i in 2:
			var x:=.158*(i*2-1)
			jewel(x,y+.24,.14,.123,IVORY)
			box(x,y+.17,.164,.155,.14,.12,IVORY,STONE)
			for k in S:jewel(x+k*.047,y+.253,.243,.036,SOOT)
func _dial(x:float,y:float,z:float,r:float):
	var old:=start(Vector3(x,y,z),0,r)
	for k in 16:
		var a:=k*TAU/16.
		var b:=(k+1)*TAU/16.
		var p:=Vector3(sin(a),cos(a),0)
		var q:=Vector3(sin(b),cos(b),0)
		rod(p,q,.077,BRASS,METAL)
		rod(p*.89,p*(.56 if k%4==0 else .78),.037,shine,GLASS)
		face([Vector3(0,0,-.06),q,p],DARK,METAL)
	rod(Vector3.ZERO,Vector3(.68,.35,.08),.035,BRASS,METAL)
	rod(Vector3.ZERO,Vector3(-.13,.55,.09),.041,IVORY,METAL)
	jewel(0,0,.1,.116,shine,LIGHT)
	_hot(Vector3.ZERO,shine,2.2)
	frame=old

func _colonnades():
	# A lower opening is always passable. Pillars sit on opposite shoulders
	# of the passage and leave at least a two-metre opening in its centre.
	var built:=[]
	for route in plan.routes:
		if route.size()<7:continue
		var m:=floori(route.size()*.5)
		var p:Vector2=route[m]
		var d:=Vector2(route[m+2])-Vector2(route[m-2])
		if d.length_squared()<2.:continue
		var far:=true
		for site in plan.result.sites:
			if p.distance_to(site.pos)<3.15:far=false
		for other in built:
			if p.distance_to(other)<5.2:far=false
		if not far:continue
		var theta:=atan2(d.x,d.y)
		var left:=d.normalized().orthogonal()
		var width:=2.46
		for side in S:
			if not plan.open(Vector2i((p+side*left*1.83).round())):width=1.53
		var old:=start(_at(p),theta)
		_arcade(width)
		frame=old
		built.append(p)


func _arcade(width:float):
	if plan.mine:_timber(width)
	elif themed=="grove":_tree_arch(width)
	elif nautical and rng.randf()<.6:_jetty(width)
	elif plan.natural:_drip_arch(width)
	else:_rib(width)

func _timber(width:float):
	for sign_ in S:
		var x:float=width*sign_
		box(x,1.57,0,.263,3.14,.33,BEAM,WOOD)
		for y in [.09,2.53,2.96]:box(x,y,0,.33,.15,.39,IRON,METAL)
		rod(Vector3(x,2.19,0),Vector3(x*.48,3.14,0),.122,OAK)
	box(0,3.19,0,2*width+.58,.32,.41,OAK,WOOD)
	rod(Vector3(-.51,3.04,0),Vector3(-.51,2.64,0),.022,IRON,METAL)
	band(-.51,0,2.37,.13,.31,BRIGHT,LIGHT,6)
	_hot(Vector3(-.51,2.4,.0),FIRE,4.)
func _tree_arch(width:float):
	for v in S:
		var x:float=v*width
		var bend:=Vector3(x-.17*v,2.51,.13)
		rod(Vector3(x,0,0),bend,.46,BEAM,WOOD,7,.28)
		rod(bend,Vector3(.0,3.57,.22),.27,OAK,WOOD,6,.094)
		for k in 5:
			var e:=Vector3(x*(1.-k*.19),2.44+.22*k,.15)
			var end:=e-Vector3.UP*rng.randf_range(.26,1.12)
			rod(e,end,.021,PINE,CLOTH)
			jewel(end.x,end.y,end.z,.082,shine,GLASS)
func _jetty(width:float):
	for j in 10:
		var z:=j*.346-1.6
		box(0,.021,z,width*1.95,.072,.326,vary(OAK,.74,1.02),WOOD)
	for v in S:
		for z in [-1.57,1.57]:
			band(width*v,z,.0,.102,.91,BEAM,WOOD,6)
		for y in [.36,.81]:
			rod(Vector3(width*v,y,-1.57),Vector3(width*v,y,1.57),.023,OAK,WOOD)
func _drip_arch(width:float):
	var peak:=Vector3(.0,3.98,0)
	var material:=shine if frozen else wall.lightened(.15)
	for v in S:
		var x:float=v*width
		var bend:=Vector3(x,2.83,.0)
		rod(Vector3(x,.0,.0),bend,.39,material,TILE,6,.32)
		rod(bend,peak,.53,material,TILE,6,.41)
		_rock(x,0,0,.62,1.2,vary(material))
		for k in 6:
			var a:=bend.lerp(peak,k/5.)
			_rock(a.x,a.y-.31,.0,rng.randf_range(.41,.69),rng.randf_range(.79,1.34),vary(material))
			rod(a,a-Vector3.UP*rng.randf_range(.4,1.28),.19,vary(material),GLASS if frozen else TILE,5,.0)
	if themed=="bone":
		for v in S:
			for z in [-.46,.56]:
				rod(Vector3(width*v,0,z),Vector3(.38*v,2.64,z),.2,IVORY,STONE,5,.036)
func _rib(width:float):
	for v in S:
		var x:float=width*v
		band(x,0,0,.22,2.3,wall.lightened(.15),STONE,8)
		for h in [.0,.22,2.04,2.27]:band(x,0,h,.31,.16,BRONZE if h==2.04 else ground,STONE,8)
		for k in 6:
			var p:=k/6.
			var q:=(k+1)/6.
			rod(Vector3(x*(1.-p*p),2.3+p*1.56,0),Vector3(x*(1.-q*q),2.3+q*1.56,0),.22,vary(ground),STONE,6)
	jewel(0,3.85,0,.33,BRASS)
	jewel(0,3.85,.29,.12,shine,LIGHT)
	_hot(Vector3.ZERO,shine,3.33)

# Distinctive objects are set into the shoulders of rooms. Reserve their
# physical footprints after carving so that they don't spawn enclosing walls.
func _decorate():
	if plan.mine:_rails()
	var avoid:Array[Vector2]=[]
	for site in plan.result.sites:avoid.append(site.pos)
	for p in plan.result.traps+plan.result.enemies:avoid.append(p)
	for key in plan.halls:
		var center:=Vector2(plan.halls[key])
		var side:=1 if rng.randi()%2==0 else -1
		# The near side of the stair arch can hide a large object on the left.
		if key=="A":side=1
		var amount:=2 if key=="A" else 1
		for delta in [Vector2(2*side,-2),Vector2(-2*side,-2),Vector2(2*side,2)]:
			var p:Vector2=center+delta
			if not plan.open(Vector2i(p)):continue
			var ok:=true
			for other in avoid:
				if p.distance_squared_to(other)<3.05:ok=false
			if not ok:continue
			var old:=start(_at(p),rng.randf_range(-.29,.87))
			_fixture(key=="A",amount)
			frame=old
			plan.result.walls.append(Rect2(p-.5*Vector2.ONE,Vector2.ONE))
			avoid.append(p)
			contact.append(p)
			amount-=1
			if amount<=0:break


func _fixture(_entry:bool,amount:int):
	var hue:=vary(ground)
	var n:=rng.randi()%3
	match themed:
		"mine","gold":
			if amount>1 or n==0:_cart()
			else:
				_rock(.0,.0,.0,.6,.77,wall)
				_clump(1.)
				lantern(-.42,-.33,0,.76)
				_hot(Vector3.ZERO,FIRE,3.8)
		"bone":_ossuary()
		"crypt":
			if plan.region_id==35 or n==2:_guardian()
			else:_coffin()
		"clock":_pendulum(hue)
		"keep":
			if amount>1 or n==2:_weapons()
			else:_brazier()
		"grove":_tree()
		"wreck","canal":
			if amount>1 or n==2:_anchor()
			else:
				barrel(-.23,-.33)
				barrel(.19,.28,.0,.86)
				lantern(-.3,.28,0,.68)
				_hot(Vector3.ZERO,FIRE,3.1)
		"vault","shrine","drow":
			if n==0 or plan.region_id==35:_guardian()
			else:_altar()
		"ember":_basalt()
		"void":_spire()
		_:
			if n==1 and not frozen:_brazier()
			else:
				_rock(.0,.0,.0,.67,.5,hue)
				_clump(1.7)

func _rails():
	var laid:={}
	for route in plan.routes:
		for i in range(1,route.size()):
			var p:=Vector2(route[i-1])
			var q:=Vector2(route[i])
			if p==q:continue
			var key:=Vector3i(roundi(p.x+q.x),roundi(p.y+q.y),int(p.x==q.x))
			if laid.has(key):continue
			laid[key]=true
			var old:=start(_at((p+q)*.5),atan2(q.x-p.x,q.y-p.y))
			box(.0,.011,.0,1.31,.055,.21,vary(BEAM),WOOD)
			for v in S:
				box(v*.405,.054,.0,.087,.067,1.,IRON,METAL)
				box(v*.405,.09,.0,.038,.007,1.,BRONZE,METAL)
			frame=old
func _cart():
	box(.0,.37,.0,1.12,.16,.8,IRON,METAL)
	for i in S:
		for j in S:
			var end:=Vector3(.4*i,.22,.46*j)
			rod(end-Vector3(0,0,.18*j),end,.21,IRON,METAL,8)
			jewel(end.x,end.y,end.z,.14,BRASS)
		box(.0,.72,.44*i,1.22,.61,.09,OAK,WOOD)
		for y in [.49,.98]:box(.0,y,.46*i,1.31,.074,.082,IRON,METAL)
		box(.59*i,.72,.0,.074,.6,.87,BEAM,WOOD)
	for k in 18:
		var x:=rng.randf_range(-.48,.46)
		jewel(x,1.04-.33*absf(x)+rng.randf_range(.0,.14),rng.randf_range(-.29,.29),rng.randf_range(.11,.2),shine,GLASS)
	_hot(Vector3.ZERO,shine,3.4)
func _coffin():
	for h in [.06,.56,.67]:box(0,h,0,1.65,.13,.86,ground)
	box(0,.35,0,1.48,.39,.79,wall)
	box(0,.75,0,1.17,.055,.086,BRASS,METAL)
	box(-.28,.75,0,.095,.056,.61,BRASS,METAL)
	for v in S:
		band(.62*v,.0,.74,.064,.22,IVORY,CLOTH,5)
		jewel(.62*v,1.,0,.062,BRIGHT,LIGHT)
	_hot(Vector3.ZERO,BRIGHT,2.4)
func _ossuary():
	for i in 4:
		for v in S:
			var z:=i*.29-.435
			var top:=1.-.03*i
			var mid:=Vector3(.68*v,.68,z)
			rod(Vector3(.29*v,.0,z),mid,.077,IVORY,STONE,5)
			rod(mid,Vector3(.26*v,top+.31,z),.086,IVORY,STONE,5,.018)
	rod(Vector3.ZERO,Vector3(0,.75,.53),.14,IVORY,STONE,6)
	jewel(0,.82,.59,.34,IVORY)
	for v in S:jewel(.12*v,.85,.82,.086,SOOT)
func _pendulum(hue:Color):
	box(0,.12,0,1.02,.24,.97,hue)
	box(0,1.48,-.17,.71,2.54,.4,BEAM,WOOD)
	for v in S:
		band(.39*v,.19,.16,.069,2.26,BRASS,METAL,6)
	rod(Vector3(.0,1.79,.16),Vector3(.0,.61,.16),.024,BRASS,10)
	jewel(.0,.63,.18,.19,BRASS,10)
	_dial(0,2.28,.31,.64)
func _weapons():
	box(0,.35,0,1.12,.17,.64,BEAM,WOOD)
	for v in S:
		box(.47*v,.67,0,.092,1.34,.42,OAK,WOOD)
		var a:=Vector3(.3*v,0,.06)
		var b:=Vector3(-.69*v,1.99,.16)
		rod(a,b,.054,OAK)
		rod(b,b+Vector3(-.13*v,.33,.06),.122,IVORY,METAL,4,.0)
	box(0,1.23,0,1.19,.18,.36,BEAM,WOOD)
	flag(0,1.48,.24,.69,1.06,ROSE)
func _brazier():
	band(0,0,0,.48,.16,wall,STONE,8)
	ring(0,0,.12,.32,1.,.18,ground,STONE,8)
	ring(0,0,.86,.21,1.16,.5,BRONZE,METAL,8)
	band(0,0,1.16,.5,.082,BRASS,METAL,8)
	var fire:=shine if plan.natural or crypt else FIRE
	for k in 7:
		var base:=polar(0,1.23,0,.194,k*.9)
		rod(base,base+Vector3(.04,rng.randf_range(.37,.84),.03),.184,fire if k%2 else BRIGHT,LIGHT,5,.0)
	_hot(Vector3(.0,1.52,.0),fire,4.7)
func _tree():
	var bend:=Vector3(-.21,1.47,.07)
	rod(Vector3.ZERO,bend,.39,BEAM,WOOD,7,.32)
	rod(bend,Vector3(.26,3.29,-.19),.31,BEAM,WOOD,7,.21)
	for k in 5:
		var top:=polar(.26,3.23+rng.randf_range(-.46,.63),-.19,1.22,k*1.257)
		rod(bend,top,.18,OAK,WOOD,6,.037)
		rod(bend*.43,polar(0,-.07,0,.87,k*1.257),.134,OAK,WOOD,5,.07)
		for j in 5:
			var leaf:=polar(top.x,top.y+.17*sin(j*2.7),top.z,.33,j*1.257)
			var hue:=vary(PINE,.69,1.28)
			ring(leaf.x,leaf.z,leaf.y,.59,leaf.y+.36,.24,hue,CLOTH,5)
			ring(leaf.x,leaf.z,leaf.y+.36,.24,leaf.y+.44,.0,hue.lightened(.11),CLOTH,5)
			ring(leaf.x,leaf.z,leaf.y-.32,.042,leaf.y,.59,hue.darkened(.21),CLOTH,5)
		var chain:=top-Vector3.UP*rng.randf_range(.7,1.53)
		rod(top,chain,.022,PINE,CLOTH)
		jewel(chain.x,chain.y,chain.z,.107,shine,LIGHT)
	_clump(1.4)
func _anchor():
	var end:=Vector3(.29,1.62,.0)
	rod(Vector3(.0,.17,.0),end,.094,IRON,METAL,6)
	rod(Vector3(-.47,1.36,0),Vector3(.86,1.13,0),.117,OAK)
	for v in S:
		var wide:=Vector3(.49*v,.41,.0)
		rod(Vector3(.0,.17,.0),wide,.076,IRON,METAL)
		rod(wide,wide+Vector3(.13*v,.32,0),.175,IRON,METAL,4,.0)
	jewel(end.x,end.y,.0,.157,BRASS)
	barrel(.38,-.4,.0,.82)
func _guardian():
	band(0,0,0,.59,.27,wall)
	band(0,0,.27,.54,.11,BRASS,METAL)
	ring(0,0,.38,.42,1.21,.23,ground,STONE,7)
	ring(0,0,1.21,.23,1.72,.42,ground,STONE,7)
	jewel(0,1.97,0,.29,IVORY,STONE)
	for v in S:
		rod(Vector3(.32*v,1.67,0),Vector3(.22*v,1.26,.38),.117,ground,STONE,5)
		jewel(.095*v,1.96,.21,.038,shine,LIGHT)
	rod(Vector3(.0,.47,.41),Vector3(.0,1.31,.41),.083,IVORY,METAL)
	box(0,1.24,.41,.62,.074,.12,BRASS,METAL)
	jewel(0,1.49,.41,.086,BRASS)
	_hot(Vector3.ZERO,shine,2.52)
func _altar():
	box(0,.11,0,1.24,.22,.91,ground)
	box(0,.55,0,.93,.72,.64,wall)
	box(0,.92,0,1.24,.15,.91,ground)
	trim(0,.57,.34,.45,.66,BRASS)
	for i in 6:
		var x:=i*.171-.43
		var h:=rng.randf_range(.32,.68)
		band(x,.13*cos(i*3),1.,.066,h,IVORY,CLOTH,6)
		jewel(x,1.02+h,.13*cos(i*3),.079,shine,LIGHT)
	_hot(Vector3(.0,1.44,.0),shine,3.57)
func _basalt():
	for i in 5:
		var p:=polar(0,.0,0,.34,i*1.257)
		var h:=rng.randf_range(.61,1.98)
		band(p.x,p.z,.0,.23,h,SOOT,TILE,6)
		band(p.x,p.z,h,.22,.071,FIRE,LIGHT,6)
	_hot(Vector3(.0,1.21,.0),FIRE,4.41)
func _spire():
	for v in S:
		var old:=start(Vector3(v*.52,0,0))
		rod(Vector3.ZERO,Vector3(.28*v,2.,0),.28,wall,TILE,6,.0)
		frame=old
	jewel(0,1.27,0,.42,shine,GLASS)
	jewel(0,1.27,.28,.125,shine,LIGHT)
	_hot(Vector3(.0,1.27,.0),shine,4.2)

# Both stairs have a pediment and a threshold glyph. Amber arrows point up
# to the previous level, turquoise arrows lead further underground.
func _portal():
	for s in plan.result.sites:
		if not s.key in ["exit","down","boss"]:continue
		var up:bool=s.key=="exit"
		var old:=start(_at(s.pos),PI if up else 0.)
		if s.key=="boss":
			_seal(2.84,shine)
			for v in S:
				var base:=start(Vector3(2.72*v,.0,-1.89))
				if plan.natural:_spire()
				else:_brazier()
				frame=base
			frame=old
			continue
		var glow:=BRIGHT if up else Color("42ffd4")
		for i in 6:
			var h:=.096*(i+1) if up else .044*(6-i)
			box(0,h*.5,-i*.284,2.4,h,.29,ground.darkened(.043*i))
		for v in S:
			var x:float=v*1.35
			band(x,-1.43,.0,.24,2.21,wall.lightened(.17),STONE,7)
			for y in [.04,.34,1.81,2.01]:band(x,-1.43,y,.324,.19,BRONZE if y==1.81 else ground,METAL if y==1.81 else STONE,7)
			for i in 6:
				var t1:=i*PI/12.
				var t2:=(i+1)*PI/12.
				var a:=Vector3(x*cos(t1),2.21+sin(t1)*1.32,-1.43)
				var b:=Vector3(x*cos(t2),2.21+sin(t2)*1.32,-1.43)
				rod(a,b,.256,vary(ground),STONE,6)
				rod(a+Vector3.BACK*.239,b+Vector3.BACK*.239,.033,glow,LIGHT)
			for z in [.41,.77]:rod(Vector3(.49*v,.049,z),Vector3(.0,.049,z-.33),.049,glow,LIGHT)
			jewel(x,2.11,-1.11,.146,glow,LIGHT)
			if plan.natural:
				_rock(x,.0,-1.42,.51,1.04,wall)
				for k in 5:
					var t:=k*PI/10.
					var p:=Vector3(x*cos(t),2.21+sin(t)*1.32,-1.43)
					_rock(p.x,p.y-.26,p.z,.47,.86,vary(wall))
					rod(p,p-Vector3.UP*rng.randf_range(.36,.86),.128,wall,TILE,5,.0)
		# Each landing carries one brass stud per floor. Read the depth
		# from either side of the arch even when the label has faded.
		var count:int=plan.floor_id+(1 if up else 2)
		for sign_side in S:
			var z:float=-1.43+sign_side*.286
			for x in [-.34,.34]:
				rod(Vector3(x,3.21,z),Vector3(x,3.45,-1.43),.025,BRONZE,METAL)
			box(0,3.12,z,.85,.228,.065,SOOT,METAL)
			for i in count:
				jewel((i-(count-1)*.5)*.172,3.12,z+.041*sign_side,.078,BRASS)
		jewel(0,3.54,-1.43,.34,BRASS)
		jewel(0,3.54,-1.13,.14,glow,LIGHT)
		_hot(Vector3(.0,1.4,-.92),glow,4.4)
		frame=old
	var gate:Vector2=plan.result.gate.get_center()
	var old:=start(_at(gate))
	for v in S:
		box(0,1.64,1.59*v,.68,3.32,.42,ground)
		for y in [.21,2.93,3.22]:box(0,y,1.59*v,.74,.19,.54,BRONZE,METAL)
	box(.0,3.37,.0,.7,.41,3.48,wall)
	frame=old

func _seal(radius:float,c:Color):
	ring(0,0,.026,radius,.026,radius-.094,c,GLASS,32)
	ring(0,0,.038,radius-.41,.038,radius-.46,c,LIGHT,32)
	for k in 16:
		var theta:=TAU*k/16.
		var a:=polar(0,.039,0,radius-.26,theta)
		rod(a,polar(0,.039,0,radius-.26,theta+.16),.043,c,LIGHT)
		if k%4==0:
			rod(a,polar(0,.04,0,radius-.86,theta),.026,c,GLASS)
	_hot(Vector3.ZERO,c,radius*1.5)


func _reliquary():
	band(.0,.0,.0,.41,.13,wall)
	ring(.0,.0,.13,.33,.79,.19,ground)
	band(.0,.0,.78,.37,.11,BRASS,METAL)

func _treasures():
	for s in plan.result.sites:
		var old:=start(_at(s.pos),.49)
		if s.key=="relic":
			_seal(1.33,BRIGHT)
			_reliquary()
		elif s.key=="secret":
			band(.0,.0,.0,.45,.16,wall)
			band(.0,.0,.16,.29,.45,BRONZE,METAL)
			band(.0,.0,.61,.41,.092,BRASS,METAL)
			_hot(Vector3.ZERO,BRIGHT,2.23)
		elif s.key in ["chest","chest2"]:
			box(0,.33,0,1.13,.56,.73,OAK,WOOD)
			box(0,.11,0,1.18,.079,.77,BRONZE,METAL)
			box(0,.6,0,1.2,.06,.79,BRASS,METAL)
			for v in S:box(.43*v,.34,0,.088,.54,.79,BRASS,METAL)
			_hot(Vector3.ZERO,BRIGHT,2.55)
		frame=old
	for p in plan.result.traps:
		var base:=start(_at(p))
		for i in 5:box(0,.04,(i-2)*.27,1.34,.056,.217,IRON,METAL)
		for v in S:box(.74*v,.054,0,.12,.074,1.36,BRONZE,METAL)
		frame=base

# Only interactive parts move. Local pivots are at each hinge or switch.
func grille()->ArrayMesh:
	for y in [.19,1.27,2.68]:
		box(0,y,0,.136,.14,3.06,IRON,METAL)
	for i in 11:
		var z:=.29*(i-5)
		box(.0,1.44,z,.084,2.83,.078,IRON,METAL)
		rod(Vector3(0,2.74,z),Vector3(0,3.29,z),.14,BRASS,METAL,5,.0)
	for v in S:jewel(.07*v,1.27,0,.18,FIRE,GLASS)
	return finish()
func handle()->ArrayMesh:
	rod(Vector3.ZERO,Vector3(0,.73,0),.052,IRON,METAL,6)
	jewel(0,0,0,.105,BRASS)
	jewel(0,.77,0,.17,BRIGHT,LIGHT)
	return finish()
func relic()->ArrayMesh:
	for v in S:
		rod(Vector3.ZERO,Vector3(.0,.46*v,.0),.23,BRIGHT,GLASS,6,.0)
	ring(0,0,-.041,.26,.041,.26,BRASS,METAL,8)
	jewel(0,.0,.26,.096,BRIGHT,LIGHT)
	return finish()
func spikes()->ArrayMesh:
	for i in 4:
		for j in 4:
			var p:=Vector3(i*.31-.465,.048,j*.31-.465)
			rod(p,p+.33*Vector3.UP,.086,IVORY,METAL,4,.0)
	for v in S:box(.74*v,.097,0,.056,.06,1.32,Color("ff5525"),LIGHT)
	return finish()
func lid()->ArrayMesh:
	box(0,.086,.36,1.14,.186,.74,BEAM,WOOD)
	box(0,.196,.36,1.14,.103,.51,OAK,WOOD)
	for v in S:
		box(.43*v,.134,.36,.091,.26,.77,BRASS,METAL)
	box(0,.036,.75,.19,.33,.061,BRASS,METAL)
	jewel(0,.037,.79,.066,BRIGHT,LIGHT)
	return finish()

# One small linear texture for the entire floor, two texels per metre.
func bake()->ImageTexture:
	var mid:int=plan.half*2
	var span:int=2*mid
	var im:=Image.create_empty(span,span,false,Image.FORMAT_RGBA8)
	im.fill(Color(.0,.0,.0,.025))
	for p in plan.pools:
		var level:=.27
		for d in CARDINALS:
			if not plan.pools.has(p+d) and not plan.open(p+d):level-=.087
		im.fill_rect(Rect2i(p*2+Vector2i(mid-1,mid-1),Vector2i(2,2)),Color(0,0,0,maxf(level,.04)))
	for z in range(1-plan.half,plan.half):
		for x in range(1-plan.half,plan.half):
			if not plan.open(Vector2i(x,z)):continue
			for i in S:
				for j in S:
					var alpha:=.53
					if plan.open(Vector2i(x+i,z)):alpha+=.235
					if plan.open(Vector2i(x,z+j)):alpha+=.235
					im.set_pixel(mid+2*x+(i-1)*.5,mid+2*z+(j-1)*.5,Color(.0,.0,.0,alpha))
	for site in plan.result.sites:
		if site.key in ["chest","chest2","secret","relic"]:contact.append(site.pos)
	for p in contact:
		var center:Vector2=p*2.+Vector2.ONE*(mid-.5)
		for y in range(maxi(0,int(center.y)-2),mini(span,int(center.y)+4)):
			for x in range(maxi(0,int(center.x)-2),mini(span,int(center.x)+4)):
				var t:=smoothstep(.0,3.3,center.distance_to(Vector2(x,y)))
				var a:=im.get_pixel(x,y).a
				im.set_pixel(x,y,Color(.0,.0,.0,a*lerpf(.18,1.,t)))
	for source in lights:
		var center:Vector2=source[0]*2.+Vector2.ONE*(mid-.5)
		var radius:float=source[2]*2.
		var hue:Color=source[1]*source[1]
		for y in range(maxi(0,floori(center.y-radius)),mini(span,ceili(center.y+radius))):
			for x in range(maxi(0,floori(center.x-radius)),mini(span,ceili(center.x+radius))):
				var t:=1.-center.distance_to(Vector2(x,y))/radius
				if t<=.0:continue
				var c:=im.get_pixel(x,y)
				var w:=t*t*.91
				im.set_pixel(x,y,Color(c.r+hue.r*w,c.g+hue.g*w,c.b+hue.b*w,c.a))
	return ImageTexture.create_from_image(im)
