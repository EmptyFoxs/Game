extends RefCounted
## Keep help separate from mission prompts. The two slots follow marching
## order, including when the second ally acts slightly later than the first.
const V=preload("voices.gd")
const R=preload("relief28.gd")
const HOLD:=2.65

static func slot(h,count:int,index:int)->Rect2:
	# Keep the HP/MP cluster to the left and the satchel, sound and
	# pause buttons to the right. Satchel draws after the combat overlay.
	var lane:=Rect2(374,16,h.size.x-684.,76)
	var width:=minf(324.,floorf((lane.size.x-10.)*.5))
	var x:float=lane.get_center().x+(index-.5*(count-1))*(width+10.)
	return Rect2(roundf(x-width*.5),lane.position.y,width,lane.size.y)

static func covers(h,c,p:Vector2)->bool:
	for j in c.party.size():
		var i:int=c.party[j]
		if c.march.members.has(i) and c.march.members[i].remaining>0. and slot(h,c.party.size(),j).grow(22.).has_point(p):return true
	return false

static func draw(h,c):
	for j in c.party.size():
		var i:int=c.party[j]
		if not c.march.members.has(i):continue
		var m:Dictionary=c.march.members[i]
		if m.remaining<=0.:continue
		var box:=slot(h,c.party.size(),j)
		var fade:=minf(1.,m.remaining*4.)
		var tint:=Color(V.COLORS[i],fade)
		var mid:=box.get_center()
		h.draw_colored_polygon(h.bevel(box,10),Color(h.INK,.86*fade))
		h.rim(box,10,Color(tint,.72*fade),Color(tint,.15*fade))
		h.gem(mid-Vector2(box.size.x*.5-20.,0),6.,tint)
		h.gem(mid+Vector2(box.size.x*.5-20.,0),6.,tint)
		h.words(V.NAMES[i],mid-Vector2(0,16),21,tint,h.TITLE)
		h.words(m.caption,mid+Vector2(0,13),22,Color(h.IVORY,fade))
		h.draw_rect(Rect2(box.position+Vector2(14,71),Vector2((box.size.x-28.)*m.remaining/HOLD,2)),tint)

# Draw through the existing 3D effects batch. Animation beats only affect
# the illustration, never damage, resources, displacement or cooldown.
static func paint(g,b,low:bool):
	var c=g.trail.company
	for i in c.party:
		if i<2 or not c.march.members.has(i):continue
		var m:Dictionary=c.march.members[i]
		if m.reply or m.act<=0.:continue
		var t:float=R.HELP-m.act
		var tint:Color=V.COLORS[i]
		var target:Vector3=g.floor_pos(m.action_at)
		if i==2:
			var hit:=t-R.STRIKE
			if hit<0. or hit>.38:continue
			var centre:=target+Vector3.UP*(1.+.25*hit-1.7*hit*hit)
			for j in (5 if low else 9):
				var dir:Vector3=b.up.rotated(b.view,j*2.4)
				var p:=centre+dir*(.085+hit*(1.25+.44*(j%3)))
				b._shard(p,dir,.17,.044,tint,.94*(1.-hit/.38))
		elif i==3:
			var phase:float=clampf((t-R.HEAL+.38)/.91,0.,1.)
			if phase<=0. or phase>=1.:continue
			# Two blue strips wrap the moving patient at chest height.
			var step:=7 if low else 14
			for sign_x in [-1.,1.]:
				var prev:Vector3
				for k in step+1:
					var u:=float(k)/step
					var turn:=phase*TAU+u*3.65
					var r:float=sign_x*(.62-.18*phase)
					var p:Vector3=g.hero.position+Vector3(r*cos(turn),.3+.93*phase+.34*u,r*sin(turn))
					if k:b._ray(prev,p,.064,.064,tint,sin(u*PI)*sin(phase*PI)*.82)
					prev=p
		else:
			for beat in [R.BEATS[0],R.BEATS[3],R.BEATS[5]]:
				var age:float=(t-beat)/.34
				if age<0. or age>=1.:continue
				for j in (4 if low else 8):
					var angle:=j*TAU/(4. if low else 8.)
					var dir:=Vector3.FORWARD.rotated(Vector3.UP,angle)
					var p:=target+Vector3.UP*.19+dir*(.63+age*3.86)
					for side in [-1.,1.]:
						b._ray(p,p-dir*.24+dir.cross(Vector3.UP)*side*.19,.065,.018,tint,.86*(1.-age))
