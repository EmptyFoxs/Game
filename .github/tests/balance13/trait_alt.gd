extends SceneTree

# Fixed opportunity test of six passives per job in Echo of Drumir 0.13.0.
# All three classes reach a stationary target at 1.5 m and get eight chains.
# No foe AI, terrain, flanking, gear, consumables, gifts, pressure or push.
var g
var p
var f
var path:="user://passive-22-"+str(Time.get_ticks_usec())+".cfg"
const STEP=.05
var out
var count:=0

func _initialize():
	OS.set_environment("ECHO_QA","1")
	call_deferred("run")
func run():
	g=load("res://world.tscn").instantiate()
	g.save_path=path
	root.add_child(g)
	g.set_process(false)
	g.set_physics_process(false)
	g.sound.set_enabled(false)
	p=g.paths
	await process_frame
	g.command("enter")
	out=FileAccess.open(OS.get_cmdline_user_args()[0],FileAccess.WRITE)
	out.store_csv_line(PackedStringArray(["Враг","Класс","Ветка","Пассивная 1","Пассивная 2","Урон за 20 с","Остаток ОЗ","Остаток маны","Умение 1","Умение 2","Порох","Слабые заряды"]),";")
	for job in 3:
		g.build.job=job
		g.build.race=1
		g.build.preset()
		g.town.data.xp=2490
		g.quest_taken=true
		g.spawn_stage(1)
		g.panel("")
		g.hero.position=Vector3.ZERO
		f=g.foes[0]
		for n in range(1,g.foes.size()):g.foes[n].dead=true
		f.node.position=Vector3(0,0,1.5)
		assert(g.town.level()==22 and abs(g.weapon_bonus-1.407)<.00001)
		print("job ",job," hp ",g.max_hp," mana ",g.max_mana," gift ",g.gift," stats ",g.build.stats)
		for group in 2:
			for branch in 4:
				probe(job,branch,group,[-1,-1])
				for a in 5:
					for b in range(a+1,6):probe(job,branch,group,[a,b])
				await process_frame
	out.close()
	print("PASS ",count)
	g.free()
	DirAccess.remove_absolute(ProjectSettings.globalize_path(path))
	quit()
func probe(job:int,branch:int,group:int,traits:Array):
	p.fresh()
	p.selected=branch
	p.points[branch]=[5,5,5]
	p.traits[branch]=traits
	var desired:Array=[[1,22],[25,26],[11,29]][job]
	for n in 10:
		var idx:=desired.find(p.id_for(n))
		if idx>=0:p.loadout[branch][idx]=n
	assert(p.skill_id(0)==desired[0] and p.skill_id(1)==desired[1])
	g.hp=g.max_hp*.34
	g.mana=g.max_mana
	g.counter_time=0.
	g.cooldown.fill(0.)
	g.invulnerable=0.
	g.powder_cd=0.
	g.state="idle"
	f.kind="boss" if group==0 else "knight"
	f.hp=1000000.
	f.maximum=f.hp
	f.pressure=0.
	f.brace=100.
	f.wind=0.
	f.stun=0.
	var casts:=[0,0]
	var powder:=0
	var weak_hits:=0
	for k in 400:
		var j:=k%50
		if k>0:
			g.cooldown[2]=maxf(0.,g.cooldown[2]-STEP)
			g.cooldown[3]=maxf(0.,g.cooldown[3]-STEP)
			g.counter_time=maxf(0.,g.counter_time-STEP)
			g.powder_cd=maxf(0.,g.powder_cd-STEP)
			g.mana=minf(g.max_mana,g.mana+STEP*(2+g.build.stats[3]+(p.rank(2) if p.active()==p.STORM else 0)))
			g.hp=minf(g.max_hp,g.hp+STEP*.1*g.build.stats[3])
			f.stun=maxf(0.,f.stun-STEP)
			p.tick(STEP)
		for s in [1,0]:
			if p.cd[s]<=0. and g.mana>=p.cost(s) and p.cast(s):casts[s]+=1
		if job==2 and g.powder_cd<=0.:
			g.powder_cd=7.
			powder+=1
			g.damage_foe(f,p.powder_damage(67.),Vector2.DOWN,true)
			if group==1:f.stun=maxf(f.stun,.67)+(1. if p.active()==p.DEMOLITION else 0.)
		if j in [4,16,28]:
			var chain:int=[4,16,28].find(j)
			if job==1:
				var weak:bool=g.mana<g.SPELL_COST
				if weak:weak_hits+=1
				else:g.mana-=g.SPELL_COST
				bolt(chain,false,weak)
			else:
				f.wind=.1 if group==1 and chain==0 and f.stun<=0. else 0.
				var base:float=([32.,35.,54.] if job==0 else [26.,28.,41.])[chain]
				var damage:float=p.blade_damage(f,chain,false,base*g.build.damage(false))
				g.damage_foe(f,damage,Vector2.DOWN,chain==2)
				p.stagger(f,chain,false)
				f.wind=0.
		if group==1:
			if job==1 and k%240 in [64,76,88] and k<360:bolt([64,76,88].find(k%240),true,false)
			if k in [37,277]:
				if job==0:
					g.cooldown[2]=.8
					g.state="block"
					g.invulnerable=0.
					g.face=Vector2.DOWN
					g.phase=.10
					g.take_hit(25.,f)
					g.state="idle"
				elif job==2:
					g.counter_time=2.2
					p.instinct.dodge(p)
			if k in [45,170,295]:p.instinct.kill(p)
		if k in [41,141,241,341]:
			g.invulnerable=0.
			g.take_hit(25.,null)
		g.floating.clear()
		g.effects.clear()
	var row=PackedStringArray(["Главарь" if group==0 else "Обычный",g.build.JOBS[job],p.title()])
	for trait_index in traits:row.append(p.TRAITS[p.trait_id(trait_index)][0] if trait_index>=0 else "—")
	row.append_array(PackedStringArray([str(int(f.maximum-f.hp)),("%.2f"%g.hp).replace(".",","),("%.2f"%g.mana).replace(".",","),str(casts[0]),str(casts[1]),str(powder),str(weak_hits)]))
	out.store_csv_line(row,";")
	count+=1

func bolt(chain:int,echo:bool,weak:bool):
	var raw:float=(16. if weak else (46. if chain==2 else 32.))*g.build.damage(true)*(.72 if echo else 1.)
	var damage:float=p.instinct.bolt_power(p,f,p.bolt_damage(raw,echo),echo,weak)
	g.damage_foe(f,damage,Vector2.DOWN,not weak and chain==2)
	p.on_bolt(f,damage,echo,weak)
