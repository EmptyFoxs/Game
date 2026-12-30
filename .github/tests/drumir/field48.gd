extends "field47.gd"

# Compare both full-detail point sets in each live cell, before and after
# moving surplus patches. Field47 independently checks the later LOD sort.
class Recorder extends Survey:
	var original:=[]
	var moved:=0
	var unsafe:=0
	func _infill(visible:Dictionary,fill:Array,s,cover):
		original=fill.duplicate()
		super._infill(visible,fill,s,cover)
		if original.size()!=fill.size():
			unsafe+=1
			return
		for j in fill.size():
			if original[j]==fill[j]:continue
			moved+=1
			var p:Vector3=fill[j].origin
			if j<ceili(fill.size()*.82) or _reserved(original[j].origin,cover,s):unsafe+=1
			if Roads.distance(Vector2(p.x,p.z),cover.bits,s.road_edges,s._hub)<9.:unsafe+=1
			var slot:=floori((p.z+24.)/1.6)*30+floori((p.x+24.)/1.6)
			if not beds[slot] or beds[slot][1]!=Vector2(p.x,p.z):unsafe+=1

var recorder:=Recorder.new()
var saved48:=0
var lost48:=0
var open48:=0

func _measure(k:Vector2i,entry:Dictionary):
	super._measure(k,entry)
	if entry.draw.is_empty():return
	# A different sampling offset for each streamed cell, unrelated to
	# either field47 or the staggered lattice in hinter34.
	var rng:=RandomNumberGenerator.new()
	rng.seed=24107+419*k.y+k.x
	var shift:=Vector3(rng.randf_range(.01,3.19),0.,rng.randf_range(.01,3.19))
	var a:=_dots(entry.draw,recorder.original,shift)
	var b:=_dots(entry.draw,entry.fill,shift)
	var data:Array=entry.key
	for z in range(1,15):
		for x in range(1,15):
			var p:=Vector2(x,z)*3.2-Vector2(22.4+shift.x,22.4+shift.z)
			if Road.distance(p,data[7],data[8],data[5])<9. or cause(p,entry)!="open":continue
			var n:=z*16+x
			open48+=1
			if not a[n] and b[n]:saved48+=1
			if a[n] and not b[n]:lost48+=1

func _verify_totals():
	super._verify_totals()
	print("FIELD48 Ultra ",open48," moved ",recorder.moved," unsafe ",recorder.unsafe," filled ",saved48," new gaps ",lost48)
	verify(open48>85000 and recorder.moved>0 and recorder.unsafe==0,"only unused safe seeds, no donor from visible prefix or road")
	verify(saved48>=15 and saved48>lost48*3,"spare canopy reaches new gaps")
	verify(left_now.z<=45 and vacancies.z<=24,"at least half of the gaps closed in both DEV47 surveys")

func run():
	probe47=recorder
	await super.run()
