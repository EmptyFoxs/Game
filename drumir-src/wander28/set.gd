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
		5,6:
			# The arrow points west at the oar and east at the toll house.
			var blue:=Color("2dbcc7")
			var d:=1. if lit else -1.
			rod(Vector3(0,-.18,0),Vector3(0,1.56,0),.056,BEAM,WOOD,8)
			if id==5:
				box(0,1.23,0,1.05,.42,.09,OAK,WOOD)
				rod(Vector3(-.44*d,1.23,.06),Vector3(.4*d,1.23,.06),.039,IVORY,CLOTH,6)
				for s in S:rod(Vector3(.17*d,1.23+s*.14,.06),Vector3(.42*d,1.23,.06),.039,IVORY,CLOTH,6)
			else:
				for s in S:
					var previous:=Vector3(0,1.12,.074)
					for j in range(1,15):
						var t:=TAU*j/14.
						var here:=Vector3(s*(.161*(1.-cos(t))+.03),1.12+.099*sin(t)+.071*(1.-cos(t)),.075+.039*sin(2.*t))
						rod(previous,here,.038,blue,CLOTH,7)
						previous=here
				jewel(0,1.13,.098,.077,BRASS,METAL)
			band(0,0,1.04,.094,.1,blue,CLOTH,9)
			for s in S:rod(Vector3(.03*s,1.1,.07),Vector3(s*.14,.6+s*.1,.18),.053,blue,CLOTH,6,.019)
		7:
			# Cup and saucer at the end of the old table.
			ring(0,0,0,.13,.033,.18,IVORY,STONE,14)
			ring(0,0,.03,.072,.22,.123,Color("3dc8c2"),STONE,14)
			ring(0,0,.21,.115,.21,0.,DARK,STONE,14)
		8:
			for s in S:
				rod(Vector3(.21*s,-.06,0),Vector3(.07*s,1.52,0),.049,OAK,WOOD,8)
				rod(Vector3(.07*s,1.52,0),Vector3(.13*s,2.1,0),.067,OAK,WOOD,8,.128)
				band(.13*s,0,2.07,.129,.054,Color("3dc8c2"),CLOTH,10)
		9:
			# Chalk on a board. Blue water, no bridge, amber detour.
			for s in S:box(.45*s,.68,0,.08,1.56,.09,BEAM,WOOD)
			box(0,1.16,0,1.29,.95,.1,DARK,STONE)
			for j in 8:
				rod(Vector3(-.58+j*.14,1.15+.09*sin(j),.073),Vector3(-.44+j*.14,1.15+.09*sin(j+1),.073),.033,Color("48c9df"),CLOTH,6)
			for j in 5:jewel(-.41+j*.18,1.45-.085*sin(j),.09,.053,BRASS,METAL)
		10:
			for s in S:
				ring(.21*s,0,.02,.15,.86,.15,PINE,CLOTH,10)
				for y in [.21,.67]:band(.21*s,0,y,.159,.059,OAK,WOOD,10)
				band(.21*s,0,.83,.158,.067,Color("3dc8c2"),CLOTH,10)
		11:
			# A hollowed-out trunk, wet hoops and an overflowing copper spout.
			for s in S:
				box(s*.62,.18,0,.24,.46,.88,BEAM,WOOD)
				box(0,.52,s*.35,1.97,.41,.10,OAK,WOOD)
				box(s*.93,.52,0,.12,.42,.71,BEAM,WOOD)
				box(s*.64,.52,.414,.075,.46,.033,BRONZE,METAL)
				box(s*.64,.74,0,.075,.035,.83,BRASS,METAL)
			box(0,.634,0,1.82,.06,.65,Color("3b9eb1"),WATER)
			rod(Vector3(-.69,.06,-.48),Vector3(-.69,1.22,-.48),.094,BRONZE,METAL,9)
			rod(Vector3(-.7,1.19,-.48),Vector3(-.7,1.1,.01),.078,BRASS,METAL,9)
			rod(Vector3(-.7,1.1,.01),Vector3(-.62,.65,.1),.041,Color("68c6cc"),WATER,7,.025)
			band(-.62,.1,.668,.136,.013,Color("92dce3"),CLOTH,15)
		12:
			# Blue flax grows between old boards where the sluice discharges.
			for s in S:box(0,.073,s*.43,1.83,.21,.08,BEAM,WOOD)
			box(0,.07,0,1.77,.16,.84,Color("534039"),STONE)
			for i in 19:
				var base:=Vector3(rng.randf_range(-.79,.79),.12,rng.randf_range(-.34,.34))
				var top:=base+Vector3(rng.randf_range(-.17,.17),rng.randf_range(.43,.88),.035)
				rod(base,top,.017,Color("638243"),CLOTH,4,.008)
				for s in S:
					var v:=base.lerp(top,.55+.15*s)
					rod(v,v+Vector3(.108*s,.16,.06),.033,Color("89a45b"),CLOTH,4,.002)
				for j in 5:
					var a:=TAU*j/5.
					var b:=top+Vector3(sin(a),cos(a),.035)*.076
					rod(top,b,.025,vary(Color("6f9af4")),CLOTH,5,.038)
				jewel(top.x,top.y,top.z+.016,.031,Color("f7cd77"),CLOTH)
	return finish()
