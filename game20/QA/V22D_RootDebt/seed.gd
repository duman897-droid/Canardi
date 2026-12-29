extends SceneTree
const Store=preload("res://SaveStore.gd")
func _initialize():
 var source=Store.read_record(OS.get_environment("SEED"),true)
 assert(source!=null)
 var mode=OS.get_environment("MODE")
 source.erase("root_debt")
 source.q=5;source.rescued=true;source.last=[1100,945]
 source.ore=0 if mode=="b" else 6
 if 13 not in source.cleared:source.cleared.append(13)
 if mode=="a_uncleared":
  source.vaults.erase(1)
  source.xp=12000
  source.player_hp=300
  source.pot=40
  source.equipped=[{"slot":0,"grade":3,"lv":20,"power":36},{"slot":1,"grade":3,"lv":20,"power":32},{"slot":2,"grade":3,"lv":20,"power":76}]
 elif mode=="a":
  if 1 not in source.vaults:source.vaults.append(1)
 elif mode=="b":source.vaults.erase(1)
 elif mode=="rollback_ore" or mode=="pause":source.root_debt=5
 elif mode=="rollback_reward":source.root_debt=6
 assert(Store.write_record(source))
 print("SEEDED ",mode," stage input absent ",source.vaults," ore ",source.ore)
 quit()
