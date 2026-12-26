extends "res://craft24/geometry.gd"
const ACTIVE=["Birch","Gnarled","Spruce","Ridge","Rubble","Field_saguaro","Field_hoodoo","Field_ochre","Field_shale","Field_willow","Field_witch","Field_fir","Bridge","Sandstone0","Sandstone1","Sandstone2"]
const WOODLAND=Color("594236")
const MARSH=Color("3c2e41")
const JADE=Color("498d51")
const LAVA=Color("d4632e")

func make(key:String,old:Mesh,quality:int)->ArrayMesh:
	rich=quality>2
	rng.seed=47+key.hash()
	match key:
		"Ridge","Rubble":rockpile(key=="Ridge")
		"Field_saguaro":saguaro()
		"Field_hoodoo","Field_ochre","Field_shale":pillars(key)
		"Sandstone0","Sandstone1","Sandstone2":strata(Vector3.ZERO,true,true,1.)
		"Bridge":bridge()
		_:canopy(key)
	return with_lod(old,.042 if rich else .029)

func rockpile(high:bool):
	var size:=1. if high else .32
	for i in (13 if rich else 8):
		var a:=i*2.39
		var d:=sqrt(i/13.)
		var h:=(1.52 if high else .27)*(.94-.72*d)
		var at:=Vector3(2.15*d*cos(a),h*.58,.67*d*sin(a))*size
		var radius:=.42+.74*(1.-d)
		stone(at,Vector3(1.31*radius,h*1.11,.91*radius)*size,vary(Color("8b827a"),.75,1.09),1,12 if rich else 8,.16)

func saguaro():
	var sides:=24 if rich else 12
	for i in [0,-1,1]:
		var y:float=1.18+i*.36
		var x:float=i*.72
		var h:float=3.34 if i==0 else 2.72+.32*i
		if i==0:
			stem([-U*.36,U*.68,U*2.37,U*3.17,U*3.29,U*h],[.21,.254,.28,.26,.163,.02],JADE,7,sides,.134)
		else:
			var bend:=Vector3(x,0,.15*i)
			stem([U*y,bend*.49+U*y,bend*.79+U*(y+.09),bend*.97+U*(y+.24),bend+U*(y+.47),bend+U*(h-.21),bend+U*(h-.07),bend+U*h],[.198,.198,.212,.203,.19,.19,.129,.012],JADE,7,sides,.155)
		var radius:=.23 if i==0 else .16
		for j in (6 if rich else 3):
			var pos:=polar(x,h-.08,.15*i,radius*.76,j*2.4)
			stone(pos,Vector3(.073,.093,.073),Color("e04445") if j%2 else Color("fd9c36"),7,6)
	for j in (72 if rich else 21):
		var a:=TAU*(j%8)/8.
		var h:=.11+.34*floorf(j/8.)+.11*sin(j)
		rod(polar(0,h,0,.243,a),polar(0,h+.13,0,.334,a),.019,IVORY,7,3,.002)
	for j in (7 if rich else 4):stone(polar(0,.011,0,.44,j*.891),Vector3(.19,.08,.16),vary(LAVA),13,6)

func pillars(key:String):
	if key=="Field_shale":
		for k in 4:
			var z:=polar(0,.065*k,0,.42,k*2.37)
			stone(z,Vector3(.44,.39+.24*k,.51),vary(LAVA),13,10)
	else:
		var red:=key=="Field_hoodoo"
		strata(Vector3.ZERO,red,false,1.)
		strata(Vector3(-.59,0,.47),red,false,.52)

func strata(p:Vector3,red:bool,scarp:bool,scale_v:float):
	var widths:=[1.,.91,.8,.773,.624,.556,.487,.434,.411,.585,.656,.61,.51,.41,.07]
	var levels:=[-.49,.05,.16,.185,.288,.32,.47,.58,.632,.699,.759,.88,.931,.969,.995]
	var tint:=["81372b","a6432e","cc623e","e49354","a33d29","df7537","ca6026","95412f","eb9551","b44b2f","eb9049","cd5225","dc7742","edb462","d89152"]
	var n:=22 if rich and scarp else (14 if rich else 10)
	var phase:=rng.randf_range(-.32,.32)
	for j in levels.size():
		var t:float=levels[j]
		var prev:=maxi(0,j-1)
		var next:=mini(j+1,levels.size()-1)
		var slope:float=(widths[prev]-widths[next])/((levels[next]-levels[prev])*3.46)
		var c:=Color(tint[j]) if red else Color(tint[j]).lerp(Color("f5c485"),.52)
		var row:=_vert.size()
		for i in n:
			var a:=TAU*i/n
			var r:float=widths[j]*(.9+.084*sin(4.*a+phase)+.04*sin(7.*a-t))+.037*cos(5.*a)
			if scarp:r=.29+.7*r
			var pos:=Vector3(sin(a)*r+t*.189,3.46*t+.133*cos(a+.71)+.064*cos(a*3.+t*3.),r*cos(a))
			if scarp:pos=Vector3(pos.x*2.24,4.731*t-2.95+pos.x*.18+phase,pos.z*1.368)
			var normal:=Vector3(sin(a)*.81,slope,cos(a)).normalized()
			vertex(p+pos*scale_v,normal,vary(c,.92,1.031),Vector2(13,0))
		if j:join_row(row-n,n)
	var k:=_vert.size()-n
	for i in range(1,n-1):_idx.append_array(PackedInt32Array([k,k+i+1,k+i]))

func spray(at:Vector3,tip:Vector3,spread:Vector3,col:Color):
	var axis:=at.direction_to(tip)
	var norm:=spread.cross(axis).normalized()
	if norm.y<0.:norm=-norm
	var k:=_vert.size()
	vertex(at,norm,col.darkened(.34),Vector2(3.,0))
	vertex(tip,norm,col.lightened(.076),Vector2(3.,1.))
	for side:float in S:
		vertex(at.lerp(tip,.62)+spread*side,norm,col,Vector2(3.34,.62))
	_idx.append_array(PackedInt32Array([k,k+2,k+1,k,k+1,k+3]))

func canopy(key:String):
	var fir:=key in ["Spruce","Field_fir"]
	var black:=key.begins_with("Field_")
	var weep:=key=="Field_willow"
	var bare:=key in ["Gnarled","Field_witch"]
	var tone:=MARSH if black else (Color("a19075") if key=="Birch" else WOODLAND)
	var height:=(7.9 if fir else 5.97)
	var bent:=.071 if fir else .23
	var slot:=7 if black else 2
	var leaf:=Color("4d5971") if black else (Color("52784e") if fir else Color("adbb58"))
	var spine:=PackedVector3Array()
	for j in 8:spine.append(Vector3(sin(j*1.708)*bent,(j-1)*height/6.,sin(j*1.134)*bent))
	stem(spine,[.51,.42,.37,.308,.21,.162,.088,.025],tone,slot,14 if rich else 10,.073)
	for i in (7 if rich else 5):
		var a:=TAU*i/(7. if rich else 5.)
		var p:=polar(0,.27,0,.54,a)
		var tip:=polar(0,-.25,0,1.19,a+.28)
		stem([spine[1]+U*.93,p,p.lerp(tip,.52)+U*.06,tip],[.178,.212,.13,.047],tone,slot,7)
	var rows:=8 if fir else 4
	var branches:=(7 if rich else 4) if fir else (4 if rich else 3)
	for j in rows:
		for i in branches:
			var a:=TAU*i/branches+j*2.41
			var d:=Vector3(cos(a),0,sin(a))
			var side:=d.cross(U)
			var level:=1.7+j*.83 if fir else 1.65+j*.88
			var root:=spine[1+floori(level/(height/6.))].lerp(spine[2+floori(level/(height/6.))],fposmod(level/(height/6.),1.))
			var span:=(2.45-j*.287 if fir else 1.82-j*.214)*rng.randf_range(.76,1.16)
			var rise:=rng.randf_range(-.56,.06) if fir else rng.randf_range(1.42,2.12)
			var tip:=root+d*span+U*rise
			var mid:=root.lerp(tip,.49)+side*.21-U*.13
			var dark:=vary(tone)
			var width:=.073 if fir else .181-j*.022
			stem([root,mid,tip],[width,width*.68,.011],dark,slot,5 if fir else 7)
			var shoots:=4 if rich else (3 if fir else 2)
			for s in shoots:
				var sign_s:=1. if s%2 else -1.
				var base:=mid.lerp(tip,s/float(shoots))
				var shoot:=base+side*sign_s*(.51-.18*s/shoots)+d*.45+U*(.35 if not fir else -.16)
				if not fir:stem([base,shoot,shoot+U*.34+d*.19],[.046,.027,.005],dark,slot,5)
				if bare:continue
				for t in (4 if fir or not rich else 8):
					var f:=t/4.
					var limb:=base.lerp(shoot,fmod(f,.91))
					var direction:=(d+side*sign_s*(.4+.51*sin(t*2.31))+U*(.52*cos(t*1.2)-.17)).normalized()
					if weep:direction=(direction*.45-U*1.31).normalized()
					var scale_v:=rng.randf_range(.64,1.16)
					var spread:=direction.cross(U+side*.27).normalized()*.392*scale_v
					spray(limb,limb+direction*scale_v*(1.57 if weep else 1.),spread,vary(leaf))
	if black:
		for j in (4 if rich else 2):
			var p:=spine[2]+polar(0,j*.174,0,.37,j*2.4)
			stone(p,Vector3(.21,.044,.21),Color("6b9dad"),5,7)
		if bare:
			for side:float in S:
				var p:=spine[2].lerp(spine[3],.22)+Vector3(side*.123,0,.322)
				stone(p,Vector3(.085,.04,.081),Color("de822a"),5,7)
				rod(p+U*.053,p+U*.164+X*side*.18,.046,MARSH,7,5)

func bridge():
	for i in 23:
		var z:=(i-11)*.302
		ashlar(Vector3(0,-.064,z),Vector3(rng.randf_range(1.10,1.15),.113,.145),.019,vary(Color("aa7551")),2)
		if i%2==0:
			for side:float in S:band(.86*side,z,.049,.039,.023,IRON,6,6)
	for side:float in S:
		var base:=X*1.015*side
		rod(base-Z*3.48,base+Z*3.48,.121,BEAM,2,8)
		var last:=Vector3.ZERO
		for i in 5:
			var p:=base+Z*(i-2)*1.655
			stem([p-U*.43,p+U*.74,p+U*.85],[.096,.094,.06],OAK,2,9)
			band(p.x,p.z,.64,.104,.088,BRONZE,6,9)
			if i:
				var mid:=last.lerp(p,.5)+U*.55
				stem([last+U*.67,mid,p+U*.67],[.033,.04,.033],BRASS,2,6)
			last=p
