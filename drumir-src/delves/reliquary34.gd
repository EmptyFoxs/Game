extends "res://craft24/geometry.gd"

# The stair and the real lever share a single set of inlaid seals. Each
# seal answers to an existing objective receipt, never to the camera or
# current proximity. No quest flags, hit zones, save keys or inventory.
const Vault=preload("res://delves/vaults.gd")
const Heirloom=preload("res://delves/heirloom34.gd")
const JADE=Color("66ddbb")
const ASH=Color("63524d")
const LACQUER=Color("8a3f37")
var id:int
var rule:int
var marks:=[]
var record:MeshInstance3D
var trophy:MeshInstance3D
var relic:MeshInstance3D
var retro:ArrayMesh
var stand_at:Vector2
var switch_at:Vector2
var taken:=false
var tier:=-1
var observed:=-1
var time:=0.
var angle:=.56
var reading:=false

static func display_point(nav,data:Dictionary)->Vector2:
	# Entry props are at (±2,-2). Never put the cabinet over a
	# decorated tile or the actual stair at (0,+3).
	for delta in [Vector2(-2.5,.5),Vector2(2.5,.5),Vector2(-2.,.5),Vector2(2.,.5)]:
		var p:Vector2=data.start+delta
		if nav.clear(data.start,p,.51):return p
	return Vector2.INF

func place(l):
	id=l.region
	rule=Vault.rule(id)
	angle=l.g.YAW
	var h=l.hollows
	relic=h._relic
	retro=relic.mesh
	switch_at=l.sites.secret.pos
	stand_at=display_point(l.nav,l.data)
	_read(l)
	record=h._mesh(l.root,_carve(),"Печати зала")
	trophy=h._mesh(l.root,retro,"Экспонат")
	if stand_at.is_finite():
		trophy.position=l.g.floor_pos(stand_at,1.22)
		trophy.rotation=Vector3(-.36,angle,.0)
		trophy.scale=Vector3.ONE*.92
	detail(l.g.detail_quality())

func _read(l):
	taken=l.done("relic")
	observed=l.marks.size()
	marks=[]
	match rule:
		Vault.KEY:marks=[l.done("chest")]
		Vault.PAIR,Vault.ORDER:marks=[l.done("chest"),l.done("chest2")]
		Vault.DUEL:marks=[l.done("boss")]
		Vault.WARDEN:marks=[l.done("secret"),l.done("boss")]
		Vault.RAID:
			var n:=0
			for i in l.data.enemies.size():
				if l.done("mob"+str(i)):n+=1
			for i in 5:marks.append(i<n)

func detail(q:int):
	if tier==q:return
	tier=q
	record.visible=tier>0
	trophy.visible=tier>0 and taken and stand_at.is_finite()
	relic.mesh=retro if tier==0 else Heirloom.new().build(id,tier)
	trophy.mesh=relic.mesh
	relic.rotation=Vector3.ZERO if tier==0 else Vector3(-.42,angle,0.)

func tick(l,dt:float):
	time+=dt
	if observed!=l.marks.size() or taken!=l.done("relic"):
		var prior:=marks
		_read(l)
		if prior!=marks:record.mesh=_carve()
		trophy.visible=tier>0 and taken and stand_at.is_finite()
	if tier==0:return
	if relic.visible:relic.rotation=Vector3(-.43+.044*sin(time*1.7),angle+.35*sin(time*.87),.06*sin(time*.67))
	if not trophy.visible:return
	var distance:float=l._pos().distance_squared_to(stand_at)
	if distance>5.29:
		reading=false
	elif not reading and distance<3.24 and l.trail.is_empty() and not l.danger() and (l.g.notice_time<=0. or l.g.notice==l.data.title):
		reading=true
		l.g.note(Heirloom.INSCRIPTION[id],4.)

func _socket(i:int):
	var c:Color=JADE if marks[i] else ASH
	var slot:int=LIGHT if marks[i] else STONE
	band(0,0,.0,.147,.035,IRON,METAL,10)
	band(0,0,.032,.134,.018,BRASS,METAL,10)
	band(0,0,.047,.117,.019,c,slot,10)
	match rule:
		Vault.KEY:
			jewel(0,.071,.032,.046,SOOT)
			box(0,.076,-.041,.051,.019,.082,SOOT,METAL)
		Vault.ORDER:
			for j in i+1:box((j-i*.5)*.079,.075,0,.032,.023,.143,SOOT,METAL)
		Vault.PAIR:
			band(.029 if i==0 else 0.,0,.063,.078 if i==0 else .049,.012,SOOT,METAL,10)
		Vault.WARDEN:
			if i==0:
				for j in 3:box((j-1)*.051,.074,0,.023,.017,.129,SOOT,METAL)
			else:box(0,.074,0,.134,.019,.054,SOOT,METAL)
		Vault.DUEL:
			for s in S:rod(Vector3(-.059,.075,.064*s),Vector3(.059,.075,-.064*s),.018,SOOT,METAL,4)
		Vault.RAID:box(0,.073,0,.064,.016,.112,SOOT,METAL)

func _carve()->ArrayMesh:
	# Build only on changes of the objective mask. Batch the pedestal and
	# both sets of sockets into one static surface under the existing cut.
	var art=get_script().new()
	art.rule=rule
	art.marks=marks
	return art.inlays(stand_at,switch_at,angle)

func inlays(stair:Vector2,lever:Vector2,yaw:float)->ArrayMesh:
	if stair.is_finite():
		frame=Transform3D(Basis(U,yaw),Vector3(stair.x,0,stair.y))
		band(0,0,.024,.648,.128,IRON,METAL,12)
		band(0,0,.145,.558,.052,BRASS,METAL,12)
		ashlar(U*.392,Vector3(.421,.228,.331),.044,BEAM,WOOD)
		ashlar(U*.61,Vector3(.52,.058,.392),.046,LACQUER,CLOTH)
		for s in S:
			box(.354*s,.37,.332,.066,.366,.042,BRONZE,METAL)
			jewel(.354*s,.39,.368,.043,BRASS)
			rod(Vector3(.4*s,.646,-.311),Vector3(.425*s,1.45,-.32),.039,BRASS,METAL,6)
			jewel(.425*s,1.47,-.32,.069,IVORY,GLASS)
		box(0,1.002,-.345,.806,.726,.048,DARK,CLOTH)
		box(0,1.386,-.345,.85,.049,.067,BRONZE,METAL)
		for i in marks.size():
			var old:=frame
			var a:float=(i-.5*(marks.size()-1))*.531
			frame=frame.translated_local(Vector3(.719*sin(a),.069,.719*cos(a)))
			_socket(i)
			frame=old
	frame=Transform3D(Basis(U,yaw),Vector3(lever.x,0,lever.y))
	for i in marks.size():
		var old:=frame
		var a:float=(i-.5*(marks.size()-1))*.57
		frame=frame.translated_local(Vector3(.689*sin(a),.035,.689*cos(a)))
		_socket(i)
		frame=old
	return finish()
