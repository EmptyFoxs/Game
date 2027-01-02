extends SceneTree

# Synthetic book events for all 270 leads, both decisions, scout switches,
# replay and pre-0.15 saves. saga.gd exercises the book HUD by touch.
const Saga=preload("res://saga/saga.gd")
const Book=preload("res://saga/volumes.gd")
const Reserve=preload("res://saga/reserve144.gd")
const Price=preload("res://saga/price145.gd")
const Tracks=preload("res://saga/trail154.gd")
const Sprout=preload("res://saga/sprout147.gd")
const Tackle=preload("res://saga/tackle146.gd")
var game
var s
var checks:=0
var errors:=0

class World:
	var saga=Saga.new()
	var page:="saga"
	var in_city:=true
	var locals=preload("res://journey/locations.gd").new()
	var expedition:={"beacon":false,"cache":false,"rescued":false}
	var build:={"hero_name":"Добрыня"}
	var route:=[]
	var items:=[0,0,0,0,0,0]
	var grants:=0
	# This test runs the book outside the streamed world.
	var active:=false
	var data:
		get:return self
	var packs:
		get:return self
	func center(_i:int)->Vector2:return Vector2.ZERO
	func region(_at:Vector2)->int:return 7
	func land(_at:Vector2)->bool:return true
	func _quest_key(at:Vector2)->String:return str(at)
	var wild:
		get:return self
	var politics:
		get:return self
	func panel(where:String):page=where
	func note(_msg:String,_t:float):pass
	func change(_i:int,_side:bool,_title:String):pass
	func save_game():pass
	func saga_route(kind:String,region:int,extra:String):route=[kind,region,extra]
	func gain(_xp:int,_silver:int,loot:Array):
		grants+=1
		for n in 6:items[n]+=loot[n]

# Both synthetic campaigns run the actual desk confirmation logic. The walking
# suite in price145.gd covers proximity, both scribes and the physical HUD.
class Dialogue:
	var speech:
		get:return self
	func say(_trail,_message:String,_speaker:String):pass
	func ending()->int:return -1
	func choice(_chapter:int)->int:return -1

class Reader extends World:
	var trail:=Dialogue.new()
	var hud:
		get:return self
	func queue_redraw():pass

class TackleField:
	var g
	var at:=Vector2.ZERO
	func pos()->Vector2:return at
	func center(_i:int)->Vector2:return Vector2.ZERO

func check(ok:bool,why:String):
	checks+=1
	if ok:return
	errors+=1
	if errors<36:printerr("FAIL story ",s.current()," ",why)

func resume():
	var c:=ConfigFile.new()
	s.write(c)
	var old:Array=[s.answers,s.traces,s.tracing,s.trace_count,s.decision,s.main_count,s.state,s.scout,s.receipt,s.paid]
	s=Saga.new()
	s.setup(game)
	game.saga=s
	s.read_save(c)
	s.open()
	check([s.answers,s.traces,s.tracing,s.trace_count,s.decision,s.main_count,s.state,s.scout,s.receipt,s.paid]==old,"checkpoint")

func step_price145(side:int):
	var previous:int=s.count
	check(s.witness.history.get(Reserve.RECORD)==[Reserve.REGION,"dungeon",side],"the order survives into the castle")
	check(s.goal()==["room",Price.REGION,"castle"] and Price.original(s)==side,"prior order identifies the original")
	for mask in [0,1,2,3]:
		s.witness.progress[Price.RECORD]=mask
		s.signal_event("room",Price.REGION,"castle")
		Price.act(s.witness,s,"confirm145")
		check(s.count==previous and Price.state(s)==mask and not s.ready(),"no payment without both receipts and a copy")
	var pens:=["gold145","goose145"]
	Price.act(s.witness,s,pens[side])
	Price.act(s.witness,s,"confirm145")
	check(not s.ready() and Price.state(s)==(7 if side==0 else 11),"cannot strike the original")
	Price.act(s.witness,s,pens[1-side])
	s.signal_event("room",Price.REGION,"castle")
	check(not s.ready() and Price.state(s)==(11 if side==0 else 7),"marking the copy is not confirmation")
	Price.act(s.witness,s,"confirm145")
	Price.act(s.witness,s,"confirm145")
	check(s.ready() and Price.signed(s) and s.count==previous+1,"single payment after verification")

func step_field154(side:int):
	var field:=TackleField.new()
	field.g=s.g
	check(s.goal()==["gather",3,"",2] and s.needed()==1 and not s.assisted(),"unassisted field route")
	s.arrive("gather",3,"wood")
	s.signal_event("gather",3,Tracks.SITES[3])
	check(not s.ready() and s.count==0,"ordinary plants cannot establish a trail")
	var start:int=2+side
	var end:int=3-side
	for job in [start,side,side]:
		Tracks.use(field,{"job":job,"key":Tracks.SITES[job]})
	check(Tracks.stage(s)==1<<side and not s.ready(),"a repeated print cannot replace the other")
	for job in [1-side,start]:
		Tracks.use(field,{"job":job,"key":Tracks.SITES[job]})
	var stretched:=11 if side else 7
	check(Tracks.stage(s)==stretched and not s.ready(),"either end of the terrace")
	# Leaving the line must also tear the strip while following the
	# second lead or while the book is shelved. Neither may grant credit.
	var was_active:bool=s.active
	var was_tracing:bool=s.tracing
	for mode in 3:
		s.active=mode!=2
		s.tracing=mode==1
		Tracks.tick(field,Tracks.OFFSETS[start]+Vector2(0,5))
		s.active=was_active
		s.tracing=was_tracing
		check(Tracks.stage(s)==3 and not s.ready() and not s.witness.history.has(616),"lost tension on detour "+str(mode))
		Tracks.use(field,{"job":start,"key":Tracks.SITES[start]})
		check(Tracks.stage(s)==stretched,"restart from the same post")
	Tracks.tick(field,Tracks.OFFSETS[start].lerp(Tracks.OFFSETS[end],.5))
	check(Tracks.stage(s)==stretched,"tension across the terrace")
	Tracks.use(field,{"job":end,"key":Tracks.SITES[end]})
	check(s.ready() and s.count==1 and not s.witness.progress.has(616) and s.witness.history.get(616)==[3,"city",side],"the direction determines the field result")

func step_sprout147(side:int):
	var field:=TackleField.new()
	field.g=s.g
	s.arrive("gather",33,"wood")
	s.signal_event("gather",33,Sprout.SITES[0])
	check(not s.ready() and s.count==0 and s.needed()==1,"ordinary plants cannot replace the beds")
	for job in [side,1-side]:
		var item:={"job":job,"key":Sprout.SITES[job],"pos":Vector2.ZERO}
		field.at=Vector2(-1 if job==0 else 1,0)
		Sprout.use(field,item)
		check(not s.ready() and Sprout.stage(s)&(4<<job)!=0,"wrong direction retained")
		field.at.x*=-1
		Sprout.use(field,item)
		check(not s.ready() and Sprout.stage(s)&(1<<job)!=0,"corrected from inside")
	check(Sprout.stage(s)==Sprout.BOTH,"both seedlings prepared")
	field.at=Vector2(-1,0)
	Sprout.use(field,{"job":2*side,"key":Sprout.SITES[2*side],"pos":Vector2.ZERO})
	check(s.ready() and s.count==1 and Sprout.stage(s)==0 and s.echo(148).begins_with(Sprout.AFTER[side]),"saved planting outcome")

func step_tackle146(side:int):
	var field:=TackleField.new()
	field.g=s.g
	var rack:={"key":Tackle.SITES[2],"job":2,"pos":Vector2.ZERO}
	check(s.goal()[0]=="kill" and s.goal()[1]==Tackle.REGION and s.needed()==1,"a single field action resolves the lead")
	s.signal_event("kill",Tackle.REGION,"")
	s.signal_event("kill",Tackle.REGION,rack.key)
	check(not s.ready() and s.count==0,"a patrol or an event alone cannot resolve the ladder lead")
	for job in ([1,1] if side else [0]):
		Tackle.use(field,{"key":Tackle.SITES[job],"job":job})
	check(Tackle.stage(s)==(Tackle.WOUND if side else Tackle.FLAG),"choice of the winch or pennant")
	field.at.y=1. if side else -1.
	Tackle.use(field,rack)
	check(not s.ready() and not s.witness.history.has(Tackle.KEY),"wrong side of the ladder")
	field.at.y*=-1.
	Tackle.use(field,rack)
	check(s.ready() and s.count==1 and Tackle.stage(s)==Tackle.FREE,"the field action consumes preparation")

func step_objective(side:=0):
	var goal:Array=s.goal()
	var extra:String=s.detail()
	var response:String=extra
	if goal[0]=="meet":response=s.speaker()
	elif goal[0]=="boss":response="dungeon"
	game.route=[]
	s.command("saga_go")
	check(game.route==[goal[0],goal[1],extra],"active route")
	var previous:int=s.count
	s.signal_event(goal[0],-1,response)
	if response!="":s.signal_event(goal[0],goal[1],"wrong")
	check(s.count==previous,"reject alien event")
	credit_objective(goal,response,side)

# Shared with saga.gd, which drives the HUD independently and checks replays.
func credit_objective(goal:Array,response:String,side:int):
	var previous:int=s.count
	if Reserve.live(s):
		check(goal==["boss",Reserve.REGION] and response=="dungeon","reserve event route")
		s.signal_event("boss",Reserve.REGION,"dungeon")
		check(s.count==previous and not s.ready(),"a boss defeat cannot replace the order")
		s.witness.history[Reserve.RECORD]=[Reserve.REGION,"dungeon",side]
		s.signal_event("boss",Reserve.REGION,"")
		check(s.count==previous,"the order must be filed in the dungeon")
		s.signal_event(goal[0],goal[1],response)
		check(s.ready() and s.count==previous+1 and s.encounter()[2]==Reserve.OUT[side],"order on the correct route")
	elif Price.live(s):
		step_price145(side)
	elif s.witness.key(s)==s.witness.Ticket.KEY:
		var ticket=s.witness.Ticket
		s.signal_event("room",18,"inn")
		check(not s.ready() and s.count==previous,"no progress for entering inn")
		for cmd in (["copy148","next148","next148","give148"] if side else ["prev148","prev148","give148"]):
			ticket.work(s.witness,s,cmd)
		check(s.ready() and s.witness.history.get(ticket.KEY)==[18,"inn",side],"original and copy")
	elif s.witness.Lock148.live(s):
		var lock=s.witness.Lock148
		s.signal_event(goal[0],goal[1],response)
		check(not s.ready() and s.count==previous,"loot is not a proof of identity")
		s.witness.history[lock.KEY]=[18,"dungeon",side]
		s.signal_event(goal[0],goal[1],response)
		check(s.ready() and s.encounter()[2]==lock.AFTER[side],"case and press resolve the audience")
	elif s.witness.key(s)==s.witness.Prism.KEY:
		var prism=s.witness.Prism
		s.signal_event("room",33,"temple")
		prism.work(s.witness,s,"focus147")
		check(not s.ready() and s.count==previous,"entering the temple cannot focus the ray")
		for cmd in (["north147","east147"] if side else ["west147","south147"]):
			prism.work(s.witness,s,cmd)
		prism.work(s.witness,s,"focus147")
		check(s.ready() and s.witness.history.get(prism.KEY)==[33,"temple",side],"mirror retains the actual contact")
	elif Tracks.live(s):
		step_field154(side)
	elif Sprout.live(s):
		step_sprout147(side)
	elif Tackle.tracing(s):
		step_tackle146(side)
	elif s.plaza.Arena71.applies(s):
		var arena=s.plaza.Arena71
		s.g.active=true
		s.witness.progress[arena.RESCUE]=1
		s.signal_event(goal[0],goal[1],response)
		arena.credit(s,"another patrol",false)
		check(s.count==previous,"unrelated enemies cannot clear the rescue")
		arena.credit(s,s.g._quest_key(arena.approach(s)),previous+1<s.needed())
		s.g.active=false
	else:
		if s.witness.Bagh77.surveying(s):
			s.signal_event(goal[0],goal[1],response)
			check(s.count==previous,"entering Arha cannot erect a screen")
			s.witness.history[s.witness.Bagh77.KEY]=[13,"dungeon",0]
		if s.witness.key(s)==s.witness.Hearth132.RECORD and goal[0]=="room":
			s.signal_event(goal[0],goal[1],response)
			check(s.count==previous,"temple entry does not secure the hearth exit")
			s.witness.history[s.witness.Hearth132.RECORD]=[13,"temple",0]
		if s.witness.key(s)==s.witness.Dome126.BENCH and goal[0]=="room":
			s.signal_event(goal[0],goal[1],response)
			check(s.count==previous,"arrival does not balance the reserve")
			s.witness.progress[s.witness.Dome126.BENCH]=3
		var axle=s.witness.Axle125
		if s.witness.key(s) in [axle.LIST,axle.FORGE] and goal[0]=="room":
			s.signal_event(goal[0],goal[1],response)
			check(s.count==previous,"arrival does not measure the carts")
			if s.tracing:s.witness.history[axle.FORGE]=[axle.REGION,"forge",0]
			else:s.witness.progress[axle.LIST]=3
		if s.witness.key(s)==s.witness.Cask123.MARKET and goal[0]=="room":
			s.signal_event(goal[0],goal[1],response)
			check(s.count==previous,"market entry does not compare the coffee")
			s.witness.history[s.witness.Cask123.MARKET]=[18,"market",0]
		if s.witness.key(s)==s.witness.Ember121.CUP and goal[0]=="room":
			s.signal_event(goal[0],goal[1],response)
			check(s.count==previous,"entering the temple cannot prepare the sample")
			s.witness.history[s.witness.Ember121.CUP]=[18,"temple",0]
		var bell=s.witness.Clock120
		if s.witness.key(s) in [bell.BELL,bell.LITTER] and goal[0]=="room":
			s.signal_event(goal[0],goal[1],response)
			check(s.count==previous,"entering a room cannot read the clock or cover the litter")
			if s.tracing:s.witness.history[bell.LITTER]=[bell.REGION,"house",0]
			else:s.witness.progress[bell.BELL]=3
		if s.witness.Glass119.live(s) and goal[0]=="dungeon":
			var glass=s.witness.Glass119
			s.signal_event(goal[0],goal[1],response)
			check(s.count==previous,"entering the floor cannot evacuate the captives")
			s.witness.history[glass.RECORD]=[glass.REGION,"dungeon",0]
		if s.witness.Slope.tracing(s):
			s.signal_event("gather",18,"")
			check(s.count==previous,"gravel is not a resource quota")
			s.witness.history[s.witness.Slope.KEY]=[18,"city",0]
		if s.witness.EVAC_ROOMS.has(s.witness.key(s)):
			var evac:int=s.witness.key(s)
			s.signal_event(goal[0],goal[1],response)
			check(s.count==previous,"no credit from ordinary patrols, loot or doors")
			s.witness.history[evac]=s.witness.EVAC_ROOMS[evac]+[side]
		if s.witness.NORTH_ROOMS.has(s.witness.key(s)):
			var northern:int=s.witness.key(s)
			s.signal_event(goal[0],goal[1],response)
			check(s.count==previous,"visiting the port is not completing the evacuation")
			s.witness.history[northern]=[25,s.witness.NORTH_ROOMS[northern],s.promise(194) if northern==778 else side]
		if s.witness.key(s) in [756,757,760,761,764,765,768,769,772,773]:
			s.signal_event(goal[0],goal[1],response)
			check(s.count==previous,"no automatic passage at the Statue City")
			var job35:int=s.witness.key(s)
			var place35:String={757:"dungeon",764:"inn",765:"house",768:"field",773:"temple"}.get(job35,"city")
			s.witness.history[job35]=[35,place35,side]
		if s.witness.key(s) in [744,745,748,749,752,753]:
			s.signal_event(goal[0],goal[1],response)
			check(s.count==previous,"no automatic payment at the White Watch")
			var job25:int=s.witness.key(s)
			var place25:String={744:"field",745:"house",748:"dungeon",749:"dungeon",753:"field"}.get(job25,"city")
			s.witness.history[job25]=[25,place25,side]
		if s.witness.key(s) in [732,733,736,737,740,741]:
			s.signal_event(goal[0],goal[1],response)
			check(s.count==previous,"no automatic payment for the South Castle")
			var job31:int=s.witness.key(s)
			var place31:String={733:"castle",736:"dungeon",737:"inn",740:"cellar"}.get(job31,"city")
			s.witness.history[job31]=[31,place31,side]
		if s.witness.key(s) in [720,721,722,724,725,728,729]:
			s.signal_event(goal[0],goal[1],response)
			check(s.count==previous,"no credit for entering the bay or opening a chest")
			var job22:int=s.witness.key(s)
			var place22:String={720:"forge",721:"dungeon",725:"forge",728:"market"}.get(job22,"city")
			s.witness.history[job22]=[22,place22,s.promise(180) if job22==722 else side]
		if s.witness.key(s) in [708,709,712,713,716,717]:
			s.signal_event(goal[0],goal[1],response)
			check(s.count==previous,"the inn, ordinary gathering and port arrival are not rescue actions")
			var rescue:int=s.witness.key(s)
			var destination:String={708:"inn",709:"cellar",713:"forge"}.get(rescue,"city")
			s.witness.history[rescue]=[21,destination,side]
		if s.witness.key(s) in [696,697,700,701,704,705]:
			s.signal_event(goal[0],goal[1],response)
			check(s.count==previous,"visiting the quay or defeating a stray beast cannot move the raft")
			s.witness.history[s.witness.key(s)]=[21,"dungeon" if s.witness.key(s)==701 else "city",side]
		if s.witness.key(s) in [684,685,688,689,692,693]:
			s.signal_event(goal[0],goal[1],response)
			check(s.count==previous,"a visit alone cannot rescue the watch, cloak or soldier")
			var station:int=s.witness.key(s)
			var venue:String={684:"city",685:"castle",689:"forge"}.get(station,"dungeon")
			s.witness.history[station]=[7 if station<688 else 21,venue,side]
		if s.witness.key(s) in [680,681]:
			s.signal_event(goal[0],goal[1],response)
			check(s.count==previous,"no credit for a resource or a monument visit")
			s.witness.history[s.witness.key(s)]=[7,"city",side]
		if s.witness.key(s) in [672,673,676,677]:
			s.signal_event(goal[0],goal[1],response)
			check(s.count==previous,"no credit for crossing a doorway, killing a guard or opening the grate")
			var job:int=s.witness.key(s)
			s.witness.history[job]=[goal[1],{672:"castle",673:"cellar",676:"city",677:"dungeon"}[job],side]
		if s.witness.key(s) in [668,669]:
			s.signal_event(goal[0],goal[1],response)
			check(s.count==previous,"the grille and chest alone cannot lift the slab")
			s.witness.history[s.witness.key(s)]=[16,"dungeon",side]
		if s.witness.key(s) in [656,657,660,661,664,665]:
			s.signal_event(goal[0],goal[1],response)
			check(s.count==previous,"no credit for an unworked site in the First City")
			var place:String={656:"house",657:"house",660:"temple",661:"market",664:"city",665:"cellar"}[s.witness.key(s)]
			s.witness.history[s.witness.key(s)]=[16,place,side]
		if s.witness.key(s)==653:
			s.signal_event(goal[0],goal[1],response)
			check(s.count==previous,"meeting alone cannot resolve the quench")
			s.witness.history[653]=[10,"city",side]
		if s.witness.key(s) in [649,652]:
			s.signal_event(goal[0],goal[1],response)
			check(s.count==previous,"neither a gate nor a forge visit can finish the work")
			s.witness.history[s.witness.key(s)]=[10,"dungeon" if s.tracing else "forge",side]
		if s.witness.key(s) in [644,645]:
			s.signal_event(goal[0],goal[1],response)
			check(s.count==previous,"neither a chest nor the stairs can free the clasp")
			s.witness.history[s.witness.key(s)]=[10,"dungeon",side]
		if s.witness.key(s) in [637,640]:
			s.signal_event(goal[0],goal[1],response)
			check(s.count==previous,"gate or district entry cannot operate the cable")
			s.witness.history[s.witness.key(s)]=[32,"dungeon" if s.tracing else "city",side]
		if s.current()==158 and s.tracing:
			s.signal_event(goal[0],goal[1],response)
			check(s.count==previous,"entering the forge cannot place an order")
			s.witness.history[633]=[10,"forge",side]
		if s.current()==157 and s.witness.key(s) in [628,629]:
			s.signal_event(goal[0],goal[1],response)
			check(s.count==previous and s.needed()==1 and not s.assisted(),"an ordinary lever or harvest never divides water")
			s.witness.history[s.witness.key(s)]=[10,"city" if s.tracing else "dungeon",side]
		if s.current()==156:
			s.signal_event(goal[0],goal[1],response)
			check(s.count==previous,"ordinary loot and visiting the market cannot deliver collars")
			s.witness.history[s.witness.key(s)]=[3,"market" if s.tracing else "dungeon",side]
		if s.current()==155 and (s.tracing or s.witness.Snare.applies(s)):
			s.signal_event(goal[0],goal[1],response)
			check(s.count==previous,"a patrol or landmark cannot resolve the snare")
			s.witness.history[s.witness.key(s)]=[3,"city",side]
		if s.current()==154:
			check(s.tracing and s.witness.key(s)==617 and s.needed()==1 and not s.assisted(),"one unassisted investigation")
			check(goal==["dungeon",3,"0"],"Lost City floor")
			s.signal_event("chest",3,"")
			s.signal_event(goal[0],goal[1],response)
			check(s.count==previous and not s.ready(),"ordinary loot and entry prove nothing")
			s.witness.history[617]=[3,"dungeon",side]
		if s.current()==153:
			s.signal_event(goal[0],goal[1],response)
			check(s.count==previous,"neither speaking nor entering the ditch resolves the lead")
			s.witness.history[s.witness.key(s)]=[2,"dungeon" if s.tracing else "city",side]
		if s.current()==152 and s.tracing:
			s.signal_event("secret",2,"")
			s.signal_event("dungeon",2,"0")
			check(s.count==previous,"the secret and entry cannot move the spearmen")
			s.witness.history[609]=[2,"dungeon",side]
		if s.current()==152 and not s.oath and not s.tracing:
			s.signal_event("landmark",2,"")
			check(s.count==previous,"a visit is not a battle plan")
			s.witness.history[608]=[2,"city",side]
		if s.current()==151 and not s.tracing and not s.oath:
			s.signal_event("siege",2,"defend")
			check(s.count==previous,"a different siege cannot move the relief crew")
			s.witness.history[604]=[2,"city",side]
		if s.current()==151 and s.tracing:
			s.signal_event("kill",2,"")
			s.signal_event("dungeon",2,"0")
			check(s.count==previous,"a kill or entrance cannot aim the flash")
			s.witness.history[605]=[2,"dungeon",side]
		if s.current()==150 and not s.oath:
			s.signal_event(goal[0],goal[1],response)
			check(s.count==previous,"entering the crypt or the square cannot change the past")
			s.witness.history[s.witness.key(s)]=[20,"city" if s.tracing else "dungeon",side]
		if s.current()==149 and not s.oath:
			s.signal_event(goal[0],goal[1],response)
			check(s.count==previous,"neither arrival nor the hidden passage can make a seal")
			s.witness.history[s.witness.key(s)]=[33,"dungeon" if s.tracing else "city",side]
		if s.current()==143 and not s.oath:
			s.signal_event(goal[0],goal[1],response)
			check(s.count==previous,"a chest or an arrival cannot deliver the plan")
			s.witness.history[s.witness.key(s)]=[33,"dungeon",0]
		if s.current()==142 and not s.oath:
			s.signal_event(goal[0],goal[1],response)
			check(s.count==previous,"a lever or an arrival cannot extract the guest")
			s.witness.history[s.witness.key(s)]=[18,"forge" if s.tracing else "dungeon",0]
		if s.current()==141 and s.tracing:
			s.signal_event("room",18,"house")
			check(s.count==previous,"a doorstep alone cannot bear the injured man's weight")
			s.witness.history[s.witness.Crutch.KEY]=[18,"house",0]
		if s.current()==138 and goal[0]=="room":
			s.signal_event("room",18,"inn")
			check(s.count==previous,"a visit alone cannot move the key")
			s.witness.history[s.witness.Keyring.KEY]=[18,"inn",0]
		if s.current()==140 and (s.tracing or s.witness.Loom.applies(s)):
			s.signal_event(goal[0],goal[1],response)
			check(s.count==previous,"a patrol or a lever cannot release the net")
			s.witness.history[s.witness.key(s)]=[18,"dungeon" if s.tracing else "city",0]
		if s.current()==137:
			s.signal_event(goal[0],goal[1],response)
			check(s.count==previous,"ordinary kills or loot cannot resolve the ambush")
			s.witness.history[s.witness.key(s)]=[18,"dungeon" if s.tracing else "city",0]
		if s.current()==136:
			s.signal_event(goal[0],goal[1],response)
			check(s.count==previous,"arrival cannot accept the oath or disarm the guards")
			s.witness.history[s.witness.key(s)]=[12,"temple" if s.tracing else "city",0]
		if s.current()==135 and goal[0]=="room":
			s.signal_event(goal[0],goal[1],response)
			s.signal_event("gather",12,"")
			check(s.count==previous,"the drive and separator require physical work")
			s.witness.history[s.witness.key(s)]=[12,response,int(response=="cellar")]
		if s.tracing and s.current() in [133,134]:
			s.signal_event(goal[0],goal[1],response)
			s.signal_event("kill",30,"")
			check(s.count==previous,"arrival or an unrelated kill cannot adjust the key or the window")
			s.witness.history[s.witness.key(s)]=[30,response,0]
		if s.witness.Order133.live(s) and goal[0]=="dungeon":
			s.signal_event(goal[0],goal[1],response)
			check(s.count==previous,"entering Inferno does not release Vasilek")
			s.witness.history[s.witness.Order133.RECORD]=[30,"dungeon",0]
		if s.witness.Echo130.live(s) and goal[0]=="dungeon":
			s.signal_event(goal[0],goal[1],response)
			check(s.count==previous,"entering Arha is not a survey of resonators")
			s.witness.history[s.witness.Echo130.RECORD]=[13,"dungeon",0]
		if s.witness.Bear129.live(s) and goal[0]=="boss":
			var bear=s.witness.Bear129
			s.signal_event(goal[0],goal[1],response)
			check(s.count==previous and s.witness.progress.has(bear.LOG),"the guardian cannot open the iron clasp")
			s.witness.history[bear.LOG]=[bear.REGION,"dungeon",0]
		if s.witness.Ring118.live(s) and goal[0]=="boss":
			var ring=s.witness.Ring118
			s.signal_event(goal[0],goal[1],response)
			check(s.count==previous and s.witness.progress.has(ring.RECORD),"the keeper cannot restore the ring by himself")
			s.witness.history[ring.RECORD]=[ring.REGION,"dungeon",0]
		if s.current()==78 and goal[0]=="boss":
			s.signal_event(goal[0],goal[1],response)
			check(s.count==previous and s.witness.progress.has(s.witness.Clutch78.KEY),"keeper alone does not secure the eggs")
			s.witness.history[s.witness.Clutch78.KEY]=[13,"dungeon",0]
		if s.witness.Well84.live(s) and not s.witness.history.has(s.witness.Well84.KEY):
			s.signal_event(goal[0],goal[1],response)
			check(s.count==previous,"ordinary gatherings cannot fill the skins")
			s.witness.history[s.witness.Well84.KEY]=[7,"city",0]
		if s.witness.Mirror109.live(s):
			s.signal_event(goal[0],goal[1],response)
			check(s.count==previous,"the armor exchange requires seeing both parts")
			s.witness.progress[s.witness.Mirror109.CASTLE]=3
		if s.witness.Hearth132.trace(s):
			s.signal_event(goal[0],goal[1],response)
			check(s.count==previous,"the monument alone does not identify the ember")
			s.witness.history[s.witness.Hearth132.COAL]=[13,"city",0]
		if s.witness.Shadow127.live(s):
			s.signal_event(goal[0],goal[1],response)
			check(s.count==previous,"the monument cannot compare the shadows alone")
			s.witness.history[s.witness.Shadow127.KEY]=[31,"city",0]
		if s.witness.Breach114.tracing(s):
			s.signal_event(goal[0],goal[1],response)
			check(s.count==previous,"entering the square does not explain the breach")
			s.witness.history[s.witness.Breach114.ASH]=[0,"city",0]
		if s.plaza.Clay86.tracing(s):s.witness.progress[s.plaza.Clay86.TRACE]=1
		if s.fittings.Exit117.live(s):
			s.signal_event(goal[0],goal[1],response)
			check(s.count==previous,"a regular road kill cannot clear the escape route")
			response=s.fittings.Exit117.TITLES[s.fittings.Exit117.side(s)]
		if s.fittings.Nerve106.live(s):
			s.signal_event(goal[0],goal[1],response)
			check(s.count==previous,"the nerve patrol must be encountered in the correct location")
			response=s.fittings.Nerve106.TITLES[s.fittings.Nerve106.hand(s)]
		if s.fittings.Spiral104.live(s):
			s.signal_event(goal[0],goal[1],response)
			check(s.count==previous,"unrelated kills cannot clear Zena's route")
			response=s.fittings.Spiral104.TITLES[s.fittings.Spiral104.side(s)]
		if s.witness.Palms80.tracing(s):
			var marble=s.witness.Palms80
			response="marble80_cool"
			for stage in [0,1,2,3,5]:
				s.witness.progress[marble.TRACE]=stage
				s.signal_event(goal[0],goal[1],response)
				check(s.count==previous and marble.tools(s)==stage,"cooling needs water and an impression")
			s.witness.progress[marble.TRACE]=7
			s.signal_event(goal[0],goal[1],"")
			s.signal_event(goal[0],-1,response)
			check(s.count==previous and marble.tools(s)==7,"a landmark or a foreign spring cannot spend the impression")
			s.signal_event(goal[0],goal[1],response)
			check(s.ready() and not s.witness.progress.has(marble.TRACE),"cooling frees the piece and consumes the imprint")
			return
		if s.plaza.Formation81.tracing(s):
			s.signal_event(goal[0],goal[1],response)
			check(s.count==previous,"ordinary kills cannot clear a statue passage")
			# Match cross(): only the first prop and the crossing emit events.
			# Without a saved shadow the first hit looks like an old patrol.
			var guard=s.plaza.Formation81
			var first:int=guard.first(s)
			if previous==0:
				response=guard.route(s)
				check(response==guard.POSTS[first] and guard.phase(s)==0,"shadow starts at the chosen prop")
				s.witness.progress[guard.SHADOW]=1
			else:
				check(guard.phase(s)==1 and guard.route(s)==guard.POSTS[1-first],"other prop after reload")
				s.witness.progress[guard.SHADOW]=2
				response=guard.route(s)
				check(response==guard.POSTS[2] and not s.ready(),"holding the blades is not crossing")
				s.witness.progress.erase(guard.SHADOW)
		if s.witness.Wedge96.tracing(s):
			s.signal_event(goal[0],goal[1],response)
			check(s.count==previous,"a normal patrol cannot identify a false standard")
			response=s.witness.Wedge96.STANDARDS[previous]
		if s.witness.Courier98.tracing(s):
			s.signal_event(goal[0],goal[1],response)
			check(s.count==previous,"unrelated gatherings cannot trace the courier")
			var mail=s.witness.Courier98
			response=mail.SITES[1-side]
			s.signal_event("gather",mail.REGION,response)
			check(s.count==previous,"the stand alone cannot dispatch a familiar")
			s.witness.progress[mail.KEY]=(mail.SEWN if not side else mail.WRAPPED) if previous else (1<<(1-side))
		if s.witness.Bear129.bees(s):
			s.signal_event(goal[0],goal[1],response)
			check(s.count==previous,"random ingredients do not replace the Arha honey")
			response=s.witness.Bear129.HIVES[previous]
		if s.witness.Vein128.live(s):
			s.signal_event(goal[0],goal[1],response)
			check(s.count==previous,"unrelated minerals do not classify the Arha vein")
			response=s.witness.Vein128.SITES[previous]
		if s.witness.Span99.live(s):
			s.signal_event(goal[0],goal[1],response)
			check(s.count==previous,"ordinary gatherings cannot measure the span")
			var span=s.witness.Span99
			s.witness.progress[span.KEY]=3
			response=span.SITES[1]
		if s.plaza.Border103.live(s):
			s.signal_event(goal[0],goal[1],response)
			check(s.count==previous,"the map needs two survey points")
			s.witness.progress[s.plaza.Border103.KEY]=3
		if s.plaza.Clay86.live(s):
			s.signal_event(goal[0],goal[1],response)
			check(s.count==previous,"a visit does not prove the clay sample")
			var clay=s.plaza.Clay86
			s.witness.history[clay.KEY]=[clay.REGION,"city",0]
		if s.plaza.Gates102.live(s):
			s.signal_event(goal[0],goal[1],response)
			check(s.count==previous,"the landmark alone cannot resolve the approach")
			var gates=s.plaza.Gates102
			s.witness.history[gates.KEY]=[gates.REGION,"city",0]
		if s.witness.Stamp90.live(s):
			s.signal_event(goal[0],goal[1],response)
			check(s.count==previous,"ordinary ore cannot advance the samples")
			var stamp=s.witness.Stamp90
			s.witness.progress[stamp.WORK]=3
			s.signal_event(goal[0],goal[1],stamp.SITES[0])
			check(s.count==previous,"both samples still need a use in the world")
			s.witness.progress[stamp.WORK]=3|stamp.FINISHED|(stamp.PRESERVE if not side else 0)
			response=stamp.SITES[1-side]
		if s.witness.Mirror75.ash(s):
			s.signal_event(goal[0],goal[1],response)
			check(s.count==previous,"ordinary gathering cannot coat the shield")
			var ash=s.witness.Mirror75
			s.witness.progress[ash.MAT]=ash.mask(s)|(1<<previous)
			response=ash.SAMPLES[previous]
		s.signal_event(goal[0],goal[1],s.witness.Rain85.MAT_SITES[previous] if s.witness.Rain85.tracing(s) else response)

func complete_primary(side:int):
	for t in 16:
		if s.receipt:return
		var e:Array=s.encounter()
		var pick:int=side if e[0] in ["vow","deed"] else (0 if e[0]=="read" else s.trials.hint(e,s.state))
		s.command("saga_pick"+str(pick))
	check(s.receipt,"primary puzzle")

func run_campaign(side:int):
	var names:={}
	for i in s.TOTAL:
		if s.view=="shelf":s.command("saga_play")
		check(i==s.current() and s.active and not s.tracing,"active primary")
		var lead:Array=s.lead(i)
		check(lead.size()==5 and not names.has(lead[1]) and lead[3]!=lead[4],"unique authored choice")
		names[lead[1]]=true
		var primary:Array=s.goal()
		var task:Array=s.trace_goal(i)
		check(task!=primary and task[1]==primary[1],"separate target")
		check(task[0] in ["room","meet","secret","chest","kill","gather","landmark","dungeon"],"routable goal")
		if side==0:
			for attempt in 4:
				if s.ready():break
				step_objective(1-side)
			if s.encounter()[0]=="runes":s.command("saga_pick"+str(s.trials.hint(s.encounter(),s.state)))
		if i==Reserve.ID:check(task[0]=="landmark","separate seal at the monument")
		if i==Price.ID:check(task[0]=="meet","separate testimony by Orkus")
		var saved:Array=[s.state,s.count,s.ready()]
		s.command("saga_trace")
		check(s.tracing and s.goal()==task and not s.ready(),"switch to lead")
		s.command("saga_care")
		s.command("saga_pick0")
		check(s.decision==-1 and not s.receipt,"no early decision")
		for j in s.needed():
			step_objective(side if i in [168,177,182] else 1-side)
			if not s.ready():resume()
		check(s.ready(),"found lead")
		if i==Reserve.ID:
			check(s.witness.history.get(Reserve.RECORD)==([Reserve.REGION,"dungeon",1] if side==0 else null),"the seal cannot issue or replace the order")
		if i==Price.ID:
			check(Price.state(s)==(15 if side==0 else 0),"testimony cannot sign or erase a receipt")
		if i==Tackle.ID:
			check(not s.witness.history.has(s.witness.Ladder.KEY),"the lead cannot decide the siege")
		s.command("saga_trace")
		check([s.state,s.count,s.ready()]==saved,"independent progress")
		s.command("saga_trace")
		resume()
		if i==Tackle.ID:check(s.witness.history.get(Tackle.KEY)==[Tackle.REGION,"city",1-side],"field evidence survives reload before the decision")
		s.command("saga_care" if side==0 else "saga_watch")
		s.command("saga_trace")
		check(s.decision==side and not s.tracing,"lock answer")
		resume()
		for attempt in 4:
			if s.ready():break
			step_objective(1-side)
		if i==154:check(s.encounter()[0]=="read" and s.witness.history.get(616)==[3,"city",1-side],"field report replaces the rune puzzle")
		complete_primary(side)
		if not s.receipt:return
		if i==154:
			resume()
			check(s.answers[i]==-1 and s.witness.history.get(616)==[3,"city",1-side] and s.witness.history.get(617)==[3,"dungeon",1-side],"both results survive the opposite vote")
		check(s.traces.get(i,-1)==side and s.answers.size()==i+1,"durable choice")
		check(game.grants==(i+1 if side==0 else s.TOTAL),"no replay loot")
		if i%30==29:resume()
		s.command("saga_next")
	check(s.finished() and s.traces.size()==270 and s.votes(side)>270,"book ending")
	check(s.ending()==("Хранитель имён" if side==0 else "Картограф миров"),"ending")
	check(game.items[1]==270 and game.items[0]==0,"single deferred material")

func prepare(i:int):
	s.fresh()
	for n in i:s.answers.append(0 if s.scene(n)[0]=="vow" else -1)
	s.active=true
	s.paid=i
	s._prepare()
	s.open()

func edge_cases():
	var guard=s.plaza.Formation81
	prepare(guard.ID)
	s.command("saga_trace")
	var patrol:=ConfigFile.new()
	s.write(patrol)
	patrol.set_value("saga","trace_count",1)
	s.read_save(patrol)
	check(s.tracing and not s.ready() and guard.phase(s)==1,"unassisted old patrol keeps one step")
	patrol.set_value("saga","traces",{80:1})
	s.read_save(patrol)
	check(s.tracing and s.ready() and s.decision==-1,"assisted old patrol can choose a side")
	for side in 2:
		patrol.set_value("saga","decision",side)
		s.read_save(patrol)
		check(s.decision==side and not s.tracing and s.trace_count==2,"keep signed patrol decision")
	patrol.set_value("saga","decision",-1)
	for stage in [1,2]:
		patrol.set_value("saga","work34",{guard.SHADOW:stage})
		s.read_save(patrol)
		check(s.tracing and not s.ready() and s.trace_count==1 and guard.phase(s)==stage,"allies cannot open a live guard passage")

	prepare(Sprout.ID)
	var old_garden:=ConfigFile.new()
	s.write(old_garden)
	old_garden.set_value("saga","count",2)
	old_garden.set_value("saga","work34",{Sprout.KEY:5})
	old_garden.set_value("saga","ledger34",{Sprout.KEY:[18,"city",1]})
	s.read_save(old_garden)
	check(s.ready() and Sprout.stage(s)==0 and not s.witness.history.has(Sprout.KEY),"keep completed legacy harvest, reject contradictory garden and foreign record")

	prepare(Tackle.ID)
	s.command("saga_trace")
	var old_ladder:=ConfigFile.new()
	s.write(old_ladder)
	old_ladder.set_value("saga","trace_count",1)
	s.read_save(old_ladder)
	check(s.tracing and not s.ready() and s.trace_count==0,"a legacy patrol cannot resolve the ladder")
	for side in 2:
		old_ladder.set_value("saga","trace_count",2)
		old_ladder.set_value("saga","decision",side)
		s.read_save(old_ladder)
		check(s.decision==side and not s.tracing and not s.witness.history.has(Tackle.KEY),"keep the signed decision without inventing a field action")
	prepare(135)
	s.command("saga_trace")
	var oil:=ConfigFile.new()
	s.write(oil)
	oil.set_value("saga","trace_count",2)
	oil.set_value("saga","work34",{540:4,541:3,542:3,544:7,545:5})
	oil.set_value("saga","ledger34",{540:[12,"market",0],541:[12,"forge",0],542:[12,"house",1],544:[12,"temple",1],545:[12,"city",0]})
	s.read_save(oil)
	check(s.tracing and not s.ready() and s.witness.history.is_empty() and s.witness.progress.is_empty(),"reject stale gatherings and mismatched stations")
	prepare(133)
	s.command("saga_trace")
	var old_vice:=ConfigFile.new()
	s.write(old_vice)
	old_vice.set_value("saga","trace_count",1)
	s.read_save(old_vice)
	check(s.tracing and not s.ready() and s.trace_count==0,"a former patrol kill cannot free the spare key")
	s.signal_event("room",30,"forge")
	check(not s.ready(),"reaching the forge cannot release the spring")
	for side in 2:
		old_vice.set_value("saga","trace_count",2)
		old_vice.set_value("saga","decision",side)
		s.read_save(old_vice)
		check(s.decision==side and not s.tracing,"keep committed patrol response")
	prepare(134)
	s.command("saga_trace")
	s.signal_event("room",30,"castle")
	check(not s.ready(),"entering the castle cannot separate the shadows")
	prepare(10)
	step_objective()
	s.command("saga_scout")
	step_objective()
	s.command("saga_pick"+str(s.trials.hint(s.encounter(),s.state)))
	s.command("saga_trace")
	resume()
	s.command("saga_trace")
	check(s.scout==2 and s.state==1 and s.count==1,"paused scout dispatch")
	prepare(3)
	s.traces[0]=0
	check(s.needed()==1,"residents help")
	prepare(7)
	s.traces[0]=1
	check(s.needed()==2,"aid expired")
	s.traces[6]=1
	check(s.needed()==1,"watch helps")
	prepare(s.WINGS)
	check(Book.CHAPTERS[s.current()][0]=="Путь для крыльев","dragon index")
	game.expedition.rescued=true
	s.command("saga_trace")
	check(s.ready(),"earlier rescue")
	prepare(s.RIFT)
	s.command("saga_trace")
	s.signal_event("expedition",0,"cache")
	check(s.ready(),"expedition credit")
	prepare(17)
	var cfg:=ConfigFile.new()
	s.write(cfg)
	for k in ["tracing","trace_count","traces","decision"]:cfg.erase_section_key("saga",k)
	s.read_save(cfg)
	check(s.current()==17 and s.decision==-1 and not s.tracing and s.traces.is_empty(),"old saves")
	cfg.set_value("saga","traces",{0:9,1:0,18:1,"str":0})
	cfg.set_value("saga","trace_count",-10)
	cfg.set_value("saga","decision",1)
	s.read_save(cfg)
	check(s.traces=={1:0} and s.decision==-1 and s.trace_count==0,"malformed choices")

# Optional integration pass through the production scene, including real city
# walks and dungeon switches. Set STORY15_ROUTES=1 to enable this slower pass.
func walk_to_goal():
	for frame in 780:
		if game.locals.trail.is_empty() or game.page!="":return
		game.step(1./30.)

func outdoor(task:Array):
	var w=game.wild
	check(w.active and w.region(w.pos())==task[1],"outdoor region")
	for j in s.needed():
		if s.ready():return
		if j>0:
			s.open()
			game.command("saga_go")
		for step in 700:
			game.step(1./30.)
			if w.harvest.active():
				if absf(w.harvest.cursor()-w.harvest.center)<.035:game.command("harvest_hit")
			for f in game.foes:
				if not f.dead and f.active:game.damage_foe(f,999999.,Vector2.RIGHT)
			if s.count>j or (w.travel_target==null and not w.harvest.active()):break

func check_live():
	game=load("res://world.tscn").instantiate()
	game.save_path="user://story15_live_%d.cfg"%Time.get_ticks_usec()
	game.muted=true
	root.add_child(game)
	game.set_process(false)
	game.set_physics_process(false)
	game.sound.set_enabled(false)
	game.draft.preset()
	game.command("enter")
	s=game.saga
	var turns:={}
	for i in s.TOTAL:
		game.panel("")
		for f in game.foes:f.active=false
		game.hp=game.max_hp
		game.potions=5
		game.invulnerable=900.
		prepare(i)
		s.command("saga_trace")
		var task:Array=s.goal()
		var kind:String=task[0]
		turns[kind]=turns.get(kind,0)+1
		var l=game.locals
		if kind in l.FIELD_GOALS:game.wild.enter(game.wild.center(task[1])+game.wild.START,true)
		elif kind in l.CAVE_GOALS:l.enter(task[1],"dungeon")
		else:l.enter(task[1],"city")
		if not s.ready():
			if kind in ["secret","chest"]:
				for f in game.foes:
					if not f.dead:game.damage_foe(f,999999.,Vector2.RIGHT)
			var here:Vector3=game.hero.position
			s.open()
			game.command("saga_go")
			check(game.hero.position==here,"trace starts in place")
			if kind in l.FIELD_GOALS:outdoor(task)
			else:
				walk_to_goal()
				check(not s.ready() and l.nearest()==l.saga_site(),"trace needs action")
				game.command("nearby")
		check(s.ready(),"incomplete "+str(task)+" in "+str(game.locals.kind))
		await process_frame
	game.queue_free()
	await process_frame
	print("Story15 routes | ",turns," ",checks," checks, ",errors," failures")
	quit(int(errors>0))

func _initialize():
	if OS.get_environment("STORY15_ROUTES")=="1":
		OS.set_environment("ECHO_QA","1")
		call_deferred("check_live")
		return
	game=Reader.new()
	game.locals.setup(game)
	s=game.saga
	s.setup(game)
	s.open()
	for b in 9:check(Book.TRAILS[b].size()==30,"book index coverage")
	run_campaign(0)
	s.command("saga_repeat")
	s.command("saga_again")
	run_campaign(1)
	edge_cases()
	print("Story15 | 270 leads, 540 decisions, ",checks," checks, ",errors," failures")
	s.g=null
	quit(int(errors>0))
