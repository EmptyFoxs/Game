extends SceneTree
## Resolve the old expedition recipes with the same living / echo / fork
## dispatch as the game. Synthetic states are NOT playthroughs.
const Trail=preload("res://chronicle/trail.gd")
const FILE="../docs/drumir-0.34/Patterns34.md"
const LIGHTS=["beacon","lights"]
const GUIDE=["escort","walk"]
var problems:=[]
var samples:=0
var risks:=[[],[]]
var floors:=[[],[]]
var rows:=PackedStringArray()

func probe(t,i:int):
	var signatures:={}
	var min_count:=[100,100]
	var max_count:=[0,0]
	var codes:=[[],[]]
	var options:=3 if i==t.forge32.LAST else 2
	t.route=0 if i<36 else 1+(i-36)/4
	t.index=i
	for before in 2:
		for alt in options:
			for setting in 12:
				t.decisions.clear()
				for j in i:t.decisions[j]=before
				t.decisions[i]=alt
				t.living.lead=1+setting%3
				t.living.trial=1+(setting/3)%2
				t.living.drainage=1+setting%2
				t.living.oath=1+(setting/2)%2
				t.living.clues={1:1+(setting/3)%2,9:1+setting%2}
				t.imprint.lamp.copied=bool(setting%2)
				t.imprint.lamp.custody=setting%4
				t.imprint.coin=setting%4
				t.imprint.identified=bool(setting%2)
				t.ford.route=setting%3
				t.ford.bell=setting%3
				t.house.owner=setting%4
				t.name27.signed_name=bool((setting/2)%2)
				t.name27.proof=127 if setting%2 else 0
				t.name27.assistance=[0,1,2,4][(setting/2)%4]
				t.forge32.pending=true
				t.frost32.pending=true
				var seq:=PackedStringArray()
				var counts:=[0,0]
				for step in t.parts():
					t.step=step
					var kind:String=t.resolve_stage()
					seq.append(kind)
					if kind in ["echo","fork",""]:problems.append([i,step,kind])
					for k in 2:
						if kind in [LIGHTS,GUIDE][k]:
							counts[k]+=1
							if kind not in codes[k]:codes[k].append(kind)
				samples+=1
				signatures["/".join(seq)]=true
				for k in 2:
					min_count[k]=mini(min_count[k],counts[k])
					max_count[k]=maxi(max_count[k],counts[k])
	var row:="| %d | %s | %d | "%[i+1,t.Story.JOURNEYS[i].name,signatures.size()]
	for k in 2:
		if max_count[k]>0:risks[k].append(i+1)
		if min_count[k]>0:floors[k].append(i+1)
		row+=("—" if max_count[k]==0 else str(min_count[k])+"–"+str(max_count[k])+" · "+", ".join(codes[k]))+" | "
	rows.append(row.strip_edges())

func _initialize():
	var t=Trail.new()
	for i in t.TOTAL:probe(t,i)
	var head:=PackedStringArray([
		"# Где в вылазках повторяются фонари", "",
		"[План 48 глав](Missions34.md) · [Отдельная сага](Saga34.md) · [Расчёт](../../.github/checks/patterns34.gd) · [Механика](../../drumir-src/chronicle/trail.gd)", "",
		"Проверка прежнего пути через вход. Три точки зажигания объединяют lights и beacon. Сопровождение объединяет escort и walk, для которых игра создаёт одну модель фонаря. Отдельные улики, свет у входа и освещение улиц не учитываются.",
		"",
		"Godot развернул %d наборов условий для %d глав через resolve_stage, включая отголоски и решения. В каждой главе перебраны ответы героя, два набора прошлых решений и двенадцать сочетаний улик и последствий. В кузне учтён третий ответ. Состояния синтетические. Некоторые сочетания могут быть недоступны при игре."%[samples,t.TOTAL],
		"",
		"В столбцах дано число этапов на главу от минимума до максимума в этой выборке. Ноль в начале диапазона показывает вариант без данного этапа. Прочерк означает, что этап не встретился. Сначала проверять главы с положительным минимумом. Количество схем учитывает разный порядок действий, в том числе однотипные перестановки. Новые ветки вне вылазок, включая «За завалом», проверяются своими маршрутами.",
		"",
		"- Огонь встречается в %d главах. Присутствует во всех проверенных вариантах глав %s."%[risks[0].size(),str(floors[0])],
		"- Сопровождение встречается в %d главах. Присутствует во всех проверенных вариантах глав %s."%[risks[1].size(),str(floors[1])],
		"",
		"| № | Глава | Схем | Три огня | Сопровождение |",
		"|---:|---|---:|---|---|"])
	head.append_array(rows)
	head.append("")
	var path:=ProjectSettings.globalize_path("res://").path_join(FILE).simplify_path()
	var txt:="\n".join(head)
	if rows.size()!=48 or not problems.is_empty():
		push_error("Bad chapter set "+str(problems.slice(0,3)))
		quit(1)
		return
	if OS.get_cmdline_user_args()==PackedStringArray(["--write"]):
		var out:=FileAccess.open(path,FileAccess.WRITE)
		out.store_string(txt)
		out.close()
	if not FileAccess.file_exists(path) or FileAccess.get_file_as_string(path)!=txt:
		push_error("Stale Patterns34.md")
		quit(1)
		return
	print("PATTERNS34 checked ",rows.size()," chapters ",samples," synthetic cases")
	quit()
