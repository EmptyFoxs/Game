extends "res://cinema23/pieces.gd"
## Physical clues in the palace. Static pieces are merged by chapter.
const MOSS=Color("356f69")
func build(key:String):
	match key:
		"set12","set13","set14","set15":
			var i:=int(key.right(2))
			_desk(i==12)
			match i:
				12:
					_light(-.63,.92,0)
					_pages(.21,.92)
				13:
					band(.22,.1,.93,.245,.044,CLAY,CLOTH,24)
					for j in 6:band(-.22,-.11,.933+j*.026,.09,.025,BRASS,METAL,18)
				14:_crown(.928)
				15:_warrant(1.36)
		"table24":_desk(true)
		"coins24":
			_desk(false)
			band(.22,.1,.929,.239,.043,CLAY,CLOTH,30)
			for i in 7:band(-.36,-.08,.933+.024*i,.089,.023,BRASS,METAL,24)
		"crown24":_crown(0.)
		"warrant24":_warrant(0.)
		"pages24":_pages(0.,0.)
		"bench24":
			box(0,.43,-.12,2.1,.08,.47,BEAM,WOOD)
			for i in 3:box(0,.62+.17*i,-.33,2.1,.15,.065,OAK,WOOD)
			for s in S:
				for z in [-.31,.04]:band(s*.86,z,0,.045,1.1 if z<0 else .41,BRONZE,METAL,12)
		"ticket24":
			band(0,0,0,.101,.028,BEAM,WOOD,28)
			band(0,0,.029,.084,.004,OAK,WOOD,28)
			for z in S:
				ring(0,.028*z,.034,.033,.034,.024,IVORY,CLOTH,16)
		"court24":
			for s in S:
				var x:float=s*2.39
				band(x,-3,0,.37,3.8,SLATE,STONE,24)
				for y in [.0,.22,2.78,3.16]:band(x,-3,y,.46,.13,BRONZE,METAL,24)
				rod(Vector3(x,3.,-3.),Vector3(x*.44,3.,-3.),.042,BRASS,METAL,12)
				flag(x*.72,2.99,-2.99,.89,1.74,MOSS)
				band(s*1.26,-2.8,0,.22,1.22,IRON,METAL,20)
				_light(s*1.26,1.22,-2.8)
			for j in 4:box(0,.115*j,-3.61-.42*j,5.,.22,.48,SLATE,STONE)
		_:super.build(key)

const CLAY=Color("ae643c")
func _desk(carved:bool):
	for s in S:
		for z in S:
			var x:float=s*.77
			band(x,z*.31,0,.11,.19,BEAM,WOOD,14)
			ring(x,z*.31,.18,.085,.85,.061,OAK,WOOD,14)
			for y in [.17,.24,.78]:band(x,z*.31,y,.099,.04,BRONZE,METAL,16)
	for i in 4:box(0,.859,(i-1.5)*.233,1.925,.12,.23,vary(BEAM),WOOD)
	for s in S:
		box(s*.91,.882,0,.077,.107,.962,BRONZE,METAL)
		jewel(s*.91,.89,.49,.028,BRASS)
	if not carved:return
	for j in 6:
		var x:float=(j-2.5)*.245
		var ink:=IVORY if j==5 else OAK
		for edge in S:
			rod(Vector3(x-.089,.86,.476),Vector3(x-.01,.86+.029*edge,.476),.006,ink,CLOTH,6)
			rod(Vector3(x-.01,.86+.029*edge,.476),Vector3(x+.092,.86-.029*edge,.476),.006,ink,CLOTH,6)
		rod(Vector3(x+.092,.831,.476),Vector3(x+.092,.889,.476),.006,ink,CLOTH,6)
		jewel(x-.04,.862,.485,.009,ink,CLOTH)

func _pages(x:float,y:float):
	for j in 4:
		var old:=start(Vector3(x,y+.008+j*.009,.05),.078*j-.071)
		box(0,0,0,.65,.008,.58,IVORY if j==3 else CHALK,CLOTH)
		if j==3:
			for n in 6:box(-.067,.008,(n-3)*.056,.378-rng.randf()*.091,.005,.007,BEAM,WOOD)
			band(.193,.116,.005,.073,.01,WINE,CLOTH,28)
			jewel(.193,.016,.116,.013,BRASS)
		frame=old

func _crown(h:float):
	var p:=start(Vector3(0,h,0))
	for r in [.275,.296]:ring(0,0,0,r,.18,r,BRONZE,METAL,44)
	for y in [.006,.14]:ring(0,0,y,.301,y+.027,.301,BRASS,METAL,40)
	for j in 12:
		var old:=start(Vector3.ZERO,TAU*j/12)
		var top:=Vector3(0,.34 if j%3==0 else .269,.31)
		face([Vector3(-.078,.178,.282),Vector3(.078,.178,.282),top],BRASS,METAL)
		jewel(0,top.y,top.z,.025,PALE,GLASS)
		trim(0,.081,.31,.078,.091,BRASS)
		frame=old
	frame=p

func _warrant(y:float):
	# The missing line is an actual slot, not ink on the paper.
	for j in 2:
		var e:float=1. if j==0 else -1.
		box(0,y+.165*e,0,.58,.247,.014,IVORY,CLOTH)
		box(.255*e,y,0,.07,.088,.014,IVORY,CLOTH)
		for i in 4:
			box(0,y+e*(.081+.048*i),.009,.42-.034*(i%3),.011,.009,BEAM,CLOTH)
	for s in S:box(.268*s,y,.012,.008,.54,.008,BRONZE,METAL)
