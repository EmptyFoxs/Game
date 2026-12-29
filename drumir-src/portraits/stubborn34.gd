extends "res://portraits/facets.gd"
# The four mercenaries use the same bones in the gallery and on the map.
# Bake the trim into the existing part before settling it. No extra materials.
const TEAM:=["Пуха","Бомба","Зена","Вжик"]
const BERRY:=Color("891937")
const BRASS:=Color("bc7436")
const BLUE:=Color("1b3558")
const DIAMOND:=Color("85d9ef")

func _join(f):
	f.points.append_array(points)
	f.normals.append_array(normals)
	f.colors.append_array(colors)

# An elliptical ribbon with a rolled edge. No overlapping caps at the joints.
func _rim(center:Vector3,x:Vector3,y:Vector3,r:float,h:float,tone:Color,n:=24):
	var d:=x.cross(y).normalized()
	var prev:=[]
	for i in n+1:
		var a:=TAU*i/n
		var radial:=x*cos(a)+y*sin(a)
		var row:=[]
		for j in 6:
			var b:=TAU*j/6
			row.append(center+radial*(1.+r*cos(b))+d*h*sin(b))
		if i>0:
			for j in 6:
				var m:=(j+1)%6
				var b:=TAU*(j+.5)/6
				quad(prev[j],prev[m],row[m],row[j],tone,radial.normalized()*cos(b)+d*sin(b))
		prev=row

# A tapered swept path. Sections perpendicular to the bend also close the
# reverse side when the character turns away from the camera.
func _sweep(path:Array,radius:Array,wide:Vector3,tone:Color,depth:=.58,n:=8):
	var prev:=[]
	for i in path.size():
		var p:Vector3=path[i]
		var e:Vector3=(path[mini(path.size()-1,i+1)]-path[maxi(0,i-1)]).normalized()
		var z:=e.cross(wide).normalized()
		var x:=z.cross(e)
		var row:=[]
		for j in n:
			var t:=TAU*j/n
			row.append(p+(cos(t)*x+sin(t)*z*depth)*radius[i])
		for j in n:
			var m:=(j+1)%n
			if i:
				var mid:Vector3=(path[i-1]+p)*.5
				quad(prev[j],row[j],row[m],prev[m],tone,(row[m]+prev[j])*.5-mid)
			if i==0 or i==path.size()-1:tri(p,row[j],row[m],tone,e if i else -e)
		prev=row

func likeness(f,k):
	# Jaw breadth, length of chin, ear pitch and nose bridge survive a
	# material change. Eyes and the mouth keep the shared facial landmarks.
	var shape:Vector4={
		"Пуха":Vector4(.118,-.171,.053,.187),
		"Бомба":Vector4(.149,-.205,.085,.214),
		"Зена":Vector4(.131,-.191,.132,.207),
		"Вжик":Vector4(.093,-.174,.182,.224)
	}[k.who]
	var skin:Color=k.skin
	var shade:=skin.darkened(.12)
	var jaw:=shape.x
	profile([Vector3(0,shape.y,.055),Vector3(0,shape.y*.86,.045),Vector3(0,-.104,.029),Vector3(0,-.061,.024),Vector3(0,-.024,.015),Vector3(0,.027,-.003),Vector3(0,.126,-.03),Vector3(0,.188,-.025)],
	[jaw*.46,jaw*.81,jaw+.014,.153,.164,.163,.152,.083],[.067,.092,.119,.14,.146,.163,.141,.091],skin,18,.26)
	var end:=Vector3(0,-.052,shape.w)
	var width:=.039 if k.who=="Бомба" else .029
	profile([Vector3(0,-.078,.16),end,Vector3(0,-.021,shape.w-.016),Vector3(0,.047,.15)],[width*.51,width,.019,.012],[.018,.017,.022,.016],skin.lightened(.035),9)
	for s in [-1.,1.]:
		var wing:=end+Vector3(width*.81*s,-.011,-.018)
		rod(wing,wing+Vector3(.004*s,.005,.012),.014,.009,shade,6)
		var ear:=Vector3(.136*s,-.012,-.016)
		var tip:=ear+Vector3((.124 if k.who=="Бомба" else .193)*s,shape.z,-.084)
		_sweep([ear,ear.lerp(tip,.32)+Vector3(0,.006,.023),ear.lerp(tip,.64)+Vector3(0,.001,.018),tip],[.071,.056,.029,.001],Vector3.UP,skin,.69)
		var start:=ear+Vector3(.015*s,.014,.052)
		leaf(start,tip+Vector3(-.016*s,-.001,.021),.023,skin.darkened(.34))
		if k.who!="Бомба":hoop(ear+Vector3(.047*s,-.026+.18*shape.z,.042),.021,.004,GOLD,true,8)
		if k.who=="Пуха":
			for j in 3:
				var p:=Vector3((.058+j*.015)*s,-.042+.007*(j%2),.155-.008*j)
				disc(p,.0045,.01,skin.darkened(.37),6)
		if k.who=="Вжик":
			leaf(Vector3(.102*s,.011,.146),Vector3(.154*s,.036,.116),.006,INK)
		if k.who=="Бомба":
			var p:=Vector3(.066*s,-.125,.143)
			_sweep([p,p+Vector3(.018*s,.019,.024),p+Vector3(.018*s,.051,.044),p+Vector3(.037*s,.09,.044)],[.015,.018,.012,.001],Vector3.RIGHT,IVORY,.83)
	_join(f)

func crown(f,k):
	match k.who:
		"Пуха":
			# Wide rolled brim, bent tip, a pin through the burnt-orange knot.
			var prev:=[]
			for i in 33:
				var t:=TAU*i/32
				var edge:=Vector3(.382*sin(t),.147+.037*sin(2.*t+.6)+.018*cos(t),.335*cos(t)-.032)
				var inn:=Vector3(.2*sin(t),.157,.212*cos(t)-.046)
				var row:=[inn,inn.lerp(edge,.65)-Vector3.UP*.021,edge,edge+Vector3.UP*.017,inn+Vector3.UP*.028]
				if i:
					for j in 4:
						var normal:=Vector3.UP if j==3 else (edge.normalized() if j==2 else Vector3.DOWN)
						quad(prev[j],row[j],row[j+1],prev[j+1],[BLUE,k.mail,GOLD,k.mail][j],normal)
				prev=row
			_sweep([Vector3(0,.149,-.042),Vector3(-.017,.228,-.045),Vector3(-.036,.342,-.052),Vector3(-.021,.435,-.069),Vector3(.063,.496,-.078),Vector3(.186,.496,-.065),Vector3(.27,.421,-.048)],[.225,.209,.157,.105,.069,.042,.003],Vector3.RIGHT,k.cloth,1.06,18)
			_rim(Vector3(-.011,.217,-.046),Vector3.RIGHT*.216,Vector3.BACK*.228,.04,.026,BRASS)
			_rim(Vector3(-.011,.24,-.046),Vector3.RIGHT*.211,Vector3.BACK*.225,.027,.009,GOLD)
			disc(Vector3(.012,.234,.188),.044,.021,GOLD)
			gem(Vector3(.012,.234,.202),.035,.054,k.light)
			# Two forelocks, clear of the pupils.
			for s in [-1.,1.]:
				_sweep([Vector3(.137*s,.103,.108),Vector3(.162*s,.045,.124),Vector3(.168*s,-.071,.082),Vector3(.189*s,-.143,.108),Vector3(.164*s,-.179,.159)],[.032,.038,.031,.021,.002],Vector3.RIGHT,k.mane.lightened(.13),.8)
		"Бомба":
			band(Vector3(0,.119,-.013),.187,.195,.054,k.cloth,16)
			for i in 5:
				var t:=(i-2)*.42
				gem(Vector3(.18*sin(t),.123,.196*cos(t)-.01),.022,.026,GOLD if i!=2 else k.light)
			# Two swept loops of hair tied behind the existing braid.
			for s in [-1.,1.]:
				var knot:=Vector3(.12*s,.192,-.12)
				rod(knot,knot+Vector3(.057*s,.037,-.014),.092,.079,BRASS,12)
				for j in 3:
					var p:=knot+Vector3(.042*s,.023,.04*(j-1))
					_sweep([p,p+Vector3(.045*s,.067,-.051),p+Vector3(.092*s,.052,-.121),p+Vector3(.125*s,-.03,-.151),p+Vector3(.108*s,-.136-.046*j,-.162)],[.058,.064,.057,.039,.003],Vector3.RIGHT,k.mane.lightened(.045*j),.71)
				hoop(Vector3(.184*s,-.056,.006),.036,.006,GOLD,true,9)
		"Зена":
			profile([Vector3(0,.074,-.042),Vector3(0,.124,-.048),Vector3(0,.219,-.066),Vector3(0,.274,-.064),Vector3(0,.308,-.062)],[.192,.209,.18,.111,.013],[.229,.251,.218,.143,.06],k.mail,18)
			_rim(Vector3(0,.096,-.038),Vector3.RIGHT*.201,Vector3.BACK*.245,.04,.019,GOLD)
			for s in [-1.,1.]:
				_sweep([Vector3(.161*s,.103,.089),Vector3(.165*s,.051,.113),Vector3(.149*s,-.072,.108),Vector3(.128*s,-.128,.091)],[.054,.045,.035,.007],Vector3.RIGHT,k.mail,.73)
				for i in 3:
					var t:=.033*i
					_sweep([Vector3(.146*s,.12,.094-t),Vector3((.203-t)*s,.18+t,.043-t),Vector3((.271-t)*s,.255+t,-.028-t),Vector3((.318-t)*s,.284+t*1.88,-.094-t)],[.014,.04,.03,.002],Vector3.RIGHT,IVORY.darkened(.085*i),.51)
			_sweep([Vector3(0,.236,-.029),Vector3(0,.349,-.066),Vector3(0,.387,-.175),Vector3(0,.358,-.299),Vector3(0,.234,-.446),Vector3(0,.118,-.469)],[.056,.071,.086,.074,.046,.005],Vector3.RIGHT,k.cloth,.87,12)
			star(Vector3(0,.145,.215),.092,GOLD)
			gem(Vector3(0,.147,.241),.025,.043,k.light)
		"Вжик":
			band(Vector3(0,.12,-.013),.193,.206,.061,BERRY,16)
			# The head wrap is knotted over one ear; leave the other free.
			var knot:=Vector3(-.143,.159,-.148)
			orb(knot,Vector3(.064,.05,.066),k.cloth)
			for i in 2:
				_sweep([knot,knot+Vector3(-.054,.052,-.072),knot+Vector3(-.107,.073-.064*i,-.161),knot+Vector3(-.126,.031-.117*i,-.257),knot+Vector3(-.103,-.071-.157*i,-.31-.063*i)],[.022,.044,.046,.028,.003],Vector3.RIGHT,k.cloth.lightened(.06*i),.24)
			for s in [-1.,1.]:
				var root:=Vector3(.148*s,.112,-.031)
				_sweep([root,root+Vector3(.011*s,.08,-.07),root+Vector3(.046*s,.156,-.193),root+Vector3(.055*s,.166,-.308)],[.024,.047,.03,.003],Vector3.RIGHT,k.mane,.71)
				leaf(Vector3(.009*s,.097,.206),Vector3(.109*s,.153,.169),.019,GOLD)

	_join(f)

func coat(f,k):
	match k.who:
		"Пуха":
			# Cutaway over-robe. Open in front, six soft pleats at the back.
			var prev:=[]
			for i in 33:
				var a:=lerpf(.266,TAU-.266,i/32.)
				var ray:=Vector3(sin(a),0,cos(a)*.84)
				var ridge:=.034*cos(8.*a)
				var low:=.117+.084*pow(cos(.5*a),4.)+.026*sin(8.*a)
				var row:=[Vector3.UP*.984+ray*.212,Vector3(0,.775,-.014)+ray*(.282+ridge*.31),Vector3(0,.443,-.027)+ray*(.373+ridge*.58),Vector3(0,low+.042,-.029)+ray*(.442+ridge),Vector3(0,low,-.029)+ray*(.443+ridge)]
				if i:
					for j in 4:
						quad(prev[j],prev[j+1],row[j+1],row[j],GOLD if j==3 else k.cloth.lightened(.048*cos(8.*a)),ray)
				if i in [0,32]:line(row,.011,k.light)
				prev=row
			var seam:=Vector3(0,1.379,-.187)
			_rim(seam,Vector3.RIGHT*.129,Vector3.UP*.134,.061,.011,GOLD,16)
			for s in [-1.,1.]:
				var p:=Vector3(.143*s,1.488,.114)
				_sweep([p,p+Vector3(.055*s,-.093,.041),p+Vector3(.056*s,-.174,.037),p+Vector3(-.006*s,-.311,.053)],[.038,.059,.043,.004],Vector3.RIGHT,k.cloth,.23)
		"Бомба":
			# Hide collar, low across the club arm. Two bands join under it.
			for s in [-1.,1.]:
				var strap:=[Vector3(-.208,1.473,.1*s),Vector3(-.072,1.331,.195*s),Vector3(.156,1.093,.134*s)]
				_sweep(strap,[.065,.057,.043],Vector3.RIGHT,LEATHER,.34)
				for i in 11:
					var a:=PI*i/10.
					var p:=Vector3(.242*cos(a),1.495-.045*sin(a),.147*sin(a)*s)
					var b:=(1.-cos(a))*.5
					var edge:=p+Vector3(.132*cos(a),-.086-.107*b-.031*sin(i*3.7),.06*s*sin(a))
					_sweep([p,edge.lerp(p,.5)+Vector3(0,.019,.026*s),edge],[.071,.053,.004],Vector3.RIGHT,Color("9e8069").lightened(.055*(i%4)),.83,6)
			for i in 3:
				var p:=Vector3(-.182+i*.062,1.416-.076*i,-.205)
				rod(p,p+Vector3(.055,.039,0),.012,.013,BRASS)
		"Вжик":
			profile([Vector3(0,1.442,.05),Vector3(0,1.5,.023),Vector3(0,1.554,.022),Vector3(0,1.603,.037)],[.209,.221,.189,.146],[.13,.157,.157,.126],BERRY,16)
			for i in 3:
				var p:=Vector3(-.09-i*.069,1.272+.049*i,.206-.031*i)
				rod(p,p+Vector3(.048,.079,-.029),.021,.018,k.mail)
				rod(p+Vector3(.048,.079,-.029),p+Vector3(.066,.098,-.035),.021,.018,GOLD)
		"Зена":
			for i in 3:
				var a:=Vector3(0,1.119+i*.067,.149+i*.027)
				for s in [-1.,1.]:
					var b:=Vector3(.173*s,a.y+.081,a.z-.04)
					_sweep([a,a.lerp(b,.48)+Vector3(0,.0,.015),b],[.036,.037,.024],Vector3.UP,k.mail.darkened(.21-.063*i),.54)
	_join(f)

func shoulder(f,k,s:float,hand:Vector3,glove:Color):
	var thumb:=hand+Vector3(-.056*s,.039,.027)
	_sweep([thumb,hand+Vector3(-.053*s,.06,.084),hand+Vector3(-.015*s,.063,.107)],[.034,.03,.019],Vector3.UP,glove.lightened(.065),.83,7)
	match k.who:
		"Зена":
			for j in 3:
				var t:=(j-1)*.081
				_sweep([Vector3(.008*s,.112,t),Vector3(.097*s,.134,t),Vector3(.18*s,.096,t),Vector3(.235*s,-.029,t)],[.036,.051,.048,.009],Vector3.BACK,STEEL if j!=1 else GOLD,.51)
		"Бомба":
			if s>0:
				rod(Vector3(.042,-.116,.014),Vector3(.065,-.186,.024),.119,.112,LEATHER,10)
				_join(f)
				return
			profile([Vector3(-.128,-.158,0),Vector3(-.097,-.073,0),Vector3(-.065,.067,0),Vector3(0,.137,-.011)],[.131,.19,.171,.131],[.152,.218,.2,.139],Color("443e4a"),12)
			for i in 4:
				var p:=Vector3(-.238+.035*i,-.012,.159+.018*i)
				gem(p,.026,.057,k.light if i==1 else IRON)
			for i in 3:
				var p:=Vector3(-.154,.056,.129-i*.111)
				_sweep([p,p+Vector3(-.053,.036,0),p+Vector3(-.078,.09,-.034)],[.049,.032,.006],Vector3.BACK,IRON,.72)
		"Вжик":
			var c:=Vector3(.084*s,-.021,.013)
			for j in 3:
				var p:=c+Vector3(.02*j*s,-.048*j,.024*j)
				_sweep([p+Vector3(-.097*s,.077,.089),p+Vector3(.043*s,.054,.131),p+Vector3(.107*s,-.092,.087)],[.041,.064,.002],Vector3.UP,k.mail.lightened(.077*(2-j)),.48)
		"Пуха":
			for i in 5:
				var a:=i*TAU/5.
				var from:=Vector3(.041*s,-.023,.012)+Vector3(.134*cos(a),.0,.125*sin(a))
				_sweep([from,from+Vector3(.035*cos(a),-.111,.048*sin(a)),from+Vector3(.096*s,-.24,.069*sin(a))],[.042,.059,.003],Vector3.RIGHT,k.cloth.lightened(.04*(i%3)),.46,6)
	_join(f)

func cloak(f,k):
	if k.who=="Вжик":
		# A split tail runs behind the arms. It turns with the shoulder line.
		for s in [-1.,1.]:
			var prev:=[]
			for i in 7:
				var f34:=i/6.
				var row:=[Vector3(.223*s*f34,0,0),Vector3(.274*s*f34,-.289,-.123),Vector3((.062+.299*f34)*s,-.571,-.212-.031*sin(5.*f34)),Vector3((.219+.136*f34)*s,-.773-.246*s*(.5-f34),-.41-.065*cos(6.*f34))]
				if i:
					for j in 3:quad(prev[j],prev[j+1],row[j+1],row[j],k.cloth.darkened(.19*sin(i*3.)),Vector3.FORWARD)
				if i in [0,6]:line(row,.009,k.light)
				prev=row
	else:
		var p:=Vector3(0,-.341,-.191)
		star(p,.15,GOLD)
		for s in [-1.,1.]:
			line([Vector3(.122*s,-.069,-.083),Vector3(.178*s,-.395,-.192),Vector3(.0,-.582,-.226)],.009,IVORY)
	_join(f)

func wield(actor,arm,k,hand:Vector3,s:float):
	var light:=Vector3.ZERO
	match k.who:
		"Пуха":light=_beacon(k)
		"Бомба":_club()
		"Зена":light=_sceptre(k)
		"Вжик":_fang(k,s)
	settle(arm,"Relic",hand)
	if light!=Vector3.ZERO:
		var r:=.077 if k.who=="Пуха" else .059
		profile([Vector3.DOWN*r*1.41,Vector3.DOWN*r*.18,Vector3.UP*r*.36,Vector3.UP*r*1.4],[.001,r,.94*r,.001],[.001,r,.94*r,.001],k.light,7)
		for i in 3:
			var v:=Vector3(sin(i*TAU/3.),0,cos(i*TAU/3.))*r*.879
			point(v,v+Vector3.UP*r*.64,.014,IVORY)
		actor.gems.append(settle(arm,"Light",hand+light,true))

func _beacon(k)->Vector3:
	var d:=Vector3(.115,1.,-.019)
	rod(-d*1.037,d*.829,.029,.038,LEATHER,10)
	for t in [-1.03,-.168,.12,.617,.688,.806]:
		rod(d*t,d*(t+.037),.047,.044,GOLD,10)
	var p:=d*1.018
	_rim(p,Vector3.RIGHT*.219,Vector3.UP*.223,.095,.021,GOLD,28)
	_rim(p,Vector3.RIGHT*.166,Vector3.UP*.184,.048,.009,k.light)
	_rim(p,Vector3.RIGHT*.103+Vector3.BACK*.162,Vector3.UP*.196,.053,.012,BRASS)
	for i in 4:
		var v:=Vector3(cos(i*PI*.5),sin(i*PI*.5),0)
		var c:=p+v*.218
		rod(c-v*.057,c+v*.029,.016,.024,BRASS)
		gem(c+Vector3.BACK*.021,.023,.036,k.light)
	return p

func _sceptre(k)->Vector3:
	var d:=Vector3(.128,1.,-.009)
	var p:=d*1.038
	rod(-d*.611,p-d*.154,.033,.039,STEEL,10)
	rod(-d*.233,d*.316,.036,.038,LEATHER,9)
	for i in [-.611,-.244,.292,.715,.779,.884]:
		rod(i*d,(i+.031)*d,.053,.047,GOLD,10)
	for i in 6:
		var v:=Vector3(cos(i*TAU/6.),0,sin(i*TAU/6.))
		_sweep([p-d*.237,p+v*.122-d*.137,p+v*.156-d*.053,p+v*.153+d*.031,p+v*.225+d*.161],[.026,.039,.047,.028,.001],v,GOLD if i%3==0 else STEEL,.57)
	_rim(p,Vector3.RIGHT*.134,Vector3.UP*.179,.088,.011,GOLD,20)
	gem(p+Vector3.UP*.163,.027,.061,k.light)
	return p

func _club():
	var d:=Vector3(.23,1.,-.036)
	rod(-d*.38,d*.468,.039,.056,LEATHER,10)
	for i in [-.381,-.177,.131,.207]:
		rod(d*i,d*(i+.032),.064,.062,BRASS,10)
	var iron:=Color("39384b")
	_sweep([d*.191,d*.316,d*.451,d*.691,d*.808,d*.859],[.059,.101,.156,.198,.166,.111],Vector3.RIGHT,iron,.9,12)
	for t in [.283,.374,.761]:
		var r:=.186 if t>.7 else (.132 if t>.3 else .094)
		rod(d*t,d*(t+.031),r,r+.004,IRON if t<.7 else BRASS,12)
	for i in 8:
		var a:=i*TAU/8.
		var v:=Vector3(cos(a),0,sin(a))
		var cross:=v.cross(d).normalized()
		_sweep([d*.325+v*.104,d*.466+v*.152,d*.683+v*.183,d*.821+v*.138],[.022,.046,.065,.015],cross,IRON.darkened(.2 if i%2 else .39),.55,6)
		for j in 2:
			var t:=.46+.146*j+.044*(i%2)
			var p:=d*t+v*(.166+.039*j)
			var tip:=p+v*(.063+.012*sin(i*2.3+j))+d*(.013 if j else -.021)
			rod(p-v*.037,p,.037,.049,iron,6)
			rod(p,p.lerp(tip,.45),.039,.042,DIAMOND,6)
			rod(p.lerp(tip,.45),tip,.042,.017,IVORY if (i+j)%3==0 else DIAMOND.lightened(.49),6)
	rod(d*.837,d*.884,.113,.066,IRON)
	rod(d*.879,d*.901,.059,.047,DIAMOND)

func _fang(k,s:float):
	# The cutting edge lies on the outside of each mirrored blade.
	var d:=Vector3(.426*s,-.681,.616).normalized()
	var transverse:=Vector3(-d.y,d.x,0).normalized()*s
	var ridge:=transverse.cross(d)*-s
	rod(-d*.161,d*.145,.029,.029,LEATHER)
	rod(-d*.184,-d*.141,.034,.049,GOLD,8)
	var root:=d*.144
	for side in [-1.,1.]:
		var v:Vector3=transverse*side
		_sweep([root,root+v*.079,root+v*.124+d*.023,root+v*.143+d*.113],[.036,.029,.024,.001],d,GOLD,.76)
	gem(root+ridge*.037,.023,.042,k.light)
	var prev:=[]
	for i in 15:
		var t:=i/14.
		var p:=root+d*(.521*t)+transverse*(.122*sin(PI*t)-.064*t)
		var w:=.074*(.63+.53*sin(t*PI))*(1.-t*t)
		var row:=[p-transverse*w,p+ridge*w*.239,p+transverse*w*.66,p+transverse*w,p+transverse*w*.66,p-ridge*w*.239]
		row[2]+=ridge*w*.13
		row[4]-=ridge*w*.13
		if i>0:
			for j in 6:
				var m:=(j+1)%6
				quad(prev[j],row[j],row[m],prev[m],[IRON,STEEL,BERRY,BERRY,STEEL,IRON][j],ridge if j<3 else -ridge)
			rod(prev[3],row[3],.008*(1.-t)+.001,.008*(1.-t),k.light,4)
		prev=row
