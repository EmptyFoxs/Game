extends "res://wild/places/atelier.gd"

# Arena of the Eastern Castle. The field, through-gate, pennants and stands
# use a single surface with the same material and cutaway as the district.
const AQUA=Color("3cccb7")
const MAROON=Color("b54539")
const INLAY=Color("293e4d")
const MASONRY=Color("80818a")
const CHALK=Color("ffe197")
var finishings=preload("res://wild/places.gd").new()
var lantern_light:OmniLight3D
var flame:MeshInstance3D

func _court():
	box(0,-.27,0,74.,.25,74.,Color("4f5663"))
	band(0,0,-.18,7.62,.157,INLAY,STONE,72)
	for i in 56:
		var a:=TAU*i/56
		var b:=TAU*(i+1)/56
		var c:=vary(Color("d4aa74"),.95,1.03)
		face([Vector3(0,-.012,0),polar(0,-.012,0,6.36,a),polar(0,-.012,0,6.36,b)],c,STONE)
		face([polar(0,-.009,0,6.36,a),polar(0,-.009,0,6.94,a),polar(0,-.009,0,6.94,b),polar(0,-.009,0,6.36,b)],vary(INLAY),TILE)
		for r in [6.27,6.4,6.82,2.35,2.17]:
			var low:float=r-.043
			face([polar(0,.002,0,r,a),polar(0,.002,0,r,b),polar(0,.002,0,low,b),polar(0,.002,0,low,a)],BRASS if r>2.3 else INLAY,METAL)
		var d:=polar(0,.004,0,6.61,(a+b)*.5)
		jewel(d.x,.003,d.z,.088,AQUA if i%7==0 else CHALK,METAL)
		if i%2==0:
			rod(polar(0,.007,0,6.19,a),polar(0,.007,0,5.85 if i%7 else 5.62,a),.034,BRONZE,METAL)
	for i in 12:
		var a:=TAU*i/12
		var high:=polar(0,.006,0,3.35 if i%3==0 else 2.,a)
		var low:=polar(0,.006,0,.51,a)
		for side in S:
			var tip:=polar(0,.006,0,1.,a+.252*side)
			face([low,high,tip],INLAY if side<0 else BRONZE,TILE)
			rod(high,tip,.018,CHALK,METAL)
	band(0,0,-.016,.58,.024,BRASS,METAL,18)
	band(0,0,.008,.405,.008,INLAY,STONE,12)
	band(0,0,.016,.21,.005,AQUA,GLASS,8)
	for i in 210:
		var p:=polar(0,.012,0,rng.randf_range(2.62,5.93),rng.randf()*TAU)
		var size:=rng.randf_range(.013,.063)
		face([p,p+Vector3.RIGHT*size*1.4,p+Vector3.BACK*size],vary(BRONZE,.7,1.1),STONE)

func _stands():
	for k in 32:
		var a:=k*TAU/32.
		var old:=start(polar(0,.0,0,7.43,a),a+PI)
		var dye:Color=MAROON if sin(a)<0. else Color("2d898d")
		box(0.,.216,0.,1.54,.49,1.,vary(MASONRY))
		box(0.,.487,.14,1.53,.095,.77,INLAY)
		box(0.,.537,.46,1.52,.052,.065,BRASS,METAL)
		if absi(k-16)<2:
			frame=old
			continue
		for n in 4:
			var y:=.36+n*.56
			var z:=-n*.89-.78
			box(0.,y*.5-.1,z,1.72+.18*n,y+.19,1.14,vary(MASONRY))
			box(0.,y,z,1.72+.18*n,.135,.93,vary(BEAM),WOOD)
			if cos(a)<.53 and n<3 and k%4:
				for side in S:
					if rng.randf()<.27:continue
					var x:float=side*rng.randf_range(.26,.59)
					var body:Color=[dye,INLAY,BRONZE,BEAM][rng.randi_range(0,3)]
					var bright:=rng.randf()<.25
					var skin:=Color("c28d67") if bright else Color("9c6546")
					ring(x,z,y,.26,y+.67,.205,body,CLOTH,6)
					band(x,z,y+.3,.231,.059,BEAM,WOOD,6)
					band(x,z,y+.64,.169,.24,skin,STONE,6)
					ring(x,z,y+.82,.195,y+1.,.084,BRONZE if bright else IRON,METAL,6)
					box(x,y+.8,z+.14,.26,.049,.059,SOOT)
					for arm in S:
						var shoulder:=Vector3(x+.164*arm,y+.57,z)
						var elbow:=Vector3(x+.24*arm,y+.42,z+.148)
						var hand:=Vector3(x+.145*arm,y+(.87 if bright else .56),z+.32)
						rod(shoulder,elbow,.096,body,CLOTH,5,.072)
						rod(elbow,hand,.072,body,CLOTH,5,.057)
						jewel(hand.x,hand.y,hand.z,.068,skin,STONE)
		if cos(a)<.6:
			box(0.,2.25,-4.46,2.56,4.6,1.,MASONRY)
			for side in S:box(side*.62,4.9,-4.46,.62,.86,1.,MASONRY)
			if k%4==0:
				rod(Vector3(0,0,-1),Vector3(0,4.15,-1),.084,BEAM)
				flag(0,4.,-.88,1.51,2.34,dye)
				jewel(0,4.19,-1,.147,BRASS)
			elif k%4==2:lantern(0,0,.48,1.16)
		frame=old

func _gate():
	box(0,2.48,-9.,6.3,4.94,1.04,MASONRY)
	box(0,1.83,-8.39,3.75,3.66,.29,DARK)
	for k in range(-5,6):box(k*.32,1.84,-8.17,.12,3.68,.17,BEAM,WOOD)
	for y in [.36,1.97,3.51]:box(0,y,-8.08,3.8,.135,.14,BRONZE,METAL)
	for side in S:
		var x:float=side*2.66
		band(x,-8.45,0,1.08,5.37,MASONRY,STONE,10)
		for y in [1.02,4.16,5.21]:band(x,-8.45,y,1.17,.17,INLAY,STONE,10)
		flag(x,4.32,-7.31,1.34,2.72,MAROON if side<0. else Color("2d898d"))
		ring(x,-8.45,5.38,1.33,7.46,.04,INLAY,TILE,10)
		jewel(x,7.52,-8.45,.146,BRASS)
		lantern(x,-7.26,.16,1.1)
	trim(0,4.31,-8.36,1.19,1.18,BRASS)
	jewel(0,4.32,-8.32,.242,AQUA,LIGHT)

func build(root:Node3D,center:Vector2):
	rng.seed=4421
	_court()
	_stands()
	_gate()
	var mesh:=MeshInstance3D.new()
	mesh.name="VeteransRing"
	mesh.mesh=finish()
	mesh.material_override=finishings._material
	mesh.position=Vector3(center.x,0,center.y)
	root.add_child(mesh)
	var ember=preload("res://wild/places/atelier.gd").new()
	ember.rod(Vector3(0,-.56,0),Vector3.ZERO,.057,BEAM)
	ember.band(0,0,-.16,.13,.16,BRASS,METAL,6)
	ember.ring(0,0,0,.137,.48,.0,FIRE,LIGHT,8)
	flame=MeshInstance3D.new()
	flame.mesh=ember.finish()
	flame.material_override=finishings._material
	flame.hide()
	root.add_child(flame)
	lantern_light=OmniLight3D.new()
	lantern_light.light_color=Color("ffc265")
	lantern_light.light_energy=0.
	lantern_light.omni_range=7.16
	flame.add_child(lantern_light)
	finishings.set_focus(center)

func tick(p:Vector2,flash:float,time:float):
	finishings.set_focus(p)
	flame.visible=flash>0.
	if flash>0.:
		flame.position=Vector3(p.x-.57,1.85+.12*sin(6.*time),p.y+.19)
		flame.scale.y=1.+.18*sin(time*20.)
		lantern_light.light_energy=minf(1.,flash*3.)*(5.1+.31*sin(23.*time))
