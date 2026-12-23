extends "res://lands21/gate.gd"

# A self-contained, replaceable decoration. Only this one surface changes
# after a siege, an ownership change, or a repair. No navigation rebuild.
var dye:Color
var icon:int

func banner(state:Dictionary,castle:Transform3D,board:Vector2,hall:bool)->ArrayMesh:
	dye=state.get("color",PINE)
	icon=clampi(int(state.get("emblem",0)),0,7)
	var danger:=bool(state.get("siege",false))
	var hits:=clampi(int(state.get("damage",0)),0,100)
	rng.seed=12131+icon*179
	if hall:
		for s in S:
			var old:=start(Vector3(s*2.176,0,-5.398))
			_standard()
			frame=old
		return finish()
	var origin:=start(Vector3(board.x+1.126,.641,board.y+.551),.41,.917) if board.x<0 else start(Vector3(board.x-.722,1.947,board.y-.159),.428,.842)
	_standard()
	frame=origin
	for s in S:
		var old:=start(Vector3(2.917*s,4.73,19.294),PI,.922)
		_standard()
		frame=old
	frame=castle
	var previous:=start(Vector3(0,4.244,1.091),0.,1.143)
	_standard()
	frame=previous
	for s in S:
		var old:=start(Vector3(2.52*s,.351,1.608))
		_cloth()
		frame=old
		if danger:
			old=start(Vector3(1.953*s,3.892,1.473))
			_brazier()
			frame=old
		if hits>0:
			for i in 1+hits/11:
				var p:=Vector3(s*(2.561+rng.randf_range(-.623,.741)),.336+(i%3)*.199,1.64)
				rod(p,p+Vector3(.357*s,.361,.02),.096,SOOT,STONE,5,.029)
				jewel(p.x,.21,p.z+.216,.251,vary(STONE_GREY),STONE)
	frame=Transform3D.IDENTITY
	for s in S:
		if danger:
			var old:=start(Vector3(s*2.947,0,18.632))
			_brazier()
			frame=old
		if hits>0:
			for i in 1+hits/8:
				var x:float=s*(3.836+i*.646)
				box(x,.287,19.477,.55,.574,.554,vary(STONE_GREY))
				if i%2==0:
					rod(Vector3(x,.23,19.468),Vector3(x+.893,1.876,19.876),.103,BEAM)
					rod(Vector3(x+.893,.23,19.468),Vector3(x,1.876,19.876),.103,BEAM)
	improvements(state.get("buildings",Vector3i.ZERO),dye)
	return finish()

func _standard():
	band(0,0,0,.172,.181,BRONZE,METAL,8)
	rod(Vector3.ZERO,Vector3.UP*2.706,.063,BEAM)
	jewel(0,2.833,0,.132,BRASS)
	rod(Vector3(-.821,2.641,0),Vector3(.821,2.641,0),.049,BRASS,METAL)
	var old:=start(Vector3(0,.331,.089))
	_cloth()
	frame=old

func _cloth():
	box(0,1.555,0,1.379,1.536,.047,dye,CLOTH)
	face([Vector3(-.691,.788,.031),Vector3(.691,.788,.031),Vector3(0,.401,.031)],dye,CLOTH)
	for s in S:
		box(.651*s,1.569,.044,.051,1.487,.032,BRASS,METAL)
		rod(Vector3(.666*s,.823,.077),Vector3(0,.438,.081),.026,BRASS,METAL)
	var old:=start(Vector3(0,1.554,.121))
	match icon:
		0:
			for i in 13:
				var a:=PI*.312+i*PI*.106
				var b:=a+PI*.106
				rod(Vector3(cos(a),sin(a),0)*.39,Vector3(cos(b),sin(b),0)*.39,.026+.064*sin(i*PI/13.),IVORY,METAL,5)
		1:
			box(0,-.116,0,.468,.651,.044,IVORY,METAL)
			box(0,.24,0,.723,.158,.044,IVORY,METAL)
			for i in 3:box((i-1.)*.292,.349,0,.131,.17,.041,IVORY,METAL)
			box(0,-.294,.037,.141,.316,.044,dye,METAL)
		2:
			_disc(0,-.166,.239)
			for i in 4:_disc((i-1.5)*.212,.339-.102*absf(i-1.5),.09)
		3,5:
			for i in 16:
				var a:=TAU*i/16
				var b:=TAU*(i+1)/16
				var p:=Vector3(cos(a),sin(a),0)
				var q:=Vector3(cos(b),sin(b),0)
				rod(p*.311,q*.311,.052,IVORY,METAL,5)
				if icon==5 and i%2==0:rod(p*.251,p*.504,.066,BRASS,METAL,4,.012)
		4:
			box(0,-.121,0,.106,.723,.049,IVORY,METAL)
			box(0,.251,0,.721,.231,.049,IVORY,METAL)
		6:
			for s in S:
				face([Vector3(0,.477,0),Vector3(s*.304,0,0),Vector3(0,-.477,0)],IVORY if s>0 else BRASS,METAL)
		7:
			for i in 14:
				var p:=Vector3(.298*sin(i*.434),.467-i*.067,0)
				var q:=Vector3(.298*sin((i+1)*.434),.467-(i+1)*.067,0)
				rod(p,q,.064,IVORY,METAL,4)
			_disc(0,.431,.097)
	frame=old

func _disc(x:float,y:float,r:float):
	var p:=Vector3(x,y,.031)
	for i in 8:
		var a:=i*TAU/8.
		var b:=(i+1)*TAU/8.
		face([p,p+Vector3(cos(a),sin(a),0)*r,p+Vector3(cos(b),sin(b),0)*r],IVORY,METAL)

func _brazier():
	band(0,0,0,.242,.679,IRON,METAL,8)
	ring(0,0,.647,.144,1.03,.473,BRONZE,METAL,8)
	for i in 6:
		var p:=polar(0,1.035,0,.217,TAU*i/6.)
		rod(p,p+Vector3(.071,.594+rng.randf()*.617,.17),.161,FIRE,LIGHT,5,.003)
