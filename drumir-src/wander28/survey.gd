extends RefCounted

# One bit for each 16 x 16 pixel square of the original north-up chart.
# Halves fit exactly in a JSON number when moving a hero to another device.
const GRID:=Vector2i(96,64)
const HALF:=48
var rows: Array[int]=[]
var tiles:=0
var last:=Vector2i(-1,-1)
var veil:ImageTexture
var dirty:=true
var enabled:=true

func fresh():
	rows.resize(GRID.y*2)
	rows.fill(0)
	last=Vector2i(-1,-1)
	tiles=0
	dirty=true
	enabled=true

func read_save(cfg:ConfigFile):
	fresh()
	enabled=cfg.get_value("explore","mist28",1)!=0
	for i in rows.size():
		var value=cfg.get_value("explore","ink28_%d"%i,0)
		if value is int and value>0 and value<(1<<HALF):
			rows[i]=value
			while value>0:
				value&=value-1
				tiles+=1

func write(cfg:ConfigFile):
	cfg.set_value("explore","mist28",int(enabled))
	for i in rows.size():
		if rows[i]:cfg.set_value("explore","ink28_%d"%i,rows[i])

func has_cell(x:int,y:int)->bool:
	return x>=0 and y>=0 and x<GRID.x and y<GRID.y and bool(rows[y*2+x/HALF]&(1<<(x%HALF)))

func reveal(px:Vector2,walking:=true):
	var here:=Vector2i((px/16.).floor())
	if walking:
		if here==last:return
		last=here
	# Reveal local surroundings only. A boat or caravan cannot ink a straight
	# line through intervening land and an unvisited plot pin reveals nothing.
	for y in range(maxi(0,here.y-2),mini(GRID.y,here.y+3)):
		for x in range(maxi(0,here.x-2),mini(GRID.x,here.x+3)):
			if Vector2i(x,y).distance_squared_to(here)>5 or has_cell(x,y):continue
			rows[y*2+x/HALF]|=1<<(x%HALF)
			tiles+=1
			dirty=true

func paint(h,box:Rect2,source:Rect2):
	if not enabled:return
	if dirty:
		var layer:=Image.create_empty(GRID.x,GRID.y,false,Image.FORMAT_RGBA8)
		for y in GRID.y:
			for x in GRID.x:
				var light:=0.
				for d in [Vector2i.UP,Vector2i.DOWN,Vector2i.LEFT,Vector2i.RIGHT]:
					if has_cell(x+d.x,y+d.y):light+=.105
				if has_cell(x,y):light+=.58
				var mist:=Color("0a1e2b")
				mist.a=clampf(.78*(1.-light),0.,.78)
				layer.set_pixel(x,y,mist)
		if veil:veil.update(layer)
		else:veil=ImageTexture.create_from_image(layer)
		dirty=false
	h.draw_texture_rect_region(veil,box,Rect2(source.position/16.,source.size/16.))
