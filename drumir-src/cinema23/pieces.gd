extends "res://stage23/props.gd"
## Joints are at the hinge, axle, spine or point of contact of the moving
## piece. Static scenic meshes come from the matching interactable places.
func finish()->ArrayMesh:
	# The world camera normally views these props at 12 metres. Protect
	# highlights in inserts by giving the practical lights some headroom.
	for j in _tint.size():
		var c:=_tint[j]
		var k:=.91-.18*smoothstep(.43,.94,maxf(c.r,maxf(c.g,c.b)))
		_tint[j]=Color(c.r*k,c.g*k,c.b*k)
	return super.finish()

const BLUE=Color("37b9db")
const PALE=Color("69ddb9")
const WINE=Color("7b2633")
func make(key:String):
	match key:
		"thread":
			for j in 8:
				var a:=Vector3(.03*sin(j*1.24),-.09*j,.019*cos(j*.77))
				var b:=Vector3(.03*sin((j+1)*1.24),-.09*(j+1),.019*cos((j+1)*.77))
				rod(a,b,.018,BLUE,GLASS,7)
			_hoop(Vector3(0,-.77,0),.083,.026,.033,BRASS,16)
			jewel(0,-.78,.021,.048,BLUE,LIGHT)
		"seal_press":
			rod(Vector3(0,.06,0),Vector3(0,1.26,0),.051,BRONZE,METAL,14)
			band(0,0,.024,.165,.05,BRASS,METAL,18)
			ring(0,0,.074,.165,.16,.066,BRONZE,METAL,18)
			for y in [.168,.798,1.065]:band(0,0,y,.076,.041,BRASS,METAL)
		"press":
			for side in S:
				rod(Vector3(.357*side,.93,0),Vector3(.357*side,1.657,0),.041,IRON,METAL,8)
				band(.357*side,0,1.53,.057,.092,BRASS,METAL)
			box(0,1.624,0,.83,.112,.147,EBONY,WOOD)
			band(0,0,1.534,.099,.165,BRONZE,METAL)
		"wax":
			band(0,0,0,.138,.019,WINE,CLOTH,18)
			ring(0,0,.019,.138,.042,.119,ROSE,CLOTH,18)
			ring(0,0,.042,.119,.017,.101,ROSE,CLOTH,18)
			for s in S:
				box(.042*s,.027,0,.014,.014,.11,BRASS,METAL)
				rod(Vector3(.042*s,.027,-.055),Vector3(0,.027,.017),.009,BRASS,METAL,6)
		"block":
			box(0,0,0,2.78,.158,.127,ROSE,WOOD)
			for j in 8:
				box((j-3.5)*.31,0,0,.095,.168,.144,IVORY,CLOTH)
			for s in S:box(s*1.21,0,0,.152,.192,.162,BRONZE,METAL)
			trim(0,0,.104,.29,.34,BRASS)
		"booth":
			for s in S:
				var x:float=1.275*s
				band(x,0,0,.25,.219,SLATE)
				rod(Vector3(x,.204,0),Vector3(x,2.06,0),.119,BEAM,WOOD,10)
				for y in [.31,.91,1.845]:band(x,0,y,.137,.12,BRONZE,METAL)
				_light(x,2.03,0)
				rod(Vector3(x-.21,2.,0),Vector3(x+.21,2.,0),.052,OAK,WOOD,7)
			barrel(1.91,.43)
			band(1.91,.43,.84,.211,.081,BRONZE,METAL)
		"coin":
			band(0,0,0,.094,.019,BRASS,METAL,16)
			band(0,0,.02,.066,.007,COPPER,METAL,14)
			box(0,.026,0,.032,.019,.063,BRASS,METAL)
		"beam23":
			box(0,0,0,3.44,.197,.218,BEAM,WOOD)
			for j in [-1.58,-1.36,-.62,.62,1.36,1.58]:
				box(j,0,0,.093,.23,.251,IRON,METAL)
				jewel(j,0,.136,.029,BRASS)
		"shale":
			for j in 4:
				_slag(rng.randf_range(-.35,.35),0,rng.randf_range(-.2,.2),rng.randf_range(.052,.131),rng.randf_range(.039,.127),SLATE)
		"fleck":
			jewel(0,0,0,.04,PALE,LIGHT)
		"fleck_amber":
			jewel(0,0,0,.041,FIRE,LIGHT)
		"trace":
			band(0,0,0,.073,.008,CHALK,CLOTH)
			for k in 5:box((k-2)*.035,.004,-.096+.012*(k-2)*(k-2),.027,.008,.117,CHALK,CLOTH)
		"echo":
			_hoop(Vector3.ZERO,.24,.012,.022,PALE,28)
		"cable":
			rod(Vector3.ZERO,Vector3.UP*2.15,.031,OAK,WOOD,9)
			for j in 8:band(0,0,j*.25,.038,.034,BRONZE,METAL,9)
		"counterweight":
			ring(0,0,-.55,.206,-.11,.164,IRON,METAL,15)
			for y in [-.587,-.195]:band(0,0,y,.222,.067,BRONZE,METAL,15)
			_hoop(Vector3(0,-.057,0),.091,.023,.041,BRASS)
			_helmet(0,-.171,0)
		"flood":
			for j in 18:
				box(0,-.089+sin(1.49*j)*.021,j*.143,5.11,.217,.151,vary(TEAL,.86,1.18),WATER)
				var u:=rng.randf_range(-2.,1.85)
				rod(Vector3(u,.044,j*.143),Vector3(u+.268,.044,j*.143),.017,PALE,GLASS,6,.003)
		"cask":
			barrel(0,0,-.42,.99)
			for s in S:
				band(0,0,.417*s,.323,.015,BEAM,WOOD,16)
				for j in range(-3,4):
					var z:=j*.09
					var length:=sqrt(.321*.321-z*z)
					box(0,.427*s,z,2.*length,.007,.008,EBONY,WOOD)
					for k in S:band(k*(length-.027),z+.02,.429*s,.014,.006,BRONZE,METAL)
				for j in 2:
					box(0,.43*s,j*.28-.14,.524,.016,.054,IRON,METAL)
					for k in S:band(.217*k,j*.28-.14,.437*s,.017,.01,BRASS,METAL)
			_hoop(Vector3(0,.061,.364),.092,.014,.023,BRONZE)
			rod(Vector3(0,.055,.321),Vector3(0,.055,.415),.066,OAK,WOOD,12)
		"rails23":
			for s in S:box(0,.088,s*.32,7.,.049,.057,IRON,METAL)
			for j in 17:box((j-8)*.401,.043,0,.129,.074,.975,BEAM,WOOD)
		"folio":
			for j in 8:box(.219,0,(j-3.5)*.062,.30,.012,.008,BEAM)
			box(.217,-.008,0,.43,.009,.542,IVORY,CLOTH)
		"wand":
			rod(Vector3(0,0,.12),Vector3(0,0,-.84),.031,OAK,WOOD,9,.021)
			rod(Vector3(0,0,.12),Vector3(0,0,-.13),.037,BEAM,WOOD,9)
			for z in [-.77,-.153,.11]:
				rod(Vector3(0,0,z-.013),Vector3(0,0,z+.013),.038,BRASS,METAL,10)
			jewel(0,0,-.837,.062,BRASS,METAL)
		"bucket":
			_helmet(0,0,0)
		"quill":
			rod(Vector3.ZERO,Vector3(.29,.57,0),.015,BRASS,METAL,6,.004)
			for s in S:
				var p:=Vector3(.095,.18,0)
				var q:=Vector3(.29,.57,.002)
				var v:=Vector3(.07*s,-.034*s,0)
				face([p,p.lerp(q,.29)+v,p.lerp(q,.77)+v*.81,q],IVORY,CLOTH)
		"blade":
			rod(Vector3.ZERO,Vector3(0,.371,0),.045,BEAM,WOOD,11)
			for j in [.04,.095,.15,.206,.262,.321]:band(0,0,j,.048,.016,BRASS,METAL)
			jewel(0,-.028,0,.086,BRASS)
			rod(Vector3(-.24,.35,0),Vector3(.24,.35,0),.042,BRASS,METAL,9)
			for side in S:
				jewel(side*.24,.35,0,.053,BRASS)
				for edge in S:
					var spine:=Vector3(0,.38,.034*side)
					var high:=Vector3(0,1.09,.028*side)
					var base:=Vector3(.072*edge,.38,0)
					var tip:=Vector3(.056*edge,1.09,0)
					var hue:=Color("9aa8b3") if edge==side else Color("c6cfd8")
					face([spine,base,tip,high],hue,METAL)
					face([high,tip,Vector3(0,1.31,0)],hue,METAL)
				rod(Vector3(0,.434,side*.033),Vector3(0,1.05,side*.028),.009,BRONZE,METAL,6,.003)
		"letter":
			box(0,0,0,.614,.032,.414,IVORY,CLOTH)
			# The workshop box has no underside. Close the reverse of this
			# particular page because the seal turns away from the camera.
			face([Vector3(-.307,-.016,-.207),Vector3(.307,-.016,-.207),Vector3(.307,-.016,.207),Vector3(-.307,-.016,.207)],IVORY,CLOTH)
			for edge in S:
				for j in 2:
					var rim:=.174-.009*j
					rod(Vector3(-rim-.1,-.017,rim*edge),Vector3(rim+.1,-.017,rim*edge),.0017,BRONZE,METAL,5)
					rod(Vector3((rim+.1)*edge,-.017,-rim),Vector3((rim+.1)*edge,-.017,rim),.0017,BRONZE,METAL,5)
				for side in S:
					jewel(.241*edge,-.017,.143*side,.012,BRONZE)
					jewel(.21*edge,-.017,.143*side,.006,BRASS)
			for s in S:rod(Vector3(.304*s,.021,-.201),Vector3(0,.022,.057),.008,BEAM)
			band(0,.041,.018,.074,.014,ROSE,CLOTH,18)
			for s in S:
				box(s*.055,.018,0,.021,.01,.414,BLUE,CLOTH)
				box(s*.29,.018,0,.006,.005,.388,BRONZE,CLOTH)
				box(0,.018,s*.192,.578,.005,.006,BRONZE,CLOTH)
				box(s*.233,.017,.108,.092,.004,.007,BRONZE,CLOTH)
				box(s*.233,.017,.137,.092,.004,.007,BRONZE,CLOTH)
			for j in 16:
				var a:=TAU*j/16.
				band(.057*cos(a),.041+.057*sin(a),.032,.004,.002,BRASS,METAL,5)
			rod(Vector3(-.031,.032,.061),Vector3(0,.032,.008),.005,BRASS,METAL,6)
			rod(Vector3(.031,.032,.061),Vector3(0,.032,.008),.005,BRASS,METAL,6)
		"key":
			rod(Vector3(0,0,.018),Vector3(.389,0,0),.027,BRASS,METAL,12)
			_hoop(Vector3(-.087,0,0),.098,.019,.035,BRASS)
			for x in [.265,.339]:box(x,-.034,0,.039,.105,.03,BRASS,METAL)
		"dais":
			for j in 3:
				box(0,.073+j*.141,0,1.739-j*.16,.139,1.116-j*.113,vary(SLATE))
			box(0,.41,0,1.321,.048,.727,WINE,CLOTH)
			for s in S:
				band(.79*s,0,.0,.153,.565,IRON,METAL,10)
				_light(s*.79,.573,0)
		"lantern":
			_light(0,0,0)
		"back":
			for s in S:
				for j in 2:
					var p:=start(Vector3((2.39+j*1.24)*s,.0,-2.1+j*.82),s*-.27)
					for h in 3:
						box(0,.139+.35*h,0,1.296,.348,.715,vary(SLATE))
					lantern(.23,0,1.012,.91)
					frame=p
				rod(Vector3(2.564*s,.0,-4.17),Vector3(2.564*s,3.29,-4.17),.12,BEAM)
				flag(2.564*s,3.17,-4.13,.925,1.526,TEAL)
		_:
			build(key)

func _helmet(x:float,y:float,z:float):
	var prev:=start(Vector3(x,y,z))
	band(0,0,0,.202,.152,EBONY,STONE,18)
	ring(0,0,.154,.225,.268,.16,IRON,METAL,18)
	ring(0,0,.268,.16,.334,.0,SLATE,METAL,18)
	for h in [.025,.096,.171]:band(0,0,h,.228,.021,BRONZE,METAL,18)
	box(0,.124,.213,.043,.226,.031,BRASS,METAL)
	for s in S:
		rod(Vector3(.053*s,.14,.211),Vector3(.17*s,.14,.158),.016,PALE,GLASS,6,.005)
	frame=prev

# The chapter model has pairs of crossed sticks resting on all three
# skins. Free the middle skin and put the moving mallets in the hands.
func _drums():
	for j in 3:
		var old:=start(Vector3((j-1)*.911,0,0),.14*j,1.13 if j==1 else .855)
		band(0,0,.067,.413,.768,ROSE,WOOD,24)
		band(0,0,.826,.409,.047,IVORY,CLOTH,24)
		for h in [.067,.756]:
			ring(0,0,h,.433,h+.084,.433,BRASS,METAL,24)
			ring(0,0,h+.042,.435,h+.051,.435,BRONZE,METAL,24)
		for k in 14:
			var a:=k*TAU/14.
			var anchor:=polar(0,.811,0,.436,a)
			for side in S:rod(anchor,polar(0,.104,0,.436,a+PI*side/14.),.014,IVORY,CLOTH,6)
			jewel(anchor.x,anchor.y,anchor.z,.029,BRONZE)
		if j!=1:
			for side in S:
				var p:=Vector3(.21*side,.911,.279)
				rod(p,Vector3(-.215*side,.891,-.269),.021,OAK,WOOD,8)
				jewel(p.x,p.y,p.z,.042,BRONZE)
		else:
			for r in [.28,.302]:ring(0,0,.874,r,.874,r+.008,BEAM,CLOTH,36)
		frame=old
	for k in 3:_chain(Vector3(-.109+k*.096,.879,.453),Vector3(.045+k*.095,.053,1.031),.087)
