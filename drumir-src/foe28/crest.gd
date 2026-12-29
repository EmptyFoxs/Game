extends RefCounted
# One pair of contour landmarks per species, in trunk space. The profiles
# grow out of the existing shell / mane. UV stores the signed opening
# vector for each vertex, including a stationary root at the attachment.
const PAIR:=[-1.,1.]
const ICE:=Color("9fe6ef")
const FROTH:=Color("dbe4be")
const MOSS:=Color("3b885a")
const JADE:=Color("bce36b")
const TIDE:=Color("318ca0")
const IVORY:=Color("fff0ce")
const BRASS:=Color("df9e43")
const FIRE:=Color("e66b39")
const WINE:=Color("9c3855")
const INK:=Color("313351")
const LILAC:=Color("ac80d9")
const UMBER:=Color("79402b")

# Painted cross sections at the root, throat, shoulder, waist, lip and tip.
# Breadth and keel depth are independent. A crab plate, a feather and a lock
# of fur can now move on the same attack clock without sharing a silhouette.
enum Form { ARMOUR, FUR, FEATHER, LEAF, PETAL, CRYSTAL, FIN, VEIL }
const SECTION:=[
	[.63,1.11,1.31,1.22,.82,.24],
	[.91,1.32,1.12,.71,.49,.06],
	[.31,1.09,1.39,1.15,.71,.07],
	[.19,.83,1.41,1.23,.64,.06],
	[.23,.69,1.23,1.52,1.34,.28],
	[.72,.98,.92,.84,.79,.09],
	[.46,1.15,1.68,1.23,.69,.13],
	[.58,1.21,1.45,.82,1.04,.06]
]
const DEPTH:=[.68,.66,.22,.23,.35,.78,.27,.37]
const TWIST:=[.25,.78,.39,.63,-.47,.04,-.35,1.37]
const FORMS:={
	"frost":Form.FUR,"bison":Form.FUR,"lynx":Form.FUR,
	"owl":Form.FEATHER,"moth":Form.FEATHER,"treant":Form.LEAF,"mantis":Form.LEAF,
	"prism":Form.CRYSTAL,"ember":Form.CRYSTAL,"drummer":Form.CRYSTAL,
	"blossom":Form.PETAL,"lantern":Form.PETAL,"ray":Form.FIN,"jelly":Form.FIN,
	"cobra":Form.FIN,"drake":Form.FIN,"shade":Form.VEIL,"weaver":Form.VEIL,
	"tortoise":Form.ARMOUR,"marsh":Form.ARMOUR,"toad":Form.ARMOUR
}

static func frond(m,s:float,p:Vector3,q:Vector3,r:Vector3,width:float,base:Color,edge:Color,spread:Vector2):
	var kind:String=m.species24
	var form:int=FORMS[kind]
	var fine:bool=m._tier24==3
	var n:=12 if fine else 8
	var rows:=8 if fine else 5
	var axis:=p.direction_to(q)
	var broad:=Vector3.UP if form in [Form.FIN,Form.VEIL] else Vector3.RIGHT
	if absf(axis.dot(broad))>.91:broad=Vector3.FORWARD
	broad=broad.slide(axis).normalized()
	var mirror:=Vector3(s,1,1)
	var start:=base.srgb_to_linear()
	var trim:=edge.srgb_to_linear()
	var offset:=Vector2(s*spread.x,spread.y)
	var seed:=r.dot(Vector3(31.,7.,15.))
	for i in rows+1:
		var t:=float(i)/rows
		axis=(q-p).lerp(r-q,t).normalized()
		broad=broad.slide(axis).normalized()
		var x:=broad.rotated(axis,TWIST[form]*t+.19*sin(seed))
		var z:=x.cross(axis)
		var u:=t*5.
		var idx:=mini(4,floori(u))
		var breadth:=lerpf(SECTION[form][idx],SECTION[form][idx+1],u-idx)
		var depth:=lerpf(1.,.21,t)*float(DEPTH[form])+.08
		var pos:=p.lerp(q,t).lerp(q.lerp(r,t),t)
		if form==Form.VEIL:pos+=x*width*.43*sin(TAU*t+seed)*sin(PI*t)
		if form==Form.PETAL:pos-=z*width*sin(PI*t)*.62
		if form==Form.FUR:pos+=x*width*sin(seed)*.49*t*t
		m._tool.set_uv(offset*t*t)
		for j in n:
			var angle:=TAU*j/n
			var a:=cos(angle)
			var b:=sin(angle)
			var flank:=absf(a)
			var w:=breadth*(1.+.13*a*sin(seed))
			var h:=depth
			var mark:=smoothstep(.75,1.,flank)*.31+smoothstep(.72,1.,t)*.62
			match form:
				Form.FEATHER,Form.LEAF:
					# Trailing barbs gather towards the dark central quill.
					w*=1.-.21*flank*float(i%2)*sin(PI*t)
					h+=.24*(1.-flank)
					mark+=.62*(1.-smoothstep(.04,.38,flank))
				Form.ARMOUR,Form.CRYSTAL:
					if j%2:h*=.77
					mark+=.42 if i==rows-2 else .09*float(j%2)
				Form.FUR:
					w*=1.+.19*sin(i*.72+seed+j*3.)
					mark+=.19*cos(3.*angle+seed)
				Form.PETAL,Form.FIN,Form.VEIL:
					mark+=.32*pow(1.-flank,3.)+.22*float(i==rows-1)
			var v:=pos+width*(x*a*w+z*b*h)
			var norm:Vector3=(x*a*h+z*b*w+axis*t*t*.11).normalized()
			var paint:=start.lerp(trim,clampf(mark,0.,.98)).darkened(.45*pow(1.-t,2.))
			paint.a=1.-.13*clampf(mark,0.,1.)
			m._vertex(v*mirror,norm*mirror,paint)
			if i:
				var at:int=m._count24-n
				var l:=at+j
				var k:=at+(j+1)%n
				if s<0.:
					var swap:=l
					l=k
					k=swap
				m._tool.add_index(l)
				m._tool.add_index(k+n)
				m._tool.add_index(l+n)
				m._tool.add_index(l)
				m._tool.add_index(k)
				m._tool.add_index(k+n)
		m._count24+=n

static func add(m,kind:String):
	for s:float in PAIR:
		match kind:
			"marsh":
				# Paired, hooked fans filter salt between the rear shell spines.
				for i in 3:
					frond(m,s,Vector3(.24,.22,.18),Vector3(.43,.58,.25),Vector3(.28+.15*i,.71-.12*i,.32+.09*i),.043,TIDE,FROTH,Vector2(.12,.16))
			"ember":
				for i in 3:
					frond(m,s,Vector3(.53,.56,-.09),Vector3(.81,.59-.09*i,-.17),Vector3(.78+.09*i,.92-.21*i,.02),.072,UMBER,FIRE,Vector2(.15,.13))
			"frost","lynx","bison":
				var ox:=kind=="bison"
				var wolf:=kind=="frost"
				for i in (7 if m._tier24==3 else 5):
					var u:=i/6.
					var point:=Vector3(.39 if ox else .21,(.43 if ox else .24)-u*.17,-.31+.55*u)
					frond(m,s,point,point+Vector3(.17,.17,.11),point+Vector3(.19,.22-.37*u,.36),.072,INK if wolf else UMBER,ICE if wolf or ox else IVORY,Vector2(.09,.14))
			"drake":
				for i in 4:
					frond(m,s,Vector3(.14,.15,-.22+i*.14),Vector3(.31,.45,.12*i),Vector3(.3+.07*i,.76-.13*i,.13+.16*i),.076,WINE,BRASS,Vector2(.16,.19))
			"weaver":
				for i in 3:
					frond(m,s,Vector3(.15,.43,.19+.14*i),Vector3(.47,.56,.29+.12*i),Vector3(.42+.11*i,.48-.18*i,.85+.06*i),.049,INK,LILAC,Vector2(.13,.12))
			"mantis":
				for i in 3:
					frond(m,s,Vector3(.13,.14,.18),Vector3(.54,.09+.19*i,.49),Vector3(.24,.26+.19*i,1.24),.086,MOSS,JADE,Vector2(.28,.14))
			"treant":
				for i in 4:
					frond(m,s,Vector3(.26,.49,-.18),Vector3(.45,.15,-.51),Vector3(.18+.12*i,-.33+.07*i,-.48),.048,MOSS,JADE,Vector2(.16,.13))
			"prism":
				for i in 3:
					frond(m,s,Vector3(.08,.48,.04),Vector3(.38,.48,.08),Vector3(.31+.13*i,.93-.13*i,.04),.071,FIRE,BRASS,Vector2(.18,.11))
			"shade":
				for i in 4:
					frond(m,s,Vector3(.28,.11,.08),Vector3(.42,.26,.41),Vector3(.26+.13*i,-.83+.19*i,.65),.07,INK,ICE,Vector2(.25,.26))
			"moth":
				for i in 4:
					frond(m,s,Vector3(.12,.19,-.29),Vector3(.18,.52,-.48),Vector3(.21+.11*i,.68-.051*i,-.46),.033,LILAC,IVORY,Vector2(.18,.085))
			"drummer","lantern":
				var drum:=kind=="drummer"
				var p:=Vector3(.25,.5 if drum else .31,.11)
				for i in 3:
					frond(m,s,p,p+Vector3(.21,.13,.02),p+Vector3(.12+.14*i,.62-.12*i,.18),.058,WINE if drum else INK,BRASS,Vector2(.18,.12))
			"jelly":
				for i in 4:
					frond(m,s,Vector3(.13,.48,.02),Vector3(.47,.55,.16*i),Vector3(.59,.12,.14*i),.034,TIDE,ICE,Vector2(.19,.23))
			"blossom":
				for i in 3:
					frond(m,s,Vector3(.08,.32,.04),Vector3(.19,.55,.05),Vector3(.09+.11*i,.76+.05*i,.14),.041,WINE,BRASS,Vector2(.22,.04))
			"toad":
				for i in 4:
					frond(m,s,Vector3(.32,.08,-.12+.09*i),Vector3(.57,.25,-.14+.12*i),Vector3(.59,.33-.11*i,.02+.11*i),.051,MOSS,JADE,Vector2(.15,.07))
			"cobra":
				for i in 4:
					frond(m,s,Vector3(.1,.33,.19),Vector3(.52,.41,.27),Vector3(.63+.035*i,.76-.145*i,.51),.052,MOSS,BRASS,Vector2(.12,.21))
			"tortoise":
				for i in 4:
					frond(m,s,Vector3(.37,.36,-.29+.18*i),Vector3(.54,.49,-.21+.19*i),Vector3(.72,.63-.12*i,-.07+.21*i),.069,INK,FIRE,Vector2(.14,.14))
			"owl":
				for i in 5:
					frond(m,s,Vector3(.16,.03,-.19),Vector3(.31,.04,-.32),Vector3(.23+.051*i,-.38+.07*i,-.23),.058,INK,IVORY,Vector2(.09,.07))
			"ray":
				for i in 3:
					frond(m,s,Vector3(.12,.09,-.13+.16*i),Vector3(.31,.1,.18+.16*i),Vector3(.31+.06*i,.16,.65+.16*i),.049,TIDE,ICE,Vector2(.09,.19))
	m.splay28=Vector2.ZERO
