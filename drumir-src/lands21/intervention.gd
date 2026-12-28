extends RefCounted

# A paid order travels with the active clan. The order is committed when
# the battlefield is created, including when a player later retreats.
static func use(s):
	if s.reserve21<0 or s._ended or s.g.hp<=0.:return
	var g=s.g
	var origin:Vector2=s.hero_pos()
	var title:String=g.lands21.ORDERS[s.reserve21]
	match s.reserve21:
		0:
			if s.gate_hp<=0 or s.phase!=0:
				g.note("Инженерам нужны целые ворота.")
				return
			if s.defending:
				if s.gate_max<=s.gate_hp:
					g.note("Ворота пока целы. Вызови инженеров после удара.")
					return
				s.gate_hp=minf(s.gate_max,s.gate_hp+65.)
				s.fort.hit(s.gate_hp/s.gate_max)
				g.ring(s.fort.control,2.1,s.GREEN,.65)
			else:s._gate_hit(65.)
		1:
			var wounded:bool=g.hp<g.max_hp
			for ally in s.squad:
				if not ally.dead and ally.hp<ally.maximum:wounded=true
			if not wounded:
				g.note("В отряде пока нет раненых.")
				return
			g.hp=minf(g.max_hp,g.hp+g.max_hp*.32)
			for ally in s.squad:
				if not ally.dead:
					ally.hp=minf(ally.maximum,ally.hp+ally.maximum*.5)
					g.ring(s._pos(ally),1.2,s.GREEN,.5)
		2:
			var target:Dictionary={}
			var nearest:=INF
			for f in g.foes:
				if f.dead:continue
				var distance:float=origin.distance_squared_to(s._pos(f))
				if distance<nearest:
					target=f
					nearest=distance
			if target.is_empty():
				g.note("Пока нет цели для обстрела.")
				return
			var aim:Vector2=s._pos(target)
			# Lead two ordinary catapult shells from independent flanks.
			# They land after 0.91 s and can miss moving enemies.
			for side in [-1,1]:
				s._shot(g.floor_pos(Vector2(9.4*side,10.),5.42),aim+Vector2(1.7*side,0),false)
				s.shots.back().watchtower=51.*s._scale
				g.ring(aim+Vector2(1.7*side,0),3.14,s.AMBER,.91)
		4:
			if not s.launch_tower():return
	s.reserve21=-1
	g.sound.play("rune")
	g.ring(origin,1.9,s.GREEN,.59)
	g.note("Приказ исполнен · "+title,2.1)
