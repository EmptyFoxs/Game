extends RefCounted
# One pair of contour landmarks per species, in trunk space. The tubes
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

# The second layer is narrower so the silhouette remains easy to read
# over snow, water and the grey walls of the mines, even without sound.
static func frond(m,s:float,p:Vector3,q:Vector3,r:Vector3,width:float,base:Color,edge:Color,spread:Vector2):
	p.x*=s
	q.x*=s
	r.x*=s
	spread.x*=s
	m.splay28=spread
	m.curl24(p,q,r,width,.003,base)
	var ridge:=Vector3(0,.49,-.64)*width
	m.curl24(p+ridge,q+ridge,r+ridge*.1,width*.39,.002,edge,.13)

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
