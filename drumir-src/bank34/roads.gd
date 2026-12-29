extends RefCounted
## Axis directions connect the actual 48 m town grid. A shared boundary has
## one phase on both sides, even if the cells stream in reverse order.
const Geo=preload("res://wild/geo.gd")
const E:=1
const W:=2
const S:=4
const N:=8
# First turn horizontal unless the third entry is 1. Island tracks reach
# their own shores. No road across the strait or change to boat physics.
const LINKS=[
	[0,4,1],[0,28,1],[28,1,0],[1,2,1],[2,5,1],[5,8,1],[8,10,1],
	[10,20,0],[10,35,1],[35,3,0],[3,31,0],[31,7,1],[7,0,1],
	[4,9,1],[9,32,1],[32,31,0],[4,16,0],[16,15,0],[16,6,0],
	[6,0,0],[6,27,0],[27,11,0],[11,17,1],[17,18,1],[18,2,0],
	[17,34,0],[34,19,0],[19,8,0],[28,33,0],[33,5,1],[33,10,0],
	[12,13,1],[13,14,0],[13,29,0],[14,30,1],[12,29,1]
]
var cells:={}
func _init():
	for link in LINKS:
		var k:Vector2i=Geo.CELLS[link[0]]
		var dest:Vector2i=Geo.CELLS[link[1]]
		while k!=dest:
			var horizontal:bool=k.y==dest.y or (k.x!=dest.x and link[2]==0)
			var step:=Vector2i(signi(dest.x-k.x),0) if horizontal else Vector2i(0,signi(dest.y-k.y))
			var dir:=E if step.x==1 else W if step.x==-1 else S if step.y==1 else N
			cells[k]=int(cells.get(k,0))|dir
			k+=step
			cells[k]=int(cells.get(k,0))|int({E:W,W:E,S:N,N:S}[dir])
	for i in range(Geo.PORT_START,Geo.PORT_END):
		var k:Vector2i=Geo.CELLS[i]
		cells[k]=15
		for pair in [[Vector2i.RIGHT,W],[Vector2i.LEFT,E],[Vector2i.DOWN,N],[Vector2i.UP,S]]:
			var side:Vector2i=k+pair[0]
			cells[side]=int(cells.get(side,0))|int(pair[1])

# Each component is the edge offset of a through street measured from
# the cell axis. Opposite edge samples use the same integer grid coordinate.
func edges(k:Vector2i)->Vector4:
	var m:int=cells.get(k,0)
	return Vector4(_wave(k.x,k.y,0) if m&E else 0.,_wave(k.x-1,k.y,0) if m&W else 0.,
		_wave(k.y,k.x,1) if m&S else 0.,_wave(k.y-1,k.x,1) if m&N else 0.)
static func _wave(a:int,b:int,j:int)->float:
	return 2.68*sin(a*1.765+b*2.15+j+.71)+.76*sin(a*.72-b*4.26+j*2.1)
static func bend(u:float,edge:float,hub:bool)->float:
	var v:=smoothstep(13. if hub else 2.,24.,absf(u))
	return edge*v+sin(v*TAU)*(.33 if hub else .81)
static func distance(p:Vector2,m:int,edge:Vector4,hub:bool)->float:
	var d:=99.
	if m&(E if p.x>=0. else W):
		d=absf(p.y-bend(p.x,edge.x if p.x>=0. else edge.y,hub))
	if m&(S if p.y>=0. else N):
		d=minf(d,absf(p.x-bend(p.y,edge.z if p.y>=0. else edge.w,hub)))
	if m!=0:d=minf(d,p.length())
	if hub:
		# Short streets also serve the vault, courtyard and market even
		# when they do not lead to a neighbouring village.
		var lane:=minf(absf(p.x),absf(p.y))+6.*smoothstep(12.,20.,p.length())
		d=minf(d,minf(lane,p.length()-5.8))
	return d
