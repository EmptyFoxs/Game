extends "tail203.gd"

# Seed the chapter, then use the normal gate, town controls and saves.
func go():
	await start_frontier(203,tail203)

func start_frontier(id:int,play:Callable):
	var region:=35 if id in [244,245,246,247,248,249,250] else 17 if id==200 else 12 if id in [226,227,228,229,230,231,232] else 34 if id in [221,222,223,224,225,233,234,235,236,237,238,239,240,241,242,243,251,252,253,254,255,256] else 8 if id in [216,217,218,219,220] else 16 if id in [213,214,215] else 18 if id in [211,212] else 0 if id>=259 else 19 if id in [210,257,258] else 30 if id>=206 else 7
	root.disable_3d=true
	root.size=Vector2i(915,412)
	scene=load("res://world.tscn")
	for side in 2:
		save="user://frontier_%d_%d_%d.cfg"%[id,side,Time.get_ticks_usec()]
		await launch()
		for k in ["class1","next","next","enter","pause","settings16","settings16_reset","settings16_auto","quality","quality","shadows","settings16_back","zoom","zoom","zoom","resume"]:await press(k)
		if not failed.is_empty():break
		for n in id:g.saga.answers.append(side if g.saga.scene(n)[0]=="vow" else -1)
		g.saga.paid=id
		g.saga.witness.history[688]=[21,"dungeon",side]
		g.saga.witness.history[689]=[21,"forge",1-side]
		g.saga.witness.history[692]=[21,"dungeon",side]
		g.saga.witness.history[693]=[21,"dungeon",side]
		g.saga.witness.history[696]=[21,"city",side]
		g.saga.witness.history[697]=[21,"city",side]
		g.saga.witness.history[704]=[21,"city",side]
		g.saga.witness.history[705]=[21,"city",1-side]
		g.saga.witness.history[712]=[21,"city",side]
		g.saga.witness.history[713]=[21,"forge",side]
		g.saga.witness.history[700]=[21,"city",side]
		g.saga.witness.history[701]=[21,"dungeon",side]
		g.saga.witness.history[720]=[22,"forge",side]
		g.saga.witness.history[721]=[22,"dungeon",side]
		g.saga.witness.history[724]=[22,"city",side]
		g.saga.witness.history[725]=[22,"forge",side]
		g.saga.witness.history[600]=[20,"dungeon",g.saga.answers[150]]
		g.saga.witness.history[728]=[22,"market",side]
		g.saga.witness.history[729]=[22,"city",side]
		g.saga.witness.history[504]=[31,"cellar",0]
		g.saga.witness.history[509]=[31,"city",side]
		g.saga.witness.history[732]=[31,"city",side]
		g.saga.witness.history[733]=[31,"castle",side]
		g.saga.witness.history[736]=[31,"dungeon",side]
		g.saga.witness.history[737]=[31,"inn",side]
		g.saga.witness.history[740]=[31,"cellar",side]
		g.saga.witness.history[741]=[31,"city",side]
		g.saga.witness.history[744]=[25,"field",side]
		g.saga.witness.history[745]=[25,"house",side]
		g.saga.witness.history[748]=[25,"dungeon",side]
		g.saga.witness.history[749]=[25,"dungeon",1-side]
		g.saga.witness.history[752]=[25,"city",side]
		g.saga.witness.history[753]=[25,"field",side]
		g.saga.witness.history[756]=[35,"city",side]
		g.saga.witness.history[757]=[35,"dungeon",side]
		g.saga.witness.history[760]=[35,"city",side]
		g.saga.witness.history[761]=[35,"city",side]
		g.saga.witness.history[764]=[35,"inn",side]
		g.saga.witness.history[765]=[35,"house",side]
		g.saga.witness.history[768]=[35,"field",side]
		g.saga.witness.history[769]=[35,"city",side]
		g.saga.witness.history[772]=[35,"city",side]
		g.saga.witness.history[773]=[35,"temple",side]
		g.saga.witness.history[776]=[25,"dungeon",side]
		g.saga.witness.history[777]=[25,"dungeon",side]
		g.saga.witness.history[780]=[25,"city",side]
		g.saga.witness.history[781]=[25,"forge",side]
		g.saga.witness.history[784]=[25,"house",side]
		g.saga.witness.history[785]=[25,"city",side]
		g.saga.witness.history[788]=[25,"city",side]
		g.saga.witness.history[789]=[25,"market",side]
		g.saga.witness.history[792]=[25,"city",side]
		g.saga.witness.history[793]=[25,"dungeon",side]
		g.saga.witness.history[796]=[17,"dungeon",side]
		g.saga.witness.history[797]=[17,"city",side]
		if id>200:
			g.saga.witness.history[800]=[17,"city",side]
			g.saga.witness.history[801]=[17,"house",side]
			g.saga.witness.history[804]=[7,"field",side]
			g.saga.witness.history[805]=[7,"dungeon",side]
			g.saga.witness.history[808]=[7,"city",side]
			g.saga.witness.history[809]=[7,"inn",side]
		if id>203:
			g.saga.witness.history[812]=[7,"field",side]
			g.saga.witness.history[813]=[7,"city",side]
		if id>204:
			g.saga.witness.history[816]=[7,"city",side]
			g.saga.witness.history[817]=[7,"field",side]
		if id>205:
			g.saga.witness.history[820]=[7,"dungeon",side]
			g.saga.witness.history[821]=[7,"temple",side]
		if id>206:
			g.saga.witness.history[824]=[30,"dungeon",side]
			g.saga.witness.history[825]=[30,"dungeon",side]
		if id>207:
			g.saga.witness.history[828]=[30,"city",side]
			g.saga.witness.history[829]=[30,"city",side]
		if id>208:
			g.saga.witness.history[832]=[30,"castle",side]
			g.saga.witness.history[833]=[30,"dungeon",side]
		if id>209:
			g.saga.deeds[205]=side
			g.saga.witness.history[836]=[30,"dungeon",side]
			g.saga.witness.history[837]=[30,"city",side]
		if id>210:
			g.saga.witness.history[840]=[19,"temple",side]
			g.saga.witness.history[841]=[19,"city",side]
		if id>211:
			g.saga.witness.history[844]=[18,"city",side]
			g.saga.witness.history[845]=[18,"house",side]
		if id>212:
			g.saga.deeds[212]=side
			g.saga.witness.history[848]=[18,"city",side]
			g.saga.witness.history[849]=[18,"temple",side]
		if id>213:
			g.saga.witness.history[852]=[16,"house",side]
			g.saga.witness.history[853]=[16,"city",side]
		if id>214:
			g.saga.witness.history[856]=[16,"dungeon",side]
			g.saga.witness.history[857]=[16,"city",side]
		if id>215:
			g.saga.witness.history[860]=[16,"city",side]
			g.saga.witness.history[861]=[16,"dungeon",side]
		if id>216:
			g.saga.witness.history[864]=[8,"dungeon",side]
			g.saga.witness.history[865]=[8,"forge",side]
		if id>217:
			g.saga.witness.history[868]=[8,"city",side]
			g.saga.witness.history[869]=[8,"city",side]
		if id>218:
			g.saga.witness.history[872]=[8,"market",side]
			g.saga.witness.history[873]=[8,"inn",side]
		if id>219:
			g.saga.witness.history[876]=[8,"city",side]
			g.saga.witness.history[877]=[8,"dungeon",side]
		if id>220:
			g.saga.witness.history[880]=[8,"house",side]
			g.saga.witness.history[881]=[8,"inn",side]
		if id>221:
			g.saga.witness.history[884]=[34,"city",side]
			g.saga.witness.history[885]=[34,"castle",side]
		if id>222:
			g.saga.witness.history[888]=[34,"dungeon",side]
			g.saga.witness.history[889]=[34,"city",side]
			g.saga.deeds[222]=side
		if id>223:
			g.saga.witness.history[892]=[34,"inn",side]
			g.saga.witness.history[893]=[34,"temple",side]
		if id>224:
			g.saga.witness.history[896]=[34,"city",side]
			g.saga.witness.history[897]=[34,"dungeon",side]
		if id>225:
			g.saga.witness.history[900]=[34,"castle",side]
			g.saga.witness.history[901]=[34,"city",1-side]
		if id>226:
			g.saga.witness.history[904]=[12,"market",side]
			g.saga.witness.history[905]=[12,"forge",1-side]
		if id>227:
			g.saga.witness.history[908]=[12,"dungeon",side]
			g.saga.witness.history[909]=[12,"dungeon",1-side]
		if id>228:
			g.saga.witness.history[912]=[12,"dungeon",side]
			g.saga.witness.history[913]=[12,"city",1-side]
		if id>229:
			g.saga.witness.history[916]=[12,"dungeon",side]
			g.saga.witness.history[917]=[12,"forge",1-side]
		if id>230:
			g.saga.witness.history[920]=[12,"dungeon",side]
			g.saga.witness.history[921]=[12,"dungeon",1-side]
		if id>231:
			g.saga.witness.history[924]=[12,"dungeon",side]
			g.saga.witness.history[925]=[12,"city",1-side]
		if id>232:
			g.saga.witness.history[928]=[12,"city",side]
			g.saga.witness.history[929]=[12,"house",1-side]
		if id>233:
			g.saga.witness.history[932]=[34,"city",side]
			g.saga.witness.history[933]=[34,"dungeon",1-side]
		if id>234:
			g.saga.witness.history[936]=[34,"city",side]
			g.saga.witness.history[937]=[34,"forge",1-side]
		if id>235:
			g.saga.witness.history[940]=[34,"city",side]
			g.saga.witness.history[941]=[34,"market",1-side]
		if id>236:
			g.saga.witness.history[944]=[34,"forge",side]
			g.saga.witness.history[945]=[34,"city",1-side]
		if id>237:
			g.saga.witness.history[948]=[34,"dungeon",side]
			g.saga.witness.history[949]=[34,"dungeon",1-side]
		if id>238:
			g.saga.witness.history[952]=[34,"city",side]
			g.saga.witness.history[953]=[34,"city",1-side]
		if id>239:
			g.saga.witness.history[956]=[34,"city",side]
			g.saga.witness.history[957]=[34,"dungeon",1-side]
			g.saga.deeds[239]=1-side
		if id>240:
			g.saga.witness.history[960]=[34,"market",side]
			g.saga.witness.history[961]=[34,"dungeon",1-side]
		if id>241:
			g.saga.witness.history[964]=[34,"city",side]
			g.saga.witness.history[965]=[34,"city",1-side]
		if id>242:
			g.saga.witness.history[968]=[34,"inn",side]
			g.saga.witness.history[969]=[34,"forge",1-side]
		if id>243:
			g.saga.witness.history[972]=[34,"dungeon",side]
			g.saga.witness.history[973]=[34,"dungeon",1-side]
		if id>244:
			g.saga.witness.history[976]=[35,"city",side]
			g.saga.witness.history[977]=[35,"city",1-side]
		if id>245:
			g.saga.witness.history[980]=[35,"inn",side]
			g.saga.witness.history[981]=[35,"city",1-side]
		if id>246:
			g.saga.witness.history[984]=[35,"forge",side]
			g.saga.witness.history[985]=[35,"dungeon",1-side]
			g.saga.deeds[246]=side
		if id>247:
			g.saga.witness.history[988]=[35,"city",side]
			g.saga.witness.history[989]=[35,"forge",1-side]
		if id>248:
			g.saga.witness.history[992]=[35,"city",side]
			g.saga.witness.history[993]=[35,"dungeon",1-side]
		if id>249:
			g.saga.witness.history[996]=[35,"dungeon",side]
			g.saga.witness.history[997]=[35,"city",1-side]
		if id>250:
			g.saga.witness.history[1000]=[35,"dungeon",side]
			g.saga.witness.history[1001]=[35,"temple",1-side]
		if id>251:
			g.saga.witness.history[1004]=[34,"market",side]
			g.saga.witness.history[1005]=[34,"house",1-side]
		if id>252:
			g.saga.witness.history[1008]=[34,"dungeon",side]
			g.saga.witness.history[1009]=[34,"city",1-side]
		if id>253:
			g.saga.witness.history[1012]=[34,"dungeon",side]
			g.saga.witness.history[1013]=[34,"city",1-side]
		if id>254:
			g.saga.witness.history[1016]=[34,"city",side]
			g.saga.witness.history[1017]=[34,"castle",1-side]
		if id>255:
			g.saga.deeds[255]=1-side
			g.saga.witness.history[1020]=[34,"dungeon",side]
			g.saga.witness.history[1021]=[34,"dungeon",1-side]
		if id>256:
			g.saga.witness.history[1024]=[34,"city",side]
			g.saga.witness.history[1025]=[34,"market",1-side]
		if id>257:
			g.saga.witness.history[1028]=[19,"city",side]
			g.saga.witness.history[1029]=[19,"temple",1-side]
		if id>258:
			g.saga.witness.history[1032]=[19,"house",side]
			g.saga.witness.history[1033]=[19,"market",1-side]
		if id>259:
			g.saga.witness.history[1036]=[0,"dungeon",side]
			g.saga.witness.history[1037]=[0,"dungeon",1-side]
		if id>260:
			g.saga.witness.history[1040]=[0,"house",side]
			g.saga.witness.history[1041]=[0,"city",1-side]
		if id>261:
			g.saga.witness.history[1044]=[0,"city",side]
			g.saga.witness.history[1045]=[0,"city",1-side]
		if id>262:
			g.saga.witness.history[1048]=[0,"city",1-side]
			g.saga.witness.history[1049]=[0,"house",side]
		if id>263:
			g.saga.deeds[20]=side
			g.saga.witness.history[1052]=[0,"temple",side]
			g.saga.witness.history[1053]=[0,"inn",1-side]
		if id>264:
			g.saga.witness.history[1056]=[0,"dungeon",side]
			g.saga.witness.history[1057]=[0,"castle",1-side]
		if id>264:g.saga.deeds[264]=side
		if id>265:
			g.saga.witness.history[1060]=[0,"city",side]
			g.saga.witness.history[1061]=[0,"inn",1-side]
		if id>266:
			g.saga.witness.history[1064]=[0,"city",side]
			g.saga.witness.history[1065]=[0,"dungeon",1-side]
		if id>267:
			g.saga.witness.history[1068]=[0,"dungeon",side]
			g.saga.witness.history[1069]=[0,"temple",1-side]
		if id>268:
			g.saga.witness.history[1072]=[0,"house",side]
			g.saga.witness.history[1073]=[0,"city",1-side]
		g.saga._prepare()
		stick=InputEventScreenTouch.new()
		stick.index=3
		drag=InputEventScreenDrag.new()
		drag.index=3
		await press("world_open")
		w.enter(w.center(region)+l.DOOR+Vector2(2.,2.))
		await menu_action("guide_saga")
		for cmd in ["saga_play","saga_close"]:await press(cmd)
		await road(w.center(region)+l.DOOR,w.hub_name(region),"door"+str(region))
		if failed.is_empty():await play.call(side)
		await retire()
		DirAccess.remove_absolute(ProjectSettings.globalize_path(save))
		if not failed.is_empty():break
	print("QUICK",id," ",count," checks ",taps," taps ",reloads," DR34 ",snapshots," frames ",failed.slice(0,4))
	quit(int(not failed.is_empty()))
