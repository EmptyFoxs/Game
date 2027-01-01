extends RefCounted

# Keep a representative tuft on both shoulders and both field belts as
# vegetation is thinned. Reorder only the display copy of each species.
# One cache miss per new piece of road, never a per-frame operation.
const Roads=preload("res://bank34/roads.gd")
const BANDS:=12*8*4
var offsets:=PackedFloat32Array()
var present:=PackedByteArray()
var leaders:=PackedInt32Array()
var marked:=PackedByteArray()
var bits:int

func _slot(axis:float,along:float,side:int)->int:
	var row:=side*12+floori(absf(axis)*.5)
	if absf(axis)>=24.:return -1
	var x:=along-offsets[row]
	var d:=absf(x)
	if d>=17.:return -1
	return row*8+(4 if x<0 else 0)+(0 if d<3.6 else (1 if d<7.5 else (2 if d<12. else 3)))

func prepare(mask:int,edges:Vector4,town:bool):
	bits=mask
	if not bits:return
	offsets.resize(48)
	for d in 4:
		if not bits&(1<<d):continue
		for j in 12:offsets[d*12+j]=Roads.bend(1.+j*2.,edges[d],town)
	present.resize(BANDS)
	leaders.resize(BANDS)
	present.fill(0)
	leaders.fill(-1)

func _reserve(at:Vector3,i:int,visible:bool):
	# Do not promote growth on the plaza or sacrifice a long view
	# for the innermost eight metres at a crossing.
	var horizontal:int=0 if at.x>=0 else 1
	var vertical:int=2 if at.z>=0 else 3
	var a:=_slot(at.x,at.z,horizontal) if absf(at.x)>=8. and bits&(1<<horizontal) else -1
	var b:=_slot(at.z,at.x,vertical) if absf(at.z)>=8. and bits&(1<<vertical) else -1
	if a>=0:
		if visible:
			if not present[a]:marked[i]=1
			present[a]=1
		elif leaders[a]<0:leaders[a]=i
	if b>=0:
		if visible:
			if not present[b]:marked[i]=1
			present[b]=1
		elif leaders[b]<0:leaders[b]=i

# Isolated breaks in dry and rocky belts use a new safe point in an
# empty 1.6 m bed, replacing a duplicate in that same batch. Never grow
# a new batch. Reject the whole proposal if there is no place to put it.
const Workshop=preload("res://wander28/log_site.gd")
const Pier=preload("res://wander28/pier_hamlet.gd")
const DIST:=[2.51,5.53,9.72,14.5]
const WIDTH:=[.77,1.71,2.,2.27]

func _ground(s,p:Vector2,special:Array,blocks:Array,bridges:Array)->float:
	var at:Vector2=s._world+p
	if s._world==Vector2(-480,240) and Pier.on_landing(p):return 0.
	var d:=Roads.distance(p,bits,s.road_edges,s._hub)
	if d<1.65:return 0.
	if s._coast and (not s.is_land.call(at) or not s.is_land.call(at+Vector2(.23,.23)) or not s.is_land.call(at-Vector2(.35,.35))):return 0.
	if s._area==10:
		var rel:Vector2=at-s.relief.geo.anchors[10]
		if absf(rel.y-s.relief.channel(rel.x))<1.73:return 0.
	if s._zone in [0,4,5,6,8,9] and (not s._hub or p.length()>17.):
		if absf(p.y-s._river(p.x))<(3.85 if s._zone==9 else 1.88):return 0.
	if Workshop.clip_grass(at) or Pier.clear_at(at):return 0.
	for pt:Vector2 in special:
		if p.distance_squared_to(pt)<1.21:return 0.
	for b:Vector3 in blocks:
		if p.distance_squared_to(Vector2(b.x,b.y))<(b.z+.23)*(b.z+.23):return 0.
	for deck:Transform3D in bridges:
		var local:=deck.affine_inverse()*Vector3(p.x,0.,p.y)
		if absf(local.x)<1.37 and absf(local.z)<3.77:return 0.
	return d

func _backfill(beds,s,fill:Array,base:int,special:Array,blocks:Array,bridges:Array):
	var cursor:=fill.size()-1
	# Moving a patch within its own slot is safe too, provided it
	# was not the only patch protecting another stretch of road.
	var movable:={}
	for j in fill.size():
		if marked[base+j]:continue
		var at:Vector3=fill[j].origin
		movable[floori((at.z+24.)/1.6)*30+floori((at.x+24.)/1.6)]=j
	for code in BANDS:
		if present[code] or leaders[code]>=0:continue
		var side:=code/96
		if not bits&(1<<side):continue
		var row:=code/8
		if row%12<4:continue
		var distance:float=1.+(row%12)*2.
		var band:=code%4
		var phase:=sin(row*3.3+s._world.x*.51+s._world.y*.62)
		for i in 37:
			var x:float=distance+.94*sin(i*2.41+phase)
			var y:float=DIST[band]+WIDTH[band]*cos(i*1.714+phase)
			if side%2:x=-x
			y=offsets[row]+(-y if code%8>=4 else y)
			var p:=Vector2(x,y) if side<2 else Vector2(y,x)
			var cell:=Vector2i(((p+Vector2.ONE*24.)/1.6).floor())
			var key:=cell.y*30+cell.x
			if beds.space[key]!=0 and not movable.has(key):continue
			var mid:=Vector2(cell)*1.6-Vector2.ONE*23.2
			p=mid+(p-mid).clampf(-.508,.508)
			if (_slot(p.x,p.y,side) if side<2 else _slot(p.y,p.x,side))!=code:continue
			var up:Vector3=s._relief_tile.normal((roundi(p.y*.5)+13)*27+roundi(p.x*.5)+13)
			if up.y<.81:continue
			var d:=_ground(s,p,special,blocks,bridges)
			if d<1.65:continue
			var target:int=movable.get(key,-1)
			if target<0:
				while cursor>=0 and marked[base+cursor]:cursor-=1
				if cursor<0:return
				target=cursor
			elif marked[base+target]:continue
			beds.space[key]=2
			fill[target]=beds.plant([key,p,up,d,phase],s._area,s._relief_tile,s._world)
			marked[base+target]=2
			break

func order(raw:Dictionary,fill:Array,beds,s,special:Array,blocks:Array,bridges:Array)->Dictionary:
	if not bits:return raw
	# Prefer a large batch for hidden candidates. Give the smaller
	# groups first refusal for points that are already visible. This
	# leaves spare slots for swapping even on a narrow strip of land.
	var keys:=raw.keys()
	keys.sort_custom(func(a,b):return raw[a].size()>raw[b].size())
	var groups:=[]
	for key in keys:groups.append(raw[key])
	groups.append(fill)
	var drawn:=raw.duplicate()
	var prefix:=[]
	var count:=0
	for g in groups:count+=g.size()
	marked.resize(count)
	marked.fill(0)
	var base:=0
	for g in groups:
		var limit:=ceili(g.size()*(.50 if is_same(g,fill) else .34))
		prefix.append(limit)
		for i in range(limit,g.size()):_reserve(g[i].origin,base+i,false)
		base+=g.size()
	for j in range(groups.size()-1,-1,-1):
		var g:Array=groups[j]
		base-=g.size()
		for i in prefix[j]:_reserve(g[i].origin,base+i,true)
	for j in BANDS:
		if not present[j] and leaders[j]>=0:marked[leaders[j]]=2
	if s._area in beds.FIRST:_backfill(beds,s,fill,count-fill.size(),special,blocks,bridges)
	base=0
	for j in groups.size():
		var g:Array=groups[j]
		var limit:int=prefix[j]
		var cursor:=limit-1
		var target:Array=g
		for i in range(limit,g.size()):
			if marked[base+i]!=2:continue
			while cursor>=0 and marked[base+cursor]:cursor-=1
			if cursor<0:break
			if j<keys.size() and is_same(target,g):
				target=g.duplicate()
				drawn[keys[j]]=target
			var old=target[cursor]
			target[cursor]=target[i]
			target[i]=old
			cursor-=1
		base+=g.size()
	return drawn
