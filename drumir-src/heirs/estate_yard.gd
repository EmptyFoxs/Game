extends RefCounted

# Side yards have fixed footprints so upgrades never trap a saved hero.
# Doors face the middle lane and are clear of both variants of the ballista.
const SITES:=[Vector2(-13.,-11.65),Vector2(-12.,-3.68),Vector2(12.,-3.68),Vector2(13.,-11.65)]

static func plots(info:Dictionary,e):
	for i in 4:
		var p:Vector2=SITES[i]
		info.walls.append(Rect2(p-Vector2(1.13,1.65),Vector2(2.26,3.3)))
		info.sites.append({"key":"house17_%d"%i,"title":e.TITLES[i],"pos":p-Vector2(2.33*signf(p.x),0.)})

static func build(a,e,root):
	for i in 4:
		var p:Vector2=SITES[i]
		var old:Transform3D=a.start(Vector3(p.x,0.,p.y),-signf(p.x)*PI*.5)
		var rank:int=e.rank(i)
		var tint:Color=e.TINT[i]
		a.box(0,.14,0,3.24,.28,2.21,a.STONE_GREY)
		for j in 11:a.box(-1.46+.292*j,.302,0,.278,.064,2.08,a.vary(a.OAK),a.WOOD)
		if rank==0 and i>0:
			for s in a.S:
				a.box(s*1.43,.61,.96,.14,.79,.14,a.BEAM,a.WOOD)
				a.rod(Vector3(s*1.43,1.06,.96),Vector3(s*1.43,1.09,-.89),.05,a.BEAM)
			a.box(0,.76,.96,2.87,.16,.11,a.BEAM,a.WOOD)
			a.barrel(.88,-.5,.33,.96)
			a.flag(-1.43,1.55,.96,.59,.71,tint)
			a.frame=old
			continue
		if i>=2:
			# The eastern wall is between the player and the camera. Use an
			# open paddock and an outdoor forge so no roof hides the horse.
			for s in a.S:
				for t in a.S:
					a.box(s*1.46,.86,t*.97,.17,1.19,.17,a.BEAM,a.WOOD)
					a.box(s*1.46,1.46,t*.97,.21,.09,.21,a.BRASS,a.METAL)
				a.box(s*1.46,.83,0,.12,.18,1.94,a.OAK,a.WOOD)
			a.box(0,.78,-.96,2.86,.68,.14,a.BEAM,a.WOOD)
			a.box(0,.33,.95,2.91,.34,.2,a.BEAM,a.WOOD)
			for d in rank:a.jewel((d-(rank-1)*.5)*.32,.49,1.,.103,tint,a.LIGHT)
		else:
			for s in a.S:
				for t in a.S:a.box(s*1.47,1.49,t*.93,.16,2.38,.16,a.BEAM,a.WOOD)
				var start:=Vector3(1.75*s,2.74,-1.21)
				var end:=Vector3(1.75*s,2.74,1.29)
				for j in 4:
					var lo:=float(j)/4.
					var hi:=float(j+1)/4.
					var near:=Vector3(0.,3.38,-1.21)
					var far:=Vector3(0.,3.38,1.29)
					var corners:=[start.lerp(near,lo),end.lerp(far,lo),end.lerp(far,hi),start.lerp(near,hi)]
					if s>0:corners.reverse()
					a.face(corners,a.vary(tint.darkened(.43)),a.TILE)
				a.rod(Vector3(0,3.38,1.29),end,.092,a.BEAM)
				a.rod(end,start,.092,a.BEAM)
			a.box(0,2.65,.99,3.12,.25,.19,a.BEAM,a.WOOD)
			a.box(0,1.45,-.98,2.96,2.33,.14,a.STONE_GREY)
			for d in rank:a.jewel((d-(rank-1)*.5)*.32,2.66,1.11,.104,tint,a.LIGHT)
		match i:
			0:
				for side in a.S:
					a.box(side*1.44,1.48,0,.13,2.38,1.79,a.IVORY)
					for y in [.44,1.29,2.55]:
						a.box(side*1.5,y,0,.13,.13,1.92,a.BEAM,a.WOOD)
					a.rod(Vector3(side*1.53,1.29,-.86),Vector3(side*1.53,2.55,.86),.095,a.BEAM)
					a.rod(Vector3(side*1.53,1.29,.86),Vector3(side*1.53,2.55,-.86),.095,a.BEAM)
				a.box(0,1.4,.71,2.96,2.18,.27,a.IVORY)
				a.face([Vector3(-1.5,2.66,.75),Vector3(1.5,2.66,.75),Vector3(0.,3.38,.75)],a.OAK,a.WOOD)
				for d in 6:a.box(d*.152-.38,1.17,.87,.143,1.79,.13,a.vary(a.BEAM),a.WOOD)
				a.jewel(.31,1.11,.98,.059,a.BRASS)
				for s in a.S:
					a.box(s,1.54,.89,.57,.8,.16,a.FIRE if e.g.life.built[0] else a.IRON,a.LIGHT)
					a.box(s,1.54,.997,.065,.81,.06,a.BEAM,a.WOOD)
					a.box(s,1.54,.997,.59,.06,.06,a.BEAM,a.WOOD)
				if e.g.life.built[0]:a.box(.78,3.23,-.56,.46,1.36,.42,a.STONE_GREY)
				if e.g.life.built[1]:a.barrel(.95,.95,.27,.84)
				if e.g.life.built[2]:
					for j in 5:a.jewel(-1.3+j*.13,.88,1.,.167,a.PINE)
			1:
				for j in rank:
					a.box(0,.38+j*.67,.0,2.92,.14,1.2,a.BEAM,a.WOOD)
					for k in 3:
						var x:float=k*.89-.89
						a.box(x,.7+j*.67,0,.8,.49,.95,a.vary(a.OAK),a.WOOD)
						for s in a.S:a.box(x+s*.26,.7+j*.67,0,.059,.52,.98,a.BRONZE,a.METAL)
				a.barrel(.81,.72,.34,.85)
			2:
				a.box(-.32,.64,.0,1.76,.61,1.18,a.BEAM,a.WOOD)
				a.box(-.32,1.02,.0,2.06,.16,1.25,a.IRON,a.METAL)
				for n in rank:a.box(-.79+n*.38,1.18,0,.29,.18,.67,a.BRASS,a.METAL)
				a.band(.91,0,.34,.45,.83,a.STONE_GREY)
				a.band(.91,0,1.14,.47,.09,a.BRONZE,a.METAL)
				for ii in 6:
					var end:Vector3=a.polar(.91,1.21,.0,.36,TAU*ii/6.)
					a.jewel(end.x,end.y,end.z,.104,a.BRASS,a.LIGHT)
				a.rod(Vector3(-1.14,1.13,.39),Vector3(-.29,1.16,.2),.047,a.BEAM)
				a.box(-1.13,1.19,.34,.21,.19,.48,a.IRON,a.METAL)
				a.jewel(.91,1.17,0,.34,a.FIRE,a.LIGHT)
			3:
				for y in [.64,.99]:a.box(0,y,.92,2.95,.12,.11,a.OAK,a.WOOD)
				for s in a.S:a.box(s*1.36,.68,0,.14,.71,1.9,a.OAK,a.WOOD)
				for j in rank:
					a.box(-1.24,.48+j*.27,.41,.42,.245,.69,a.BRASS,a.CLOTH)
					for z in [.21,.61]:a.box(-1.24,.48+j*.27,z,.43,.25,.045,a.BEAM,a.WOOD)
		a.frame=old
	var id:int=e.g.stable.favorite()
	if e.rank(3)>0 and id>0:
		var mount=preload("res://mounts/beast.gd").new()
		mount.build(root,id,e.g.stable.levels[id])
		mount.mount.position=Vector3(SITES[3].x-.3,.335,SITES[3].y-.16)
		mount.mount.rotation.y=PI-.37
		mount.mount.scale=Vector3.ONE*.86
		return mount
	return null
