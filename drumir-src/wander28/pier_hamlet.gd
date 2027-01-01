extends RefCounted

# Сетные Дворы. The two families roofed their huts with retired fishing
# boats. Coordinates in the plan and collision list are world XZ. Meshes
# live in the shore cell, in metres relative to the landing.
const Origin=Vector2(-246,12)
const NEST=Vector2(-238,7.55)
const HUTS=[Vector2(-235.32,1.76),Vector2(-230.61,1.18)]
const NET=Vector2(-237.01,5.07)
const RACK=Vector2(-230.3,4.72)
const Geometry=preload("res://craft24/geometry.gd")
static var _models:={}
var _yard:MeshInstance3D
var _catch:MeshInstance3D
var _door:MeshInstance3D
var _relief

# Coordinates in the western beach cell, relative to its centre.
static func on_landing(p:Vector2)->bool:
	return absf(p.y-4.85)<=1.86 and p.x>=2.8 and p.x<=12.7

static func clear_at(p:Vector2)->bool:
	if p.x< -249.7 or p.x> -228.1 or p.y< -1.2 or p.y>18.:return false
	# Keep the herb border between the tracks and clear a narrow path
	# down to the landing. Do not consume a roll of the landscape RNG.
	if p.y<4.3 and p.x> -237.8:return true
	if p.y>13. and p.x< -241. and p.y<17.86:return true
	if p.distance_squared_to(NEST)<1.8:return true
	if p.distance_squared_to(Vector2(-232.22,7.08))<1.35 or p.distance_squared_to(Vector2(-231.28,7.09))<1.35:return true
	if p.y<6.1 and p.y>3.67 and (absf(p.x-NET.x)<2. or absf(p.x-RACK.x)<1.68):return true
	if p.y<8.3:return false
	return absf(p.y-(9.44-.104*(p.x+234.)))<.8 or absf(p.x+238.+.52*(p.y-9.5))<.73

func _part(parent:Node3D,material:Material,label:String)->MeshInstance3D:
	var node:=MeshInstance3D.new()
	node.name=label
	node.material_override=material
	node.visibility_range_end=48.
	parent.add_child(node)
	return node

func build(w,parent:Node3D,solid:Array,quality:int,repair:int,found:bool):
	_relief=w.scenery.relief
	_yard=_part(parent,w.places._material,"NetCourts28")
	_catch=_part(parent,w.places._material,"Catch28")
	_door=_part(parent,w.places._material,"FeatherHatch28")
	for p:Vector2 in HUTS:
		for i in 3:
			for j in 3:solid.append(Vector3(p.x+1.09*(i-1),p.y+1.08*(j-1),.82))
		solid.append(Vector3(p.x+.46,p.y+2.02,.65))
	for p:Vector2 in [NET,RACK]:
		var step:=.63 if p==NET else .49
		for i in 5:solid.append(Vector3(p.x+(i-2)*step,p.y,.34))
	solid.append(Vector3(NEST.x,NEST.y,.49))
	set_state(quality,repair,found)

func _mesh(part:int,fine:bool)->ArrayMesh:
	var key:=part+10 if fine else part
	if not _models.has(key):
		var base:=_mesh(part,false) if fine else null
		_models[key]=Yard.new().shape(_relief,part,base)
	return _models[key]

func set_state(quality:int,repair:int,found:bool,delivered:=false):
	if not is_instance_valid(_yard):return
	var fine:=quality>=2
	_yard.mesh=_mesh(0,fine)
	_door.mesh=_mesh(6 if delivered else (5 if found else 4),fine)
	_catch.visible=repair in [1,2,3]
	if _catch.visible:_catch.mesh=_mesh(repair,fine)

class Yard extends Geometry:
	const JADE=Color("197e83")
	const LAPIS=Color("267ed2")
	const OCHRE=Color("dd733b")
	const INK=Color("342e31")
	const LINEN=Color("f7dca4")
	const WICKER=Color("c69255")
	const MINT=Color("72c6b0")
	var ground

	func point(p:Vector2)->Vector3:
		return Vector3(p.x-Origin.x,ground.elevation(p),p.y-Origin.y)

	func shape(relief,part:int,base:Mesh)->ArrayMesh:
		ground=relief
		rich=base!=null
		rng.seed=28711+part
		if part==0:
			for i in 2:
				var old:=start(point(HUTS[i]))
				_house(i)
				frame=old
			var old:=start(point(NET))
			_net()
			frame=old
			start(point(RACK))
			_rack(0)
			frame=old
			start(point(NEST))
			_nest()
		elif part<4:
			start(point(RACK))
			_rack(part)
		else:
			start(point(NEST))
			_hatch(part)
		return with_lod(base,.042) if rich else finish()

	func _house(i:int):
		var coat:=JADE if i==0 else OCHRE
		var deck:=.54 if i==0 else .41
		var h:=2.09 if i==0 else 1.92
		# Stilted sills over the slope, an inset door and three steps.
		for s:float in S:
			for j in 3:
				band(1.57*s,(j-1)*1.59,-.58,.145,deck+.64,BEAM,WOOD,7)
			box(1.61*s,deck-.07,0.,.17,.22,3.68,OAK,WOOD)
			box(0.,deck-.07,1.62*s,3.66,.22,.18,BEAM,WOOD)
		for j in 3:
			var dz:=2.46-.282*j
			var top:=deck+.042-(2-j)*.126
			box(.46,top-.328,dz,1.06,.62,.28,BEAM,WOOD)
			box(.46,top,dz,1.24,.093,.337,OAK,WOOD)
		var old:=start(U*deck)
		box(0.,h*.5,0.,3.41,h,3.36,LINEN if i==0 else Color("dfbd88"),STONE)
		for side:float in S:
			for end:float in S:
				box(side*1.68,h*.5,end*1.66,.19,h,.21,BEAM,WOOD)
			box(1.72*side,.22,0.,.15,.37,3.41,coat,WOOD)
			box(0.,.22,1.71*side,3.41,.37,.14,coat,WOOD)
			box(0.,h-.05,1.733*side,3.61,.172,.19,BEAM,WOOD)
			var prev:=start(Vector3(1.716*side,1.21,0.),side*PI*.5)
			_window(coat)
			frame=prev
		var door:=start(Vector3(.46,0.,1.734))
		box(0.,.923,.0,1.12,1.868,.164,BEAM,WOOD)
		for j in 6:box((j-2.5)*.15,.862,.093,.141,1.69,.06,vary(coat),WOOD)
		for y in [.33,1.43]:
			box(0.,y,.126,.91,.093,.052,IRON,METAL)
			for s:float in S:jewel(s*.33,y,.157,.036,BRASS)
		jewel(.29,.89,.162,.067,BRASS)
		frame=door
		var front:=start(Vector3(-.89,1.22,1.72))
		_window(coat)
		frame=front
		# One household mends oars, the other smokes fish.
		if i==0:
			for s:float in S:
				var heel:=Vector3(1.22,.046,1.87)
				var handle:=Vector3(1.251+.367*s,1.735,1.87)
				rod(heel,handle,.044,BEAM,WOOD,7)
				stem([heel,heel.lerp(handle,.11),heel.lerp(handle,.31),heel.lerp(handle,.42)],[.082,.107,.098,.041],OCHRE,WOOD,7)
				jewel(handle.x,handle.y,handle.z,.067,JADE,WOOD)
		else:
			box(1.396,2.073,.95,.411,2.846,.54,Color("cd9c7a"))
			box(1.396,3.558,.95,.541,.18,.641,BEAM)
			box(1.396,3.66,.95,.31,.04,.411,INK)
		start(U*h)
		_roof(coat)
		frame=old

	func _window(coat:Color):
		box(0.,0.,0.,.879,1.02,.129,BEAM,WOOD)
		box(0.,0.,.075,.73,.83,.04,LINEN,GLASS)
		box(0.,0.,.099,.053,.871,.043,BEAM,WOOD)
		box(0.,0.,.102,.744,.063,.048,BEAM,WOOD)
		box(0.,-.486,.056,1.09,.097,.239,OAK,WOOD)
		for s:float in S:
			box(s*.592,0.,.005,.25,.95,.063,coat,WOOD)
			if rich:
				for y:float in S:box(s*.592,y*.304,.05,.247,.046,.04,LINEN,WOOD)

	# Clinker-built hulls with a raised stem and projecting keel. The
	# bands narrow near the keel and bow up at both gable ends.
	func _hull(t:float,z:float,s:float)->Vector3:
		return Vector3(s*(.074+2.046*cos(t*PI*.5)),1.415*sin(t*1.43)+.18*z*z,2.12*z)

	func _roof(coat:Color):
		var rows:=9 if rich else 5
		var cols:=9 if rich else 4
		for s:float in S:
			for j in rows:
				var a:=j/float(rows)
				var b:=(j+1.)/rows
				var tint:=vary(coat if j==0 or j==rows-1 else (LINEN if j==1 else OAK))
				for k in cols:
					var z:=-1.+k*2./cols
					var v:=-1.+(k+1)*2./cols
					var p:=_hull(a,z,s)
					var q:=_hull(a,v,s)
					var r:=_hull(b,v,s)
					var u:=_hull(b,z,s)
					var lip:=(X*s*cos(a*PI*.5)+U*sin(a*PI*.5))*(.056 if rich else .0)
					face([p+lip,q+lip,r,u] if s<0. else [u,r,q+lip,p+lip],tint,WOOD)
					if rich:face([p,q,q+lip,p+lip],tint*.54,WOOD)
			for end:float in S:
				for j in rows:
					var a:=_hull(j/float(rows),end,s)
					var b:=_hull((j+1.)/rows,end,s)
					var low:=Vector3(0.,-.145,2.12*end)
					face([low,a,b] if s*end>0. else [low,b,a],OAK,WOOD)
					rod(a,b,.098,coat,WOOD,6)
					if rich:jewel(a.x,a.y,a.z+end*.09,.033,BRASS)
				if s>0.:box(0.,.0,1.93*end,3.86,.21,.53,BEAM,WOOD)
				rod(Vector3(0.,.12,2.18*end),Vector3(s*.79,.92,2.18*end),.061,LINEN,WOOD)
		for k in cols:
			var z:=-1.+k*2./cols
			var v:=-1.+(k+1)*2./cols
			var p:=_hull(1.,z,0.)
			var q:=_hull(1.,v,0.)
			rod(p,q,.151,BEAM,WOOD,7)
		for end:float in S:
			var keel:=_hull(1.,end,0.)
			var bow:=keel+Vector3(0.,.417,.354*end)
			rod(Vector3(0.,-.16,2.21*end),keel,.121,BEAM,WOOD,6)
			rod(keel,bow,.153,coat,WOOD,7,.092)
			jewel(bow.x,bow.y,bow.z,.116,BRASS)
			if coat==JADE:
				trim(0.,.719,2.34*end,.64,.76,BRASS)
			else:
				var p:=Vector3(0.,.726,2.32*end)
				var tail:=p-.364*X
				for s:float in S:
					var edge:=p+.173*U*s
					face([tail,p+.403*X,edge],MINT if s<0. else LINEN,WOOD)
					face([tail+.143*X,tail-.18*X+U*.21*s,tail-.138*X],JADE,WOOD)
				jewel(.178,.749,2.34*end,.049,INK)

	func _knot(t:float,d:float)->Vector3:
		var sag:=4.*t*(1.-t)
		return Vector3((t-.5)*2.48,1.85-.31*t-.36*sag-.87*d,.09*sag+.081*sin(d*PI*1.54))

	func _net():
		for s:float in S:
			var h:=1.86 if s<0. else 1.55
			band(1.25*s,0.,-.61,.081,h+.776,BEAM,WOOD,7)
			band(1.25*s,0.,h-.09,.098,.138,LINEN,WOOD,7)
		var count:=12 if rich else 8
		var depth:=6 if rich else 4
		for i in count:
			var t:=i/float(count)
			var v:=(i+1.)/count
			var p:=_knot(t,0.)
			rod(p,_knot(v,0.),.033,LINEN,WOOD,5)
			if i%2==0:jewel(p.x,p.y,p.z,.094,OCHRE if i%4==0 else IVORY,WOOD)
			rod(_knot(t,1.),_knot(v,1.),.022,INK,WOOD)
			for j in depth:
				var u:=j/float(depth)
				var d:=(j+1.)/depth
				rod(_knot(t,u),_knot(v,d),.015,LINEN,WOOD)
				rod(_knot(v,u),_knot(t,d),.014,WICKER,WOOD)

	func _fish():
		var spine:=PackedVector3Array([U*-.06,-U*.21,-U*.417,-U*.512])
		stem(spine,[.014,.113,.083,.0],MINT,METAL,8)
		for s:float in S:
			face([U*-.047,U*-.208,X*s*.097],OCHRE,CLOTH)
			face([-U*.22,-U*.324,X*s*.178-U*.18],LINEN,CLOTH)
			jewel(.058*s,-.412,.047,.017,INK)
		if rich:
			for j in 3:
				var p:=X*(j-1)*.048
				rod(p+Z*.099-U*.221,p+Z*.097-U*.339,.009,IVORY,METAL)

	func _rack(route:int):
		if route==0:
			for s:float in S:
				band(s*.972,.0,-.38,.092,2.24,BEAM,WOOD,7)
				band(s*.972,.0,1.67,.114,.114,LINEN,WOOD,7)
				rod(Vector3(.974*s,1.191,.0),Vector3(.54*s,1.704,0.),.052,OAK,WOOD)
			rod(Vector3(-1.14,1.73,0.),Vector3(1.14,1.73,0.),.072,OAK,WOOD,6)
			barrel(-.553,0.,-.103,.82)
			barrel(-.087,0.,-.097,.65)
			return
		# A different line now occupies the bare rack for each repair.
		for i in 5:
			var old:=start(Vector3(.36*(i-2),1.72,.03),sin(i*7.1)*.51)
			var h:=.2+.14*sin(i*4.)
			rod(Vector3.ZERO,-U*(h+.12),.018,LINEN,WOOD)
			frame.origin-=U*h
			if route==1:
				flag(0.,-.099,0.,.267,.81,JADE if i%2==0 else IVORY)
			elif route==2:
				rod(-U*.077,-U*.57,.051,OCHRE,METAL,7,.031)
				band(0.,0.,-.17,.097,.077,BRASS,METAL)
				rod(-U*.57,-U*.671,.031,BRASS,METAL,7,.0)
			else:_fish()
			frame=old

	func _nest():
		band(0.,0.,-.233,.183,2.88,BEAM,WOOD,9)
		for y in [.12,.61,1.766,2.29]:
			band(0.,0.,y,.218,.08,BRONZE,METAL)
			band(0.,0.,y+.08,.221,.024,BRASS,METAL)
		for s:float in S:
			rod(Vector3(0.,1.891,0.),Vector3(s*.466,2.56,.0),.059,OAK,WOOD,6)
			rod(Vector3(0.,.712,0.),Vector3(.407*s,-.229,.0),.077,BEAM,WOOD,7,.11)
		# Woven willow, loose twigs, a hollow centre and three blue eggs.
		band(0.,0.,2.542,.571,.071,BEAM,WOOD,9)
		ring(0.,0.,2.595,.434,2.927,.649,OAK,WOOD,13)
		ring(0.,0.,2.927,.649,2.763,.411,WICKER,WOOD,13)
		band(0.,0.,2.721,.447,.048,INK,WOOD)
		for j in (5 if rich else 3):
			var y:=2.627+j*(.076 if rich else .135)
			var r:=.473+.62*(y-2.627)
			for i in 11:
				var a:=TAU*i/11.+j*.22
				var b:=a+.656
				var p:=polar(0.,y+.039*cos(a*6.),0.,r,a)
				var q:=polar(0.,y+.061*sin(b*4.2),0.,r+.078,b)
				rod(p,q,.043,vary(WICKER,.63,1.26),WOOD,4,.02)
		for i in 3:
			var p:=polar(0.,2.865,0.,.156,TAU*i/3.)
			stone(p,Vector3(.124,.156,.116),MINT,GLASS,8,.018)
		for s:float in S:
			var a:=Vector3(.423,2.617,.404)
			var b:=Vector3(.431+s*.093,2.517,.441)
			var c:=Vector3(.654+s*.233,2.11+s*.112,.429)
			var d:=Vector3(.92+s*.251,2.146+s*.166,.343)
			var ends:=[a,b,c,d]
			for j in 3:
				var p:Vector3=ends[j]
				var q:Vector3=ends[j+1]
				var v:=(q-p).cross(Z).normalized()*.067
				face([p-v,q-v,q+v,p+v],LAPIS,CLOTH)
		jewel(.423,2.617,.417,.133,LAPIS,CLOTH)
		# The hatch is accessible without crossing the rim of the post.
		box(0.,1.16,.17,.827,.696,.079,INK,WOOD)
		for s:float in S:
			box(.386*s,1.16,.311,.07,.716,.267,OAK,WOOD)
			box(0.,1.16+.33*s,.314,.886,.068,.371,BEAM,WOOD)
			box(0.,1.16+.33*s,.502,.89,.02,.024,BRASS,METAL)

	func _hatch(part:int):
		var old:=start(Vector3(-.356,1.16,.459),-1.98 if part>4 else .0)
		for i in 5:box(.071+i*.142,0.,0.,.138,.58,.046,vary(JADE),WOOD)
		for s:float in S:
			box(.354,.246*s,.029,.723,.047,.036,BRONZE,METAL)
			for x in [.034,.67]:jewel(x,s*.246,.049,.024,BRASS)
		jewel(.627,0.,.031,.044,BRASS)
		var shaft:=Vector3(.17,-.213,.037)
		var tip:=Vector3(.51,.214,.037)
		var rib:=Vector3(-.082,.065,0.)
		rod(shaft,tip,.013,LINEN,METAL)
		for s:float in S:
			for i in 5:
				var t:=.18+.134*i
				var a:=shaft.lerp(tip,t)
				face([a,a+rib*s*sin(t*PI)+U*.042,shaft.lerp(tip,t+.18)],IVORY,METAL)
		frame=old
		if part!=5:return
		# The other carved swallow is tucked beside a rolled letter.
		band(.106,.364,.858,.114,.046,BEAM,WOOD,11)
		var p:=Vector3(.106,.984,.364)
		stone(p,Vector3(.149,.089,.073),WICKER,WOOD,10,.022)
		stone(p+Vector3(.099,.091,0.),Vector3(.067,.061,.057),LINEN,WOOD,9,.014)
		jewel(.231,1.088,.408,.013,INK)
		rod(Vector3(.258,1.072,.364),Vector3(.327,1.057,.364),.027,OCHRE,WOOD,5,.0)
		for s:float in S:
			stem([p-X*.093,p-X*.157,p-X*.24+U*s*.064],[.036,.031,.002],OCHRE,WOOD,6)
			var v:=p+Z*.071*s
			var edge:=v+Vector3(-.055-.039*s,.141,.023*s)
			var wingtip:=edge+Vector3(-.078,.068,.0)
			stem([v,edge,wingtip],[.038,.029,.002],LINEN,WOOD,7)
			var stripe:=Z*.032*s
			stem([v+stripe,edge+stripe,wingtip],[.014,.01,.002],LAPIS,WOOD,6)
		var prev:=start(Vector3(-.251,.861,.35))
		frame.basis=frame.basis.rotated(Z,-.113)
		band(0.,0.,0.,.079,.463,IVORY,WOOD,11)
		band(0.,0.,.462,.05,.004,INK,WOOD,11)
		band(0.,0.,.189,.085,.065,OCHRE,WOOD,11)
		jewel(.0,.217,.081,.044,ROSE)
		frame=prev
