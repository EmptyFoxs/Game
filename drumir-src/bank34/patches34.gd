extends "res://bank34/coppice34.gd"

# Supplemental understory and exposed rock. A 1.6 m cell touching an
# existing planted root is left alone. No extra random numbers in the road
# sampler. Cover34 may replant a redundant patch on a sparse road.
const LIMIT:=178
const FIRST:=[2,3,7,10,11,13,18,23,25,30]
# Broad enough to read at the field camera in Средняя. These are
# existing roots, so the mobile buffer and its triangle budget are unchanged.
const FAR_SCALE:={2:1.32,7:1.36,10:1.31,12:1.29,13:1.27,16:1.28,20:1.32,22:1.26,23:1.28,25:1.25}
# One shared MultiMesh per affected cell. Per-model limits keep each
# cell below 7500 extra triangles even when all its instances are drawn.
const CAP:={
	0:122,1:166,4:107,5:128,6:131,8:117,9:150,12:160,14:126,15:131,16:157,17:116,
	19:166,20:166,21:147,22:157,24:119,26:172,27:157,28:154,29:128,31:121,32:113,33:114,34:135,35:156,
	2:153,3:156,7:112,10:178,11:150,13:178,18:158,23:112,25:155,30:165}
var beds:=[]
var space:=PackedByteArray()

var field:=[]
var meshes:={}

func reset():
	beds.resize(900)
	beds.fill(null)
	field.clear()
	space.resize(900)
	space.fill(0)

func consider(key:int,n:int,p:Vector2,up:Vector3,d:float,sweep:float):
	# A later root may still occupy this bed. Defer the ground sample,
	# rotation and scale until the whole cell has been seen.
	beds[key]=[n,p,up,d,sweep]
	field.append(key)

func placements(area:int,tile,origin:Vector2)->Array:
	var chosen:=[]
	# The seed sequence interleaves far and near roots. Cover34
	# promotes unique instances before the buffer is uploaded.
	for key in field:
		if space[key]!=0:continue
		var bed:Array=beds[key]
		space[key]=2
		chosen.append(plant(bed,area,tile,origin))
		if chosen.size()==CAP[area]:break
	return chosen

func plant(bed:Array,area:int,tile,origin:Vector2)->Transform3D:
	var latest:=area not in FIRST
	var n:int=bed[0]
	var p:Vector2=bed[1]
	var up:Vector3=bed[2]
	var d:float=bed[3]
	var scale:=.83+.165*sin(STEP*n+.32)
	var rot:=Basis(Quaternion(UP,up))*Basis(UP,STEP*n)
	# Follow the same broad world-space sweeps as the first layer.
	# Keep taller growth out of the sightline at the path's edge.
	if latest:scale*=lerpf(.94,1.45+.09*bed[4],smoothstep(1.9,4.7,d))
	scale*=lerpf(1.,FAR_SCALE.get(area,1.),smoothstep(8.,13.,d))
	var height:=scale*(.72 if d<3. else 1.)
	# Preserve the height, slope and position of the old leaders. Flattened
	# outer leaves meet the low sprays at the feet of nearby primaries.
	if area in [1,2,13,19,26] and up.y>.935 and d>2.55:
		var band:=smoothstep(2.55,5.65,d)*smoothstep(.935,.992,up.y)
		var gain:=1.38 if area==1 else 1.72
		var cap:=2.12
		if area in [19,26]:
			# Wider fans in gaps between primary colonies. Keep the
			# static footprint inside the 1.1 m clearance at landmarks.
			gain=1.22+.43*(1.-smoothstep(-1.7,1.3,bed[4]))
			cap=1.82
		scale=lerpf(scale,minf(cap,scale*gain),band)
	var point:=Vector3(p.x,tile.sample(origin+p),p.y)
	return Transform3D(rot.scaled_local(Vector3(scale,height,scale)),point)

func install(parent:MultiMeshInstance3D,items:Array,area:int):
	if items.is_empty():return
	var row:=MultiMeshInstance3D.new()
	row.name="Outwash34"
	row.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	row.material_override=parent.material_override
	row.extra_cull_margin=.39
	var buf:=MultiMesh.new()
	buf.transform_format=MultiMesh.TRANSFORM_3D
	buf.instance_count=items.size()
	for i in items.size():buf.set_instance_transform(i,items[i])
	row.multimesh=buf
	row.set_meta("area34",area)
	parent.add_child(row)

func refresh(parent:MultiMeshInstance3D,q:int):
	var row:=parent.get_node_or_null("Outwash34") as MultiMeshInstance3D
	if not row:return
	var id:int=row.get_meta("area34")
	var code:int=id*4+q
	if not meshes.has(code):meshes[code]=_bed(id,q)
	row.multimesh.mesh=meshes[code]
	row.multimesh.visible_instance_count=ceili(row.multimesh.instance_count*[0.,.5,.82,1.][q])
	# A whole 48 m square is culled from its centre. A nearby fringe can
	# otherwise disappear while crossing a corner at the widest phone zoom.
	# Keep the small second layer through the streamed 3x3. The frustum
	# still culls off-screen patches and Retro hides their parent.
	row.visibility_range_end=parent.visibility_range_end if id in FIRST else 0.

func _bed(id:int,q:int)->ArrayMesh:
	_s=SurfaceTool.new()
	_s.begin(Mesh.PRIMITIVE_TRIANGLES)
	match id:
		7:
			_pear(q)
			if q==3:_thorn(0)
		10:
			for i in q:_flake(i,true)
			for i in q+1:_yucca(i)
		_:
			_copse(id,q)
	_s.index()
	return _s.commit()

# Join the arms of the prickly pear at existing rim vertices, so both
# pads bend at the same point. An exposed fruit caps each upper edge.
func _pear(q:int):
	var tip:=BED+UP*.347+Vector3.RIGHT*.103
	var rim:=_pad(BED,tip,.164,Color("678752"))
	_pad(rim[5],tip-UP*.017-Vector3.RIGHT*.418+Vector3.BACK*.153,.118,Color("85a455"))
	if q>=2:_pad(rim[2],tip+UP*.036+Vector3.RIGHT*.301-Vector3.BACK*.199,.103,Color("89a960"))

func _yucca(i:int):
	var axis:=_d(STEP*i)
	var edge:=axis.cross(UP)
	var t:=.5+.5*sin(i*4.7+.91)
	var p:=BED+axis*.045
	var elbow:=p+axis*(.17+.112*t)+UP*(.337-.112*t)
	var tip:=p+axis*(.263+.193*t)+UP*(.609-.415*t)
	var hue:=Color("538461").lerp(Color("bec477"),t)
	_blade(p,elbow,tip,edge*.042,edge*.113,hue)
	if i%2==0:
		_tri(tip,tip-edge*.026+UP*.026,tip+(tip-elbow)*.27,Color("d99844"),12)

# Convex pads, shallow vertical pleats and a scarlet pear, in a single
# double-sided scatter surface. UV class 12 inherits the weather response.
func _pad(base:Vector3,tip:Vector3,r:float,tone:Color)->Array:
	var rise:=tip-base
	var wide:=rise.cross(Vector3.BACK).normalized()*r
	var face:=Vector3.BACK*r*.48
	var center:=base+rise*.57
	var rim:=[base,base+rise*.39+wide*.81,base+rise*.72+wide,tip+wide*.47,tip-wide*.47,base+rise*.72-wide,base+rise*.39-wide*.81]
	for i in rim.size():
		var a:Vector3=rim[i]
		var b:Vector3=rim[(i+1)%rim.size()]
		var hue:=tone.darkened(.18+.12*cos(.96*i))
		_tri(a,center+face,b,tone,12)
		_tri(a,center-face,b,hue,12)
	var bud:=tip+rise*.17
	_tri(rim[3],rim[4],bud,Color("b74337"),12)
	_tri(rim[4],tip+face*.65,bud,Color("d9503f"),12)
	return rim

# Most of these dry or wet flats have no access roads. Keep one root per
# 3.2 m square in the first prefix when the existing budget permits it.
# A primary root can only trade places with one of its own species.
const OPEN:=[1,6,7,9,10,21,28]
const Roads=preload("res://bank34/roads.gd")

# Two overlapping grids, one offset by half a square. The second catches
# holes at corners of the first. A 16th row and column preserve the edges.
func _cell(at:Vector3,offset:float)->int:
	return floori((at.z+offset)/3.2)*16+floori((at.x+offset)/3.2)

func _reserved(p:Vector3,cover,s)->bool:
	if not cover.bits:return false
	if maxf(absf(p.x),absf(p.z))<8.:return true
	if s._hub and Roads.distance(Vector2(p.x,p.z),cover.bits,s.road_edges,true)<7.5:return true
	var x:=0 if p.x>=0. else 1
	var z:=2 if p.z>=0. else 3
	return (absf(p.x)>=8. and cover.bits&(1<<x) and cover._slot(p.x,p.z,x)>=0) or \
		(absf(p.z)>=8. and cover.bits&(1<<z) and cover._slot(p.z,p.x,z)>=0)

func advance(draw:Dictionary,fill:Array,s,cover,special:Array,blocks:Array,bridges:Array)->Dictionary:
	if s._area<0 or draw.is_empty():return draw
	var grid:=PackedInt32Array()
	var seams:=PackedInt32Array()
	grid.resize(256)
	seams.resize(256)
	var groups:=draw.keys()
	groups.append("")
	for kind in groups:
		var list:Array=fill if kind=="" else draw[kind]
		var cut:=ceili(list.size()*(.5 if kind=="" else .34))
		for i in cut:
			var at:Vector3=list[i].origin
			grid[floori((at.z+24.)/3.2)*16+floori((at.x+24.)/3.2)]+=1
			seams[floori((at.z+25.6)/3.2)*16+floori((at.x+25.6)/3.2)]+=1
	# Leave the road planner's eight bands, including leaders promoted from
	# a higher tier, untouched. Also avoid the urban plaza and banks.
	var visible:=draw.duplicate()
	# Ignore the partial squares at the edge and any close to paths.
	# Zero must remain reserved for real gaps throughout both passes.
	for second in [false,true]:
		var offset:=25.6 if second else 24.
		var other:=24. if second else 25.6
		var alive:PackedInt32Array=seams if second else grid
		var locked:PackedInt32Array=grid if second else seams
		for key in 256:
			var x:=key%16
			var y:=key/16
			if x==15 or y==15 or (second and (x==0 or y==0)):
				alive[key]=-256
			elif not alive[key] and cover.bits:
				var p:=Vector2(x,y)*3.2-Vector2.ONE*(offset-1.6)
				if Roads.distance(p,cover.bits,s.road_edges,s._hub)<9.:alive[key]=-256
		if alive.find(0)<0:continue
		var cursor:=-1
		for kind in groups:
			var list:Array=fill if kind=="" else visible[kind]
			var cut:=ceili(list.size()*(.5 if kind=="" else .34))
			cursor=cut-1
			for i in range(cut,list.size()):
				var pick:Vector3=list[i].origin
				var target:=floori((pick.z+offset)/3.2)*16+floori((pick.x+offset)/3.2)
				if alive[target]:continue
				while cursor>=0:
					var at:Vector3=list[cursor].origin
					# The shifted grid ignores its outermost half squares.
					# A duplicate on those slivers can also cover a cape.
					var peer:=_cell(at,other)
					var margin:bool=not second and s._coast and s._area not in OPEN and (peer%16 in [0,15] or peer/16 in [0,15])
					if alive[_cell(at,offset)]>1 and (margin or locked[peer]>1) and not _reserved(at,cover,s):break
					cursor-=1
				if cursor<0:break
				if kind!="" and is_same(list,draw[kind]):
					list=list.duplicate()
					visible[kind]=list
				var old:Transform3D=list[cursor]
				alive[target]=1
				alive[_cell(old.origin,offset)]-=1
				locked[_cell(list[i].origin,other)]+=1
				locked[_cell(old.origin,other)]-=1
				list[cursor]=list[i]
				list[i]=old
				cursor-=1
			if alive.find(0)<0:break
		if s._area not in [7,10,11,12,13,18,23,30]:continue
		# On dunes and exposed ground, even the full layout can miss
		# every seed in a bare square. Replant one redundant secondary tuft
		# in an unused bed. Never claim an occupied 1.6 m slot or an edge.
		for key in 256:
			if cursor<0:break
			if alive[key]:continue
			var p:=Vector2(key%16,key/16)*3.2-Vector2.ONE*(offset-1.6)
			# The centre is exactly on the other lattice's boundary.
			# Keep the selected bed stable after a float32 world transform.
			p+=Vector2(.016,.016)
			var dist:float=cover._ground(s,p,special,blocks,bridges)
			if dist<9.:continue
			var corner:=(key/16)*60+(key%16)*2-(31 if second else 0)
			if space[corner] or space[corner+1] or space[corner+30] or space[corner+31]:continue
			var up:Vector3=s._relief_tile.normal((roundi(p.y*.5)+13)*27+roundi(p.x*.5)+13)
			if up.y<.81:continue
			while cursor>=0:
				var at:Vector3=fill[cursor].origin
				var cell:=_cell(at,offset)
				if alive[cell]>1 and locked[_cell(at,other)]>1 and not _reserved(at,cover,s):
					fill[cursor]=plant([key,p,up,dist,0.],s._area,s._relief_tile,s._world)
					space[floori((p.y+24.)/1.6)*30+floori((p.x+24.)/1.6)]=2
					alive[cell]-=1
					alive[key]=1
					locked[_cell(fill[cursor].origin,other)]+=1
					locked[_cell(at,other)]-=1
					cursor-=1
					break
				cursor-=1
	if seams.find(0)>=0:
		_recover(visible,draw,fill,s,cover,grid,seams,special,blocks,bridges)
	_infill(visible,fill,s,cover)
	_spread(visible,draw,fill,s,cover,groups)
	return visible

# Every 3.2 m square containing the donor must retain a fixed root.
# Sweep its possible left edge. At each departure of a nearby stem,
# check the vertical gaps in that strip (including the edges).
func _covered(donor:Vector3,groups:Array,fill:Array,prefix:int)->bool:
	var nearby:=PackedVector2Array()
	for batch in groups:
		for i in (prefix if is_same(batch,fill) else batch.size()):
			var point:Vector3=batch[i].origin-donor
			if absf(point.x)<3.2 and absf(point.z)<3.2:nearby.append(Vector2(point.x,point.z))
	nearby.append(Vector2(-3.2,0.))
	for p in nearby:
		if p.x>0.:continue
		var lo:=-3.2
		var hi:=3.2
		for q in nearby:
			if q.x<=p.x or q.x>=p.x+3.199:continue
			if q.y>0.:hi=minf(hi,q.y)
			else:lo=maxf(lo,q.y)
			if hi-lo<3.199:break
		if hi-lo>=3.199:return false
	return true

# Prefer roots near the centre of several bare windows. Their indices
# identify the last 80 cm seed cell on each axis. The same score works
# for placing spare tufts and deciding which plants survive a detail cut.
# The four possible columns form a nibble. Only evaluate uncovered
# windows. In particular, a busy row no longer needs four more checks.
const FIRST_OPEN:=[0,0,1,0,2,0,1,0,3,0,1,0,2,0,1,0]
func _gap_score(p:Vector2,col:int,row:int,taken:PackedInt64Array)->float:
	var weight:=0.
	for j in range(maxi(3,row),mini(60,row+4)):
		var gaps:=((FIELD_WINDOWS&~taken[j])>>col)&15
		while gaps:
			var k:int=col+FIRST_OPEN[gaps]
			weight+=1./(.25+p.distance_squared_to(Vector2(k,j)*.8-Vector2.ONE*24.8))
			gaps&=gaps-1
	return weight

# A 60×60 seed grid needs 12 index bits. Keep 42 fractional bits of
# the score (at most 16 windows × 4), sorted strongest first by the
# native integer sort. Lower slot wins ties without a script callback.
const INDEX_BITS:=12
const INDEX_MASK:=(1<<INDEX_BITS)-1
const SCORE_SCALE:=1<<42

# Sparse soil can leave gaps even at full density. Find empty 3.2 m
# windows with an 80 cm stride. Only donate the tail of the understory
# batch where the denser prefix already covers every affected window.
# Only dry, rocky or frosted zones have a sparse base seed rate.
func _infill(visible:Dictionary,fill:Array,s,cover):
	if s._zone not in [2,3,7,10,11] or fill.is_empty():return
	var prefix:=ceili(fill.size()*.82)
	var cursor:=fill.size()-1
	if cursor<prefix:return
	var rows:=PackedInt64Array()
	rows.resize(60)
	var batches:=visible.values()+[fill]
	for batch in batches:
		for i in (prefix if is_same(batch,fill) else batch.size()):
			var p:Vector3=batch[i].origin
			rows[floori((p.z+24.)/.8)]|=1<<floori((p.x+24.)/.8)
	var safe:=PackedInt64Array()
	safe.resize(64)
	var dense:=PackedInt64Array()
	dense.resize(63)
	for j in 60:
		var m:=rows[j]|(rows[j]<<1)
		var core:=m|(rows[j]<<2)
		for k in range(j+1,j+4):safe[k]|=core<<1
		m|=m<<2
		for k in range(j,j+4):dense[k]|=m
	var full:=dense.duplicate()
	for i in range(prefix,fill.size()):
		var p:Vector3=fill[i].origin
		var z:=floori((p.z+24.)/.8)
		var mask:=15<<floori((p.x+24.)/.8)
		for k in range(z,z+4):full[k]|=mask
	# Reuse candidates that passed the game's slope, shore, river and
	# building tests. A 1.6 m footprint cannot receive a second root.
	var candidates:=PackedInt64Array()
	for slot in field:
		if space[slot]:continue
		var p:Vector2=beds[slot][1]
		var row:=floori((p.y+24.)/.8)
		var col:=floori((p.x+24.)/.8)
		var mask:=15<<col
		if mask&FIELD_WINDOWS&~(full[row]&full[row+1]&full[row+2]&full[row+3])==0:continue
		var weight:=_gap_score(p,col,row,full)
		if weight>0.:candidates.append((-(roundi(weight*SCORE_SCALE)<<INDEX_BITS))|slot)
	candidates.sort()
	for option in candidates:
		var slot:int=option&INDEX_MASK
		if space[slot]:continue
		var bed:Array=beds[slot]
		var p:Vector2=bed[1]
		var row:=floori((p.y+24.)/.8)
		var mask:=15<<floori((p.x+24.)/.8)
		if mask&FIELD_WINDOWS&~(full[row]&full[row+1]&full[row+2]&full[row+3])==0:continue
		if row<3 or row>56:
			var partial:=true
			for z in range(maxi(3,row),mini(60,row+4)):
				if mask&FIELD_WINDOWS&~full[z]:partial=false
			if partial:continue
		if cover.bits and Roads.distance(p,cover.bits,s.road_edges,s._hub)<9.:continue
		while cursor>=prefix:
			var old:Vector3=fill[cursor].origin
			var j:=floori((old.z+24.)/.8)
			var bits:=15<<floori((old.x+24.)/.8)
			if dense[j]&dense[j+1]&dense[j+2]&dense[j+3]&bits==bits and not _reserved(old,cover,s):
				var outer:=bits|(bits<<1)
				if safe[j]&safe[j+1]&safe[j+2]&safe[j+3]&safe[j+4]&outer==outer or _covered(old,batches,fill,prefix):break
			cursor-=1
		if cursor<prefix:return
		fill[cursor]=plant(bed,s._area,s._relief_tile,s._world)
		space[slot]=2
		cursor-=1
		for k in range(row,row+4):full[k]|=mask

# Slide 3.2 m windows over Pasture's native 80 cm seed grid. A seed can
# appear in four consecutive windows along each axis. Store a whole
# row in 63 bits, including the three partial windows on either side.
# Keep the nearest roads and the full set of roots fixed. Promote the
# medium prefix first, then thicken only the additional high prefix.
# Additional matches on partial windows don't earn a promotion: their
# continuation belongs to the next chunk.
const FIELD_WINDOWS:=((1<<60)-8)
func _spread(visible:Dictionary,draw:Dictionary,fill:Array,s,cover,groups:Array):
	var rows:=PackedInt64Array()
	var seen:=PackedInt64Array()
	var extra:=PackedInt64Array()
	rows.resize(60)
	seen.resize(63)
	extra.resize(63)
	var third:=PackedInt64Array()
	third.resize(63)
	for high in [false,true]:
		rows.fill(0)
		for kind in groups:
			var arr:Array=fill if kind=="" else visible[kind]
			var medium:=ceili(arr.size()*(.5 if kind=="" else .34))
			var dense:=ceili(arr.size()*(.82 if kind=="" else .73))
			for i in range(medium if high else 0,dense if high else medium):
				var p:Vector3=arr[i].origin
				rows[floori((p.z+24.)/.8)]|=1<<floori((p.x+24.)/.8)
		# Count up to two occupied cells horizontally. When merging
		# rows, also retain a third independent root when known.
		for z in 60:
			var roots:=rows[z]
			var pair:=roots|(roots<<1)
			var both:=roots&(roots<<1)
			var mask:=pair|(pair<<2)
			var spare:=both|(both<<2)|(pair&(pair<<2))
			for j in range(z,z+4):
				third[j]|=(extra[j]&mask)|(seen[j]&spare)
				extra[j]|=spare|(seen[j]&mask)
				seen[j]|=mask
		for group in groups.size():
			var kind:String=groups[groups.size()-1-group]
			var arr:Array=fill if kind=="" else visible[kind]
			var medium:=ceili(arr.size()*(.5 if kind=="" else .34))
			var dense:=ceili(arr.size()*(.82 if kind=="" else .73))
			var start:=medium if high else 0
			var stop:=dense if high else medium
			var cursor:=stop-1
			var ranked:=PackedInt64Array()
			for i in range(stop,arr.size()):
				var p:Vector3=arr[i].origin
				var row:=floori((p.z+24.)/.8)
				var col:=floori((p.x+24.)/.8)
				var mask:=15<<col
				if mask&FIELD_WINDOWS&~(seen[row]&seen[row+1]&seen[row+2]&seen[row+3])==0:continue
				var weight:=_gap_score(Vector2(p.x,p.z),col,row,seen)
				if weight>0.:ranked.append((-(roundi(weight*SCORE_SCALE)<<INDEX_BITS))|i)
			ranked.sort()
			for option in ranked:
				var i:int=option&INDEX_MASK
				var p:Vector3=arr[i].origin
				var row:=floori((p.z+24.)/.8)
				var mask:=15<<floori((p.x+24.)/.8)
				var open:=~(seen[row]&seen[row+1]&seen[row+2]&seen[row+3])&mask&FIELD_WINDOWS
				if not open:continue
				if row<3 or row>56:
					var partial_only:=true
					for j in range(maxi(3,row),mini(60,row+4)):
						if open&~seen[j]:partial_only=false
					if partial_only:continue
				if cover.bits and Roads.distance(Vector2(p.x,p.z),cover.bits,s.road_edges,s._hub)<9.:continue
				while cursor>=start:
					var old:Vector3=arr[cursor].origin
					var bits:=15<<floori((old.x+24.)/.8)
					var z:=floori((old.z+24.)/.8)
					if extra[z]&extra[z+1]&extra[z+2]&extra[z+3]&bits==bits and not _reserved(old,cover,s):
						if kind!="" and is_same(arr,draw[kind]):
							arr=arr.duplicate()
							visible[kind]=arr
						var swap:Transform3D=arr[cursor]
						arr[cursor]=arr[i]
						arr[i]=swap
						# Only a window known to hold three roots may
						# donate twice. Keep the last root in every window.
						for j in range(z,z+4):
							extra[j]&=(~bits|third[j])
							third[j]&=~bits
						for j in range(row,row+4):
							third[j]|=extra[j]&mask
							extra[j]|=seen[j]&mask
							seen[j]|=mask
						break
					cursor-=1
				if cursor<start:break
				cursor-=1

# At the corners of a junction, almost every root is in a protected
# roadside strip. Allow a swap only if *both* intersecting strips keep a
# visible root. Only build the extra histogram for a real open gap.
func _strips(at:Vector3,cover)->Array:
	var result:=[]
	var x:=0 if at.x>=0. else 1
	var z:=2 if at.z>=0. else 3
	if absf(at.x)>=8. and cover.bits&(1<<x):
		var a:int=cover._slot(at.x,at.z,x)
		if a>=0:result.append(a)
	if absf(at.z)>=8. and cover.bits&(1<<z):
		var b:int=cover._slot(at.z,at.x,z)
		if b>=0:result.append(b)
	return result

func _recover(visible:Dictionary,draw:Dictionary,fill:Array,s,cover,grid:PackedInt32Array,seams:PackedInt32Array,special:Array,blocks:Array,bridges:Array):
	var holes:={}
	var start:=seams.find(0)
	while start>=0:
		var p:=Vector2(start%16,start/16)*3.2-Vector2.ONE*24.
		var up:Vector3=s._relief_tile.normal((roundi(p.y*.5)+13)*27+roundi(p.x*.5)+13)
		if up.y>=.81 and cover._ground(s,p,special,blocks,bridges)>=9.:holes[start]=p
		start=seams.find(0,start+1)
	if holes.is_empty():return
	var counts:=PackedInt32Array()
	counts.resize(cover.BANDS)
	var kinds:=visible.keys()
	kinds.append("")
	if cover.bits:
		for kind in kinds:
			var arr:Array=fill if kind=="" else visible[kind]
			for i in ceili(arr.size()*(.5 if kind=="" else .34)):
				for strip in _strips(arr[i].origin,cover):counts[strip]+=1
	for kind in kinds:
		var arr:Array=fill if kind=="" else visible[kind]
		var prefix:=ceili(arr.size()*(.5 if kind=="" else .34))
		var cursor:=prefix-1
		for i in range(prefix,arr.size()+holes.size()):
			var key:int=_cell(arr[i].origin,25.6) if i<arr.size() else -1
			var move:=i>=arr.size()
			if move:
				if kind!="":break
				key=holes.keys().front()
			if not holes.has(key):continue
			while cursor>=0:
				var at:Vector3=arr[cursor].origin
				var strips:=_strips(at,cover)
				var g:=_cell(at,24.)
				var b:=_cell(at,25.6)
				cursor-=1
				if grid[g]<2 or seams[b]<2:continue
				if strips.any(func(k):return counts[k]<=1):continue
				var replacement:Transform3D
				if move:
					var center:Vector2=holes[key]
					var planted:=false
					for delta in [Vector2(.37,.37),Vector2(-.37,.37),Vector2(.37,-.37),Vector2(-.37,-.37)]:
						var p:Vector2=center+delta
						var slot:=floori((p.y+24.)/1.6)*30+floori((p.x+24.)/1.6)
						if space[slot]:continue
						var dist:float=cover._ground(s,p,special,blocks,bridges)
						var up:Vector3=s._relief_tile.normal((roundi(p.y*.5)+13)*27+roundi(p.x*.5)+13)
						if dist<9. or up.y<.81:continue
						replacement=plant([slot,p,up,dist,0.],s._area,s._relief_tile,s._world)
						space[slot]=2
						planted=true
						break
					if not planted:break
				else:
					if kind!="" and is_same(arr,draw[kind]):
						arr=arr.duplicate()
						visible[kind]=arr
					replacement=arr[i]
					arr[i]=arr[cursor+1]
				arr[cursor+1]=replacement
				for strip in strips:counts[strip]-=1
				grid[g]-=1
				seams[b]-=1
				grid[_cell(replacement.origin,24.)]+=1
				seams[key]=1
				holes.erase(key)
				break
			if holes.is_empty():return
			if cursor<0:break
