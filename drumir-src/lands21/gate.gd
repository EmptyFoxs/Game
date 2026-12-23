extends "res://wild/places/atelier.gd"

# These additions use the two existing city ramparts. The foundations are
# inside the blocked strips; no new collider, scene node or draw call.
func improvements(levels:Vector3i,cloth:Color):
	if levels.x>0:
		var old:=start(Vector3(-5.83,0,19.92))
		_mill(levels.x,cloth)
		frame=old
	if levels.y>0:
		var old:=start(Vector3(5.94,0,19.87))
		_market(levels.y,cloth)
		frame=old
	if levels.z>0:
		for side in S:
			var old:=start(Vector3(8.69*side,0,19.92))
			_turret(levels.z,cloth)
			frame=old

func _mill(tier:int,cloth:Color):
	var y:=2.91+tier*.46
	ring(0,0,0,.785,y+.47,.545,IVORY,STONE,8)
	band(0,0,.031,.79,.446,STONE_GREY,STONE,8)
	band(0,0,y+.34,.765,.19,BEAM,WOOD,8)
	ring(0,0,y+.53,.84,y+1.39,0.,cloth,TILE,8)
	jewel(0,y+1.37,0,.11,BRASS)
	for n in tier:
		var h:=1.47+.57*n
		band(0,0,h,.71,.097,BEAM,WOOD,8)
		for side in S:box(.57*side,h+.24,0,.166,.233,.251,DARK)
	box(0,.69,-.711,.494,1.37,.151,BEAM,WOOD)
	var hub:=Vector3(0,y,0)
	rod(hub+Vector3.BACK*1.04,hub-Vector3.BACK*1.04,.144,OAK,WOOD,7)
	for side in S:
		var p:Vector3=hub+Vector3.BACK*.985*side
		jewel(0,y,p.z,.223,BRASS)
		for n in 4:
			var a:=.43+n*PI*.5
			var axis:=Vector3(cos(a),sin(a),0)
			var cross:=Vector3(-axis.y,axis.x,0)
			var tip:=p+axis*(1.17+.166*tier)
			rod(p,tip,.059,BEAM,WOOD)
			var sail:=[p+axis*.38,tip,tip+cross*.36,p+axis*.47+cross*.21]
			if side<0:sail.reverse()
			face(sail,IVORY,CLOTH)
			for k in 3:
				var pos:=tip-axis*.23*k
				rod(pos,pos+cross*(.36-.04*k),.029,OAK,WOOD)

func _market(tier:int,cloth:Color):
	var w:=.78+.26*tier
	for side in S:
		for z in S:
			rod(Vector3(w*side,0,z*.525),Vector3(w*side,2.52,z*.525),.101,BEAM,WOOD)
			jewel(w*side,2.51,z*.525,.132,BRASS)
		rod(Vector3(w*side,2.42,-.57),Vector3(w*side,2.42,.57),.114,BEAM,WOOD)
		rod(Vector3(-w,2.44,side*.525),Vector3(w,2.44,side*.525),.103,OAK,WOOD)
		var stripes:=5+tier*2
		for n in stripes:
			var x1:=-w-.14+2.*(w+.14)*n/stripes
			var x2:=-w-.14+2.*(w+.14)*(n+1)/stripes
			var tint:=cloth if n%2==0 else IVORY
			var a:=Vector3(x1,3.073,0)
			var b:=Vector3(x1,2.386,side*.995)
			var c:=Vector3(x2,2.386,side*.995)
			var d:=Vector3(x2,3.073,0)
			var awning:=[a,b,c,d]
			if side<0:awning.reverse()
			face(awning,tint,CLOTH)
			var edge:=[b,c,(b+c)*.5-Vector3.UP*.248]
			if side>0:edge.reverse()
			face(edge,tint,CLOTH)
		if tier>1:
			var p:=Vector3(.875*w*side,2.333,-.56)
			rod(p,p-Vector3.UP*.42,.026,BRASS,METAL)
			jewel(p.x,p.y-.47,p.z,.167,FIRE,LIGHT)
	box(0,.48,0,2.*w,.96,1.18,BEAM,WOOD)
	box(0,.97,0,2.*w+.21,.121,1.37,OAK,WOOD)
	for n in tier+1:
		var x:=(n-.5*tier)*.743
		box(x,1.167,-.354,.657,.297,.628,BRONZE,WOOD)
		for j in 3:
			jewel(x+(j-1)*.201,1.36,-.38,.141,[ROSE,PINE,FIRE,IVORY][n],CLOTH)

func _turret(tier:int,cloth:Color):
	var h:=2.915+.665*tier
	ring(0,0,0,.781,h,.676,IRON,STONE,8)
	band(0,0,0,.791,.387,STONE_GREY,STONE,8)
	for n in tier:
		band(0,0,1.42+.59*n,.775,.122,BRONZE,METAL,8)
	for side in S:
		box(0,h-.761,.654*side,.167,.643,.128,SOOT)
		box(.654*side,h-.761,0,.128,.643,.167,SOOT)
	ring(0,0,h-.31,.68,h,1.037,STONE_GREY,STONE,8)
	band(0,0,h,1.038,.246,BRONZE,METAL,8)
	for n in 8:
		var old:=start(Vector3(0,h+.409,0),n*PI*.25)
		box(0,0,.816,.339,.421,.262,STONE_GREY)
		frame=old
	if tier>=2:
		rod(Vector3(0,h,0),Vector3(0,h+1.74,0),.067,OAK,WOOD)
		jewel(0,h+1.76,0,.129,BRASS)
		for side in S:
			var pennant:=[Vector3(0,h+1.67,0),Vector3(.93,h+1.38,0),Vector3(0,h+1.11,0)]
			if side>0:pennant.reverse()
			face(pennant,cloth,CLOTH)
	if tier==3:
		for side in S:
			rod(Vector3(0,h+.43,0),Vector3(.39*side,h+.86,0),.146,BEAM,WOOD)
		rod(Vector3(0,h+.742,-.55),Vector3(0,h+.932,1.36),.224,IRON,METAL,8,.112)
