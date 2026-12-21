extends "res://districts/architecture.gd"

# Street-scale architecture, with two protected foundations and a clear
# span between them. Attached motion uses the same material and cutaway.
const Plans=preload("res://districts/plans.gd")
const Wards=preload("res://districts/wards.gd")
var span:float
var scene:String
var moving:Array[Dictionary]=[]

func prepare(n:int):
	province=n
	_local(Wards.LIST[n][1],Wards.LIST[n][3],"street")
	school=Design.STYLES[n][0]
	aura=Color(Design.STYLES[n][3])
	scene=Plans.PLANS[n][0]
	span=Plans.PLANS[n][3]
	rng.seed=33219+n*729

func build_street(n:int)->ArrayMesh:
	prepare(n)
	for s in S:
		var old:=start(Vector3(span*s,0,0))
		_wing(s)
		if n==7:_oasis(Vector3(s*.631,0,-.527),1.26,s*.63)
		if n==15:_blackwood(Vector3(s*.541,0,-.547),1.07,s*.6,s<0.)
		frame=old
	match scene:
		"studio":_line(3.47,.59,14,"flags")
		"arena":_gallery(4.12,.33,true)
		"caravan":
			_line(4.12,.83,17,"flags")
			_line(4.72,.67,12,"lights")
		"palace":_gallery(3.44,1.48,false)
		"lift":_ropeway()
		"vigil":_line(4.63,1.51,19,"lights")
		"nets":_line(3.83,.98,17,"floats")
		"cats":_catwalk()
		"jade":_torii()
		"marble":_gallery(3.47,.45,false)
		"riftwall":_line(4.28,.72,12,"sigils")
		"lanterns":_line(4.49,1.21,8,"lights")
	return finish()

# Roadside emblems are a smaller heraldic version of the two city wings.
# The two lamp sockets on each side of the road stay in the same positions.
func fringe(n:int)->ArrayMesh:
	prepare(n)
	for s in S:
		var old:=start(Vector3(s*2.91,.143,5.72),.42,.407)
		_wing(s)
		frame=old
		if n!=0:
			var pin:=Vector3(s*2.347,0,5.31)
			rod(pin,pin+Vector3.UP*3.342,.133,BEAM,WOOD,6)
			band(pin.x,pin.z,3.272,.632,.183,BRONZE,METAL,8)
			_crest(pin+Vector3.UP*3.448,.745,-s*.469)
	_freeze()
	return finish()

# Fit the moving pieces in one static batch outside the main square.
func _freeze():
	for m in moving:
		var old:=frame
		frame=m.base
		_movement(m.form)
		frame=old

func _wing(s:float):
	var left:=s<0.
	match scene:
		"studio":
			if left:
				_monument("easel")
				_jars()
			else:_palette()
			rod(Vector3(0,0,-.58),Vector3(0,3.61,0),.068,BEAM)
			jewel(0,3.68,0,.136,BRASS)
		"hunt":
			if left:_target()
			else:_windmill(false)
		"ribs":_bone_rack(s)
		"forum":_colonnade(3.36 if left else 1.91,left)
		"linden":
			_tree_arch(s,Color("89b63c"),Color("ffe990"))
			if left:_grove()
			else:_forest_sign()
		"arena":
			_tree_arch(s,PINE,IVORY)
			flag(0,3.52,.53,1.35,2.34,cloth)
			_weapons(s)
		"watch":
			if left:_beacon_pole(3.35)
			else:_watchtower()
		"caravan":
			_pole(4.79)
			if left:_awning(s)
			else:_baskets()
		"lodge":
			if left:_woodpile()
			else:_bear_pole()
		"salt":
			if left:_sailboat(s)
			else:_saltworks()
		"kilns":
			_chimney(3.01 if left else 1.85,Color("be6f3b"))
			if left:_jars()
			else:_statue_inlay()
		"peak":
			if left:_ice_crown()
			else:_fir()
		"lift":_elevator(s)
		"rift":
			_crag(s)
			if left:_facet(1.52)
			else:_facet(2.21)
		"palace":
			_colonnade(3.44,true)
			flag(0,3.19,.52,.98,1.92,cloth)
		"moon":
			if left:_crescent()
			else:_prayer_wheel()
		"orrery":_orrery(s)
		"nest":
			if left:_nest_tower()
			else:_cracked_egg()
		"vigil":
			_colonnade(4.63,false)
			_candles()
		"fetters":
			if left:_fetters()
			else:_monument("skull")
		"pendulum":
			if left:_pendulum()
			else:_dial()
		"nets":
			_pole(3.92)
			if left:_drying_net()
			else:_crab_traps()
		"gears":
			if left:_windmill(true)
			else:_gearpost()
		"mirrors":
			_prism_bank(s)
			_facet(2.86 if left else 2.43)
		"lotus":
			_lily_pool(s)
			if left:_tree_arch(s,PINE,Color("f297b3"))
			else:_pagoda_lamp()
		"lanterns":
			_pole(4.5)
			if left:_ice_crown()
			else:
				var old:=start(Vector3.ZERO,0.,.69)
				_tower()
				_lens()
				frame=old
		"coal":
			if left:_chimney(3.23,SOOT)
			else:_coal_crane()
		"prison":
			if left:_gibbet()
			else:_gatehouse()
		"cats":
			_pole(3.72 if left else 4.34)
			_monument("cat")
		"agate":_stone_oak(s)
		"inferno":
			_spike(s)
			_brazier(.93)
		"banners":
			if left:_warstand()
			else:_ballista()
		"bower":
			_tree_arch(s,Color("31904f"),Color("ff96b3"))
			_flower_spray(s)
		"jade":
			_jade_pier()
		"riftwall":
			_shards(s)
		"marble":
			_colonnade(3.47,false)
			var old:=start(Vector3(0,.26,.59),-.31*s,.73)
			_monument("statue")
			frame=old

func _attachment(p:Vector3,form:String,speed:float):
	moving.append({"base":frame.translated_local(p),"form":form,"speed":speed})

func moving_parts(host:Node3D,material:ShaderMaterial)->Array:
	var parts:=[]
	for spec in moving:
		var form=get_script().new()
		form.prepare(province)
		form._movement(spec.form)
		var unit:=MeshInstance3D.new()
		unit.mesh=form.finish()
		unit.material_override=material
		unit.name="Moving_"+spec.form
		unit.transform=spec.base
		host.add_child(unit,true)
		parts.append([unit,spec.base,spec.form,spec.speed])
	return parts

static func animate(parts:Array,time:float):
	for m in parts:
		var t:float=time*m[3]
		var turn:=Transform3D.IDENTITY
		match m[2]:
			"drum","facet","armillary":
				turn=turn.rotated(Vector3.UP,t)
				if m[2]=="facet":turn.origin.y=.12*sin(t*1.95)
			"swarm","sparks","fountain","incense","geodes":
				turn=turn.rotated(Vector3.UP,t)
				turn.origin.y=(.112 if m[2]=="fountain" else .236)*sin(t*2.17)
			"weathervane","watch":turn=turn.rotated(Vector3.UP,t)
			"chime","shackle","catch","mirror","yarn","tassels":
				turn=turn.rotated(Vector3.BACK,.244*sin(t)+.061*sin(1.631*t))
			"weight":turn=turn.rotated(Vector3.BACK,.389*sin(t))
			"skip":turn.origin=Vector3(sin(t)*2.36,.18*pow(sin(t),2),0)
			_:turn=turn.rotated(Vector3.BACK,t)
		m[0].transform=m[1]*turn

func _movement(form:String):
	match form:
		"sails":
			for i in 4:
				var arm:=Vector3(cos(i*PI*.5),sin(i*PI*.5),0)
				var edge:=arm.cross(Vector3.BACK)*.484
				rod(Vector3.ZERO,arm*1.768,.061,BEAM)
				face([arm*.42,arm*1.74,arm*1.74+edge,arm*.52+edge*.45],IVORY,CLOTH)
				for j in 5:
					var p:=arm*(.61+j*.274)
					rod(p,p+edge*(.534+j*.111),.026,OAK)
			jewel(0,0,.079,.219,BRASS)
		"gear","paddles":
			_wheel(Vector3.ZERO,.918)
			for j in 18:
				var d:=Vector3(cos(j*TAU/18),sin(j*TAU/18),0)
				var q:=d.cross(Vector3.BACK)
				if form=="paddles":
					rod(d*.89-Vector3.BACK*.243,d*.89+Vector3.BACK*.243,.085,OAK)
					face([d*.81-q*.15,d*.81+q*.15,d*1.191+q*.155,d*1.191-q*.155],BRONZE,METAL)
				else:rod(d*.896,d*1.11,.119,COPPER,METAL,5)
				if j%3==0:jewel(d.x*.898,d.y*.898,.087,.056,BRASS)
		"weight":
			rod(Vector3.ZERO,Vector3.DOWN*2.04,.068,BRASS,METAL)
			_medal(Vector3.DOWN*2.066,.434,BRASS,METAL,18)
			_medal(Vector3(0,-2.066,.026),.322,cloth,METAL)
			trim(0,-2.066,.05,.372,.518,IVORY)
		"drum":
			band(0,0,-.81,.657,1.62,roof,METAL,12)
			for y in [-.84,-.619,.599,.789]:band(0,0,y,.714,.079,BRASS,METAL,12)
			for j in 8:
				var old:=start(polar(0,0,0,.652,j*TAU/8.),j*TAU/8.)
				trim(0,0,0,.381,.88,aura)
				frame=old
		"skip":
			for s in S:rod(Vector3(s*.47,-.86,0),Vector3(0,0,0),.037,IRON,METAL)
			_wheel(Vector3.ZERO,.176)
			ring(0,0,-1.43,.357,-.867,.52,BEAM,WOOD,8)
			band(0,0,-.91,.532,.099,IRON,METAL,8)
			for j in 6:
				var p:=polar(0,-.799,0,.287,j*TAU/6.)
				jewel(p.x,p.y,p.z,.182,BRASS)
		"facet":
			for s in S:
				ring(0,0,0,.574,s*1.112,.008,aura if s>0 else cloth,GLASS,5)
				for j in 5:rod(polar(0,0,0,.58,j*TAU/5),Vector3.UP*s*1.117,.021,BRASS,METAL)
			band(0,0,-.054,.603,.108,BRASS,METAL)
		"armillary":
			for k in 3:
				var old:=start(Vector3.ZERO,k*1.018)
				for j in 24:
					var a:=TAU*j/24.
					var b:=TAU*(j+1)/24.
					var p:=Vector3(cos(a),sin(a),0)*(1.+.116*k)
					rod(p,Vector3(cos(b),sin(b),0)*(1.+.116*k),.035,BRASS,METAL,6)
					if j==k*9:jewel(p.x,p.y,p.z,.182,cloth if k%2 else aura,GLASS)
				frame=old
			jewel(0,0,0,.444,light,LIGHT)
		"hand":
			rod(Vector3(0,-.189,0),Vector3.UP*.927,.069,BRASS,METAL,4,.042)
			jewel(0,0,.042,.125,BRONZE)

func _pole(h:float):
	band(0,0,0,.502,.246,BEAM,WOOD,8)
	ring(0,0,.24,.237,h,.118,OAK,WOOD,8)
	for y in [.24,.68,h-.343,h-.096]:band(0,0,y,.274 if y<1. else .164,.113,BRONZE,METAL,8)
	jewel(0,h+.083,0,.148,BRASS)

func _line(h:float,dip:float,n:int,form:String):
	for j in n:
		var u:=float(j)/n
		var v:=float(j+1)/n
		var a:=Vector3((2*u-1.)*span,h-dip*sin(PI*u),0)
		var b:=Vector3((2*v-1.)*span,h-dip*sin(PI*v),0)
		var p:=a.lerp(b,.5)
		rod(a,b,.034,BEAM)
		match form:
			"flags":
				var shade:Color=[cloth,IVORY,ROSE,BRASS,PINE][j%5]
				var end:=p+Vector3(.094,-.534,.117)
				face([a,b,end],shade,CLOTH)
				rod(a,end,.016,BRASS,METAL)
			"lights":
				var y:=p.y-.314-.22*(j%2)
				rod(p,Vector3(p.x,y,0),.018,BRONZE)
				band(p.x,0,y-.21,.164,.352,aura if j%2 else Color("ffc050"),GLASS,8)
				for off in [-.248,.121]:band(p.x,0,y+off,.178,.063,BRASS,METAL,8)
			"floats":jewel(p.x,p.y,0,.111,ROSE if j%3==0 else IVORY)
			"sigils":
				face([a,b,p+Vector3.DOWN*.542],cloth,METAL)
				jewel(p.x,p.y-.188,.048,.088,aura,GLASS)

func _gallery(h:float,rise:float,vines:bool):
	for j in 16:
		var a:=j*PI/16.
		var b:=(j+1)*PI/16.
		var p:=Vector3(span*cos(a),h+rise*sin(a),0)
		var q:=Vector3(span*cos(b),h+rise*sin(b),0)
		rod(p,q,.283,BEAM if vines else wall,WOOD if vines else STONE,6)
		rod(p+Vector3.BACK*.273,q+Vector3.BACK*.273,.062,BRASS,METAL)
		if vines:_spray(p,a,PINE)
		elif j%2==1:rod(p,p+Vector3.UP*(.68*sin(a)),.131,IVORY,STONE,5,.017)

func _palette():
	band(0,0,0,.787,.187,BEAM,WOOD)
	for i in 7:
		var p:=Vector3((i-3)*.163,.14,0)
		var q:=Vector3(p.x*2.51,2.134+.68*cos(i*1.953),0)
		var col:Color=[ROSE,FIRE,BRASS,PINE,WATER_BLUE,cloth,IVORY][i]
		rod(p,q,.069,OAK)
		rod(q.lerp(p,.12),q,.103,BRASS,METAL)
		rod(q,q+(q-p).normalized()*.513,.161,col,CLOTH,7,.006)
	_medal(Vector3(0,.938,.097),.803,OAK,WOOD,16)
	for j in 9:
		var a:=TAU*j/9.
		_medal(Vector3(.585*cos(a),.93+.585*sin(a),.14),.135,[FIRE,ROSE,PINE,WATER_BLUE,IVORY][j%5],CLOTH)

func _jars():
	for j in 5:
		var x:=(j-2)*.337
		var h:=.293+.287*absf(sin(j))
		ring(x,.751,.091,.133,h,.19,ROSE if j%2 else BRONZE,STONE,8)
		band(x,.751,h,.157,.067,BRASS,METAL,8)
		band(x,.751,h+.07,.122,.009,[cloth,PINE,IVORY,ROSE,FIRE][j],GLASS,8)

func _target():
	for s in S:rod(Vector3(.743*s,0,0),Vector3(-.321*s,2.312,0),.084,BEAM)
	for i in 6:_medal(Vector3(0,1.46,.1+i*.012),.97-.159*i,[OAK,IVORY,ROSE,IVORY,ROSE,BRASS][i],STONE,20)
	for j in 4:
		var p:=Vector3(.136*j-.15,1.321+.121*sin(j*4.2),.195)
		var q:=p+Vector3(.117*j,.472,.768)
		rod(p,q,.023,BEAM)
		jewel(q.x,q.y,q.z,.08,ROSE)
	for s in S:jewel(.65*s,.18,.287,.162,STONE_GREY)

func _windmill(water:bool):
	ring(0,0,0,.793,2.31,.52,wall,STONE,8)
	band(0,0,2.21,.681,.194,BRONZE,METAL,8)
	ring(0,0,2.41,.901,3.168,.02,roof,TILE,8)
	var h:=1.38 if water else 2.1
	rod(Vector3(0,h,0),Vector3(0,h,1.),.139,BEAM)
	_attachment(Vector3(0,h,.949),"paddles" if water else "sails",-.709 if water else .436)

func _bone_rack(s:float):
	for j in 4:
		var z:=(j-1.5)*.479
		var p:=Vector3(0,.134,z)
		var height:=4.074-.23*j
		for k in 9:
			var a:=(k+1)*.224
			var q:=Vector3((sin(a)*1.26-.823*a)*s,height*(1.-cos(a))*.65+.134,z-.073*k)
			rod(p,q,.287-.023*k,IVORY,STONE,7,.255-.027*k)
			p=q
		rod(p,p+Vector3(-1.359*s,.391,-.18),.102,IVORY,STONE,7,.009)
	band(0,0,0,.915,.304,SOOT,STONE,8)
	for j in 3:rod(Vector3(0,.232,.75),Vector3((j-1.)*.33,1.791+.286*(j%2),.941),.147,IVORY,STONE,6,.009)

func _colonnade(h:float,crown:bool):
	band(0,0,0,.879,.361,STONE_GREY,STONE,12)
	band(0,0,.361,.698,.162,BRASS,METAL)
	band(0,0,.521,.518,h-.57,wall,STONE,12)
	for j in 12:
		var p:=polar(0,.56,0,.537,j*TAU/12.)
		rod(p,p+Vector3.UP*(h-.66),.077,IVORY,STONE,5)
	if crown:
		box(0,h-.2,0,1.546,.211,1.54,IVORY)
		box(0,h,0,1.796,.191,1.791,wall)
	else:
		for j in 9:
			var p:=polar(0,h-.123,0,.334,j*TAU/9.)
			rod(p,p+Vector3.UP*rng.randf_range(.121,.512),.16,wall,STONE,5,.035)

func _tree_arch(s:float,leaves:Color,bloom:Color):
	var p:=Vector3.ZERO
	for i in 5:
		var q:=Vector3(s*.263*sin(i*.941),.88*(i+1),-.3*sin(i))
		rod(p,q,.514-i*.066,BEAM,WOOD,9,.448-i*.066)
		for j in 3:
			var a:=i*1.4+j*TAU/3.
			var v:=polar(q.x,q.y+.548,q.z,.715+.314*i,a)
			rod(p,v,.146,OAK,WOOD,6,.044)
			if i>0:
				_spray(v,a,leaves)
				_spray(v+Vector3.UP*.27,a*1.86,leaves.lightened(.132))
				for k in 4:
					var bud:=v+Vector3(.627*cos(k*1.72),.24*sin(k),.69*sin(k*2.1))
					jewel(bud.x,bud.y,bud.z,.122,bloom,CLOTH)
		p=q
	for j in 7:rod(Vector3.UP*.781,polar(0,.004,0,1.,j*TAU/7),.184,BEAM,WOOD,6,.051)

func _weapons(s:float):
	for j in 4:
		var p:=Vector3((j-1.5)*.389,.014,.61)
		var q:=p+Vector3((j-1.5)*.167,2.83-.163*(j%2),.037*s)
		rod(p,q,.04,OAK)
		rod(q,q+Vector3.UP*.539,.126,IVORY,METAL,4,.018)
		jewel(q.x,q.y,q.z,.086,BRASS)
	var c:=Vector3(0,.766,.75)
	_medal(c,.741,BRONZE,METAL)
	_medal(c+Vector3.BACK*.043,.67,cloth,METAL)
	trim(0,.766,.864,.923,1.163,BRASS)

func _beacon_pole(h:float):
	_pole(h)
	ring(0,0,h-.442,.19,h,.732,IRON,METAL,7)
	for j in 9:
		var p:=polar(0,h,0,.421,TAU*j/9)
		rod(p,Vector3(p.x*.417,h+.341+rng.randf()*.653,p.z*.38),.211,aura,LIGHT,6,.002)

func _watchtower():
	for s in S:
		for t in S:
			var p:=Vector3(s*.751,0,t*.72)
			rod(p,p+Vector3.UP*2.315,.131,BEAM)
			rod(p,Vector3(-p.x,2.182,p.z),.081,OAK)
	box(0,2.36,0,2.114,.202,2.1,OAK,WOOD)
	for y in [2.53,3.2]:box(0,y,0,1.968,.11,1.947,BEAM,WOOD)
	var old:=start(Vector3(0,2.521,0),0.,.74)
	_monument("skull")
	frame=old
	_chain(Vector3(.741,.121,.74),Vector3(.741,2.282,.74),8)

func _awning(s:float):
	for k in S:
		var q:=Vector3(.774*k,2.263,.682)
		rod(Vector3(q.x,0,q.z),q,.068,OAK)
		rod(q,Vector3(0,3.083,0),.057,BEAM)
		if k<0.:face([q,Vector3(0,3.071,0),Vector3(-.774*k,2.263,.682)],cloth,CLOTH)
		flag(.686*k,2.297,.689,.469,1.12,cloth if k==s else ROSE)
	_jars()

func _woodpile():
	for j in 4:
		for k in 4-j:
			var p:=Vector3((k-(3.-j)*.5)*.48,.247+j*.424,-.891)
			var q:=p+Vector3.BACK*1.712
			rod(p,q,.264,BEAM,WOOD,8)
			_medal(q,.216,Color("d69d53"),WOOD,8)
			_medal(q+Vector3.BACK*.012,.111,BRONZE,WOOD,8)
	var old:=start(Vector3(.22,1.321,0),0.,.83)
	_cut()
	frame=old

func _bear_pole():
	_pole(2.421)
	for s in S:
		box(s*.511,2.91,0,.443,.608,.342,BEAM,WOOD)
		jewel(.338*s,2.366,.547,.092,FIRE,GLASS)
		jewel(.342*s,1.867,.71,.156,IVORY)
	ring(0,0,1.664,.63,2.456,.891,BEAM,WOOD,8)
	ring(0,0,2.456,.891,2.944,.426,OAK,WOOD,8)
	box(0,2.016,.664,.539,.418,.377,OAK,WOOD)
	box(0,2.116,.926,.212,.164,.151,IRON,METAL)
	flag(0,1.728,.294,1.079,1.251,cloth)

func _sailboat(s:float):
	_pole(4.49)
	rod(Vector3(-1.491,3.951,0),Vector3(1.49,3.951,0),.078,BEAM)
	for j in 12:
		var a:=(j-6.)*.222
		var b:=a+.222
		var shade:=cloth if j%2 else IVORY
		var p:=Vector3(a,3.88,0)
		var q:=Vector3(b,3.88,0)
		var m:=Vector3(a+.359*s,2.591,.61)
		var n:=Vector3(b+.359*s,2.591,.61)
		face([p,m,n,q],shade,CLOTH)
		face([m,Vector3(a+.519*s,1.197,.217),Vector3(b+.519*s,1.197,.217),n],shade,CLOTH)
	for k in S:barrel(.519*k,.351,0,.847)
	flag(.362,4.531,0,.717,.433,ROSE)

func _saltworks():
	_windmill(true)
	for j in 3:
		var p:=Vector3((j-1.)*.469,.13,.726)
		ring(p.x,p.z,.003,.423,.54+.296*sin(j*2.73),.036,SNOW,STONE,6)

func _chimney(h:float,brick:Color):
	ring(0,0,0,.882,h,.431,brick,STONE,10)
	for j in 6:
		var y:=j*(h-.151)/5.
		band(0,0,y,.94-y/h*.43,.103,BRONZE,METAL)
	band(0,0,h,.612,.188,SOOT,STONE)
	band(0,0,h+.192,.412,.031,FIRE,LIGHT)
	for j in 8:
		var p:=polar(0,h+.17,0,.336,TAU*j/8)
		rod(p,p+Vector3(.162*cos(j*.73),.611+.296*sin(j),-.211),.127,Color("ff6023"),LIGHT,6,.006)
	box(0,.707,.733,.813,1.147,.188,IRON,METAL)
	box(0,.604,.837,.68,.817,.094,FIRE,LIGHT)
	for j in 5:box((j-2)*.129,.604,.901,.036,.827,.049,SOOT,METAL)

func _statue_inlay():
	var old:=start(Vector3(0,.074,.726),0.,.53)
	_warrior()
	frame=old

func _ice_crown():
	for j in 15:
		var a:=j*2.39
		var v:=polar(0,.014,0,.726,a)
		var p:=Vector3(v.x,.016,v.z)
		var q:=p+Vector3(.536*v.x,1.216+j*.16,.514*v.z)
		var c:=Color("6383a4").lerp(Color("8acfe3"),j/15.)
		rod(p,q,.191,c,GLASS,5,.334)
		rod(q,q+(q-p).normalized()*.639,.337,SNOW,STONE,5,.007)
	for j in 7:jewel(.724*sin(j),.127,.67*cos(j),.362,SNOW,STONE)

func _fir():
	band(0,0,0,.264,3.76,BEAM,WOOD,8)
	for k in 5:
		var h:=.774+k*.613
		var r:=1.316-k*.186
		ring(0,0,h,r,h+1.43,.02,PINE,STONE,9)
		ring(0,0,h+.261,r*.876,h+1.54,.01,SNOW,STONE,9)
		for i in 9:
			var p:=polar(0,h+.264,0,r*.826,TAU*i/9.)
			rod(p,p-Vector3.UP*rng.randf_range(.188,.652),.086,SNOW,GLASS,5,.011)
	for j in 6:jewel(.58*sin(j),.171,.615*cos(j),.417,SNOW,STONE)

func _elevator(s:float):
	for k in S:
		var p:=Vector3(.739*k,0,0)
		rod(p,Vector3(0,4.594,0),.138,BEAM)
		rod(p+Vector3.BACK*.642,Vector3(0,4.45,0),.09,OAK)
	for j in 8:
		var h:=.43+j*.489
		box(0,h,.09,1.631-h*.273,.113,.171,BEAM,WOOD)
	_attachment(Vector3(0,3.494,.253),"gear",.691*s)
	_ore()

func _ropeway():
	# The two guide wires and the bucket carriage follow the same parabola.
	for j in 24:
		var x:=(j/12.-1.)*span
		var y:=x+span/12.
		rod(Vector3(x,4.03+.18*pow(x/2.36,2),0),Vector3(y,4.03+.18*pow(y/2.36,2),0),.045,IRON,METAL)
	_attachment(Vector3(0,4.07,0),"skip",.462)

func _crag(s:float):
	for j in 6:
		var p:=polar(0,.011,0,.682,TAU*j/6.)
		var q:=p+Vector3(.532*s,.424+j*.34,-.513)
		rod(p,q,.383,SOOT,STONE,6,.101)
		rod(q,q+Vector3.UP*.319,.113,aura,GLASS,6,.011)

func _facet(h:float):
	ring(0,0,.023,.674,h-1.124,.216,roof,STONE,8)
	band(0,0,h-1.149,.287,.078,BRASS,METAL)
	_attachment(Vector3(0,h+.174,.147),"facet",.741)

func _crescent():
	band(0,0,0,.849,.227,BRONZE,METAL)
	band(0,0,.226,.587,.651,SOOT,STONE)
	for i in 24:
		var a:=(i-12)*.184
		var b:=a+.184
		var p:=Vector3(-cos(a),sin(a),0)*1.37+Vector3(0,2.16,0)
		var q:=Vector3(-cos(b),sin(b),0)*1.37+Vector3(0,2.16,0)
		rod(p,q,.262*cos(a*.72),BRASS,METAL,6,.262*cos(b*.72))
		rod(p+Vector3.BACK*.259,q+Vector3.BACK*.259,.021,aura,GLASS)
	rod(Vector3(.801,3.257,0),Vector3(.801,2.493,0),.021,BRONZE)
	jewel(.801,2.184,0,.402,aura,GLASS)
	_candles()

func _prayer_wheel():
	_pole(3.21)
	_attachment(Vector3(0,1.58,0),"drum",.87)
	ring(0,0,2.616,.85,3.336,.004,roof,TILE,8)

func _orrery(s:float):
	ring(0,0,0,.84,.613,.498,wall,STONE,10)
	band(0,0,.615,.613,.217,BRASS,METAL)
	_attachment(Vector3(0,2.113,0),"armillary",s*.611)
	for i in 7:
		var p:=polar(0,.189,0,.813,i*TAU/7)
		jewel(p.x,p.y,p.z,.11,aura,GLASS)

func _nest_tower():
	ring(0,0,0,.771,2.55,.552,STONE_GREY,STONE,9)
	for j in 5:band(0,0,j*.561,.812-j*.045,.127,wall,STONE,9)
	var old:=start(Vector3(0,2.467,0),0.,1.107)
	_nest()
	frame=old
	_weapons(-1.)

func _cracked_egg():
	band(0,0,0,.937,.317,BEAM,WOOD,8)
	ring(0,0,.313,.542,1.21,.931,IVORY,STONE,9)
	for j in 9:
		var p:=polar(0,1.211,0,.934,j*TAU/9)
		var q:=polar(0,1.211,0,.934,(j+1)*TAU/9)
		face([p,q,(p+q)*.419+Vector3.UP*(.69+.328*sin(j*2.774))],IVORY,STONE)
	rod(Vector3(0,.66,0),Vector3(0,2.06,0),.421,SOOT,STONE,6,.219)
	for s in S:rod(Vector3(s*.162,1.826,0),Vector3(s*.863,2.814,-.36),.139,BRONZE,METAL,6,.016)
	jewel(0,2.124,.06,.436,BRONZE)
	for s in S:jewel(.181*s,2.146,.401,.078,FIRE,LIGHT)

func _candles():
	for i in 12:
		var p:=polar(0,.42,0,.832,i*TAU/12)
		var h:=.456+.705*absf(cos(i*1.31))
		band(p.x,p.z,0,.083,h,IVORY,STONE,7)
		rod(Vector3(p.x,h,p.z),Vector3(p.x+.05,h+.264,p.z),.072,light,LIGHT,5,.004)

func _fetters():
	for s in S:
		var p:=Vector3(.394*s,0,0)
		var q:=Vector3(.936*s,3.427,-.174)
		rod(p,q,.248,IVORY,STONE,7,.034)
		_chain(Vector3(.477*s,.109,.237),q,11)
	_wheel(Vector3(0,1.96,0),.926)
	_chain(Vector3(0,.141,.24),Vector3(0,2.873,.24),9)
	jewel(0,1.883,.245,.308,aura,LIGHT)

func _pendulum():
	for s in S:box(.677*s,1.824,0,.237,3.667,.28,BEAM,WOOD)
	box(0,3.394,0,1.795,.258,.568,OAK,WOOD)
	_attachment(Vector3(0,3.276,.213),"weight",1.97)
	_roof(1.182,.49,3.548,.59)

func _dial():
	_pole(3.623)
	_medal(Vector3(0,2.281,.237),1.221,BRASS,METAL,32)
	_medal(Vector3(0,2.281,.251),1.12,DARK,STONE,32)
	for j in 12:
		var d:=Vector3(cos(j*PI/6),sin(j*PI/6),0)
		var p:=Vector3(0,2.281,.301)
		rod(p+d*.882,p+d*1.077,.041,IVORY,METAL)
	_attachment(Vector3(0,2.281,.317),"hand",-.283)

func _drying_net():
	for s in S:box(.892*s,1.173,.38,.091,2.346,.12,BEAM,WOOD)
	for i in 10:
		var p:=Vector3((i-4.5)*.201,2.284,.411)
		rod(p,p-Vector3.UP*(1.564+.19*cos(i*2.19)),.021,IVORY)
		var q:=Vector3(-.898,2.284-i*.157,.412)
		rod(q,q+Vector3.RIGHT*1.796,.019,IVORY)
		if i%3==0:
			var a:=p-Vector3.UP*(.416+.673*absf(sin(i)))
			rod(a,a+Vector3.UP*.364,.164,WATER_BLUE,METAL,6,.021)
			rod(a,a-Vector3.UP*.373,.162,IVORY,METAL,6,.021)
			jewel(a.x,a.y+.149,a.z+.122,.033,SOOT)

func _crab_traps():
	for i in 3:
		var old:=start(Vector3(-.456+i*.496,.513 if i==1 else 0.,.538),0.,.869)
		for j in 12:
			var p:=polar(0,0,0,.412,j*TAU/12)
			rod(p,p+Vector3.UP*.731,.037,OAK)
		for y in [.078,.329,.668]:band(0,0,y,.42,.054,BEAM,WOOD,12)
		frame=old
	for k in S:flag(.357*k,3.551,0,.674,.685,ROSE if k>0 else IVORY)

func _gearpost():
	_pole(3.747)
	_attachment(Vector3(0,1.233,.626),"gear",-.511)
	var prev:=start(Vector3(0,2.921,.612),0.,.731)
	_attachment(Vector3.ZERO,"gear",.699)
	frame=prev
	for s in S:rod(Vector3(.614*s,0,0),Vector3(0,3.161,0),.094,IRON,METAL,6)

func _prism_bank(s:float):
	for i in 6:
		var p:=polar(0,.085,0,.641,TAU*i/6.)
		var q:=p+Vector3(.582*p.x,.714+.617*cos(i*.624*s),p.z*.642)
		rod(p,q,.184,aura,GLASS,5,.007)
	band(0,0,0,.719,.226,BRASS,METAL,8)

func _lily_pool(s:float):
	band(0,0,0,1.,.159,BRASS,METAL,12)
	band(0,0,.159,.948,.074,WATER_BLUE,WATER,12)
	for j in 8:
		var p:=polar(0,.23,0,.727,j*TAU/8.)
		band(p.x,p.z,.241,.223,.015,PINE,STONE,8)
		if j%2==0:
			for i in 7:
				var q:=polar(p.x,.489,p.z,.197,i*TAU/7.)
				rod(p,q,.076,Color("ff81b3"),CLOTH,5,.006)
			jewel(p.x,.377,p.z,.089,BRASS)
	var old:=start(Vector3(0,.243,-.49),s*.21,.37)
	_lotus()
	frame=old

func _pagoda_lamp():
	_pole(3.24)
	band(0,0,1.272,.624,1.127,Color("ff889a"),GLASS,8)
	_pagoda(1.162,1.162,2.385,.84)
	for i in 8:
		var p:=polar(0,1.243,0,.625,i*PI/4)
		rod(p,p+Vector3.UP*1.149,.042,BRONZE,METAL)

func _coal_crane():
	_pole(3.48)
	rod(Vector3(0,1.813,0),Vector3(-1.12,3.64,0),.128,BEAM)
	box(0,3.534,0,2.764,.179,.168,BEAM,WOOD)
	_wheel(Vector3(-1.21,3.56,.097),.246)
	rod(Vector3(-1.21,3.514,.148),Vector3(-1.21,2.321,.148),.031,IRON,METAL)
	box(-1.21,2.283,.13,.493,.417,.601,BRONZE,METAL)
	for j in 17:
		var p:=polar(0,.204+.076*(j%3),0,.744-.036*j,2.391*j)
		jewel(p.x,p.y,p.z,.322,SOOT,STONE)

func _gibbet():
	_pole(4.382)
	box(0,4.136,0,2.38,.212,.238,BEAM,WOOD)
	for s in S:
		_chain(Vector3(.723*s,2.981,0),Vector3(.723*s,4.113,0),4)
		var x:float=.719*s
		for j in 9:
			var p:=polar(x,1.824,0,.456,j*TAU/9)
			rod(p,p+Vector3.UP*1.15,.033,IRON,METAL)
		for y in [1.82,2.959]:band(x,0,y,.478,.086,IRON,METAL,9)
		jewel(x,2.417,0,.221,light,GLASS)

func _gatehouse():
	for s in S:box(.792*s,1.617,0,.334,3.237,.681,wall)
	for j in 6:
		var x:=(j-2.5)*.216
		box(x,1.737,0,.086,2.69,.078,IRON,METAL)
		rod(Vector3(x,.473,0),Vector3(x,.109,0),.109,IRON,METAL,5,.008)
	for y in [.832,1.846,2.845]:box(0,y,.047,1.263,.113,.076,BRONZE,METAL)
	box(0,3.252,0,2.106,.236,.941,wall)
	var old:=start(Vector3(0,3.347,0),0.,.664)
	_monument("skull")
	frame=old

func _catwalk():
	for i in 21:
		var u:=i/20.
		var p:=Vector3((2.*u-1.)*span,3.72+.62*u-.939*sin(PI*u),0)
		box(p.x,p.y,p.z,.314,.131,.667,OAK,WOOD)
		for s in S:box(p.x,p.y-.086,s*.217,.399,.081,.075,BEAM,WOOD)
		if i in [4,12,17]:
			var old:=start(p,.22*i,.363)
			_monument("cat")
			frame=old

func _stone_oak(s:float):
	var old:=start(Vector3.ZERO,.409*s,.796)
	_monument("stone_tree")
	frame=old
	_prism_bank(s)

func _spike(s:float):
	for i in 6:
		var p:=polar(0,0,0,.61,i*TAU/6.)
		var q:=p+Vector3(s*(.86-i*.25),2.24+i*.391,-.38)
		rod(p,q,.379,SOOT,STONE,6,.138)
		rod(q,q+Vector3(-s*.496,.934,.092),.143,ROSE,GLASS,6,.006)
		var v:=p+Vector3.BACK*.19
		rod(v,q+Vector3.BACK*.11,.061,FIRE,LIGHT,5,.013)

func _brazier(z:float):
	band(0,z,.059,.294,.687,BRONZE,METAL)
	ring(0,z,.621,.283,1.074,.514,IRON,METAL,9)
	for j in 8:
		var p:=polar(0,1.101,z,.353,j*TAU/8.)
		rod(p,p+Vector3(.218*sin(j),.61+.32*cos(j),.041),.136,FIRE,LIGHT,6,.004)

func _warstand():
	for j in 3:
		var x:=(j-1)*.76
		var h:=3.371+.782*(j%2)
		rod(Vector3(x,0,0),Vector3(x,h,0),.071,BEAM)
		rod(Vector3(x,h,0),Vector3(x,h+.531,0),.159,BRASS,METAL,4,.004)
		flag(x,h-.121,0,.689,1.918,[ROSE,cloth,IVORY][j])
	_weapons(1.)

func _flower_spray(s:float):
	for j in 9:
		var p:=polar(0,0,0,.741,j*TAU/9.)
		var q:=p+Vector3(.339*s,.952+.583*cos(j),.337)
		rod(p,q,.029,PINE)
		for k in 5:
			var v:=q+Vector3(cos(k*TAU/5),sin(k*TAU/5),.113)*.243
			rod(q,v,.096,Color("ff92be"),CLOTH,6,.046)
		jewel(q.x,q.y,q.z,.089,BRASS)

func _jade_pier():
	band(0,0,0,.759,.386,IVORY,STONE,8)
	band(0,0,.386,.317,4.01,Color("286659"),STONE,8)
	for h in [.351,.764,3.128,3.98,4.214]:band(0,0,h,.424,.146,BRASS,METAL,8)
	for i in 4:
		trim(0,1.074+.528*i,.318,.291,.414,aura)

func _torii():
	box(0,3.25,0,span*2.41,.241,.377,roof,WOOD)
	box(0,4.18,0,span*2.52,.332,.606,cloth,WOOD)
	var old:=start(Vector3(0,4.241,0))
	_pagoda(span*1.357,1.247,0.,.717)
	frame=old
	for s in S:
		for j in 3:
			var x:float=(span-j*.521-.521)*s
			rod(Vector3(x,3.12,0),Vector3(x,2.661,0),.024,BEAM)
			jewel(x,2.593,0,.196,ROSE,GLASS)

func _shards(s:float):
	for j in 7:
		var p:=Vector3((j-3)*.227,.039,.33*sin(j))
		var h:=4.389-.569*absf(j-3)
		var q:=Vector3(p.x*1.379*s,h,0)
		rod(p,q,.209,SOOT,STONE,6,.072)
		rod(q,q+Vector3.UP*.586,.161,aura,GLASS,6,.007)
		if j%2==0:jewel(q.x,h*.471,.27,.179,aura,GLASS)
