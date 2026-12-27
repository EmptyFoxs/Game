extends "res://craft24/trim.gd"

# New ornament is baked into the district's indexed surface. It inherits
# the facade cutaway and disappears with the original high-detail layer.
const LAKE := Color("206b70")
const BRASS_LEAF := Color("d7ac62")
const CHALK := Color("d8c6a6")
const BERRY := Color("91476c")
const VINE := Color("335341")

func _boat(radius:float):
	# A bronze rosette with enamel sails. Positive Z faces the viewer.
	var n := 40 if rich else 24
	for i in n:
		var a := TAU*i/n
		var b := TAU*(i+1)/n
		var p := polar(0,0,0,radius,a)
		var q := polar(0,0,0,radius,b)
		face([Vector3.ZERO,p,q],LAKE.darkened(.11 if i%2 else .2),METAL)
		face([p,p*1.065,q*1.065,q],BRASS_LEAF,METAL)
		if rich:
			var lip := U*.002
			face([p*.714+lip,p*.734+lip,q*.734+lip,q*.714+lip],BRONZE,METAL)
	for i in 8:
		var a := TAU*i/8.
		var p := polar(0,.003,0,radius*.861,a)
		var out := Vector3(sin(a),0,cos(a))
		var side := out.cross(U)
		var centre := p+U*.013
		for j in 4:
			var dir := out.rotated(U,j*PI*.5)
			var tangent := side.rotated(U,j*PI*.5)
			var end := p+dir*radius*(.131 if j%2==0 else .094)
			for s:float in S:
				var knot := p+(dir+tangent*s)*radius*.036
				face([knot,end,centre],BRASS_LEAF if s>0 else CHALK,METAL)
	var base := U*.006
	var mast := X*radius*.055
	face([base-X*radius*.584+Z*radius*.127,base-X*radius*.317+Z*radius*.344,
		base+X*radius*.26+Z*radius*.344,base+X*radius*.535+Z*radius*.127],BRASS_LEAF,METAL)
	face([base-mast-Z*radius*.59,base-X*radius*.50+Z*radius*.097,base-mast+Z*radius*.097],CHALK,METAL)
	face([base+mast-Z*radius*.405,base+mast+Z*radius*.097,base+X*radius*.46+Z*radius*.097],BRASS_LEAF,METAL)
	for j in 2:
		var p := base-X*.322*radius+Z*radius*(.398+j*.073)
		for i in 12:
			var q := base+X*radius*(i-5)*.0537+Z*radius*(.398+j*.073+.017*sin((i+1)*PI/3.))
			face([p,p+Z*.032*radius,q+Z*.032*radius,q],CHALK,METAL)
			p=q

func _flower(p:Vector3,tone:Color,scale_v:float):
	var count := 5 if rich else 4
	for j in count:
		var a := TAU*j/count
		var d := Vector3(cos(a),sin(a),.28)
		var across := d.cross(Z)*.43
		var col := tone.lightened(.14 if j%2 else .03)
		face([p,p+(d*.72+across)*scale_v,p+d*scale_v,p+(d*.72-across)*scale_v],col,CLOTH)
	if rich:
		var tip := p+Z*.033
		face([tip-X*.024,tip-U*.025,tip+X*.024,tip+U*.025],BRASS_LEAF,CLOTH)

func _garland(a:Vector3,b:Vector3,dip:float,tone:Color,live:bool):
	var n := 17 if rich else 11
	var last := a
	for i in n:
		var t := float(i+1)/n
		var p := a.lerp(b,t)-U*sin(PI*t)*dip+Z*.039*sin(TAU*t)
		rod(last,p,.027,BEAM,WOOD,4)
		var axis := last.direction_to(p)
		if live:
			for s:float in S:
				var branch := X if absf(axis.y)>.7 else U
				var tip := p+axis*rng.randf_range(-.089,.128)+branch*s*rng.randf_range(.104,.252)+Z*.072
				var mid := p.lerp(tip,.54)
				var width := axis*.075
				var ridge := mid+Z*.054
				var green := VINE.lerp(LEAF,rng.randf())
				face([p,mid-width,tip,ridge],green,CLOTH)
				face([p,ridge,tip,mid+width],green.lightened(.085),CLOTH)
			if i%2==0:
				var drop := sin(t*PI)*rng.randf_range(.09,.34)
				var bud := p-U*drop+Z*.097
				rod(p,bud,.014,VINE,WOOD,3)
				_flower(bud,tone,.117)
				if rich:_flower(bud+U*.09+X*.064,tone.lightened(.16),.087)
		elif i%2==1:
			var corner := p-U*.315+Z*.058
			face([last,p,p.lerp(corner,.6),last.lerp(corner,.6)],tone,CLOTH)
			face([last.lerp(corner,.6),p.lerp(corner,.6),corner],BRASS_LEAF,CLOTH)
		last=p

func eastern_gate():
	super()
	rng.seed=18091
	frame=Transform3D(Basis.IDENTITY,Vector3(14.03,.024,0))
	_boat(1.69)
	for i in 2:
		frame=Transform3D(Basis.IDENTITY,Vector3(16.96 if i==0 else 9.43,0,-5.37 if i==0 else -5.035))
		var col := BERRY if i==0 else Color("c87439")
		# Lintel ends sit on the masonry, above the two pre-existing awnings.
		rod(Vector3(-2.70,3.98,.219),Vector3(2.70,3.98,.219),.089,BEAM,WOOD,8)
		for s:float in S:
			var hook := Vector3(s*2.56,3.948,.24)
			var join := Vector3(s*.414,3.962,.24)
			rod(hook-Z*.345,hook+Z*.126,.074,BRONZE,METAL,7)
			_garland(hook,join,.54,col,true)
			_garland(Vector3(s*2.51,3.16,1.10),Vector3(s*2.54,.67,.40),.22,col,true)
		var old:=frame
		frame*=Transform3D(Basis(X,PI*.5),Vector3(0,3.895,.322))
		_boat(.461)
		frame=old
	# The two towers stand either side of the road. Keep the span well above
	# the player and its support rings inside the existing masonry.
	frame=Transform3D(Basis(U,-PI*.5),Vector3(22.40,0.,-.18))
	for s:float in S:
		var end := Vector3(s*3.47,5.05,0)
		var middle := Vector3(0,4.27,0)
		_garland(end,middle,.206,LAKE if s>0 else CRIMSON,false)
		rod(end-Z*.44,end+Z*.13,.081,BRONZE,METAL,8)
	frame=Transform3D.IDENTITY

func ward(l):
	super(l)
	rng.seed=61872+l.region*23
	var theme:String=Wards.LIST[l.region][3]
	var live := theme in ["wood","city","temple","dock","jade"]
	var col := Color(Patterns.STYLES[l.region][3]).lerp(BERRY,.25)
	for key:String in ["inn","house","temple"]:
		var shop := l.root.get_node_or_null("Front_"+key) as Node3D
		if not shop:continue
		frame=shop.transform
		var size:Vector2=Wards.SIZE[key]
		var depth:=size.y*.5-.031
		for s:float in S:
			var hook:=Vector3(s*size.x*.41,3.51,depth)
			rod(hook-Z*.67,hook+Z*.086,.06,BRONZE,METAL,6)
			_garland(hook,Vector3(0,3.61,depth),.362,col,live)
	frame=Transform3D.IDENTITY
