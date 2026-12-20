extends "res://districts/procession.gd"

# The same craft is recognisable at the town gate, either side of the
# market door, and at the producer's counter. The indoor view leaves the
# centre open so that the actual merchant is visible behind the goods.
func table(n:int,indoors:bool)->ArrayMesh:
	prepare(n)
	_countertop(indoors)
	return finish()

# An indoor display of the local craft, arranged as a pair of miniatures.
# The stand fills the alcove without obscuring the shopkeeper or the exit.
func stand(n:int)->ArrayMesh:
	prepare(n)
	for s in S:
		var x:float=s*.774
		band(x,0,0,.724,.128,BEAM,WOOD,8)
		band(x,0,.128,.61,.54,OAK,WOOD,8)
		band(x,0,.668,.719,.087,BRASS,METAL,8)
		var old:=start(Vector3(x,.756,0),.211*s,.296 if school=="grove" else .39)
		_wing(s)
		frame=old
	_freeze()
	return finish()

func _stall():
	_countertop(false)

func _countertop(indoors:bool):
	var top:=1.06 if indoors else .91
	var half:=1.57 if indoors else 1.36
	for s in S:
		var x:float=(half-.169)*s
		box(x,top*.5,0,.179,top,.716,BEAM,WOOD)
		box(x,top*.53,.381,.223,top*.68,.082,BRONZE,METAL)
		for j in 3:jewel(x,.226+j*.227,.441,.042,BRASS)
	box(0,top*.474,0,half*1.897,top*.73,.644,OAK,WOOD)
	box(0,top-.064,0,half*2.,.128,.986,BEAM,WOOD)
	box(0,top+.015,0,half*2.+.065,.046,1.028,OAK,WOOD)
	for j in 12:
		var u:=half*(j-6.)/6.
		var v:=half*(j-5.)/6.
		var dip:=.567 if j%2==0 else .426
		face([Vector3(u,top,.512),Vector3(v,top,.512),Vector3((u+v)*.5,top-dip,.566)],cloth if j%2 else roof,CLOTH)
		jewel((u+v)*.5,top-dip,.546,.044,BRASS)
	for s in S:
		var x:float=s*(half-.122)
		if indoors:
			band(x,0,top+.038,.092,.701,BRONZE,METAL)
			jewel(x,top+.963,0,.222,aura,GLASS)
		else:
			rod(Vector3(x,.014,-.327),Vector3(x,2.479,-.327),.074,BEAM)
			rod(Vector3(x,1.692,-.327),Vector3(x,2.267,.616),.053,OAK)
	if not indoors:_awning_top(half)
	var old:=start(Vector3(0,top+.051,.071),.025,.87 if indoors else .811)
	_sample()
	frame=old

func _awning_top(half:float):
	var gable:=school in ["stave","lodge","garden","court","foundry","gaol"]
	var exotic:=school in ["pagoda","grove","prism","infernal"]
	if gable or exotic:
		var old:=start(Vector3(0,0,-.102))
		_roof(half+.321,1.103,2.276,.746)
		frame=old
		return
	for j in 10:
		var a:=(j-5.)*.326
		var b:=a+.326
		var color:=cloth if j%2 else IVORY
		var p:=Vector3(a,2.612,-.913)
		var q:=Vector3(b,2.612,-.913)
		for k in 5:
			var u:=(k+1.)/5.
			var m:=Vector3(a,2.61-.412*u-.249*sin(u*PI),-.913+1.891*u)
			var n:=m+Vector3.RIGHT*.326
			face([p,q,n,m],color,CLOTH)
			p=m
			q=n
		face([p,q,p.lerp(q,.5)-Vector3.UP*.235],color,CLOTH)

func _sample():
	# Each product is modelled in its own local frame. Three small articles
	# flank a larger demonstration piece, or one long object fills the tray.
	for j in 3:
		var old:=start(Vector3((j-1)*.923,0,.059 if j==1 else -.067),.213*(j-1),.441 if j==1 else .337)
		match province:
			0:
				if j==1:_palette()
				else:_jars()
			1:
				if j==1:_target()
				else:
					band(0,0,0,.546,.134,BEAM,WOOD)
					rod(Vector3.UP*.1,Vector3(.324,1.463,0),.326,IVORY,STONE,7,.003)
			2:
				for k in 3:
					var q:=Vector3((k-1)*.501,1.389+.241*(k%2),0)
					rod(Vector3.ZERO,q,.082,BEAM)
					rod(q,q+Vector3.UP*.781,.246,IVORY,STONE,4,.007)
			3:_remnant()
			4:
				ring(0,0,0,.436,.914,.637,OAK,WOOD,9)
				_spray(Vector3.UP*.934,j*.59,PINE)
			5:
				for s in S:
					var p:=Vector3(.46*s,1.038,0)
					rod(Vector3.ZERO,p,.078,BEAM)
					_spray(p,j*1.01,PINE)
					jewel(p.x,p.y,p.z,.167,light,GLASS)
			6:
				lantern(0,0,0,1.32)
				lantern(.419,.339,0,.87)
			7:
				_wheel(Vector3(0,1.101,0),.956)
				for s in S:rod(Vector3(.171*s,.09,0),Vector3(.261*s,1.643,0),.114,OAK)
			8:
				_hide()
				if j==1:_bear_pole()
			9:
				band(0,0,0,.89,.319,BEAM,WOOD,8)
				ring(0,0,.319,.832,1.278,.031,SNOW,STONE,8)
			10:
				ring(0,0,0,.596,.607,.86,BRONZE,STONE)
				ring(0,0,.607,.86,1.516,.239,Color("bf5141"),STONE)
				band(0,0,1.512,.341,.196,BRASS,METAL)
			11:
				for k in 4:box(0,.182+k*.322,0,1.683-k*.081,.327,1.164,SNOW if k%2 else roof,CLOTH)
			12:_ore()
			13:_crystals()
			14:_lifeline()
			15:_codex()
			16:_movement_raised("armillary",1.264)
			17:_nest()
			18:_candles()
			19:_monument("skull")
			20:
				var small:=start(Vector3.ZERO,0.,.481)
				_clock()
				frame=small
			21:_drying_net()
			22:_movement_raised("gear",1.123)
			23:_mirrors()
			24:
				var small:=start(Vector3.ZERO,0.,.641)
				_lotus()
				frame=small
			25:_bell()
			26:_brazier(0.)
			27:
				for k in 3:
					var x:=(k-1)*.48
					_wheel(Vector3(x,1.52,.07),.214)
					rod(Vector3(x,0,0),Vector3(x,1.344,.07),.06,BRASS,METAL)
					for i in 3:box(x+.133,.097+i*.208,0,.296,.085,.118,BRASS,METAL)
			28:_monument("cat")
			29:_masonry()
			30:_anvil()
			31:_chest()
			32:_grove()
			33:_landmark("jade")
			34:
				band(0,0,0,.79,1.297,cloth,WOOD,12)
				for h in [0.,1.264]:band(0,0,h,.86,.135,BRASS,METAL,12)
				band(0,0,1.396,.79,.031,IVORY,STONE,12)
				for k in 8:rod(polar(0,.116,0,.854,k*PI*.25),polar(0,1.369,0,.854,(k+1)*PI*.25),.042,IVORY)
			35:_masks()
		frame=old

func _movement_raised(kind:String,height:float):
	var old:=start(Vector3.UP*height)
	_movement(kind)
	frame=old
