extends "res://craft24/geometry.gd"

# A single indexed prop, with the gallery's material and illumination.
const PALE=Color("d5bd86")
const TEAL=Color("59e1bc")
const FUR=Color("42363c")

func paw(p:Vector3,hue:Color):
	band(p.x,p.z,p.y,.095,.017,hue,CLOTH,8)
	for j in 3:band(p.x+.075*(j-1),p.z-.096-.034*(j%2),p.y,.038,.018,hue,CLOTH,7)

func link(p:Vector3,hue:Color,tilt:=0.):
	for i in 10:
		var at:=p+Vector3(.126*cos(TAU*i/10),.078*sin(TAU*i/10),0.).rotated(Z,tilt)
		var next:=p+Vector3(.126*cos(TAU*(i+1)/10),.078*sin(TAU*(i+1)/10),0.).rotated(Z,tilt)
		rod(at,next,.022,hue,METAL,5)

func hound(state:int):
	stone(Vector3(.033,.53,0),Vector3(.217,.282,.387),FUR,CLOTH,9,.018)
	stone(Vector3(0,.856,.248),Vector3(.221,.24,.238),FUR,CLOTH,9,.022)
	stone(Vector3(0,.794,.45),Vector3(.137,.098,.157),IRON,CLOTH,9,.02)
	stone(Vector3(0,.825,.582),Vector3(.084,.048,.062),DARK,CLOTH,8,.01)
	for side in S:
		for z in [-.231,.211]:
			var paw_at:=Vector3(side*.149,.129,z)
			stem([paw_at,paw_at+U*.19-Z*.048,paw_at+U*.46],[.045,.054,.079],FUR,CLOTH,6)
			stone(paw_at+Z*.046,Vector3(.076,.052,.102),SOOT,CLOTH,6,.017)
		var ear:=Vector3(.132*side,.961,.222)
		rod(ear,ear+U*.294+X*.052*side-Z*.072,.113,FUR,CLOTH,7,.005)
		jewel(.097*side,.903,.449,.033,FIRE,LIGHT)
	band(0,.191,.679,.219,.067,ROSE,CLOTH,14)
	for j in 4:
		var slack:=state==4
		link(Vector3(-.142-j*(.063 if slack else .119),.703-(.157 if slack else .085)*j,.308),BRASS if state>=3 else IRON,-1.27 if slack else -.56)
	stem([Vector3(0,.542,-.283),Vector3(.275,.223,-.488),Vector3(.531,.113,-.117)],[.088,.074,.018],FUR,CLOTH,8)

func platform():
	for x in [-.313,.313]:
		for z in [-.212,.212]:box(x,.343,z,.087,.69,.087,BEAM,WOOD)
	for j in 4:box(0,.698,.165*(j-1.5),.867,.085,.159,OAK,WOOD)
	box(0,.55,.222,.72,.081,.054,BRASS,METAL)

func build(kind:int,state:int)->ArrayMesh:
	rng.seed=35011+kind
	if kind==-2:
		for j in 5:paw(Vector3(.233*sin(j*4.),.073,.65-j*.32),TEAL if state%2 else FIRE)
		for j in 3:link(Vector3(-.423,.114,.177*j-.225),BRASS if state>=2 else IRON)
		if state>=2:jewel(.388,.167,.228,.112,FIRE,GLASS)
		else:
			for j in 3:box(.404,.082,.233*j-.23,.134,.054,.19,OAK,WOOD)
	elif kind==-1:
		band(0,0,.07,.322,.112,STONE_GREY,STONE,12)
		rod(U*.166,U*1.24,.045,BRONZE,METAL,7)
		if state%2:flag(0,1.21,0,.53,.481,WATER_BLUE)
		else:
			box(0,.875,0,.537,.484,.086,BEAM,WOOD)
			for j in 4:box(-.026,.756+j*.08,.062,.383-.028*j,.036,.031,IVORY,CLOTH)
	elif kind==-3:
		box(0,.109,.0,1.06,.106,.751,DARK,STONE)
		for j in 6:box((j-2.5)*.16,.164,.0,.046,.076,.707,IRON,METAL)
		for z in [-.363,.363]:box(0,.17,z,1.06,.114,.092,BRONZE,METAL)
		for side in S:box(side*.52,.287,.0,.092,.549,.789,STONE_GREY,STONE)
		box(.269*(state-1),.23,0,.324,.122,.47,BRASS,METAL)
		lantern(.526,-.173,.568,.72)
	elif kind==0:hound(state)
	else:
		platform()
		var trim:=TEAL if state==3 else BRASS
		match kind:
			1:
				for j in 3:link(Vector3((j-1)*.191,.838,0),trim,.235*(j-1))
				for side in S:rod(Vector3(.083*side,1.22,0),Vector3(.058*side,.932,0),.068,IVORY,STONE,8,.006)
			2,5:
				for side in S:box(side*.32,1.,0,.113,.602,.124,BRONZE,METAL)
				rod(Vector3(-.428,1.187,0),Vector3(.426,1.187,0),.134,BEAM,WOOD,10)
				for j in 7:
					var p:=Vector3((j-3)*.069,1.187,0)
					rod(p,p+X*.052,.148,trim if j%2 else IRON,METAL,9)
				if kind==2:rod(Vector3(.412,1.187,0),Vector3(.423,1.49,.17),.048,PALE,WOOD)
				else:
					for j in 3:rod(Vector3((j-1)*.182,.773,.183),Vector3((j-1)*.182,1.19,.136),.027,[FIRE,PALE,WATER_BLUE][j],CLOTH)
			3,4:
				for j in 3:
					var x:float=(j-1)*.231
					var y:=.936+j*.168
					band(x,0,.741,.091,y-.741,BRONZE,METAL,9)
					ring(x,0,y,.095,y+.09,.127,trim,METAL,9)
					band(x,0,y+.067,.098,.023,WATER_BLUE if kind==3 else DARK,GLASS,9)
				if kind==3:box(0,.812,.229,.701,.087,.088,IRON,METAL)
			6:
				ring(0,0,.733,.286,.88,.158,trim,METAL,12)
				jewel(0,1.031,0,.224,TEAL,GLASS)
				rod(Vector3(.317,.761,0),Vector3(.317,1.521,0),.038,BRASS,METAL)
				rod(Vector3(.317,1.521,0),Vector3(.04,1.462,0),.029,BRASS,METAL)
				jewel(.04,1.403,0,.079,FIRE,LIGHT)
			7:
				box(0,.763,0,.574,.044,.508,IVORY,CLOTH)
				for j in 4:box(-.094,.794,-.13+.083*j,.272,.013,.021,IRON,CLOTH)
				band(.207,.13,.788,.079,.025,ROSE,CLOTH)
				rod(Vector3(.343,.773,-.231),Vector3(.393,1.119,.012),.021,BEAM,WOOD)
			8:
				box(0,.782,0,.689,.107,.496,ROSE,CLOTH)
				stone(Vector3(0,1.082,0),Vector3(.222,.298,.221),PALE,STONE,10,.014)
				for side in S:rod(Vector3(side*.235,.821,.223),Vector3(side*.056,1.368,0),.036,trim,CLOTH,6)
			9:
				box(0,.966,0,.596,.468,.418,IRON,METAL)
				for side in S:box(side*.174,.966,0,.049,.482,.436,trim,METAL)
				rod(Vector3(0,.977,.19),Vector3(0,.977,.52),.043,BRASS,METAL,7)
				link(Vector3(0,.977,.52),trim)
	return finish()
