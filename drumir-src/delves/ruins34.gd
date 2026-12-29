extends "res://delves/depths34.gd"

# Outdoor details continue along the two edges of the stair. The centre
# stays clear for travel. Only the far wall's moving part needs a second draw.
const W2=[2,3,5,6,8,9]
const BASALT=Color("4e4d5b")
const VERTEBRA=Color("dcd0ad")
const PLASTER=Color("cebda1")
const ANCIENT=Color("a44f37")
const COPPER=Color("ba7b43")
const PATINA=Color("468582")
const MOSS=Color("698132")
const TORCH=Color("c97537")
const CEDAR=Color("724732")
const SLATE=Color("46566b")
const CHALK=Color("a8b2ac")
const LILAC=Color("8279be")
const BLUEBERRY=Color("545097")
const SALT=Color("d2dacb")
const BRINE=Color("376271")
var pad_count:=0
var crust:=false
var pigment:Color
var worn:Color

func compose(plan,detail:int)->ArrayMesh:
	region=plan.region_id
	stage=3 if plan.result.layout==plan.Vault.ID else plan.floor_id
	grade=detail
	rich=grade==3
	sides=[0,6,8,12][grade]
	var group:int=W2.find(region)
	pigment=[VERTEBRA,PLASTER,MOSS,LILAC,BLUEBERRY,SALT][group]
	worn=[BASALT,ANCIENT,CEDAR,SLATE,PINE,BRINE][group]
	crust=plan.natural
	rng.seed=340320+plan.seed_value
	var lever:=Vector2.ZERO
	for obj in plan.result.sites:
		if obj.key=="secret":lever=obj.pos
	backing=_mount(plan,lever,Vector3.INF)
	entrance=_mount(plan,plan.result.start,backing.origin)
	var offset:=.206 if crust else .064
	if backing!=Transform3D.IDENTITY:
		backing=backing.translated_local(Z*offset)
		frame=backing
		_bed()
		match region:
			2:_ossuary()
			3:_forum()
			5:_castle()
			6:_bellpit()
			8:_forest()
			9:_marsh()
	if entrance!=Transform3D.IDENTITY:
		entrance=entrance.translated_local(Z*offset)
		frame=entrance
		_bed()
		_surface()
	_stair(plan,lever)
	_verges(plan)
	return finish()

func _bed():
	ashlar(Vector3(0,-.106,-.212),Vector3(1.472,.215,.416),.052,worn,TILE)
	if crust:
		for j in 5:
			var p:=Vector3((j-2)*.55,.123,-.044)
			stone(p,Vector3(.321,.181,.172),vary(worn),TILE,sides)

func _stair(plan,lever:Vector2):
	var origin:Vector2=plan.result.start
	for side:float in S:
		# Keep references to the landing carvings already in mason.gd.
		# A canvas edge or worn rim sits outside the existing central inlay.
		var pos:=origin+Vector2(2*side,-2)
		if plan.open(Vector2i(pos)):
			frame=Transform3D(Basis.IDENTITY,_xyz(pos,.029))
			pad_count+=1
			var count:=14 if grade==1 else 20
			for j in count:
				if (j+stage)%8==0:continue
				var a:=TAU*j/count
				var b:=TAU*(j+1)/count-.019
				var size:=.972-.092*absf(sin(3.*a))
				var p:=polar(0,0,0,.72,a)
				var q:=polar(0,0,0,.72,b)
				var u:=polar(0,.012,0,size,a)
				var v:=polar(0,.012,0,size,b)
				face([p,q,v,u],vary(pigment if j%4==0 else worn),CLOTH)
				if j%3==0:
					var m:=(p+q+u+v)*.25+U*.023
					var n:=(q-p)*.32
					var d:=(u-p)*.405
					face([m-n,m+d,m+n,m-d],BRASS,METAL)
		for i in 7:
			var delta:=Vector2(side*(1.527+.133*sin(i*1.14)),.84-i*.487)
			if not plan.open(Vector2i((origin+delta).round())):continue
			frame=Transform3D(Basis(U,side*(.12*i-.53)),_xyz(origin+delta,.053))
			match region:
				2:
					var v:=Vector3(.068*side,0,.051)
					rod(-v,v,.046,VERTEBRA,CLOTH,6)
					jewel(v.x,.015,v.z,.062,VERTEBRA,CLOTH)
				3:
					box(0,0,0,.354,.032,.389,PLASTER if i%3 else ANCIENT,TILE)
					box(.075*side,.021,0,.051,.014,.39,COPPER,METAL)
					if i%3==0:box(0,.029,0,.168,.017,.059,PATINA,GLASS)
				5:
					for j in 3:_fallen(Vector3(.075*j,0,0),.251+j*.037,i+j,MOSS)
				6:
					face([X*.26,Z*.217,-X*.237,-Z*.168],vary(BRINE),GLASS)
					for k in 3:rod(X*.1*k,Z*.109+X*.1*k,.016,CHALK,TILE)
				8:
					# Alternating pawprints lead past the two existing landmarks.
					band(0,0,-.021,.083,.01,BARK,CLOTH,7)
					for k in 3:band(.07*(k-1),-.107,-.015,.033,.016,BARK,CLOTH,6)
				9:
					box(0,-.017,0,.568,.063,.408,vary(CEDAR),WOOD)
					for s:float in S:
						band(.22*s,0,.014,.034,.019,IRON,METAL,6)
						if rich:box(.269*s,.022,.073,.053,.015,.189,SALT,CLOTH)
	# A matching thread of colour beside the switch, outside the handle.
	frame=Transform3D(Basis.IDENTITY,_xyz(lever,.046))
	for side:float in S:
		for i in 4+stage:
			var c:=Vector3(side*(.73+.054*i),0,.413-i*.157)
			face([c-X*.111,c-Z*.065,c+X*.122,c+Z*.066],pigment if i%2 else worn,GLASS)

func _fallen(p:Vector3,r:float,k:int,c:Color):
	var d:=Vector3(cos(k*2.13),.065,sin(k*2.13))*r
	var tangent:=d.cross(U)*.266
	var tip:=p+d
	var ridge:=p+d*.531+U*.023
	for s:float in S:
		var e:=p+d*.434+tangent*s
		face([p,ridge,e],c,CLOTH)
		face([ridge,tip,e],c.lightened(.136),CLOTH)

func _verges(plan):
	var strips:=[]
	for z in range(-plan.half+1,plan.half):
		for x in range(-plan.half+1,plan.half):
			var p:=Vector2i(x,z)
			if not plan.open(p):continue
			for d:Vector2i in [Vector2i.UP,Vector2i.LEFT,Vector2i.RIGHT,Vector2i.DOWN]:
				if plan.open(p+d):continue
				strips.append([p,d])
				break
	var count:=mini(strips.size(),[0,12,22,35][grade])
	for j in count:
		var line:Array=strips[(j*strips.size()/count+plan.seed_value)%strips.size()]
		var inward:Vector2=-Vector2(line[1])
		var p:=Vector2(line[0])-inward*.371
		frame=Transform3D(Basis(U,atan2(inward.x,inward.y)),_xyz(p,.037))
		edge_count+=1
		for k in 3:
			var a:=Vector3(k*.162-.164,.032,.008)
			var h:=rng.randf_range(.126,.29)
			match region:
				2:rod(a,a+Vector3(-.087,h*.4,.107),.057,TUSK,CLOTH,5,.012)
				3:
					face([a,a+Z*.21,a+X*.168],PLASTER,TILE)
					face([a,a+Z*.21,a-X*.084],ANCIENT,TILE)
				5:_fallen(a,.24,k+j,MOSS if k%2 else CEDAR)
				6:
					rod(a,a+Vector3(.12,h,.082),.053,CHALK,TILE,4,.0)
					if stage==1:rod(a,a+Vector3(-.045,h*.84,.156),.043,LILAC,GLASS,4,.0)
				8:
					_leaf(a,Vector3(.122*(k-1),h,.127),.054,PINE)
					if k==1:jewel(a.x,h*.55,.061,.069,BLUEBERRY,GLASS)
				9:ring(a.x,a.z,0,.109,h*.34,.023,SALT,TILE,5,.32)

func _surface():
	for s:float in S:
		var p:=X*(1.09*s)
		match region:
			2:
				_column(p,1.88,BASALT)
				_tine(p+U*1.64,-s,1.42)
				rod(p+X*.25*s,p+X*.25*s+U*2.56,.071,BEAM)
				rod(p+X*.25*s+U*2.49,p+X*.25*s+U*3.08,.134,VERTEBRA,CLOTH,sides,.005)
			3:
				_column(p,1.29 if s<0 else 2.44,PLASTER)
				_ivy(p+U*(1.36 if s<0 else 2.49)+Z*.155,s)
			5:
				stock(p,2.491)
				rod(p+U*1.639,U*2.766,.116,OAK,WOOD,sides)
				_ivy(p+U*2.182+Z*.157,s)
			6:
				stock(p,2.65)
				for i in 5:
					var x:=s*i*.29
					box(x,3.126-absf(x)*.396,.032,.366,.116,.491,SLATE,TILE)
				for k in 5:
					var a:=p-X*s*k*.147
					_leaf(a,U*(.72-.083*k)+X*s*.087,.043,MOSS)
			8:
				stock(p,2.394)
				for i in 4:
					var v:=p+U*(1.97-i*.294)
					rod(v,v-X*s*.403-U*.21,.123,BEAM,WOOD,sides,.022)
					for k in 4:_leaf(v-X*s*k*.109,-U*.337+X*s*.11,.071,PINE)
			9:
				stock(p,2.82)
				for k in 4:
					band(p.x,0,.176+.201*k,.182,.077,SALT,TILE,sides)
					var v:=p-X*s*(.42+.163*k)+Z*.155
					rod(v,v+U*(.47+.063*k),.039,MOSS,CLOTH,5,.009)
	match region:
		2:flag(0,2.186,.297,.74,1.707,BASALT)
		3:
			for j in 3:box(0,.16+j*.16,.174,1.731-j*.167,.137,.418,PLASTER,TILE)
		5:flag(0,2.553,.209,.724,1.964,PINE)
		6:_fork(Vector3(0,.153,.243),1.974,.264)
		8:box(0,.754,.028,2.042,.174,.161,BEAM,WOOD)
		9:
			for i in 4:box(0,2.76-.186*i,.058,2.384,.147,.181,vary(OAK),WOOD)

func stock(p:Vector3,h:float):
	stem([p,p+U*h*.27,p+U*h*.82,p+U*h],[.19,.166,.154,.131],CEDAR,WOOD,sides,.141)
	for y in [.221,h-.156]:band(p.x,p.z,y,.191,.091,BRONZE,METAL,sides)

func _column(p:Vector3,h:float,c:Color):
	ashlar(p+U*.195,Vector3(.288,.176,.215),.039,c,TILE)
	stem([p+U*.33,p+U*.47,p+U*h*.783,p+U*h],[.215,.178,.166,.213],c,STONE,sides,.115)
	ashlar(p+U*h,Vector3(.269,.113,.226),.026,c,TILE)
	band(p.x,p.z,h-.168,.218,.068,COPPER,METAL,sides)

func _tine(p:Vector3,s:float,h:float):
	stem([p,p+X*s*.331+U*h*.372,p+X*s*.345+U*h*.681,p+X*s*.202+U*h*.869,p-X*s*.134+U*h],
		[.145,.154,.088,.043,.003],VERTEBRA,CLOTH,sides,.069)

func _ivy(p:Vector3,s:float):
	var last:=p
	for i in 6:
		var a:=p+Vector3(s*.147*sin(i*1.94),-.168*i,.061)
		rod(last,a,.019,PINE,CLOTH)
		_leaf(a,Vector3(.226*(-1 if i%2 else 1),-.217,.036),.104,MOSS)
		if i==2:
			for j in 5:
				var d:=Vector3(cos(j*1.257),sin(j*1.257),.41)
				_leaf(a,d*.152,.064,ROSE)
			jewel(a.x,a.y,a.z+.047,.046,BRASS)
		last=a

func _ossuary():
	for s:float in S:
		var p:=Vector3(s*1.037,.09,.101)
		match stage:
			0:
				_column(p,2.57,BASALT)
				for k in 4:
					var v:=p-X*s*(.22+k*.22)
					rod(v,v+U*(1.295+.221*k)+X*.14*s,.069,OAK,WOOD,sides)
					rod(v+U*(1.263+.221*k)+X*.14*s,v+U*(1.747+.221*k)+X*.14*s,.129,VERTEBRA,CLOTH,sides,.014)
			1:
				for j in 4:_tine(p-X*s*(.238*j)+U*(.116*j),s,2.61-j*.316)
			2:
				_column(p,2.126,BASALT)
				_tine(p+U*1.946,-s,1.41)
				for j in 4:
					var v:=p-X*s*(.211+j*.116)+Z*.108
					band(v.x,v.z,.09,.064,.381+.086*j,TUSK,CLOTH,sides)
					jewel(v.x,.546+.086*j,v.z,.041,TORCH,LIGHT)
			3:
				for j in 4:
					var y:=.43+j*.733
					var a:=Vector3(.267*s,y,.124)
					stem([a,a+X*s*.513+U*.068,a+X*s*.849+U*.318,a+X*s*.771+U*.612],[.123,.105,.071,.006],TUSK,CLOTH,sides)
	match stage:
		0:box(0,2.749,.08,2.857,.32,.241,BASALT,STONE)
		1:flag(0,3.049,.021,.631,1.11,ROSE)
		2:
			ashlar(U*.569,Vector3(.739,.498,.298),.056,BASALT,TILE)
			ashlar(U*1.974,Vector3(.614,.974,.092),.041,SOOT,TILE)
			for j in 7:
				var x:=(j-3)*.147
				rod(X*x+U*2.018+Z*.115,X*x+U*(3.379-absf(x)*.675)+Z*.116,.064,VERTEBRA,CLOTH,sides,.012)
		3:
			for j in 6:stone(Vector3(0,.353+.467*j,.061),Vector3(.365,.266,.21),TUSK,CLOTH,sides)

func _forum():
	for s:float in S:
		var v:=X*s*1.112
		if stage==2:
			for k in 8:
				var edge:=v+U*(.23+k*.315)
				ashlar(edge,Vector3(.29,.147,.148),.017,ANCIENT if k%3 else BASALT,STONE)
				rod(edge+Z*.169,edge+Vector3(-.146*s,.211,.17),.019,Color("aa4222"),LIGHT,4)
		else:
			_column(v,2.267,PLASTER)
			if stage!=1:_ivy(v+U*2.266+Z*.199,s)
	match stage:
		0:
			for i in 11:
				if i==3:continue
				var a:=PI*i/11.
				var b:=PI*(i+1)/11.-.021
				var p:=Vector3(cos(a),sin(a),0)
				var q:=Vector3(cos(b),sin(b),0)
				var v:=U*2.175+Z*.16
				face([v+p*.996,v+p*1.26,v+q*1.26,v+q*.996],PLASTER,TILE)
				rod(v+p*1.22,v+q*1.22,.072,ANCIENT,STONE,sides)
		1:
			for j in 5:
				var x:=(j-2)*.295
				_column(X*x,1.032+j%2*.421,BASALT)
			box(0,2.482,.017,2.521,.273,.369,PATINA,TILE)
		2:
			rod(Vector3(-1.311,2.857,.145),Vector3(.527,2.229,.113),.119,SOOT,WOOD,sides)
			for i in 7:
				var p:=Vector3((i-3)*.211,.109,.022)
				rod(p,p+Vector3(.165,.416+.242*sin(i),.031),.127,TORCH,LIGHT,6,.005)
		3:
			for j in 7:
				var v:=Vector3((j-3)*.326,2.626,.089)
				rod(v,v-U*.45+Z*.219,.166,ROSE if j%2 else PLASTER,CLOTH,sides)
			box(0,.612,.147,2.36,.211,.283,OAK,WOOD)
			for i in 11:box((i-5)*.157,.901,.213,.119,.302,.145,vary(PLASTER),CLOTH)

func _castle():
	for s:float in S:
		var p:=Vector3(1.082*s,.011,.067)
		if stage==1:
			var v:=p-X*s*.244
			stem([p,v+U*.869,v-X*s*.117+U*1.748,p+U*2.511,v-X*s*.491+U*3.186],
				[.264,.373,.203,.235,.115],BARK,WOOD,sides,.211)
			for j in 5:
				var branch:=v+U*(1.193+.278*j)
				stone(branch,Vector3(.238,.049,.185),SHELF,TILE,sides)
				_leaf(branch+Z*.143,Vector3(-s*.324,.247,.096),.138,MOSS)
		else:
			stock(p,2.649)
			for j in 3:
				var v:=p+U*(.728+j*.633)+Z*.099
				rod(v,v-X*s*.403+U*.479,.076,OAK,WOOD,sides)
			_ivy(p+U*2.531+Z*.134,-s)
	match stage:
		0:
			for k in 7:
				var x:=(k-3)*.27
				var top:=Vector3(x+.142*sin(k),.847+.176*k,.12)
				rod(X*x,top,.126,CEDAR,WOOD,sides,.087)
				rod(top,top+Vector3(.115,.324,.017),.093,OAK,WOOD,sides,.003)
			rod(Vector3(-.974,2.631,.161),Vector3(.631,2.074,.157),.098,OAK,WOOD,sides)
		1:
			for k in 7:
				var x:=(k-3)*.217
				stem([Vector3(x,.159,.036),Vector3(x*.319,.715,.127),Vector3(x*.482,1.413,.057),
					Vector3(x*.43,2.229,.083),Vector3(x,3.017,.015)],[.114,.052,.071,.092,.038],vary(CEDAR),WOOD,sides,.161)
		3:
			box(0,2.601,.071,2.556,.17,.232,OAK,WOOD)
			for j in 7:
				var x:=(j-3)*.223
				box(x,1.352,.049,.202,2.427,.094,vary(BEAM),WOOD)
				for y in [.426,2.333]:jewel(x,y,.117,.046,COPPER)

func _fork(p:Vector3,h:float,r:float):
	rod(p,p+U*h*.351,.073,BRONZE,METAL,sides)
	var b:=p+U*h*.351
	for s:float in S:
		stem([b,b+X*r*s,b+X*r*s+U*.099,p+X*r*s+U*h],[.061,.061,.052,.049],BRASS,METAL,sides)
		jewel(p.x+s*r,p.y+h,p.z,.067,PATINA,GLASS)

func _bell(p:Vector3,r:float):
	var k:=sides*2
	stem([p+U*r,p+U*r*.93,p+U*r*.65,p+U*r*.22,p+U*r*.084,p,p+U*r*.105],
		[r*.07,r*.317,r*.419,r*.502,r*.672,r*.691,r*.524],COPPER,METAL,k,.048)
	for y in [.171,.65]:
		ring(p.x,p.z,p.y+r*y,r*(.607 if y<.3 else .448),p.y+r*(y+.056),r*(.532 if y<.3 else .447),BRASS,METAL,k)
	rod(p+U*r*.38,p-U*r*.171,.064,IRON,METAL,sides)
	jewel(p.x,p.y-r*.172,p.z,r*.133,BRASS)

func _bellpit():
	for s:float in S:
		var p:=Vector3(1.082*s,.021,.086)
		if stage==3:
			stock(p,3.16)
			rod(p+U*2.394,p+U*3.127-X*.582*s,.096,OAK,WOOD,sides)
		else:
			for j in 4:
				var v:=p+X*.089*sin(j)+U*(.177+j*.699)
				stone(v,Vector3(.324,.443,.178),vary(CHALK),TILE,sides)
			for j in 4:
				var v:=p-X*s*j*.191+U*3.212
				rod(v,v-U*(.424+j*.149),.172,CHALK,TILE,sides,.007)
	match stage:
		0:
			for i in 5:
				var x:=(i-2)*.337
				var v:=Vector3(x,2.63,.117)
				face([v,v-U*2.701+Z*.164,v-U*2.701+Z*.164+X*.244,v+X*.316],BRINE,WATER)
				if i%2:_fork(Vector3(x,.25,.241),1.032,.099)
		1:
			for j in 9:
				var v:=Vector3((j-4)*.204,.12,.043)
				var h:=.63+absf(j-4)*.366
				rod(v,v+U*h,.161,SLATE,TILE,6)
				_shard(v+U*h,h*.51,.177,LILAC if j%2 else PATINA)
		3:
			box(0,3.113,.077,2.598,.191,.184,OAK,WOOD)
			for s:float in S:_fork(Vector3(.764*s,.207,.139),1.49,.163)
			rod(Vector3(0,2.059,.177),Vector3(0,3.211,.126),.047,BRONZE,METAL,sides)

func _antler(p:Vector3,s:float,h:float):
	var a:=p+X*s*.474+U*h*.242
	var b:=p+X*s*.764+U*h*.582
	var c:=p+X*s*.881+U*h
	stem([p,a,b,c],[.111,.096,.062,.004],TUSK,CLOTH,sides,.071)
	for v:Vector3 in [a,b]:
		stem([v,v-X*s*.15+U*.261,v-X*s*.129+U*.516],[.068,.037,.002],TUSK,CLOTH,sides)

func _forest():
	for s:float in S:
		var v:=Vector3(s*1.083,.018,.093)
		match stage:
			0:
				_antler(Vector3(.242*s,1.879,.098),s,1.39)
				for j in 4:
					var p:=v-X*s*.151*j
					rod(p,p+U*(1.907-j*.293),.096,BEAM,WOOD,sides)
					_tine(p+U*(.823-j*.162),-s,.681-j*.051)
			1:
				stem([v,v-X*s*.217+U*1.433,v+U*2.162,v-X*s*.249+U*3.241],
					[.306,.183,.139,.08],BARK,WOOD,sides,.151)
				for j in 6:
					var a:=v+U*(1.341+.316*j)
					rod(a,a-X*s*.787+U*.128,.056,BEAM,WOOD,sides,.017)
					for i in 6:
						var q:=a-X*s*.139*i+U*.021*i
						_leaf(q,-U*(.37-i*.019)-X*s*.107,.072,PINE)
				_fern(v,-s)
			3:
				stock(v,2.842)
				_ivy(v+U*2.416+Z*.162,s)
				_fern(v,-s)
	if stage==0:
		stone(Vector3(0,1.862,.006),Vector3(.492,.617,.223),TUSK,CLOTH,sides)
		for s:float in S:
			stone(Vector3(s*.181,1.896,.18),Vector3(.101,.174,.058),SOOT,CLOTH,sides)
			rod(Vector3(.207*s,1.652,.118),Vector3(.179*s,1.016,.157),.129,IVORY,CLOTH,sides,.004)
	elif stage==3:
		for j in 3:
			var x:=(j-1)*.521
			stock(X*x,1.977+.619*(j%2))
			_antler(Vector3(x,1.997,.034),-1 if j==0 else 1,.461)
		box(0,2.876,.041,2.696,.197,.141,OAK,WOOD)

func _marsh():
	for s:float in S:
		var p:=Vector3(1.092*s,.033,.088)
		match stage:
			0:
				for j in 5:
					var a:=p-X*s*.132*j+U*.512*j
					ashlar(a+U*.268,Vector3(.301,.247,.147),.052,SALT if j%2 else CHALK,TILE)
					for i in 3:
						_shard(a+X*.086*i+U*.482+Z*.094,.232+i*.071,.087,SALT)
			1:
				stock(p,2.931)
				for j in 7:
					band(p.x,p.z,.14+j*.361,.17,.056,SALT if j%3 else BRONZE,METAL,sides)
			3:
				for j in 8:
					var b:=p*Vector3(.93+sin(j*.826)*.165,1,1)+U*(.197+j*.374)
					stone(b,Vector3(.293,.223,.134),CHALK,TILE,sides)
	if stage==0:
		for i in 3:box(0,.647+i*.413,.157,1.37,.085,.093,IRON,METAL)
		for s:float in S:box(s*.637,.966,.161,.071,1.752,.077,IRON,METAL)
	elif stage==1:
		box(0,2.927,.067,2.526,.153,.176,BEAM,WOOD)
		for j in 5:
			for s:float in S:
				var v:=X*s*.799+U*(.152+j*.179)+Z*.126
				ashlar(v,Vector3(.198,.078,.204),.021,CHALK,TILE)
			box(0,.152+j*.179,.052,1.379,.153,.233,vary(BRINE),STONE)
		box(0,.919,.122,1.981,.125,.415,SALT,TILE)
	else:
		var last:=Vector3(.081,1.663,.132)
		for j in range(1,45):
			var a:=j*.301
			var v:=Vector3(cos(a)*(.081+.019*j),1.663+sin(a)*(.085+.03*j),.127)
			rod(last,v,.054,CHALK,TILE,5)
			if j%2:_shard(v,.24,.068,SALT)
			last=v

func moving()->ArrayMesh:
	frame=Transform3D.IDENTITY
	_vert.clear()
	_norm.clear()
	_tint.clear()
	_uv.clear()
	_idx.clear()
	match region:
		2:
			travel=U*[.931,-.624,.747,.621][stage]
			match stage:
				0:
					for i in 5:
						var v:=Vector3((i-2)*.311,.642,.311)
						rod(v,v+U*1.316,.047,IRON,METAL,sides)
						rod(v+U*.017,v-U*.316,.11,BRONZE,METAL,sides,.007)
					box(0,1.347,.31,1.479,.092,.118,BRONZE,METAL)
				1:
					for i in 4:
						var p:=Vector3((i-1.5)*.271,2.122-.139*(i%2),.294)
						rod(p,p+U*.921,.017,COPPER)
						rod(p,p-U*.38,.114,TUSK,CLOTH,sides,.007)
				2:
					for i in 6:
						var a:=i*TAU/6.
						var p:=polar(0,1.372,.263,.203,a)
						rod(p,p+U*(.18+.094*(i%2)),.075,COPPER,METAL,sides,.009)
					band(0,.263,1.273,.234,.117,BRASS,METAL,sides*2)
				3:
					for j in 4:
						var y:=.67+.541*j
						stone(Vector3(0,y,.262),Vector3(.194,.192,.095),VERTEBRA,CLOTH,sides)
						for s:float in S:
							rod(Vector3(.075*s,y,.268),Vector3(.383*s,y+.191,.281),.096,TUSK,CLOTH,sides,.017)
		3:
			travel=U*[.672,-.713,.495,.752][stage]
			match stage:
				0:
					ashlar(Vector3(0,1.734,.275),Vector3(.28,.251,.086),.032,PLASTER,TILE)
					trim(0,1.71,.375,.307,.437,COPPER)
				1:
					for i in 5:
						var x:=(i-2)*.278
						box(x,2.269,.305,.214,.391,.156,PATINA,METAL)
						rod(Vector3(x,2.164,.391),Vector3(x+.042,2.376,.391),.019,BRASS,METAL)
				2:
					for j in 3:
						var v:=Vector3((j-1)*.467,1.316,.234)
						rod(v,v+U*(.414+j*.213),.152,SOOT,TILE,5)
						_shard(v+U*(.494+j*.213),.399,.13,LAVA)
				3:
					# Names roll out on a scroll between two bronze spindles.
					for y in [.851,1.702]:rod(Vector3(-.671,y,.336),Vector3(.671,y,.336),.069,COPPER,METAL,sides)
					box(0,1.282,.327,1.108,.849,.037,PLASTER,CLOTH)
					for i in 5:box(-.061,1.04+i*.131,.354,.652+.143*sin(i),.041,.014,BARK,CLOTH)
		5:
			travel=U*[.513,.863,0.,1.117][stage]
			if stage==0:
				for s:float in S:
					rod(Vector3(.466*s,.502,.326),Vector3(-.466*s,1.535,.319),.068,IRON,METAL,sides)
					jewel(.466*s,.502,.326,.117,BRASS)
			elif stage==1:
				stone(Vector3(0,1.241,.246),Vector3(.235,.372,.153),MOSS,GLASS,sides)
				for j in 5:_leaf(Vector3(0,1.382,.293),Vector3(.196*(j-2),.369,.043),.109,LIME)
				jewel(0,1.254,.381,.082,Color("91a552"),LIGHT)
			else:flag(0,1.856,.254,1.161,1.574,PINE)
		6:
			travel=U*[.596,-.763,0.,-.819][stage]
			if stage==0:
				for i in 3:_bell(Vector3((i-1)*.421,1.248+i*.211,.274),.287)
			elif stage==1:_fork(Vector3(0,1.756,.343),1.291,.244)
			else:_bell(Vector3(0,2.062,.122),.81)
		8:
			travel=U*[.612,-.518,0.,.737][stage]
			if stage==0:
				rod(Vector3(-.494,.896,.316),Vector3(.494,.896,.316),.041,COPPER,METAL)
				for k in 5:
					var p:=Vector3((k-2)*.197,.912,.317)
					rod(p,p-U*(.462-.114*absf(k-2)),.086,TUSK,CLOTH,sides,.004)
			elif stage==1:
				for i in 5:
					var p:=Vector3((i-2)*.265,1.816+i%2*.396,.228)
					rod(p,p+U*.827,.017,MOSS,CLOTH)
					stone(p,Vector3(.152,.216,.127),BLUEBERRY,GLASS,sides)
			else:
				for i in 3:
					var x:=(i-1)*.514
					var y:=1.219+.375*(i%2)
					jewel(x,y,.304,.146,COPPER)
					for j in 3:jewel(x+(j-1)*.139,y+.216,.297,.071,TUSK,CLOTH)
		9:
			travel=U*[.582,.92,0.,.471][stage]
			match stage:
				0:
					ashlar(Vector3(0,1.298,.285),Vector3(.31,.448,.083),.067,SALT,TILE)
					for h in [1.042,1.544]:box(0,h,.289,.733,.081,.212,IRON,METAL)
				1:
					ring(0,.139,1.137,.194,1.609,.253,CEDAR,WOOD,sides*2)
					for y in [1.151,1.569]:band(0,.139,y,.248,.064,BRONZE,METAL,sides)
					band(0,.139,1.63,.226,.008,BRINE,WATER,sides)
					for s:float in S:rod(Vector3(s*.204,1.541,.127),Vector3(0,2.071,.095),.023,BEAM)
					rod(Vector3(0,2.071,.095),Vector3(0,2.993,.086),.034,OAK)
				3:
					for i in 9:
						var v:=Vector3(cos(i*.698),sin(i*.698),.094)
						var p:=Vector3(0,1.321,.311)
						stem([p,p+v*.328,p+v*.523],[.056,.101,.007],SALT,GLASS,sides)
					jewel(0,1.321,.377,.139,COPPER)
	return finish()
