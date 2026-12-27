extends "res://craft24/geometry.gd"

const COPPER=Color("df8648")
const GILT=Color("ffd582")
const PATINA=Color("38867d")
const BLUE=Color("1e729e")
const SKY=Color("53d3ed")
const CHAR=Color("382f2f")
const LINEN=Color("eee3be")
const HEMP=Color("c99e6e")

func model(kind:int,far:Mesh=null)->ArrayMesh:
	rich=far!=null
	rng.seed=177603+kind
	match kind:
		0:_hearth()
		1:_yard()
		2:_pointer()
		3:_sail()
		4:_cart()
	return with_lod(far,.05) if rich else finish()

# The beam's two sawn ends catch light even where a rafter has broken away.
func _beam(a:Vector3,b:Vector3,r:float,c:Color,slot:=WOOD):
	var n:=8 if rich else 5
	var delta:=a.direction_to(b)*r*.23
	if rich:
		stem([a,a+delta,b-delta,b],[r*.14,r,r,r*.18],c,slot,n,.075)
	else:
		stem([a,b],[r,r],c,slot,n)
	# Caps avoid see-through tube ends on broken timber and the handles.
	var first:=_vert.size()-(4 if rich else 2)*n
	var last:=_vert.size()-n
	for i in range(1,n-1):
		_idx.append_array(PackedInt32Array([first,first+i,first+i+1,last,last+i+1,last+i]))

func _block(p:Vector3,size:Vector3,color:Color):
	if rich:ashlar(p,size*.5,.036,color,STONE)
	else:box(p.x,p.y,p.z,size.x,size.y,size.z,color,STONE)

# Thickets of leaning fireweed. Three petals and an ochre heart stand above
# the lower green blades at the edge of the ashes.
func _weeds(p:Vector3,h:float,flower:=false):
	for i in (9 if rich else 5):
		var d:=Vector3(sin(2.4*i),0.,cos(2.4*i))
		var base:=p+d*.067
		var axis:=d.cross(U)*.048
		var tint:=vary(Color("849847"))
		var knee:=base+(U*.44+d*.13)*h
		var tip:=base+(U*(.7+.3*cos(i))+d*.51)*h
		face([base,knee+axis,knee-axis],tint,CLOTH)
		face([knee-axis,knee+axis,tip],tint,CLOTH)
	if not flower:return
	var bud:=p+h*(U*1.35+X*.1)
	rod(p,bud,.018,PINE,CLOTH,4,.009)
	for i in 3:
		var b:=bud-U*(.089*i)
		var d:=Vector3(sin(i*2.15),0.,cos(i*2.15))
		rod(b,b+d*.089+U*.037,.023,Color("d97371"),CLOTH,4,.061)
	jewel(bud.x,bud.y,bud.z,.047,GILT,CLOTH)

func _hearth():
	# One blackened footprint, a half chimney arch, two shattered gables.
	stone(Vector3(0.,-.08,0.),Vector3(2.84,.216,2.38),Color("474041"),STONE,16,.049)
	for side:float in S:
		for i in 7:
			_block(Vector3(side*2.07,.037,-1.62+.54*i),Vector3(.34,.50,.526),vary(STONE_GREY))
		for i in 6:
			if side>0. and i in [2,3]:continue
			_block(Vector3(-1.59+.638*i,.037,side*1.64),Vector3(.625,.50,.35),vary(STONE_GREY))
	for i in 9:
		var p:=polar(0.,.09,0.,.46+i*.141,i*2.4)
		_block(p,Vector3(.53,.22,.38),vary(Color("4a4140")))
	# Ash curls around the collapsed firewood and a scorched kettle.
	for j in 17:
		var a:=j*2.399
		var point:=polar(.07,.13+.017*sin(a),-.13,.45+.081*j,a)
		var prev:=start(point,a)
		var c:=vary(Color("89817b"),.55,1.19)
		face([X*.26,-Z*.17,-X*.341,Z*.183],c,STONE)
		frame=prev
	ring(-1.28,.24,.135,.18,.324,.236,Color("964e39"),STONE,9)
	ring(-1.28,.24,.324,.236,.453,.174,Color("934a34"),STONE,9)
	ring(-1.28,.24,.453,.174,.453,.126,HEMP,STONE,9)
	ring(-1.28,.24,.453,.126,.408,0.,SOOT,STONE,9)
	# Cold firebox with intact stone voussoirs. The throat narrows into
	# alternating courses. A dark open chimney pot survives the fire.
	var saved:=start(Vector3(-1.17,0.,-1.10))
	var clay:=Color("ad7761")
	for side:float in S:
		_block(Vector3(side*.588,.41,0.),Vector3(.36,.69,.83),vary(clay))
		_block(Vector3(side*.56,.789,0.),Vector3(.44,.16,.91),STONE_GREY)
	_block(Vector3(0.,.67,-.32),Vector3(1.,1.16,.135),CHAR)
	for j in 9:
		var arc:=PI*(j+.5)/9.
		frame.basis=Basis(Z,arc-PI*.5)
		var p:=Vector3(.592*cos(arc),.865+.592*sin(arc),0.)
		_block(frame.basis.inverse()*p,Vector3(.214,.39,.852),vary(clay))
	frame.basis=Basis.IDENTITY
	_block(Vector3(0.,1.49,0.),Vector3(1.47,.236,.85),Color("91685a"))
	for j in 10:
		var w:=maxf(.702,1.31-.17*j)
		var y:=1.725+.231*j
		if rich and j%2==0:
			for side:float in S:
				_block(Vector3(side*w*.25,y,0.),Vector3(w*.49,.225,.69),vary(clay))
		else:_block(Vector3(0.,y,0.),Vector3(w,.225,.712),vary(clay))
	_block(Vector3(0.,3.973,0.),Vector3(.96,.147,.91),Color("89796d"))
	band(0.,0.,4.025,.32,.153,Color("934a34"),STONE,12)
	ring(0.,0.,4.18,.335,4.24,.249,Color("654843"),STONE,12)
	ring(0.,0.,4.24,.249,4.20,0.,SOOT,STONE,12)
	frame=saved
	for i in 8:
		var y:=.40+.234*i
		_beam(Vector3(-2.16,y,-1.70),Vector3(2.16,y,-1.70),.142,vary(CHAR))
		var end:=1.06-.289*i+.14*sin(i*3.)
		_beam(Vector3(-2.08,y,-1.83),Vector3(-2.08,y,end),.13,vary(Color("664339")))
		if i<4:_beam(Vector3(2.1,y,-1.83),Vector3(2.1,y,1.53-.31*i),.134,vary(CHAR))
	# Wide opening where the front lintel fell. The intact rear truss gives
	# way to a sagging ridge, a surviving strip of red tile and loose slats.
	for s:float in S:
		_beam(Vector3(s*2.11,.22,-1.67),Vector3(s*2.11,2.41,-1.67),.133,BEAM)
		_beam(Vector3(s*2.31,2.02,-1.65),Vector3(0.,3.44,-1.65),.154,CHAR)
		_beam(Vector3(s*2.08,.24,1.66),Vector3(s*2.04,1.32+s*.42,1.61),.148,CHAR)
		_beam(Vector3(s*2.05,.35,1.63),Vector3(s*.97,.34,1.61),.138,BEAM)
		_beam(Vector3(s*2.11,.47,1.61),Vector3(s*1.56,.54,1.62),.095,CHAR)
	_beam(Vector3(0.,3.43,-1.87),Vector3(.46,.22,1.37),.14,CHAR)
	_beam(Vector3(-1.72,.24,.8),Vector3(2.05,1.61,1.62),.143,Color("51423c"))
	_beam(Vector3(-2.08,1.28,-.38),Vector3(1.27,.18,.91),.112,BEAM)
	_beam(Vector3(2.12,2.28,-1.79),Vector3(2.12,.34,.73),.16,CHAR)
	for j in 8:
		var top:=Vector3(.265*j,3.54-.163*j,-1.96)
		var edge:=top+Vector3(.23,-.14,0.)
		var loose:=Z*(.67+.12*cos(j*2.3))
		face([top,top+loose,edge+loose,edge],vary(Color("a34c3b")),TILE)
		rod(top+loose,edge+loose,.037,Color("be6547"),TILE,6)
		if j%2==0:_beam(top-U*.18,top+loose*1.64-U*(.21+.46*sin(j*.36)),.067,CHAR)
	for j in (20 if rich else 8):
		var p:=polar(.05,.144,-.08,.63+.55*absf(sin(j*.74)),j*2.39)
		rod(p,p+Vector3(sin(j),.13,cos(j))*.54,.064,vary(CHAR),WOOD,5,.029)
	for i in 7:
		_weeds(Vector3(-1.8+i*.49,.01,1.97+.16*sin(i*1.6)),.48+.18*cos(i),i%3==1)
	if rich:
		for i in 6:
			_weeds(Vector3(2.37,0.,-.95+i*.43),.52+.22*sin(i),i%2==0)

# Frames widen towards the sheer, then pull in at both ends of the keel.
# One gunwale is bare so that the player can see the unfinished ribs.
func _hull(x:float,h:float,sign_z:float)->Vector3:
	var t:=absf(x)/2.33
	return Vector3(x,.41+.56*t*t*t+.73*h,.21+sign_z*(.107+.71*sin(1.46*h))*(1.-.974*t*t))

func _boat():
	var steps:=18 if rich else 10
	var ribs:=11 if rich else 7
	for i in ribs:
		var x:=(i/(ribs-1.)-.5)*4.41
		for s:float in S:
			var spine:=PackedVector3Array()
			for j in 6:spine.append(_hull(x,j*.2,s))
			stem(spine,[.063,.059,.054,.051,.048,.045],HEMP,WOOD,5)
	for side:float in S:
		var cap:=PackedVector3Array()
		var width:=PackedFloat32Array()
		for i in steps+1:
			var x:=(float(i)/steps-.5)*4.66
			cap.append(_hull(x,1.,side))
			width.append(.056)
			if not i:continue
			var prev:=x-4.66/steps
			var rows:=5 if side<0. or absf(x)>1.65 else 2
			for j in rows:
				var a:=.2*j
				var b:=a+.199
				var p:=_hull(prev,a,side)+Z*side*.043
				var q:=_hull(x,a,side)+Z*side*.043
				var r:=_hull(x,b,side)+Z*side*.056
				var v:=_hull(prev,b,side)+Z*side*.056
				var tone:=vary(PATINA if j==4 else Color("b37647"),.883,1.08)
				if side>0.:face([p,q,r,v],tone,WOOD)
				else:face([q,p,v,r],tone,WOOD)
			if side>0.:rod(_hull(prev,0.,0.),_hull(x,0.,0.),.081,BEAM,WOOD,5)
		stem(cap,width,Color("d89c65"),WOOD,8 if rich else 5)
		var prow:=Vector3(2.33*side,.924,.21)
		stem([prow,prow+Vector3(.051*side,.532,0.),prow+Vector3(-.056*side,1.,0.)],[.073,.089,.056],BEAM,WOOD,8)
		jewel(prow.x-.056*side,1.934,prow.z,.08,COPPER)
		_beam(Vector3(side*.982,1.,-.51),Vector3(side*.982,1.,.945),.088,OAK)

func _yard():
	# Boat shed. A sloping ribbed awning hangs from the aft posts. Several
	# seams are ripped open to reveal the hull from an isometric camera.
	for s:float in S:
		for z in [-1.46,1.21]:
			var h:=3.71 if z<0. else 2.67
			var x:=s*2.4
			_block(Vector3(x,.062,z),Vector3(.405,.50,.454),STONE_GREY)
			_beam(Vector3(x,.15,z),Vector3(x,h+.16,z),.137,BEAM)
			_beam(Vector3(x,h-.63,z),Vector3(x-.62*s,h,z),.082,OAK)
			band(x,z,h-.29,.155,.096,PATINA,METAL)
		_beam(Vector3(s*2.4,3.825,-1.76),Vector3(s*2.4,2.52,1.63),.119,BEAM)
		# Two X trestles under the hull.
		for d:float in S:
			_beam(Vector3(s*1.35,-.18,.21+d*.7),Vector3(s*1.35,.61,.21-d*.53),.083,BEAM)
	_beam(Vector3(-2.61,3.7,-1.46),Vector3(2.61,3.7,-1.46),.139,BEAM)
	_beam(Vector3(-2.62,2.66,1.21),Vector3(2.62,2.66,1.21),.106,OAK)
	_beam(Vector3(-2.38,.21,-1.46),Vector3(2.38,3.68,-1.46),.081,OAK)
	for i in 12:
		var x:=.425*i-2.55
		var length:float=[3.03,3.01,2.72,1.56,1.23,.84,.96,1.64,1.93,2.89,3.08,3.01][i]
		var col:=vary(Color("b16c44") if i%4==0 else Color("568883"))
		var p:=Vector3(x,3.937,-1.65)
		var q:=p+X*.42
		var sag:=Vector3(0.,-.39,1.)*length
		var b:=p+sag-U*(.45 if i==3 else .05)
		var c:=q+sag-U*(.33 if i==7 else .064)
		face([p,b,c,q],col,CLOTH)
		rod(b,c,.023,HEMP,CLOTH,5)
		if i%2==0:
			_beam(p-U*.134,p+sag-U*.14,.065,BEAM)
			if rich:rod(p,p+sag,.018,LINEN,CLOTH,4)
	# Patched wooden windscreen and an old triangular net.
	for i in 5:box(-1.79,.356+.369*i,-1.393,1.2,.35,.095,vary(OAK),WOOD)
	var left:=Vector3(-.92,3.69,-1.342)
	var right:=Vector3(2.39,3.69,-1.342)
	var lower:=Vector3(1.26,1.26,-1.342)
	var n:=9 if rich else 6
	for i in n:
		var t:=float(i)/n
		var top:=left.lerp(right,t)
		var end:=left.lerp(lower,t)
		var outer:=right.lerp(lower,1.-t)
		rod(top,outer,.018,HEMP,CLOTH,4)
		rod(end,right.lerp(lower,t),.015,HEMP,CLOTH,4)
		if i:rod(top,end,.012,HEMP,CLOTH,4)
		if i%2==0:jewel(outer.x,outer.y,outer.z,.061,Color("d99a65"),WOOD)
	rod(right,lower,.022,HEMP,CLOTH,5)
	_boat()
	barrel(-1.89,1.63,-.135,.82)
	for j in 4:
		var x:=.47*j-1.11
		_weeds(Vector3(x,.0,1.53),.4+.12*sin(j*2.16))
	if rich:
		# Pole and oar tucked against the right pillar.
		_beam(Vector3(1.55,-.13,1.46),Vector3(2.5,2.23,1.46),.057,HEMP)
		_beam(Vector3(1.52,-.13,1.46),Vector3(1.8,.59,1.46),.122,PATINA)
		for j in 4:
			_weeds(Vector3(1.33+.254*j,0.,1.66),.51+.115*sin(j),j==0)

# Pennant tails follow the copper fish and catch the same gusts as the sail.
func _pointer():
	_beam(U*-.24,U*2.83,.102,BEAM)
	for y in [-.04,.26,1.98,2.42,2.59]:
		band(0.,0.,y,.17 if y<0. else .118,.103,COPPER if y>1. else PATINA,METAL)
	for s:float in S:
		var old:=U*(2.48 if s>0. else 2.28)
		var n:=12 if rich else 7
		for i in range(1,n+1):
			var t:=float(i)/n
			var cur:=Vector3(s*t*.85,old.y,1.02*t+.09*sin(7.*t))
			cur.y=(2.48 if s>0. else 2.28)-.39*t*t+.076*sin(t*9.)
			var w:=U*.102
			face([old-w,cur-w,cur+w,old+w],SKY if s>0. else BLUE,CLOTH)
			rod(old-w,cur-w,.016,IVORY,CLOTH)
			old=cur
	var count:=12 if rich else 8
	var scale_x:=[.015,.128,.201,.176,.065,.028]
	var scale_y:=[.027,.179,.303,.276,.103,.057]
	var lengths:=[-.84,-.694,-.31,.102,.426,.567]
	for j in lengths.size():
		var at:=_vert.size()
		for i in count:
			var a:=i*TAU/count
			var p:=Vector3(scale_x[j]*cos(a),2.942+scale_y[j]*sin(a),lengths[j])
			var normal:=Vector3(cos(a),sin(a)*.78,[-1.,-.51,-.14,.16,.52,.79][j]).normalized()
			vertex(p,normal,COPPER.lerp(GILT,.46-.39*sin(a)),Vector2(METAL,0.))
		if j:join_row(at-count,count)
	# Forked tail, swept dorsal fin, gill flashes and dark eyes on both flanks.
	var base:=Vector3(0.,2.94,.476)
	var fork:=base+Z*.244
	face([Vector3(0.,3.18,-.34),Vector3(0.,3.41,.006),Vector3(0.,3.17,.179)],PATINA,METAL)
	for side:float in S:
		var tip:=base+U*side*.293+Z*.436
		face([base-U*side*.064,base+U*side*.095,tip,fork],COPPER,METAL)
		rod(tip,fork,.021,GILT,METAL)
		rod(base,tip,.019,PATINA,METAL)
		var eye:=Vector3(side*.154,3.019,-.56)
		jewel(eye.x,eye.y,eye.z,.068,IVORY)
		jewel(eye.x+.054*side,eye.y,eye.z,.038,DARK)
		var fin:=Vector3(side*.175,2.951,-.185)
		var end:=fin+Vector3(side*.211,-.151,.208)
		face([fin,fin+Z*.136,end],PATINA,METAL)
		for j in (3 if rich else 1):
			var gill:=Vector3(side*.173,2.94,-.383+.154*j)
			var mark:=gill+Vector3(side*.038,.0,.07)
			for s:float in S:rod(gill+Vector3(side*-.015,s*.176,0.),mark,.016,GILT,METAL)
	rod(Vector3(0.,2.946,-.842),Vector3(0.,2.946,-.911),.043,GILT,METAL,7,.009)

# A folded rectangle with hemmed borders and an embroidered shoal. Motifs
# use the same parametric position and cloth animation as the fabric below.
func _sheet(x:float,v:float)->Vector3:
	return Vector3(x,1.786-v*(1.304-.148*x*x),.056*sin(8.*x+v)+.094*v)

func _embroider(p:Vector2,q:Vector2,a:float,b:float,lift:Vector3,c:Color):
	var left:=_sheet(p.x,p.y-a)+lift
	var right:=_sheet(q.x,q.y-b)+lift
	var low:=_sheet(p.x,p.y+a)+lift
	var end:=_sheet(q.x,q.y+b)+lift
	if a==0.:face([left,end,right],c,CLOTH)
	elif b==0.:face([left,low,right],c,CLOTH)
	else:face([left,low,end,right],c,CLOTH)

func _sail():
	for s:float in S:
		_beam(Vector3(s*.864,-.168,0.),Vector3(s*.864,1.89,0.),.063,BEAM)
		jewel(s*.864,1.88,0.,.083,COPPER)
	_beam(Vector3(-.986,1.781,0.),Vector3(.986,1.781,0.),.053,OAK)
	var n:=20 if rich else 10
	var rows:=[.0,.068,.216,.778,.936,1.]
	var bands:=[BLUE,SKY,LINEN,SKY,BLUE]
	for i in n:
		var x:=-.79+1.58*i/n
		var b:=x+1.58/n
		for j in 5:
			var u:float=rows[j]
			var v:float=rows[j+1]
			face([_sheet(x,u),_sheet(x,v),_sheet(b,v),_sheet(b,u)],bands[j],CLOTH)
		var p:=_sheet(x,1.)
		rod(p,p-U*.126,.016,LINEN,CLOTH,4,.008)
		if i%2==0:
			rod(_sheet(x,.0),Vector3(x,1.831,0.),.019,LINEN,CLOTH)
			rod(_sheet(x,.148),_sheet(b,.148),.018,LINEN,CLOTH)
	for i in 3:
		var x:=(i-1)*.471
		var y:=.57 if i%2==0 else .407
		for s:float in S:
			var lift:=Z*.026*s
			var pieces:=[-.197,-.12,-.036,.022,.087,.179]
			var widths:=[.0,.078,.094,.069,.0,.093]
			for j in 5:
				_embroider(Vector2(x+pieces[j],y),Vector2(x+pieces[j+1],y),widths[j],widths[j+1],lift,BLUE if j<4 else COPPER)
			var eye:=_sheet(x-.103,y-.02)+lift*1.35
			jewel(eye.x,eye.y,eye.z,.024,GILT,CLOTH)

func _cart():
	# Two side wheels, a rear prop and a short drawbar. Keep the hub caps
	# inside the half metre verge on both sides of the axle.
	var axle:=Vector3(-.125,.324,0.)
	rod(axle-Z*.48,axle+Z*.48,.061,IRON,METAL,7)
	for s:float in S:
		var hub:=axle+Z*.408*s
		var n:=18 if rich else 12
		for i in n:
			var angle:=TAU*i/n
			var a:=Vector3(cos(angle),sin(angle),0.)
			var b:=a.rotated(Z,TAU/n)
			rod(hub+a*.306,hub+b*.306,.039,BEAM,WOOD,6)
			if rich:rod(hub+a*.329,hub+b*.329,.017,PATINA,METAL,5)
			if i%3==0:rod(hub,hub+a*.301,.025,HEMP,WOOD,5)
		jewel(hub.x,hub.y,hub.z,.091,COPPER)
		_beam(Vector3(.19,.328,s*.238),Vector3(.96,.213,s*.235),.045,OAK)
		_beam(Vector3(-.583,-.032,s*.239),Vector3(-.587,.375,s*.238),.041,BEAM)
		for j in 2:
			box(-.156,.506+.139*j,s*.318,1.202,.124,.058,vary(OAK),WOOD)
		for t:float in S:
			var x:=t*.544-.156
			box(x,.558,s*.328,.083,.392,.052,PATINA,METAL)
			jewel(x,.669,s*.356,.024,GILT)
		box(-.155+s*.59,.551,0.,.061,.308,.593,BEAM,WOOD)
	box(-.155,.392,0.,1.24,.088,.662,OAK,WOOD)
	box(-.18,.633,0.,1.07,.15,.55,CHAR,CLOTH)
	for i in (5 if rich else 3):
		var z:=.098*(i-2) if rich else .156*(i-1)
		var p:=Vector3(-.624+.065*cos(i*2.),.741,z)
		var q:=Vector3(.207+.037*sin(i*3.),.764,z+.023)
		rod(p,q,.043,COPPER,METAL,8,.053)
		rod(p-X*.074,p,.008,GILT,METAL,6,.043)
		rod(q,q+X*.063,.081,GILT,METAL,8)
		jewel(q.x+.064,q.y,q.z,.061,COPPER)
	for s:float in S:
		var point:=Vector3(-.426,.817,.268*s)
		rod(point,point-Z*s*.281,.019,HEMP,CLOTH)
		rod(point,point+Z*.082*s-U*.343,.019,HEMP,CLOTH)
