extends "res://craft24/geometry.gd"

const VERDIGRIS=Color("408b87")
const MINT=Color("85efcf")

func platform(mode:int,tier:int)->ArrayMesh:
	var n:int=[6,8,12,16][tier]
	band(0,0,.06,.72,.1,SOOT,STONE,n)
	band(0,0,.12,.62,.12,IRON,METAL,n)
	match mode:
		1:
			for s in S:
				rod(Vector3(s*.46,.1,0),Vector3(s*.54,1.41,0),.073,BEAM,WOOD,6,.055)
				rod(Vector3(s*.32,.12,.33),Vector3(s*.5,.66,0),.047,OAK)
				if tier>0:
					band(s*.54,0,1.38,.084,.095,BRASS,METAL,n)
					rod(Vector3(s*.3,1.33,0),Vector3(s*.22,1.02,0),.02,IVORY,CLOTH,5)
					box(s*.53,.89,-.027,.147,.62,.044,ROSE,CLOTH)
			rod(Vector3(-.67,1.34,0),Vector3(.67,1.34,0),.07,OAK,WOOD,6)
			jewel(0,1.42,0,.082,FIRE,GLASS)
		2:
			box(0,.28,0,.72,.28,.6,BEAM,WOOD)
			for s in S:
				box(.32*s,.49,0,.084,.49,.53,IRON,METAL)
				if tier>0:
					rod(Vector3(.315*s,.3,.31),Vector3(.315*s,.71,-.02),.042,BRASS,METAL,5)
					box(0,.28,.3*s,.84,.075,.047,BRONZE,METAL)
			for i in 3:
				var x:float=.16*(i-1)
				rod(Vector3(x,.14,.48),Vector3(x,.53,.48),.057,IVORY,METAL,5,.005)
		3:
			band(0,0,.27,.33,.25,VERDIGRIS,METAL,n)
			rod(U*.35,U*1.12,.135,BRONZE,METAL,n,.055)
			if tier>0:
				for i in 8:
					var v:=X.rotated(U,PI*i*.25)
					rod(U*.177+v*.44,U*.21+v*.55,.028,BRASS,METAL)
				band(0,0,.9,.15,.07,BRASS,METAL,n)
				band(0,0,.47,.195,.07,BRASS,METAL,n)
			jewel(0,1.22,0,.11,MINT,GLASS)
	if tier>1:
		for i in n:
			var v:=X.rotated(U,TAU*i/n)
			jewel(v.x*.64,.113,v.z*.64,.025,BRASS)
	return finish()

func mover(mode:int,tier:int)->ArrayMesh:
	var n:int=[8,12,16,24][tier]
	match mode:
		1:
			frame=Transform3D(Basis(X,PI*.5),-U*.36)
			band(0,0,0,.42,.074,BRONZE,METAL,n)
			band(0,0,.038,.36,.045,BRASS,METAL,n)
			band(0,0,.072,.27,.046,VERDIGRIS,METAL,n)
			stone(U*.09,Vector3(.16,.095,.16),FIRE,METAL,n,.05)
			if tier>0:
				for i in 12:
					var v:=X.rotated(U,i*TAU/12.)
					rod(v*.29+U*.067,v*.35+U*.067,.014,IVORY,METAL,4)
		2:
			rod(-X*.42,X*.42,.082,BRASS,METAL,n)
			for s in S:
				rod(Vector3(.43*s,0,0),Vector3(.13*s,.39,0),.045,OAK,WOOD,6)
				rod(Vector3(.19*s,-.11,0),Vector3(.18*s,.38,0),.073,VERDIGRIS,METAL,5,.013)
			rod(Vector3(-.21,.39,0),Vector3(.21,.39,0),.056,IVORY,METAL,n)
		3:
			rod(-X*.57,X*.57,.042,BRASS,METAL,6)
			for s in S:
				for i in 3:
					var at:Vector3=X*.51*s
					rod(at,at-U*.31+X.rotated(U,i*TAU/3.)*.17,.014,BRASS,METAL)
				band(.51*s,0,-.31,.2,.044,BRASS,METAL,n)
				jewel(.51*s,-.255,0,.087,ROSE if s==1 else MINT,GLASS)
			rod(Vector3(0,.045,-.26),Vector3(0,.045,.46),.106,VERDIGRIS,METAL,5,.003)
	return finish()

func arrow(mode:int)->ArrayMesh:
	for side in S:
		var from:=Vector3(.215*side,0,-.17)
		rod(from,Z*.2,.068,DARK,METAL)
		rod(from+U*.029,Z*.2+U*.029,.048,FIRE if mode==1 else MINT,LIGHT)
	return finish()
