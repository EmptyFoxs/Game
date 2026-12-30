extends "field49.gd"

# Cross-check the two existing square grids on dry ground using a circular
# footprint. In particular, a root at a square's far corner may still leave
# the centre bare. Keep all queries out of the road and obstacle exclusions.
var circles:=0
var bare_before:=Vector3i.ZERO
var bare_after:=Vector3i.ZERO

func _discs(draw:Dictionary,fill:Array,offset:Vector2)->PackedByteArray:
	var hits:=PackedByteArray()
	hits.resize(256)
	for batch in draw.values()+[fill]:
		var under:=is_same(batch,fill)
		var medium:=ceili(batch.size()*(.5 if under else .34))
		var high:=ceili(batch.size()*(.82 if under else .73))
		for i in batch.size():
			var p:Vector3=batch[i].origin
			var a:=Vector2(p.x,p.z)+offset
			var b:=Vector2i((a/3.2).floor())
			if a.distance_squared_to(Vector2(b)*3.2+Vector2.ONE*1.6)<=2.56:
				hits[b.y*16+b.x]|=7 if i<medium else 6 if i<high else 4
	return hits

func _measure(k:Vector2i,entry:Dictionary):
	super._measure(k,entry)
	var data:Array=entry.key
	if entry.draw.is_empty() or data[4] not in [2,3,7,10,11]:return
	var rng:=RandomNumberGenerator.new()
	rng.seed=2069+131*k.y+331*k.x
	var offset:=Vector2(rng.randf_range(24.,27.19),rng.randf_range(24.,27.19))
	var a:=_discs(recorder.prior,recorder.undergrowth,offset)
	var b:=_discs(entry.draw,entry.fill,offset)
	for z in range(1,15):
		for x in range(1,15):
			var p:=Vector2(x,z)*3.2+Vector2.ONE*1.6-offset
			if Road.distance(p,data[7],data[8],data[5])<9. or cause(p,entry)!="open":continue
			circles+=1
			var n:=z*16+x
			for q in 3:
				if not a[n]&(1<<q):bare_before[q]+=1
				if not b[n]&(1<<q):bare_after[q]+=1

func _verify_totals():
	super._verify_totals()
	print("FIELD50 dry circles ",circles," before and after promotion ",bare_before," -> ",bare_after)
	verify(circles>10000 and bare_after.x<bare_before.x and bare_after.y<bare_before.y and bare_after.z==bare_before.z,"smaller holes within dry fields, Ultra unchanged")
	verify(left_now.x<1700 and vacancies.x<1500,"fewer bare windows at medium detail in both independent surveys")
	verify(left_now.y<=121 and vacancies.y<=94 and left_now.z<=33 and vacancies.z<=18,"retain high and Ultra coverage")
