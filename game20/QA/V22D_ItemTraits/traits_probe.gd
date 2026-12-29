extends SceneTree
const Store=preload("res://SaveStore.gd")
var w
var checks=0
var failed=0
var mode=""
var out=""
func _initialize():call_deferred("run")
func check(ok,label):
 checks+=1
 print(("PASS " if ok else "FAIL ")+label)
 if not ok:
  failed+=1
  push_error("TRAIT "+label)
  quit(1);assert(ok,label)
func touch(p,anchor="center"):
 var actual=w.ui_screen(p,anchor)
 w.press_test(7,actual,true);w.press_test(7,actual,false)
func button(i):
 var p=w.button_screen(i)
 w.press_test(7,p,true);w.press_test(7,p,false)
func tick(v=Vector2.ZERO,n=1):
 for i in n:
  w.t+=1.0/60;w.routines();w.game(1.0/60,v,false)
func capture(name):
 if out=="":return
 var old=w.offline
 w.offline=true;w.display()
 check(w.frame.save_png(out+"/"+name+".png")==OK,"engine "+name)
 w.offline=old
func equal_item(a,b):return a==b
func generate():
 var rr=RandomNumberGenerator.new()
 rr.seed=203908;w.roll.seed=203908
 var expected_a=0;var expected_b=0;var actual_a=0;var actual_b=0
 var exact=true
 var rng_same=true
 var checked=0
 for lv in [1,4,5,10,20]:
  for minimum in [0,1,2,3]:
   for j in 32:
    var requested=-1 if j<16 else j%3
    var x=rr.randf()
    var grade=maxi(minimum,3 if x<0.018 else (2 if x<0.13 else (1 if x<0.45 else 0)))
    var slot=rr.randi_range(0,2) if requested<0 else requested
    var strength=roundi((2+lv*0.8+grade*3)*[1.0,0.72,4.0][slot])
    var old={"lv":lv,"grade":grade,"slot":slot,"power":strength}
    if w.specialized():old.school=w.role
    var item=w.roll_item(lv,minimum,requested)
    var expected=old.duplicate()
    if lv>=5 and slot==2 and grade>=1:
     expected.talisman_trait=1+int(x*10000.0)%2
     if expected.talisman_trait==1:expected_a+=1
     else:expected_b+=1
    if item.get("talisman_trait",0)==1:actual_a+=1
    if item.get("talisman_trait",0)==2:actual_b+=1
    if item!=expected or not Store.valid_item(item):exact=false
    if rr.state!=w.roll.state:rng_same=false
    if item.has("talisman_trait"):item.erase("talisman_trait")
    if item!=old:exact=false
    checked+=1
 check(exact and checked==640,"640 loot rolls match original primary/rarity/slot and valid optional trait")
 check(rng_same,"all RNG state identical to original algorithm")
 check(expected_a==actual_a and expected_b==actual_b and actual_a>0 and actual_b>0,"both traits without additional draw")
 var seal=w.roll_item(15,2,2,false)
 seal.heirloom=w.role;seal.locked=true
 check(not seal.has("talisman_trait") and Store.valid_item(seal),"existing oath heirloom explicitly trait-free")
 for role in 3:
  var old_role=w.role;w.role=role
  var v=w.vendor_item(2)
  check(not v.has("talisman_trait"),"existing vendor stock unchanged class %d"%role)
  w.role=old_role
 for bad in [{"slot":0,"lv":5,"grade":1,"power":10,"talisman_trait":1},{"slot":2,"lv":4,"grade":1,"power":10,"talisman_trait":1},{"slot":2,"lv":5,"grade":0,"power":10,"talisman_trait":1},{"slot":2,"lv":5,"grade":1,"power":10,"talisman_trait":0},{"slot":2,"lv":5,"grade":1,"power":10,"talisman_trait":3},{"slot":2,"lv":5,"grade":1,"power":10,"talisman_trait":"Yolcu"},{"slot":2,"lv":5,"grade":1,"power":10,"talisman_trait":1,"heirloom":0}]:
  check(not Store.valid_item(bad),"reject malformed/ineligible trait "+str(bad))
 print("ROLL_COUNTS ",checked," Y=",actual_a," N=",actual_b)

func trait_sample(kind,role):
 # Actual loot generator selects both traits using fixed seed; no handcrafted production bonus.
 for j in 160:
  var a=w.roll_item(8,1,2)
  if a.get("talisman_trait",0)==kind:
   return a
 return null
func open_pack():
 button(5)
 check(w.menu=="bag","actual inventory open")
func equipment(kind):
 # normal touch equip/replace, no direct assignment to equipped affinity.
 open_pack()
 var index=-1
 for i in w.s.pack.size():
  if w.s.pack[i].get("talisman_trait",0)==kind and w.s.pack[i].slot==2:
   index=i
   break
 check(index>=0 and index<12,"candidate in ordinary inventory page")
 touch(w.pack_grid_center(index))
 var a=w.s.pack[w.chosen]
 var prior=w.s.equipped[2]
 var count=w.s.pack.size()
 touch(Vector2(609,481))
 check(w.s.equipped[2]==a and w.equipped_trait()==kind,"equip trait %d through HUD"%kind)
 check(w.s.pack.size()==count-int(prior==null),"no item duplication on swap")
 if prior!=null:check(w.s.pack.has(prior),"replaced item retained in pack")
 touch(Vector2(1051,75))
 check(w.menu=="","close inventory")
func speed(running,in_combat):
 w.position_test(Vector2(830,900))
 w.menu="";w.combat_time=10 if in_combat else 0
 w.bolts.clear();w.shots.clear();w.delayed.clear()
 w.dash=0;w.swing=0;w.aim_id=-1;w.target=Vector2.ZERO
 if w.sprint!=running:button(6)
 check(w.sprint==running,"ordinary run toggle")
 var start=w.player
 tick(Vector2.RIGHT,30)
 var distance=start.distance_to(w.player)
 return distance
func dash():
 w.menu="";w.evade=0;w.dash=0;w.inv=0
 button(1)
 var wait=w.evade;var immunity=w.inv
 check(wait>0 and w.dash>0,"ordinary dash invoked")
 w.dash=0;w.inv=0
 return [wait,immunity]
func role_case(role):
 # Disposable class fixture uses existing starter roots/gear, same stats before and after.
 w.role=role;w.s.role=role;w.s.discipline=role;w.s.loadout=[role,role,role]
 w.s.paths=[role*7];w.s.pack=[];w.s.equipped=[null,null,null]
 w.s.xp=w.threshold(8);w.hp=w.cap();w.s.deep=[0,0,0]
 var y=trait_sample(1,role);var n=trait_sample(2,role)
 check(y!=null and n!=null,"natural loot roll gives two valid options class "+str(role))
 # Equal base-power test on two generated items of equal grade; use existing old unmodified primary sample.
 while n.power!=y.power:n=trait_sample(2,role)
 var old=y.duplicate(true);old.erase("talisman_trait")
 w.s.equipped[2]=old;w.s.pack=[y,n];w.hp=w.cap()
 check(w.equipped_trait()==0,"legacy item has no retroactive trait")
 var base_hp=w.cap()
 var base_dmg=w.bonus(0)
 var base_run=speed(true,false)
 var base_walk=speed(false,false)
 var base_dash=dash()
 open_pack()
 touch(w.pack_grid_center(0));capture("class%d_compare_y"%role)
 touch(Vector2(1051,75))
 equipment(1)
 check(w.cap()==base_hp and w.bonus(0)==base_dmg,"same primary HP and damage with traveler")
 var yrun=speed(true,false)
 var ywalk=speed(false,false)
 var ycombat=speed(true,true)
 var ydash=dash()
 check(is_equal_approx(yrun/base_run,1.08) or absf(yrun/base_run-1.08)<0.002,"Yolcu only travel +8%")
 check(absf(ywalk-base_walk)<0.05 and absf(ycombat-base_run)<0.05,"walking and sprint combat unchanged")
 check(is_equal_approx(ydash[0],base_dash[0]) and is_equal_approx(ydash[1],base_dash[1]),"Yolcu no dash/invulnerability change")
 equipment(2)
 check(w.cap()==base_hp and w.bonus(0)==base_dmg,"same HP/damage with watchful")
 var nrun=speed(true,false)
 var ndash=dash()
 check(absf(nrun-base_run)<0.05,"Nöbetçi no movement buff")
 check(is_equal_approx(ndash[0],maxf(1.2,base_dash[0]*0.92)) and is_equal_approx(ndash[1],base_dash[1]),"Nöbetçi cooldown bounded, immunity unchanged")
 if role==1:
  w.s.paths.append(8)
  var capped=dash()
  check(is_equal_approx(capped[0],1.2) and "sınırında" in w.trait_text(n),"existing path min 1.2s never exceeded; tooltip explains cap")
  w.s.paths.erase(8)
 print("MEASURE class=",role," baseline_run=",base_run," yrun=",yrun," ycombat=",ycombat," base_dash=",base_dash," ndash=",ndash)
 open_pack()
 # A currently selected no-trait item and equipped N both comparison.
 capture("class%d_compare_equipped"%role);touch(Vector2(1051,75))
func claim():
 # Existing cleared-wave chest reward fixture; player action is real touch, not direct claim.
 var i=5
 w.s.cleared.erase(i);w.s.encounters[i]=2
 w.position_test(w.raid_point(i));w.menu="";w.combat_time=0;w.focus_raid=i
 var lv=w.zone(w.RAIDS[i])
 check(lv>=5 and i%3==2 and w.wave(i)==2,"existing eligible raid chest fixture")
 var count=w.s.pack.size();var coin=w.s.coin;var xp=w.s.xp
 button(4)
 check(w.wave(i)==3 and w.s.pack.size()==count+1,"ordinary chest exactly one reward")
 check(w.s.coin==coin+25+lv*5 and w.s.xp==xp+40+lv*3,"existing chest currency and XP unchanged")
 var a=w.s.pack[0]
 check(a.slot==2 and a.get("talisman_trait",0) in [1,2] and Store.valid_item(a),"natural raid reward valid talisman trait")
 button(4)
 check(w.s.pack.size()==count+1 and w.s.coin==coin+25+lv*5 and w.s.xp==xp+40+lv*3,"repeat chest touch no duplicate reward")
 if w.menu!="":touch(Vector2(1056,69))
 w.menu=""
func rollback():
 var old=w.s.duplicate(true)
 var old_hp=w.hp
 var old_sha=FileAccess.get_sha256(Store.CURRENT)
 w.position_test(Vector2(1100,900));w.menu=""
 open_pack()
 # Already-generated trait 1 remains in pack from class cases; select it directly with real touch.
 var index=-1
 for i in range(w.s.pack.size()):
  if w.s.pack[i].get("talisman_trait",0)==1:index=i;break
 check(index>=0 and index<12,"rollback target present")
 touch(w.pack_grid_center(index))
 old=w.s.duplicate(true);old_hp=w.hp;old_sha=FileAccess.get_sha256(Store.CURRENT)
 var tmp=ProjectSettings.globalize_path(Store.CURRENT+".tmp")
 check(DirAccess.make_dir_absolute(tmp)==OK,"simulated save write blockage")
 touch(Vector2(609,481))
 check(w.s==old and w.hp==old_hp and w.chosen==index,"failed equip rollback exact state")
 check(FileAccess.get_sha256(Store.CURRENT)==old_sha,"failed equip preserves prior primary bytes")
 touch(Vector2(954,145))
 check(w.s==old and w.chosen==index,"failed lock rollback exact state")
 touch(Vector2(892,481));touch(Vector2(892,481))
 check(w.s==old and w.hp==old_hp and w.chosen==index,"failed sale rollback exact state")
 check(DirAccess.remove_absolute(tmp)==OK,"remove disposable write blocker")
 touch(Vector2(609,481))
 check(w.equipped_trait()==1 and w.s.pack.size()==old.pack.size(),"retry swaps once")
 capture("rollback_retry")
 touch(Vector2(1051,75))
 check(Store.read_record(Store.CURRENT,true)!=null,"retry valid durable record")
func run():
 mode=OS.get_environment("MODE");out=OS.get_environment("CAPTURES")
 var vp=SubViewport.new();vp.size=Vector2i(1440,648) if OS.get_environment("WIDE")=="yes" else Vector2i(1152,648)
 vp.world_2d=World2D.new();root.add_child(vp)
 w=load("res://World.tscn").instantiate();vp.add_child(w);w.set_process(false)
 check(not w.save_warning,"valid old save loaded")
 w.menu=""
 if mode=="legacy":
  var legacy_path="user://canardi_"+OS.get_environment("LEGACY")+".save"
  var old=Store.read_record(legacy_path,false)
  check(old!=null and w.s.q==old.q and w.s.coin==old.coin,"historical record migration")
  check(w.s.pack==old.pack and w.s.equipped==old.equipped,"historical item dictionaries preserved byte-for-byte in memory")
  check(not w.s.pack.any(func(a):return a.has("talisman_trait")) and w.equipped_trait()==0,"no retroactive traits on historical gear")
  check(w.save(),"migrated save writes same current format")
  var now=Store.read_record(Store.CURRENT,true)
  check(now.pack==old.pack and now.equipped==old.equipped,"persisted historical item data unchanged")
 elif mode=="forge":
  check(w.equipped_trait()==1,"real saved Yolcu talisman loaded")
  w.position_test(w.town[1].p+Vector2(0,24));w.combat_time=0
  w.camera.position=w.player-Vector2(0,18);w.display()
  var p=w.town[1].p-w.frame_origin-Vector2(0,15)
  w.press_test(7,p,true);w.press_test(7,p,false)
  check(w.menu=="smith","ordinary smith contact")
  touch(Vector2(576,450))
  check(w.menu=="forge","normal forge page")
  touch(Vector2(910,180))
  var a=w.s.equipped[2]
  var prior=a.duplicate(true);var coin=w.s.coin
  var upgrade=w.forge_price(a);var power=a.power
  touch(Vector2(339,378));touch(Vector2(576,532))
  check(a.forge==1 and a.power==power+w.forge_gain(2) and w.s.coin==coin-upgrade,"normal forge upgrade unchanged price and power")
  check(a.talisman_trait==prior.talisman_trait,"trait persists through upgrade")
  var reroll=w.reroll_price(a);coin=w.s.coin;power=a.power
  touch(Vector2(813,378));touch(Vector2(576,532))
  check(w.s.coin==coin-reroll and a.power!=power,"normal primary reroll unchanged price and updates power")
  check(a.talisman_trait==prior.talisman_trait and a.forge==1,"trait never rerolled or duplicated")
  capture("forge_trait");touch(Vector2(1050,69))
  open_pack()
  var index=-1
  for i in w.s.pack.size():
   if w.s.pack[i].get("talisman_trait",0)==2:index=i;break
  check(index>=0 and index<12,"other trait present for sale")
  touch(w.pack_grid_center(index))
  var sold=w.s.pack[w.chosen]
  touch(Vector2(954,145))
  var count=w.s.pack.size();coin=w.s.coin
  touch(Vector2(892,481));touch(Vector2(892,481))
  check(w.s.pack.size()==count and w.s.coin==coin and sold.locked,"locked trait protected from sale")
  touch(Vector2(954,145))
  touch(Vector2(892,481));touch(Vector2(892,481))
  check(w.s.pack.size()==count-1 and w.s.coin==coin+w.item_value(sold),"one normal unlocked sale with original value")
  check(w.equipped_trait()==1,"sale doesn't alter equipped trait")
  touch(Vector2(1051,75))
 elif mode=="reload":
  check(w.equipped_trait()==1,"cold reload trait preserved")
  check(w.s.pack.filter(func(a):return a.get("talisman_trait",0)==2).size()>=1,"other option preserved in pack")
  var record=Store.read_record(Store.CURRENT,true)
  check(record.equipped==w.s.equipped and record.pack==w.s.pack,"cold load exact item data")
  open_pack();capture("cold_traits");touch(Vector2(1051,75))
 else:
  check(w.s.q==5 and w.s.rescued,"old progression not reset")
  check(not w.s.pack.any(func(a):return a.has("talisman_trait")),"old pack unchanged before new rolls")
  generate()
  for role in 3:role_case(role)
  claim()
  rollback()
 print("TRAITS_RESULT ",mode," checks=",checks," failures=",failed)
 if w.game_audio!=null:w.game_audio.shutdown()
 await process_frame;await process_frame
 vp.queue_free();await process_frame;await process_frame
 quit(failed)
