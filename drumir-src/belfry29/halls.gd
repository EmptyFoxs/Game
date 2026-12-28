extends RefCounted

const Decor=preload("res://belfry29/art.gd")
const Npc=preload("res://folk/npc.gd")
const NAMES=["Заброшенная солеварня","Залитые дома","Затворы","Подземная река","Подводники","Тюрьма","Святилище","Логово Соляного Колокола"]
# Each location is an approach point in front of its prop, not the centre
# of the collision box. Coordinates are shared by manual travel and the plan.
const STATIONS=[
	[["exit","К весам",-8,6],["log","Сумка экспедиции",-7,-5],["rope","Спуск на канате",8,-5],["hatch","Люк в дома",8,5]],
	[["roof","По стропилам",-9,-4],["wall","Трещина в стене",0,-6],["treasury","Сокровищница",9,-4],["ladder","Лестница к затворам",8,6]],
	[["rope","Канат наверх",-8,6],["stairs","Лестница в дома",-8,-6],["gate","Маховик",0,-7],["river","К подземной реке",8,5]],
	[["upstream","К затворам",-12,4],["boat","Причал",-8,0],["bank","Дальний берег",8,0]],
	[["upstream","К реке",-9,5],["keeper","Подводник",0,-4],["crawl","Лаз под сваями",-9,-4],["lift","Клеть в тюрьму",9,4]],
	[["lift","Подъёмник",-10,6],["trap","Нажимная плита",-10,-4],["cells","Камеры",-3,-7],["wall","Кладка",4,-6],["gaoler","Смотритель",10,-3],["steps","К святилищу",10,6]],
	[["steps","Обратно в тюрьму",-8,6],["hymn","Малый колокол",-8,-5],["seal","Затвор святилища",0,-7],["relic","Реликвия",8,-5],["arch","Арка к логову",8,6]],
	[["arch","Арка святилища",-10,6],["boss","Соляной Колокол",1,0],["outlet","Морской водосброс",-9,-6],["skiff","Лодка домой",10,5]]
]
const HALF=[Vector2(11,9),Vector2(12,9),Vector2(11,10),Vector2(14,7),Vector2(12,8),Vector2(13,10),Vector2(11,10),Vector2(13,10)]
# Decorated obstacles, specified as centre and full width/depth in metres.
# The two banks deliberately leave the entire river fairway to the boat.
const LAYOUT=[
	[[-4,1,2.8,3.2,"vat"],[1,-3,3.2,3.2,"vat"],[2,4,4,1.6,"salt"]],
	[[-5,-2,3.7,3.8,"roof"],[5,1,3.7,4,"roof"],[-4,5,5.2,2.5,"pool"]],
	[[-4,-1,2.2,9,"flow"],[4,-1,2.2,9,"flow"],[0,5,4,1,"pipe"]],
	[[0,-4.9,14.5,4.2,"cliff"],[0,4.9,14.5,4.2,"cliff"]],
	[[-4.8,1.6,3.4,2.2,"nets"],[4.7,-1.9,3.2,3.8,"camp"],[1,5,3,1.8,"nets"]],
	[[-6,.5,1.3,7.4,"bars"],[0,0,1.4,7.4,"bars"],[6,.5,1.3,7.4,"bars"]],
	[[-4,-2,1.9,1.9,"pillar"],[4,-2,1.9,1.9,"pillar"],[-4,4,1.9,1.9,"pillar"],[4,4,1.9,1.9,"pillar"]],
	[[-7,1,2.4,3,"shell"],[5,-6,4.4,3,"shell"],[1,7,5,1.9,"pool"],[10,-1,2.5,3,"shell"]]
]
func _human(parent:Node3D,role:String,at:Vector2,turn:float,scale_factor:=1.):
	var actor:=Npc.new()
	parent.add_child(actor)
	actor.position=Vector3(at.x,0,at.y)
	actor.rotation.y=turn
	actor.scale=Vector3.ONE*scale_factor
	actor.setup(role)
	actor.walking(false)

func build(root:Node3D,w,floor_id:int,marks:Dictionary)->Dictionary:
	var size:Vector2=HALF[floor_id]
	var art:=Decor.new()
	var walls:=[]
	var sites:=[]
	var low:=marks.has("bell29/drain")
	art.ground(size,floor_id,low)
	for block in LAYOUT[floor_id]:
		var center:=Vector2(block[0],block[1])
		var span:=Vector2(block[2],block[3])
		walls.append(Rect2(center-span*.5,span))
		art.feature(center,span,block[4],low)
	for row in STATIONS[floor_id]:
		var spot:=Vector2(row[2],row[3])
		var prop:=spot-Vector2(0,1.32)
		var key:String=row[0]
		sites.append({"key":key,"title":row[1],"pos":spot})
		if key in ["boss","gaoler","trap"]:
			art.sigil(spot,key,marks)
			continue
		var span:=Vector2(1.82,1.04)
		if key=="keeper":
			_human(root,"gravekeeper",prop,-2.82)
		elif key=="cells":
			span=Vector2(4.5,2.2)
			prop.y-=.57
			if not marks.has("bell29/rescue"):
				for side in [-1.,1.]:_human(root,"citizen",prop+Vector2(side,.06),-2.91+side*.25,.73+.05*side)
		elif key=="boat" or key=="bank":
			span=Vector2(.81,.76)
		walls.append(Rect2(prop-span*.5,span))
		art.station(prop,key,marks)
	var base=w.places._material if w and w.places else null
	if not base:base=preload("res://wild/places.gd").new()._material
	var material:ShaderMaterial=base.duplicate()
	material.set_shader_parameter("indoor",true)
	material.set_shader_parameter("dusk",.34)
	material.set_shader_parameter("focus",sites[0].pos)
	var hall:=MeshInstance3D.new()
	hall.mesh=art.finish()
	hall.material_override=material
	hall.name="Belfry"+str(floor_id+1)
	root.add_child(hall)
	return {"bounds":Rect2(-size,size*2.),"walls":walls,"start":sites[0].pos,"title":"%d · %s"%[floor_id+1,NAMES[floor_id]],"sites":sites,"enemies":[],"traps":[],"focus_material":material}
