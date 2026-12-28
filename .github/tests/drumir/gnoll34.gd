extends SceneTree
const Actor=preload("res://actors/actor.gd")
var tests:=0
var failures:=0
func _initialize():
	go.call_deferred()
func check(ok,label):
	tests+=1
	if not ok:
		failures+=1
		printerr("FAIL ",label)
func go():
	set_meta(&"sculpt24",3)
	var a=Actor.new()
	var b=Actor.new()
	root.add_child(a)
	root.add_child(b)
	a.setup("knight")
	b.setup("knight")
	b.sculpt24.actor(b,1)
	for i in 10:
		for item in [a,b]:
			item._time=0.
			item.pose(.02,"idle",0.)
	a._time=.1
	b._time=.1
	var left=a._rig.find_bone("handslot.l")
	var bent=0.
	for k in 61:
		var t:=k/60.
		for item in [a,b]:item.pose(1./60.,"attack",t,0)
		var diff=a.blade_points()[1].distance_to(b.blade_points()[1])
		if diff>.001:print(diff)
		check(diff<.001,"blade %s"%[k])
		var shield=a._rig.get_bone_global_pose(left)
		check(shield.is_finite() and absf(shield.basis.determinant()-1.)<.001,"shield %s"%[k])
		bent=maxf(bent,shield.basis.z.angle_to(b._rig.get_bone_global_pose(left).basis.z))
		for leg in a._legs:
			var foot=a._rig.get_bone_global_pose(leg[2])
			check(foot.is_finite(),"foot")
			if k>=31 and k<=45:check(absf(foot.origin.y-.119)<.005,"foot plants")
	print("Shield rotation radians ",bent)
	check(bent>.78,"shield roll")
	for tier in [0,1,2,3,2,1,3]:
		a.sculpt24.actor(a,tier)
		check(a._detail.visible==(tier<2),"outfit hides")
		if tier<2:continue
		var s=a.sculpt24.detail.mesh.surface_get_arrays(0)
		var good=true
		for k in s[Mesh.ARRAY_VERTEX].size():
			var v=s[Mesh.ARRAY_VERTEX][k]
			var n=s[Mesh.ARRAY_NORMAL][k]
			good=good and v.is_finite() and n.is_finite() and absf(n.length_squared()-1.)<.002
		check(good,"normal length tier %s"%tier)
	a.free()
	b.free()
	print("GNOLL34 ",tests," checks, ",failures," errors")
	quit(int(failures>0))
