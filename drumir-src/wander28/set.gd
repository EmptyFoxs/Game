extends "res://wild/places/atelier.gd"

# Props are single surfaces using the same wood, stone and brass as the town.
# The crossing is a permanent landmark, even when the light isn't burning.
func build(id:int,lit:bool)->ArrayMesh:
	rng.seed=17728+id
	match id:
		0:
			# Broken oar with a narrow blue ribbon on the handle.
			for i in 8:
				var p:=polar(0,.1,0,.32,TAU*i/8.)
				jewel(p.x,.07,p.z,.18,vary(STONE_GREY),STONE)
			rod(Vector3(-.2,-.25,0),Vector3(.32,1.8,0),.064,OAK,WOOD,9)
			rod(Vector3(.32,1.8,0),Vector3(.42,2.25,0),.08,BEAM,WOOD,9,.14)
			for s in S:rod(Vector3(.1,1.23,.03),Vector3(-.55,1.32+s*.25,0),.042,Color("3dc8c2"),CLOTH,6,.018)
			trim(.365,2.01,.12,.16,.34,BRASS)
		1:
			# The deserted ferryman's toll house. Floor is open towards camera.
			for i in 9:box((i-4)*.43,0,-.8,.423,.18,2.65,vary(OAK),WOOD)
			for s in S:
				rod(Vector3(s*1.68,-.44,-1.89),Vector3(s*1.68,2.63,-1.89),.12,BEAM,WOOD,7)
				rod(Vector3(s*1.68,2.56,-1.89),Vector3(0,3.54,-1.89),.12,BEAM,WOOD,7)
				for i in 6:
					box(s*1.37,.24+i*.32,-1.85,.61,.296,.14,vary(OAK),WOOD)
				for k in 4:
					box(s*1.75,.24+.31*k,-1.24,.15,.3,1.27,vary(BEAM),WOOD)
			box(0,2.38,-1.89,3.88,.18,.2,BEAM,WOOD)
			box(0,.38,-1.88,2.42,.61,.17,OAK,WOOD)
			lantern(1.43,-.75,.05,.79)
			barrel(-1.28,-1.12,.08)
			# A second cup of tea is stone cold.
			box(0,.7,-1.,1.4,.11,.63,OAK,WOOD)
			for s in S:
				box(s*.54,.38,-1.,.11,.66,.42,BEAM,WOOD)
				ring(s*.39,-.95,.76,.071,.931,.108,IVORY,STONE,12)
				ring(s*.39,-.95,.915,.104,.915,0.,DARK,STONE,12)
			flag(.24,2.27,-1.66,.92,.95,Color("388d8e"))
		2:
			for i in 12:
				var v:=polar(0,.2,0,.67,TAU*i/12)
				jewel(v.x,.1,v.z,.2 if i%4 else .35,vary(STONE_GREY),STONE)
			for s in S:
				rod(Vector3(s*.36,-.16,-.51),Vector3(s*.35,1.39,-.51),.056,BEAM,WOOD,8)
			box(0,1.36,-.51,.91,.11,.25,BRONZE,METAL)
			ring(0,-.51,1.34,.09,.75,.3,BRASS,METAL,16)
			band(0,-.51,.74,.32,.034,BRONZE,METAL,16)
			jewel(0,.7,-.51,.089,Color("6fe9bf") if lit else IRON,LIGHT if lit else METAL)
			if lit:
				for i in 8:
					var v:=polar(0,.2,0,.41,TAU*i/8)
					jewel(v.x,.22,v.z,.065,Color("68c5b2"),LIGHT)
		3:
			# Tripod, copper pot, folded bedroll and two bowls.
			for i in 3:
				rod(polar(0,-.03,0,.89,i*TAU/3.),Vector3(0,1.5,0),.042,BEAM,WOOD,7)
			rod(Vector3.UP*1.5,Vector3.UP*1.06,.025,IRON,METAL)
			ring(0,0,.63,.24,.89,.37,BRONZE,METAL,16)
			ring(0,0,.89,.37,1.08,.28,BRONZE,METAL,16)
			band(0,0,1.07,.3,.04,BRASS,METAL,16)
			band(0,0,1.10,.26,.02,Color("582f1c"),STONE,16)
			for s in S:
				rod(Vector3(s*.82,.16,-1.12),Vector3(s*.82,.18,-.56),.16,PINE,CLOTH,10)
				ring(s*.71,.76,.01,.095,.15,.18,OAK,WOOD)
		4:
			for s in S:
				rod(Vector3(s*.23,-.25,0),Vector3(s*.23,2.14,0),.065,BEAM,WOOD,8)
			lantern(0,0,.26,1.06)
			box(0,2.19,0,.73,.11,.67,BRONZE,METAL)
			flag(-.48,2.08,0,.51,1.03,Color("239884"))
	return finish()
