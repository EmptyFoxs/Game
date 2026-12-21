extends RefCounted

# One pointer owns the reticle. Moving and holding the regular attack use
# separate pointers. A short tap never needs a target under the finger.
const NONE:=-20
const START:=30.
const CANCEL:=24.
var pointer:=NONE
var origin:=Vector2.ZERO
var axis:=Vector2.ZERO
var slot:=-1
var skill:=-1
var moved:=false

func reset():
	pointer=NONE
	axis=Vector2.ZERO
	slot=-1
	skill=-1
	moved=false

func begin(g,id:int,pos:Vector2,index:int)->bool:
	var p=g.paths
	if not p.can_fight() or not p.equipped(index):return false
	var move:int=p.skill_id(index)
	if move not in p.Arts.AIMED:return false
	if pointer!=NONE:return true
	if p.cd[index]>0. or g.mana<p.cost(index):return false
	pointer=id
	origin=pos
	slot=index
	skill=move
	return true

func drag(g,pos:Vector2):
	var offset:=pos-origin
	if offset.length_squared()>=START*START:moved=true
	if moved:
		axis=Vector2.ZERO if offset.length_squared()<=CANCEL*CANCEL else g.screen_dir(offset.normalized())

func finish(g,cancel:bool):
	var send:bool=not cancel and (not moved or axis!=Vector2.ZERO) and g.paths.can_fight() and g.paths.equipped(slot) and g.paths.skill_id(slot)==skill
	var cmd:="mastery"+str(slot)
	var direction:=axis
	reset()
	# Let the normal command path enforce arena accounting and resource checks.
	if send:g.command(cmd,direction)

func _loop(h,center:Vector2,radius:float,color:Color,width:float):
	var points:=PackedVector2Array()
	var g=h.game
	for i in 41:
		var p:Vector2=center+Vector2.from_angle(TAU*i/40.)*radius
		points.append(g.camera.unproject_position(g.floor_pos(p,.09)))
	h.draw_polyline(points,color,width,true)

func paint(h):
	if pointer==NONE or not moved:return
	var g=h.game
	var p=g.paths
	if not p.can_fight() or not p.equipped(slot) or p.skill_id(slot)!=skill:return
	var button:Vector2=h.size-Vector2(82+124*slot,374) if h.touch else Vector2(h.size.x*.5+280+slot*126,h.size.y-86)
	var hero:Vector2=g.xz(g.hero.position)
	var red:=Color("ff997b")
	var tint:Color=p.skill_tint(slot).lightened(.25)
	if axis==Vector2.ZERO:
		h.draw_circle(button,46.,red,false,3.,true)
		var tag:=button+Vector2.UP*67.
		h.draw_colored_polygon(h.bevel(Rect2(tag-Vector2(48,15),Vector2(96,30)),6),Color(h.INK,.91))
		h.words("Отмена",tag,17,red)
		return
	var radius:float=p.Arts.MOVES[skill][4]
	var targets:Array=p.arts.aim_targets(g,skill,axis)
	var valid:=not targets.is_empty()
	var to:Vector2=hero+axis*radius
	if valid:to=g.xz(targets[0].node.position)
	else:tint=red
	var start:Vector2=g.camera.unproject_position(g.hero.position+Vector3.UP*.16)
	var end:Vector2=g.camera.unproject_position(g.floor_pos(to,.16))
	h.draw_circle(button,46.,tint,false,2.5,true)
	_loop(h,hero,radius,Color(tint,.38),1.6)
	h.draw_line(start,end,Color(h.INK,.58),4.,true)
	h.draw_dashed_line(start,end,tint,2.,10.,true,true)
	if not valid:
		for v in [Vector2(7,7),Vector2(7,-7)]:h.draw_line(end-v,end+v,red,3.,true)
		return
	var foe=targets[0]
	if skill==26:_loop(h,to,2.6,Color(tint,.92),2.6)
	_loop(h,to,g.body_radius(foe.node)+.19,tint,2.8)
	var focus:Vector2=g.camera.unproject_position(foe.node.position+Vector3.UP*(1.38 if foe.kind=="boss" else 1.))
	var boost:bool=(skill in [15,26] and p.arts.charged(foe)) or (skill==7 and foe.hp<foe.maximum*.4) or (skill in [18,22,24] and foe.stun>0. and (skill!=24 or foe.kind!="boss"))
	var color:Color=h.HIGHLIGHT if boost else tint
	for i in 4:
		var a:=i*PI*.5
		h.draw_arc(focus,25.,a-.44,a+.44,10,Color(h.INK,.86),5.,true)
		h.draw_arc(focus,25.,a-.44,a+.44,10,color,2.6,true)
		h.gem(focus+Vector2.from_angle(a)*25.,4.,color)
	if boost:h.draw_arc(focus,31.,0.,TAU,40,color,1.6,true)
