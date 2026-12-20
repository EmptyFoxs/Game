extends "res://districts/landmarks.gd"

const Design=preload("res://districts/patterns.gd")
var school:String
var court:String
var threshold:String
var aura:Color
var afar:String

func build(palette:int,theme:String,kind:String)->ArrayMesh:
	var style:Array=Design.STYLES[province]
	school=style[0]
	court=style[1]
	threshold=style[2]
	aura=Color(style[3])
	afar=style[4]
	return super.build(palette,theme,kind)

# A mosaic fits in a single indexed mesh. Its layered surfaces are kept
# strictly between the street and the stone pedestal of the story object.
func _inlay(points:PackedVector3Array,c:Color,m:int):
	# A tessera appears on both sides of a mirrored pattern. Always use
	# the upper face to keep the stone under identical directional light.
	if (points[1]-points[0]).cross(points[2]-points[0]).y<0.:
		points.reverse()
	face(points,c,m)

func _slab(a:float,b:float,r:float,h:float,y:float,c:Color,m:=STONE):
	_inlay([polar(0,y,0,r,a),polar(0,y,0,r,b),polar(0,y,0,h,b),polar(0,y,0,h,a)],c,m)

func _border(r:float,w:float,y:float,c:Color,sides:=40,m:=METAL,rot:=0.):
	for i in sides:
		var a:=rot+i*TAU/sides
		_slab(a,a+TAU/sides,r,r+w,y,c,m)

func _medallion(p:Vector3,r:float,c:Color,m:=METAL,n:=12):
	for i in n:
		_inlay([p,polar(p.x,p.y,p.z,r,i*TAU/n),polar(p.x,p.y,p.z,r,(i+1)*TAU/n)],c,m)

func _ray(a:float,r:float,h:float,w:float,y:float,c:Color,d:Color,m:=METAL):
	var tail:=polar(0,y,0,r,a)
	var tip:=polar(0,y,0,h,a)
	var mid:=tail.lerp(tip,.411)
	var axis:=Vector3(cos(a),0,-sin(a))*w
	_inlay([tail,mid-axis,tip],c,m)
	_inlay([tail,tip,mid+axis],d,m)

func _plinth(r:float,c:Color,sides:=48,turn:=0.):
	_medallion(Vector3.UP*.009,r,c.darkened(.636),STONE,sides)
	for j in 4:
		var count:=sides if sides<16 else 14+j*6
		for i in count:
			var a:=turn+TAU*(i+.33*(j%2))/count
			var outer:=1.219+(j+1)*(r-1.219)/4.
			var inner:=1.219+j*(r-1.219)/4.
			_slab(a,a+TAU/count-.006,inner+.032,outer,.014,vary(c,.816,1.02))
	_border(r-.082,.087,.021,BRASS,sides,METAL,turn)

func _square():
	match court:
		"iris","lotus","paw":_floral()
		"deck","compass":_docks()
		"kilim","hide":_rugs()
		"rings":_stepping_stones()
		"spine","broken":_fracture()
		"iron","cog","clock":_gearwork()
		"flake","quartz":_frostwork()
		"eclipse","vault","altar","fissure":_sigil()
		"step":_terrace()
	# Narrow beads of light read as an inspection point even on a small screen.
	for i in 12:_medallion(polar(0,.044,0,1.341,TAU*i/12.),.037,aura,GLASS,5)

func _floral():
	var lily:=court=="lotus"
	var paws:=court=="paw"
	var n:=8 if paws else (12 if lily else 10)
	var r:=4.77 if lily else 4.36
	_plinth(r,roof.lerp(IVORY,.511),n)
	for i in n:
		var a:=(i+.5)*TAU/n
		var point:=polar(0,.026,0,r-.424,a)
		if paws:
			_medallion(polar(0,.026,0,2.833,a),.436,roof,STONE)
			for k in 4:
				var p:=polar(0,.026,0,3.546-.145*absf(1.5-k),a+(k-1.5)*.11)
				_medallion(p,.153,cloth,STONE)
			_ray(a+PI/n,1.693,4.097,.098,.027,BRASS,IVORY)
		else:
			var p:=polar(0,.027,0,1.427,a)
			var q:=polar(0,.027,0,2.731,a)
			var v:=Vector3(cos(a),0,-sin(a))
			for s in S:
				var off:Vector3=v*s
				var c:=cloth if s<0. else cloth.lightened(.162)
				if lily and i%2==0:c=Color("cb777e") if s<0. else Color("f5b0aa")
				_inlay([p,q+off*.537,point,q],c,STONE)
				_inlay([p,q+off*.627,q+off*.537],BRASS,METAL)
				_inlay([q+off*.627,point,q+off*.537],BRASS,METAL)
			_ray(a,1.537,3.668,.079,.031,IVORY,BRASS)
			_medallion(point+Vector3.UP*.007,.115,aura,GLASS,8)
		# Scalloped edges are part of the plaza, never a collider.
		for j in 6:
			var b:=a-PI/n+j*TAU/(n*6)
			var t:=float(j)/6.
			var x:=r+.692*sin(t*PI)
			var y:=r+.692*sin((t+1./6.)*PI)
			_inlay([polar(0,.018,0,r-.156,b),polar(0,.018,0,x,b),polar(0,.018,0,y,b+TAU/(n*6)),polar(0,.018,0,r-.156,b+TAU/(n*6))],vary(wall),STONE)
	_border(1.451,.118,.035,BRASS)

func _docks():
	for i in 17:
		var z:=(i-8.)*.543
		var w:=8.79-2.*maxf(0.,absf(z)-2.4)
		var c:=vary(OAK,.667,.982)
		box(0,-.038,z,w,.108,.517,c,WOOD)
		for s in S:
			var p:=Vector3(s*(w*.5-.174),.026,z)
			_medallion(p,.061,IRON,METAL,6)
	for s in S:
		box(2.346*s,.022,0,.112,.017,9.23,BRONZE,METAL)
		box(0,.022,2.346*s,8.739,.017,.127,BRONZE,METAL)
	var n:=16 if court=="compass" else 8
	for i in n:
		var a:=TAU*i/n
		_ray(a,1.231,3.971 if i%2==0 else 2.691,.223,.037,IVORY,cloth)
	_border(3.393,.082,.041,BRASS)
	_border(1.629,.061,.041,BRASS)

func _rugs():
	for i in 4:
		var a:=PI*.5*i+.242
		var old:=start(Vector3.ZERO,a)
		for j in 7:
			var w:=2.143 if court=="kilim" else 1.736-.073*j
			var z:=1.562+j*.523
			box(0,.014,z,w,.022,.521,vary(cloth,.738,1.061),STONE)
			for s in S:
				box((w*.5-.109)*s,.027,z,.057,.006,.531,BRASS,METAL)
				var p:=Vector3(0,.032,z-.22)
				var q:=Vector3(0,.032,z+.22)
				_inlay([p,Vector3(.32*s,.032,z),q],IVORY if j%2==0 else roof,STONE)
		for j in 12:box((j-5.5)*.111,.012,4.994,.043,.019,.137,IVORY,WOOD)
		frame=old
	_border(1.156,.412,.035,OAK,16,WOOD)

func _stepping_stones():
	for i in 4:
		for j in 6:
			var a:=PI*.5*i+(j-2.5)*.154
			var p:=polar(0,.015,0,2.173+j*.49,a)
			_medallion(p,.693,vary(OAK,.634,.987),WOOD,10)
			var old:=start(p)
			for r in [.227,.492,.607]:_border(r,.031,.011,BEAM,10,WOOD)
			frame=old
	_border(1.213,.311,.019,BRONZE,16,WOOD)

func _fracture():
	var bone:=court=="spine"
	var n:=16 if bone else 11
	for i in n:
		var a:=i*TAU/n
		var count:=rng.randi_range(3,6)
		for j in count:
			var r:=1.416+j*.632
			if not bone and rng.randf()<.17:continue
			var clip:=.092 if bone else rng.randf_range(.017,.113)
			_slab(a+clip,a+TAU/n-clip,r,r+.568,.018,vary(IVORY if bone else wall,.581,.925))
			if bone:
				var mid:=a+PI/n
				_ray(mid,r-.139,r+.572,.089,.023,SOOT,BRONZE)
	if bone:_border(1.647,.122,.027,IVORY,32,STONE)

func _gearwork():
	var n:=24 if court=="clock" else 16
	var r:=3.65
	_plinth(r,STONE_GREY.darkened(.189),n)
	for i in n:
		var a:=TAU*i/n
		_slab(a-.079,a+.079,r-.216,r+.486,.023,BRONZE,METAL)
		_slab(a-.063,a+.063,r+.067,r+.394,.027,BRASS,METAL)
		_slab(a-.057,a+.057,1.473,r-.297,.023,IRON,METAL)
		if i%2==0:_medallion(polar(0,.032,0,r-.476,a),.104,BRASS,METAL,6)
	_border(r-.237,.171,.033,BRASS,n)
	_border(1.869,.104,.033,BRASS,n)
	if court=="clock":
		for a in [1.73,3.81]:_ray(a,1.268,3.591,.131,.041,BRASS,IVORY)
	elif court=="iron":
		for i in 4:
			var old:=start(Vector3.ZERO,i*PI*.5)
			for j in 13:box(0,.021,3.5+j*.138,.167,.021,.081,IRON,METAL)
			frame=old

func _frostwork():
	var n:=6 if court=="flake" else 8
	_plinth(3.129,roof,n)
	for i in n:
		var a:=i*TAU/n
		var old:=start(Vector3.ZERO,a)
		_ray(0,1.222,5.398,.295,.026,IVORY,aura)
		_ray(PI/n,1.232,3.918,.484,.026,cloth,roof)
		_ray(PI/n,1.572,3.146,.146,.034,aura,IVORY)
		for j in 3:
			var z:=2.61+.616*j
			for s in S:
				_inlay([Vector3(0,.027,z),Vector3((1.393-.228*j)*s,.027,z+.964),Vector3(s*.191,.027,z+.384)],SNOW,STONE)
		frame=old
	_border(1.53,.074,.036,aura,24,GLASS)

func _sigil():
	var n:int={"eclipse":12,"vault":8,"altar":6,"fissure":5}[court]
	_plinth(4.427,roof.darkened(.082),40)
	var glow:=aura.darkened(.14)
	for i in n:
		var a:=i*TAU/n
		var b:=a+TAU*(2 if n==5 else 1)/n
		var p:=polar(0,.027,0,3.572,a)
		var q:=polar(0,.027,0,3.572,b)
		_inlay([p,p*.936,q*.936,q],BRONZE,METAL)
		_ray(a,1.491,3.802,.351,.023,cloth,roof)
		_ray(a,1.713,3.516,.064,.03,glow,BRASS,GLASS)
		_medallion(polar(0,.03,0,3.969,a),.139,glow,GLASS,8)
		if court=="fissure":
			for j in 5:
				var t:=TAU*(i+j*.172)/n
				var v:=polar(0,.028,0,3.966,t)
				var w:=polar(0,.028,0,5.416,t+.064)
				_inlay([v,w,v+Vector3(.157,0,.089)],aura,GLASS)
	for r in [1.596,3.688,4.212]:_border(r,.059,.034,BRASS)
	for i in 72:
		var a:=TAU*i/72
		_slab(a,a+.024,3.817,3.987 if i%2 else 4.108,.028,BRASS,METAL)

func _terrace():
	for i in 7:
		var w:=1.219+.497*i
		for j in 4:
			var old:=start(Vector3.ZERO,PI*.5*j)
			_inlay([Vector3(-w,.019,w),Vector3(w,.019,w),Vector3(w+.467,.019,w+.467),Vector3(-w-.467,.019,w+.467)],vary(wall if i%2 else roof),STONE)
			for k in 3:
				var x:=(k-1.)*w*.754
				box(x,.024,w+.24,.297,.009,.256,BRASS,METAL)
				box(x,.033,w+.24,.141,.007,.117,cloth,STONE)
			frame=old

func _gate():
	# All gates share the same 2.284 m aperture for the animated surface.
	# Surrounds fit the original collider and keep the hero's approach free.
	var core:=Vector3(0,1.505,0)
	var metal:=threshold in ["anchor","lintel"]
	var n:=12 if threshold=="shard" else 32
	box(0,.073,0,3.669,.141,1.413,wall)
	box(0,.18,0,3.342,.116,1.148,BRONZE,METAL)
	for i in n:
		var a:=TAU*i/n
		var b:=TAU*(i+1)/n
		var u:=Vector3(sin(a),cos(a),0)
		var v:=Vector3(sin(b),cos(b),0)
		rod(core+u*1.214,core+v*1.214,.118,BRONZE if i%2 else roof,METAL if metal else STONE,6)
		rod(core+u*1.137,core+v*1.137,.044,aura,GLASS,5)
		if i%2==0:
			var p:=core+u*1.224+Vector3.BACK*.108
			jewel(p.x,p.y,p.z,.074,BRASS)
		if threshold=="shard" and i not in [5,6,7]:
			var p:=core+u*1.238
			var h:=.673 if i%3==0 else .449
			rod(p,p+u*h,.194,aura,GLASS,5,.008)
	for s in S:
		var x:float=1.479*s
		band(x,0,.131,.346,.283,wall,STONE,8)
		band(x,0,.412,.357,.066,BRASS,METAL,8)
		match threshold:
			"shard":
				rod(Vector3(x,.46,0),Vector3(x,.91,0),.204,roof,METAL,6,.128)
				for i in 3:
					var v:=Vector3(x,.969+.267*i,0)
					jewel(v.x,v.y,v.z,.177,light,GLASS)
			"leaf","root":
				var p:=Vector3(x,.388,0)
				for i in 10:
					var a:=i*.158
					var q:=Vector3(s*(1.71*cos(a)+.082*sin(i*1.972)),1.413+1.663*sin(a),.108*sin(i*1.182))
					rod(p,q,.107,BEAM if threshold=="root" else BRASS,WOOD if threshold=="root" else METAL,6)
					if i%2==0:
						var tip:=q+Vector3(s*.326,.36,.113)
						face([q,tip+Vector3(-.311*s,-.056,0),tip,tip+Vector3(.021*s,-.211,0)],PINE,CLOTH)
						jewel(q.x,q.y,q.z+.143,.123,Color("f796c7") if province==24 else aura,GLASS)
					p=q
			"lintel":
				band(x,0,.457,.217,2.573,wall,STONE,8)
				for y in [.571,2.622,2.843]:
					band(x,0,y,.301,.148,BRASS,METAL,8)
			"claw","bone","fang":
				var color:=IVORY if threshold=="bone" else (SNOW if threshold=="fang" else SOOT)
				rod(Vector3(x,.474,0),Vector3(x*1.137,1.781,0),.307,color,STONE,6,.237)
				rod(Vector3(x*1.137,1.781,0),Vector3(x*.936,2.731,0),.242,color,STONE,6,.132)
				rod(Vector3(x*.936,2.731,0),Vector3(x*.563,3.391,0),.134,color,STONE,6,.013)
				for i in 3:jewel(x*1.092,1.179+i*.47,.224,.128,aura,GLASS)
			"anchor":
				band(x,0,.384,.168,2.359,BEAM,WOOD,8)
				for j in 3:band(x,0,.526+j*.886,.221,.112,BRASS,METAL,8)
				lantern(x,0,2.659,.476)
				_wheel(Vector3(x,1.039,.213),.383)
	if threshold=="lintel":
		box(0,3.096,0,3.867,.218,.776,wall)
		box(0,3.264,0,4.027,.11,.876,BRASS,METAL)
		if school in ["terrace","pagoda","caravan"]:_roof(2.093,.736,3.319,.561)
	else:jewel(0,2.951,0,.226,aura,GLASS)

func _desk():
	super._desk()
	if school in ["camp","caravan","pier","garden","court","terrace"]:
		# Rolled awning behind the chronicler, open on the player's side.
		for s in S:box(1.11*s,1.307,-.81,.092,2.619,.117,BEAM,WOOD)
		for j in 8:
			var x:=-1.263+.316*j
			var c:=IVORY if j%2==0 else cloth
			face([Vector3(x,2.681,-.886),Vector3(x+.315,2.681,-.886),Vector3(x+.315,2.481,-.222),Vector3(x,2.481,-.222)],c,CLOTH)
			face([Vector3(x,2.481,-.222),Vector3(x+.315,2.481,-.222),Vector3(x+.158,2.235,-.219)],c,CLOTH)
	elif school in ["prism","spire","chapel","infernal"]:
		for s in S:
			band(s*1.069,-.67,0,.145,1.657,BRONZE,METAL,7)
			jewel(1.069*s,1.895,-.67,.158,aura,GLASS)
	elif school in ["grove","lodge"]:
		for s in S:
			ring(1.011*s,-.641,0,.121,.546,.244,OAK,STONE,8)
			for i in 3:_spray(Vector3(1.011*s,.532,-.641),i*1.892,PINE)
