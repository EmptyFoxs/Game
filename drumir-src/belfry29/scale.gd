extends "res://wild/places/atelier.gd"

# One opaque surface per movable station. Water, rope and brass use the
# existing district material, including its low-end and shadow settings.
func make(i:int,low:bool)->ArrayMesh:
	rng.seed=2928+i
	var z:=1.12
	if i==0:
		for side in S:
			var x:float=side*.72
			rod(Vector3(x,-.32,z),Vector3(x*.66,2.33,z),.127,BEAM,WOOD,8)
			rod(Vector3(x*.83,1.48,z),Vector3(x*2.,2.11,z),.085,OAK,WOOD,6)
			box(x,.38,z,.19,1.12,.18,STONE_GREY)
		box(0,2.18,z,5.93,.18,.22,vary(OAK),WOOD)
		box(0,2.19,z-.12,.44,.32,.07,BRONZE,METAL)
		jewel(0,2.19,z-.16,.12,BRASS)
		for x in [-1.66,1.57,1.75]:box(x,2.18,z-.118,.064,.178,.032,IVORY)
		lantern(.85,z-.03,.79,.76)
		band(0,z,-.16,.75,.4,STONE_GREY,STONE,18)
		if low:
			band(0,z,.24,.62,.025,DARK,STONE,18)
			for x in [-.34,.34]:box(x,.36,z,.07,.23,1.23,OAK,WOOD)
			for j in 4:box(0,.46-j*.054,z-.45+j*.25,.74,.069,.086,BRASS,METAL)
		else:
			band(0,z,.24,.63,.032,WATER_BLUE,WATER,18)
	else:
		var y:=.47 if low else .98
		for s in S:
			rod(Vector3(0,2.16,z),Vector3(.48*s,y+.16,z),.023,IVORY,WOOD,6)
		box(0,2.17,z,.22,.25,.25,BRONZE,METAL)
		band(0,z,-.19,.63,.52,vary(STONE_GREY),STONE,16)
		ring(0,z,y,.18,y+.19,.56,BRONZE,METAL,20)
		band(0,z,y+.19,.57,.035,BRASS,METAL,20)
		if i==1:
			for j in range(-4,5):
				var a:=j*.27
				rod(Vector3(0,y+.24,z-.19),Vector3(.36*sin(a),y+.25+.38*cos(a),z+.05),.025,IVORY,STONE,6,.069)
		else:
			ring(0,z,y+.22,.29,y+.61,.19,IRON,METAL,12)
			band(0,z,y+.6,.19,.037,BRASS,METAL,12)
			for j in 9:
				var a:=j*PI/9.
				var b:float=(j+1)*PI/9.
				rod(Vector3(.13*cos(a),y+.63+.16*sin(a),z),Vector3(.13*cos(b),y+.63+.16*sin(b),z),.028,BRONZE,METAL,6)
	return finish()
