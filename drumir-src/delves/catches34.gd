extends "res://craft24/geometry.gd"

# These teeth share one indexed shape across the entire floor. The pale
# lip follows the actual .72 squared contact distance regardless of finish.
const Guardian=preload("res://delves/guardian.gd")
const EDGE=.8485281374
const MOSS=Color("8eae4d")
const BONE=Color("e0cfa2")
const IRIS=Color("b594ee")

func vanes(school:int)->ArrayMesh:
	for i in 4:
		var dir:=X.rotated(U,PI*.5*i)
		var x:=dir*.461
		for s in S:rod(x+dir*.14+U*.148+dir.cross(U)*s*.12,x,.027,Guardian.TINT[school],LIGHT,5,.018)
	return finish()

func rack(school:int,material:String,tier:int)->ArrayMesh:
	var hue:Color=Guardian.TINT[school]
	var n:=8+tier*2
	ring(0,0,.048,EDGE+.055,.049,EDGE-.048,SOOT,CLOTH,32)
	ring(0,0,.051,EDGE,.052,EDGE-.032,IVORY,CLOTH,32)
	for i in 8:
		var dir:=X.rotated(U,PI*.25*i)
		var edge:=dir*(EDGE-.039)+U*.064
		var side:=dir.cross(U)
		face([edge-side*.07,edge+side*.07,edge-dir*.123],hue,LIGHT)
	match school:
		Guardian.STONE:
			var body:=BONE if material in ["bone","crypt"] else IRON
			for s in S:
				rod(X*s*.37-Z*.51+U*.095,X*s*.37+Z*.51+U*.095,.137,BRONZE,METAL,n)
				for i in 3:
					var p:Vector3=X*s*.37+Z*(i-1)*.387+U*.16
					rod(p,p+U*.263-X*s*.103,.139,body,METAL,6,.002)
			rod(Z*.53+U*.187,-Z*.53+U*.187,.045,BRASS,METAL,6)
			for i in 4:box(0,.177,(i-1.5)*.244,.199,.172,.173,BONE,STONE)
		Guardian.FORGE:
			for i in 3:
				var p:=Z.rotated(U,TAU*i/3.)*.319
				band(p.x,p.z,.064,.264,.112,BRONZE,METAL,n)
				ring(p.x,p.z,.176,.257,.234,.171,BRASS,METAL,n)
				band(p.x,p.z,.233,.163,.012,SOOT,STONE,n)
				for j in tier+1:
					var at:=p+X.rotated(U,TAU*j/(tier+1.))*.083+U*.234
					rod(at,at+U*(.164+.073*sin(j*5.2)),.063,hue,LIGHT,5,.0)
		Guardian.BRIAR:
			var plant:=material=="grove"
			for i in 5:
				var dir:=Z.rotated(U,TAU*i/5.)
				var side:=dir.cross(U)
				var base:=dir*.531+U*.07
				var mid:=dir*.354+side*.331+U*.295
				stem([base,mid,side*.288+U*.342,-dir*.057+U*.482],[.095,.071,.044,.004],MOSS if plant else IRIS,CLOTH,4+tier)
				if tier>1:rod(mid,mid+U*.164+dir*.05,.07,BONE,CLOTH,4,.002)
			jewel(0,.19,0,.123,hue,GLASS)
		Guardian.TIDE:
			for j in 3:
				var r:=.574-.193*j
				var y:=.097+j*.078
				band(0,0,y,r,.046,IRON,METAL,n)
				ring(0,0,y+.045,r,y+.05,r-.069,WATER_BLUE,GLASS,n)
				for i in 5:
					var dir:=Z.rotated(U,TAU*i/5.+j*.53)
					var p:=dir*(r-.039)+U*(y+.061)
					rod(p,p+dir.cross(U)*.113+U*.129,.057,hue,GLASS,4,.0)
			jewel(0,.337,0,.103,BRASS)
		Guardian.ECHO:
			for i in 7:
				var dir:=X.rotated(U,TAU*i/7.)
				var at:=dir*.467
				var h:=.233+.142*(.5+.5*sin(i*4.))
				band(at.x,at.z,.074,.15,.079,BRONZE,METAL,8)
				var p:=at+U*.151
				var q:=p+U*h-dir*.101
				rod(p,q,.109,IRIS,GLASS,6,.078)
				rod(q,q+U*.097,.078,hue,GLASS,6,.002)
			jewel(0,.211,0,.148,hue,GLASS)
	return finish()
