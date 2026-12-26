extends "res://wild/places/atelier.gd"

# One mesh per static composition. Only the scales and the striker move.
const TEAL=Color("287470")
const SLATE=Color("58606a")
const EBONY=Color("271e22")
const COPPER=Color("c17743")
const CHALK=Color("dfd7bd")

func build(key:String):
	match key:
		"set0":_shaft()
		"wagon":_wagon()
		"drain":_drain()
		"hammer":
			rod(Vector3.ZERO,Vector3(0,.64,0),.04,OAK,WOOD,8)
			rod(Vector3(0,.6,-.19),Vector3(0,.6,.11),.105,BRASS,METAL,12)
			rod(Vector3(0,.6,.1),Vector3(0,.6,.13),.11,IRON,METAL,12,.002)
			jewel(0,0,0,.071,BRONZE)
		"beam":
			box(0,0,0,1.91,.079,.084,BRASS,METAL)
			for s in S:
				rod(Vector3(0,.157,0),Vector3(.91*s,0,0),.021,BRONZE,METAL)
				jewel(.91*s,0,0,.08,BRASS)
			rod(Vector3(0,-.33,.078),Vector3(0,.18,.078),.043,BRASS,METAL,7,.018)
			jewel(0,0,.083,.085,TEAL,GLASS)
		"weights","goods":_pan(key=="goods")
		"set2":_bench()
		"set3":_gate(false)
		"set4":_baskets()
		"set5":_chorus()
		"set6":_sluice()
		"set7":_barrels()
		"set8":_gate(true)
		"set9":_oath()
		"set10":_drums()
		"set11":_march()
		"seal":
			ring(0,0,.012,.804,.012,.756,BRASS,GLASS,36)
			ring(0,0,.014,.694,.014,.673,TEAL,GLASS,36)
			for j in 8:
				var p:=polar(0,0,0,.818,j*PI*.25)
				jewel(p.x,.018,p.z,.053,IVORY,GLASS)
		"tether":
			_chain(Vector3(.25,.625,.07),Vector3(1.09,1.112,.071),.42)
			_chain(Vector3(1.17,.062,.025),Vector3(1.39,.063,-.84),0.)
		"rails","rut","tracks":_trail(key)

# Bands in an upright plane, with a bevel on either lip.
func _hoop(p:Vector3,r:float,width:float,thickness:float,c:Color,n:=22):
	var old:=start(p)
	frame.basis=frame.basis*Basis(Vector3.RIGHT,PI*.5)
	ring(0,0,-thickness,r-width,-thickness,r,c,METAL,n)
	ring(0,0,-thickness,r,thickness*.63,r,c,METAL,n)
	ring(0,0,thickness*.63,r,thickness,r-.006,c,METAL,n)
	ring(0,0,thickness,r-.006,thickness,r-width,c,METAL,n)
	ring(0,0,thickness,r-width,-thickness,r-width,c,METAL,n)
	frame=old

func _wheel(x:float,y:float,z:float,r:float,metal:=false):
	var old:=start(Vector3(x,y,z))
	_hoop(Vector3.ZERO,r,.056,.061,IRON)
	_hoop(Vector3.ZERO,r-.054,.041,.054,BRASS if metal else BEAM)
	for j in 10:
		var a:=j*PI*.2
		var v:=Vector3(cos(a),sin(a),0)
		rod(v*.065,v*(r-.07),.029,BRONZE if metal else OAK,METAL if metal else WOOD,6)
	band(0,0,-.04,.065,.08,EBONY)
	rod(Vector3(0,0,-.1),Vector3(0,0,.089),.105,IRON,METAL,12)
	jewel(0,0,.107,.082,BRASS)
	frame=old

func _chain(p:Vector3,q:Vector3,slack:float):
	var n:=maxi(2,roundi((p.distance_to(q)+slack*.8)/.125))
	var before:=frame
	for k in n:
		var t:float=(k+.5)/n
		var point:=p.lerp(q,t)-Vector3.UP*4.*t*(1.-t)*slack
		var axis:=(q-p+Vector3.UP*4.*slack*(2.*t-1.)).normalized()
		var third:=Vector3.BACK if absf(axis.z)<.86 else Vector3.UP
		var minor:=axis.cross(third).normalized().rotated(axis,.39+1.4*(k%2))
		var prior:=point+axis*.083
		for j in 8:
			var a:=TAU*(j+1)/8.
			var next:=point+axis*.083*cos(a)+minor*.048*sin(a)
			rod(prior,next,.014,IRON if k%3 else BRONZE,METAL)
			prior=next
	frame=before

# Jagged seams with softened edges, varied mineral strata and a matte cap.
func _slag(x:float,y:float,z:float,r:float,h:float,c:Color):
	var old:=start(Vector3(x,y,z),rng.randf_range(-3.,3.))
	var skew:=rng.randf_range(.035,.23)*r
	var side:=rng.randf_range(.76,1.1)
	var prev:=Vector3.ZERO
	var rim:=Vector3.ZERO
	var top:=Vector3.ZERO
	var cuts:=[1.,1.]
	for j in 7:cuts.append(rng.randf_range(.81,1.13))
	for j in 9:
		var d:Vector3=Vector3(cos(j*PI*.25),0,-sin(j*PI*.25)*side)*r*(1. if j==8 else cuts[j])
		var a:=d*.86
		var b:=d+Vector3(skew,h*.58,0)
		var e:=d*.65+Vector3(skew,h*.9,d.x*.1)
		if j:
			face([prev,a,b,rim],vary(c,.61,.81),STONE)
			face([rim,b,e,top],vary(c),STONE)
			face([top,e,Vector3(skew,h,0)],vary(c),STONE)
		prev=a
		rim=b
		top=e
	frame=old

func _light(x:float,y:float,z:float,lit:=true):
	var old:=start(Vector3(x,y,z))
	band(0,0,0,.122,.04,BRONZE,METAL)
	band(0,0,.04,.089,.21,Color("ffc061") if lit else TEAL,LIGHT if lit else GLASS,9)
	ring(0,0,.25,.13,.334,.04,BRASS,METAL,10)
	for s in S:rod(Vector3(.092*s,.026,0),Vector3(.092*s,.26,0),.013,IRON,METAL)
	frame=old

func _shaft():
	for j in 25:
		var x:=rng.randf_range(-1.81,1.85)
		var r:=rng.randf_range(.167,.56)
		_slag(x,-.084,rng.randf_range(-.71,.29),r,(.26+r*1.34)*(1.-absf(x)*.25),SLATE)
	for s in S:
		rod(Vector3(1.62*s,0,0),Vector3(1.51*s,2.53,0),.211,BEAM)
		for y in [.36,1.86,2.39]:
			box(1.55*s,y,0,.36,.127,.338,IRON,METAL)
			jewel(1.55*s,y,.177,.049,BRASS)
		rod(Vector3(1.56*s,1.62,.03),Vector3(.87*s,2.43,.03),.11,OAK)
	box(0,2.5,0,3.74,.218,.35,OAK,WOOD)
	for j in 7:
		var x:float=(j-3)*.478
		var y:=1.939+.068*cos(j*3.12)
		rod(Vector3(x,y,.229),Vector3(x,2.5,.229),.016,IRON,METAL)
		_light(x,y,.229)
	# Buckled cage, separate bars, sheave and dropped hoist chain.
	var old:=start(Vector3(-.17,.22,.3))
	frame.basis=Basis(Vector3.BACK,-.18)
	for y in [.32,1.49]:
		box(0,y,.01,1.6,.135,.78,IRON,METAL)
		for j in 7:jewel((j-3)*.22,y,.414,.029,COPPER)
	for j in 8:
		if j in [3,4]:continue
		var x:float=(j-3.5)*.204
		rod(Vector3(x,.34,.33),Vector3(x,1.46,.33),.041,IRON,METAL,7)
	frame=old
	_wheel(0,2.7,-.177,.373,true)
	_chain(Vector3(-.39,2.66,.06),Vector3(-.37,1.73,.54),.018)
	_chain(Vector3(1.128,2.44,.243),Vector3(1.22,.155,.565),.03)
	rod(Vector3(-1.82,.019,.91),Vector3(.71,1.04,.65),.13,BEAM)
	for j in 13:_slag(rng.randf_range(-1.61,1.72),-.029,rng.randf_range(.54,.96),rng.randf_range(.083,.261),rng.randf_range(.14,.39),STONE_GREY)

func _wagon():
	for s in S:
		for x in [-.87,.87]:_wheel(x,.418,.572*s,.419)
		box(0,.442,s*.432,2.6,.162,.114,BEAM,WOOD)
		for y in [.64,.79,.946]:
			box(0,y,s*.47,2.58,.131,.081,vary(OAK),WOOD)
			box(s*1.25,y,0,.08,.131,.916,vary(OAK),WOOD)
		for x in [-1.16,-.58,.58,1.16]:
			box(x,.81,s*.518,.073,.569,.054,IRON,METAL)
			for y in [.64,.942]:jewel(x,y,s*.553,.039,BRASS)
		box(1.723,.352,s*.371,1.25,.096,.093,BEAM,WOOD)
	box(0,.54,0,2.61,.099,1.,BEAM,WOOD)
	for j in 9:box((j-4)*.26,.76,0,.248,.065,.877,OAK,WOOD)
	for s in S:_light(1.09*s,1.018,.46)
	box(.22,.787,.553,.253,.197,.046,EBONY)
	jewel(.22,.79,.59,.097,Color("65d5cb"),LIGHT)
	# The rear foot and the upright of the weighbridge remain fixed.
	rod(Vector3(0,.04,.64),Vector3(0,2.136,.64),.067,IRON,METAL,10)
	for y in [.1,1.08,1.87,2.09]:band(0,.64,y,.092,.055,BRASS,METAL,12)
	trim(0,2.204,.64,.28,.341,BRASS)
	band(0,.64,.012,.19,.13,BRONZE,METAL)

func _pan(goods:bool):
	for j in 3:rod(Vector3.ZERO,polar(0,-.783,0,.295,PI*2.*j/3.),.012,BRASS,METAL,6)
	ring(0,0,-.89,.135,-.803,.322,COPPER,METAL,20)
	band(0,0,-.803,.325,.026,BRASS,METAL,20)
	if goods:
		ring(0,0,-.78,.166,-.663,.191,IVORY,CLOTH,12)
		ring(0,0,-.663,.191,-.461,.057,IVORY,CLOTH,12)
		band(0,0,-.48,.068,.052,ROSE,CLOTH)
		ring(0,0,-.436,.045,-.383,.103,IVORY,CLOTH)
	else:
		for j in 3:
			var p:=polar(0,0,0,.143,j*TAU/3.+.8)
			var h:=.103+j*.061
			band(p.x,p.z,-.78,.091,h,IRON,METAL)
			_hoop(Vector3(p.x,h-.749,p.z),.053,.019,.016,BRASS,10)

func _drain():
	var c:=Vector3(-.341,.432,-.28)
	_hoop(c,1.086,.228,.286,SLATE,28)
	_hoop(c+Vector3.BACK*.293,.933,.068,.057,COPPER,28)
	rod(c,c+Vector3.BACK*.015,.897,EBONY,STONE,28,.0)
	for j in 9:
		var x:float=(j-4)*.199
		rod(c+Vector3(x,-.421,.139),c+Vector3(x,sqrt(.8-x*x),.139),.035,IRON,METAL,7)
	for j in 3:
		var x:float=.706+j*.333
		var h:float=1.63-j*.31
		ring(x,.077,0,.132,h,.132,COPPER,METAL,16)
		for y in [.173,h-.357,h-.119]:ring(x,.077,y,.153,y+.074,.153,BRASS,METAL,16)
		_hoop(Vector3(x,h,.195),.154,.048,.126,COPPER)
		rod(Vector3(x,h,.233),Vector3(x,h,.248),.119,EBONY,STONE,14,.0)
		band(x,.077,h-.017,.128,.116,COPPER,METAL,16)
	for j in 12:
		var p:=Vector3(c.x+cos(j*PI/11.),c.y+sin(j*PI/11.),.352)
		jewel(p.x,p.y,p.z,.042,BRASS)
	for j in 6:
		band(-.42,.34+j*.17,.01,.523-j*.036,.006+j*.001,TEAL,WATER,16)
	_wheel(-1.26,.629,.331,.367,true)

func _bench():
	# A struck-through roster, brass seal and a smith's anvil.
	for s in S:
		for t in S:
			box(.55+s*.59,.438,t*.318,.115,.88,.122,BEAM,WOOD)
	for j in 5:box(.55,.885,(j-2)*.18,1.593,.103,.175,vary(OAK),WOOD)
	box(.508,.953,.031,.683,.03,.682,IVORY,CLOTH)
	for j in 7:
		box(.452,.971,.035+j*.069-.214,.347+.048*cos(j*6.24),.006,.014,BEAM)
	box(.456,.975,-.179,.463,.007,.034,ROSE)
	_light(1.173,.934,-.214)
	band(1.025,.217,.934,.092,.132,BRONZE,METAL)
	jewel(1.025,1.102,.217,.061,BRASS)
	band(-.798,0,.0,.398,.58,BEAM,WOOD,14)
	for h in [.079,.486]:ring(-.798,0,h,.407,h+.057,.407,IRON,METAL,14)
	box(-.8,.66,0,.439,.228,.317,IRON,METAL)
	box(-.8,.804,0,.718,.128,.352,SLATE,METAL)
	rod(Vector3(-1.132,.801,0),Vector3(-1.416,.829,0),.144,IRON,METAL,12,.015)
	rod(Vector3(-.511,.911,0),Vector3(-1.271,.959,.246),.039,OAK,WOOD,8)
	box(-.643,.972,.034,.156,.177,.372,IRON,METAL)
	for j in 14:
		band(rng.randf_range(-.513,1.279),rng.randf_range(.486,.771),.014,.074,.021,COPPER,METAL)

func _gate(guard:bool):
	for s in S:
		var x:float=1.123*s
		band(x,0,.002,.241,.187,SLATE)
		rod(Vector3(x,.179,0),Vector3(x,1.76,0),.122,BEAM,WOOD,9)
		for h in [.327,1.179,1.615]:
			ring(x,0,h,.136,h+.092,.136,COPPER,METAL)
		_light(x,1.757,0)
		if guard:
			for j in 3:
				var p:=Vector3(x+j*s*.119,0,-.293-j*.059)
				rod(p,p+Vector3(.118*s,2.06+j*.12,0),.029,OAK,WOOD,7)
				rod(p+Vector3(.118*s,2.01+j*.12,0),p+Vector3(.118*s,2.39+j*.12,0),.082,SLATE,METAL,7,.006)
			_shield(x,.728,.327)
	if guard:
		box(0,1.63,0,2.24,.14,.14,OAK,WOOD)
		flag(0,1.79,.139,.84,1.32,TEAL)
	else:
		var old:=start(Vector3(-1.136,.787,.146))
		frame.basis*=Basis(Vector3.BACK,.167)
		box(1.114,0,0,2.623,.158,.127,ROSE,WOOD)
		for j in 8:
			box(.234+j*.286,0,0,.095,.168,.144,IVORY,CLOTH)
		frame=old
		barrel(.713,.52)
		band(.713,.52,.84,.216,.087,BRONZE,METAL)
		for j in 8:
			var p:=polar(.713,.935,.52,.134,j*PI*.25)
			band(p.x,p.z,p.y,.048,.018,COPPER,METAL)

func _baskets():
	for j in 3:
		var old:=start(Vector3((j-1)*.89,0,.2*cos(j*3.78)),.146*j,.94+j*.05)
		ring(0,0,0,.327,.676,.409,OAK,WOOD,16)
		for k in 10:
			var r:=.334+k*.008
			ring(0,0,.022+k*.067,r,.063+k*.067,r+.004,vary(BEAM),WOOD,16)
		for k in 11:
			var a:=k*TAU/11.
			rod(polar(0,.016,0,.34,a),polar(0,.712,0,.417,a),.017,COPPER,WOOD)
		_hoop(Vector3(0,.64,0),.396,.033,.027,OAK)
		band(0,0,.59,.39,.014,EBONY)
		if j<2:
			for k in 9:
				var p:=polar(0,0,0,.264,k*TAU/9.)
				_slag(p.x,.6,p.z,.145,.13,SOOT)
			_slag(0,.6,0,.204,.231,EBONY)
		else:
			ring(0,0,.604,.388,.741,.208,TEAL,CLOTH)
			ring(0,0,.741,.208,.781,0,TEAL,CLOTH)
			for s in S:
				band(s*.119,0,.769,.063,.067,IVORY,CLOTH)
		frame=old
	for j in 4:
		var old:=start(Vector3((j-1.5)*.397,.014,1.+.067*sin(7.*j)),.34*cos(j*1.38))
		band(0,0,0,.079,.004,CHALK,CLOTH)
		for k in 5:
			box((k-2)*.036,.004,-.122+.011*(k-2)*(k-2),.026,.007,.123,CHALK,CLOTH)
		frame=old

func _chorus():
	for j in 15:
		var x:=rng.randf_range(-1.24,1.24)
		var z:=rng.randf_range(-.46,.52)
		_slag(x,-.03,z,.348,.286,SLATE)
		var h:=rng.randf_range(.35,1.32)
		var a:=Vector3(x,.173,z)
		var b:=a+Vector3(x*.271,h,0)
		var c:=Color("70c9b7") if j%2==0 else Color("839bc4")
		rod(a,b,.113,c,GLASS,6,.149)
		rod(b,b+(b-a)*.278,.149,c,LIGHT,6,.0)
	for s in S:_hoop(Vector3(s*.569,.96,.234),.514,.029,.025,BRASS,28)

func _sluice():
	for j in 8:
		box(0,.128+j*.221,0,1.928,.208,.126,vary(BEAM),WOOD)
	for s in S:
		box(s*.94,1.011,0,.182,2.026,.312,SLATE)
		box(s*.72,.894,.114,.115,1.763,.095,IRON,METAL)
		for j in 6:jewel(s*.721,.146+j*.29,.174,.032,BRASS)
		box(s*1.001,.687,.893,.109,1.393,.111,OAK,WOOD)
		rod(Vector3(s*1.,1.376,.956),Vector3(s*.94,1.376,0),.067,OAK)
		_light(s*.94,2.026,0)
	for j in 6:
		box(0,.014,.184+j*.171,1.784,.012,.173,vary(TEAL),WATER)
	box(0,1.792,0,2.379,.182,.32,OAK,WOOD)
	rod(Vector3(0,.326,.235),Vector3(0,2.117,.235),.049,BRONZE,METAL,10)
	_wheel(0,1.078,.39,.547,true)

func _barrels():
	for j in 7:
		box(0,.152,(j-3)*.203,2.42,.132,.198,vary(OAK),WOOD)
	for s in S:
		box(.99*s,.052,0,.154,.131,1.547,BEAM,WOOD)
		barrel(s*.779,-.264,.217,1.066)
		barrel(s*.411,.392,.217)
	barrel(0,-.265,.217,1.071)
	_chain(Vector3(-1.186,.237,.691),Vector3(-.378,1.095,.17),.084)
	_light(.411,1.058,.392)
	for j in 5:jewel(-.411+(j-2)*.072,1.058,.392,.026,EBONY,STONE)

func _oath():
	for j in 3:
		box(0,.132+j*.261,0,1.804-j*.251,.249,.899-j*.112,vary(SLATE))
	box(0,.839,0,1.748,.142,.839,STONE_GREY)
	for s in S:
		var old:=start(Vector3(0,.953,.014))
		frame.basis*=Basis(Vector3.BACK,.149*s)
		box(s*.206,0,0,.415,.084,.555,BRONZE,WOOD)
		box(s*.196,.052,0,.391,.028,.508,IVORY,CLOTH)
		for j in 6:box(s*.214,.067,-.178+j*.064,.253,.005,.011,BEAM)
		frame=old
		for j in 3:
			var h:float=.391-.083*j
			band(s*.657,j*.196-.23,.914,.062,h,IVORY,CLOTH)
			jewel(s*.657,.94+h,j*.196-.23,.053,FIRE,LIGHT)
		rod(Vector3(.88*s,0,-.428),Vector3(.88*s,2.13,-.428),.042,BRONZE,METAL,8)
		flag(.88*s,2.042,-.387,.612,1.033,ROSE)
	trim(0,.498,.416,.369,.4,BRASS)

func _drums():
	for j in 3:
		var old:=start(Vector3((j-1)*.911,0,0),.14*j,1.13 if j==1 else .855)
		band(0,0,.067,.413,.768,ROSE,WOOD,20)
		band(0,0,.826,.409,.047,IVORY,CLOTH,20)
		for h in [.067,.756]:ring(0,0,h,.433,h+.084,.433,BRASS,METAL,20)
		for k in 14:
			var a:=k*TAU/14.
			var b:=polar(0,.811,0,.436,a)
			rod(b,polar(0,.104,0,.436,a-PI/14.),.014,IVORY,CLOTH,6)
			rod(b,polar(0,.104,0,.436,a+PI/14.),.014,IVORY,CLOTH,6)
		for s in S:
			var p:=Vector3(.21*s,.911,.279)
			rod(p,Vector3(-.215*s,.891,-.269),.021,OAK,WOOD,8)
			jewel(p.x,p.y,p.z,.042,BRONZE)
		frame=old
	for k in 3:_chain(Vector3(-.109+k*.096,.879,.453),Vector3(.045+k*.095,.053,1.031),.087)

func _shield(x:float,y:float,z:float):
	var p:=Vector3(x,y,z)
	rod(p,p+Vector3.BACK*.086,.378,TEAL,WOOD,20,.001)
	_hoop(p,.389,.037,.051,BRASS)
	jewel(x,y,z+.122,.097,BRONZE)
	for j in 12:
		var a:=j*PI/6.
		jewel(x+.321*cos(a),y+.321*sin(a),z+.037,.022,BRASS)

func _march():
	for s in S:
		var x:float=.731*s
		rod(Vector3(x,0,0),Vector3(x,1.56,0),.05,BEAM)
		rod(Vector3(x-.39,1.129,0),Vector3(x+.39,1.129,0),.041,BEAM)
		ring(x,0,.758,.193,1.21,.317,IRON,METAL,14)
		ring(x,0,1.21,.317,1.314,.082,BRONZE,METAL,14)
		ring(x,0,1.363,.189,1.507,.201,EBONY,STONE,14)
		ring(x,0,1.504,.226,1.662,.143,IRON,METAL,14)
		ring(x,0,1.662,.143,1.733,.0,SLATE,METAL,14)
		box(x,1.457,.207,.051,.181,.026,BRASS,METAL)
		_shield(x,.498,.228)
	rod(Vector3(0,0,0),Vector3(0,2.539,0),.048,OAK,WOOD,8)
	rod(Vector3(0,2.536,0),Vector3(0,2.883,0),.093,BRASS,METAL,7,.001)
	flag(0,2.43,.043,.909,1.392,ROSE)

func _trail(key:String):
	for j in 22:
		var z:=3.25+j*1.087
		var x:=.76*sin(j*.433)
		if key=="rails":
			if j%7<5:
				var old:=start(Vector3(1.48,.011,z),rng.randf_range(-.09,.09))
				box(0,0,0,1.327,.031,.129,vary(BEAM),WOOD)
				frame=old
				for s in S:
					box(1.48+.403*s,.049,z,.052,.041,1.081,IRON,METAL)
					jewel(1.48+.469*s,.035,z,.023,BRONZE)
			_slag(rng.randf_range(.38,2.301),-.011,z,.094,.087,SLATE)
		elif key=="rut":
			for s in S:
				box(.61*s,.009,z,.103,.009,rng.randf_range(.49,1.06),vary(BEAM,.66,.82),WOOD)
			if j%3==0:band(x,.5+z,.014,.061,.019,COPPER,METAL)
		else:
			var old:=start(Vector3(x,.009,z),.279*cos(j*.433))
			for s in S:
				box(.117*s,0,.24*s,.117,.011,.146,vary(EBONY),WOOD)
				box(.117*s,0,.24*s-.126,.095,.011,.061,BEAM,WOOD)
			frame=old
