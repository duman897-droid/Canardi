extends SceneTree
const SaveStore=preload("res://SaveStore.gd")
var checks=0
var bad=0
func _initialize():call_deferred("run")
func check(ok,label):
 checks+=1
 if not ok:bad+=1;print("FAIL ",label)
 else:print("PASS ",label)
func touch(w,p):
 var e=InputEventScreenTouch.new();e.index=9;e.position=p;e.pressed=true;w._input(e)
 e.pressed=false;w._input(e)
func local(w,p):touch(w,w.ui_screen(p))
func place(w,p):
 w.position_test(p)
 w.reset_room_fx();w.foes.clear();w.wild.clear()
 w.inv=999
func open_master(w,city):
 place(w,(w.school_site() if city else w.COURT)+Vector2(0,38))
 w.menu=""
 touch(w,w.button_screen(4))
 check(w.menu=="oath" and w.oath_local and w.oath_city==city,"actual teacher touch city="+str(city))
func dash_result(w):
 # Genuine action button touch, actual game movement, open section of the road.
 place(w,Vector2(2130,910))
 w.menu="";w.evade=0;w.facing=Vector2.RIGHT
 var start=w.player
 touch(w,w.button_screen(1))
 var inv=w.inv;var evade=w.evade
 for i in 8:
  w.t+=1.0/60.0
  w.game(1.0/60.0,Vector2.RIGHT,false)
 return [w.player.distance_to(start),inv,evade]
func hurt_result(w):
 var losses=[]
 for n in [4,17,40,73,100]:
  w.hp=w.cap();w.inv=0;w.protection=0;w.menu=""
  w.hurt(n)
  losses.append(w.cap()-w.hp)
 return losses
func stats(w):
 var dash=dash_result(w)
 var hurt=hurt_result(w)
 return [w.cap(),w.basic_power(),w.evade_time(),w.ult_time(),w.special_time(),dash,hurt,w.bonus(0),w.bonus(1),w.bonus(2)]
func capture(w,name):
 var folder=OS.get_environment("CAPTURE")
 if folder=="":return
 var old=w.offline;w.offline=true;w.display();w.frame.save_png(folder+"/"+name+".png");w.offline=old
func run():
 var vp=SubViewport.new();vp.size=Vector2i(1440,648) if OS.get_environment("WIDE")=="yes" else Vector2i(1152,648);vp.world_2d=World2D.new();root.add_child(vp)
 var w=load("res://World.tscn").instantiate();vp.add_child(w);w.set_process(false)
 var role=int(OS.get_environment("ROLE"));var mode=OS.get_environment("MODE")
 var enabled=w.has_method("active_specialization")
 var expected=1 if OS.get_environment("CHOICE")!="2" else 2
 if mode=="reload":
  check(w.s.role==role and w.s.specialization==expected and w.active_specialization()==expected,"real restart persistent specialization")
  check(w.level()==10 and w.s.trials[role]==w.REQUIRED[role],"level and own trial persistent")
  check(w.s.oaths[role]==1 and w.s.pack.size()==1 and w.s.pack[0].heirloom==role,"old oath reward persists once")
  open_master(w,true);local(w,Vector2(576,562))
  check(w.menu=="specialization" and not w.can_choose_specialization(),"locked selection after reload")
  local(w,Vector2(765 if expected==1 else 387,340));local(w,Vector2(576,514))
  check(w.s.specialization==expected and w.specialization_pending==0,"no free switching")
  capture(w,"reload")
  vp.free();print("RESULT ",checks," / ",bad);quit(1 if bad else 0);return
 # Create the normal class via actual touch; controlled XP/position fixture only.
 if w.specialized():check(false,"expected fresh disposable record")
 w.menu="origin";w.s.intro_done=true
 local(w,Vector2(218+358*role,280));local(w,Vector2(918,557))
 check(w.role==role and w.s.discipline==role,"actual origin input")
 w.s.q=5;w.s.rescued=true;w.s.tips=false;w.s.training_stage=3;w.s.onboarding=4;w.s.marks=range(6);w.s.towns=range(7);w.s.visited=range(7);w.s.xp=w.threshold(9)
 w.s.trials=[-1,-1,-1]
 var pre=stats(w)
 print("BASE_ROLE ",role," ",pre)
 if enabled:
  for option in [1,2]:
   w.s.specialization=option
   check(w.active_specialization()==0,"prelevel specialization inert "+str(option))
   check(stats(w)==pre,"actual prelevel stats same "+str(option))
  w.s.erase("specialization")
 if mode=="baseline":
  vp.free();print("RESULT ",checks," / ",bad);quit(1 if bad else 0);return
 # Own trial begins from actual mentor touch, then ordinary repeated basic combat.
 open_master(w,false)
 local(w,Vector2(576,514))
 check(w.s.trials[role]==0 and w.menu=="","trial started with normal touch")
 place(w,Vector2(2130,910))
 w.spawn(8,2180 if role==0 else 2350,910,5000)
 var enemy=w.foes[0];enemy.wait=200;enemy.stun=200
 w.facing=Vector2.RIGHT;w.cooldown=0;w.chain=0;w.combo=0
 for k in 510:
  w.t+=1.0/60.0
  w.game(1.0/60.0,Vector2.ZERO,true)
  enemy.p=w.player+Vector2(50 if role==0 else 220,0)
  if w.s.trials[role]>=w.REQUIRED[role]:break
 check(w.s.trials[role]==w.REQUIRED[role],"actual trial hits "+str(w.s.trials[role]))
 check(w.level()==9,"still level nine")
 open_master(w,true)
 local(w,Vector2(576,562))
 check(w.menu=="oath" and w.s.get("specialization",0)==0,"no choice at Lv9")
 # Existing oath reward remains awarded once and is independent of specialization.
 var oldxp=w.s.xp;var oldpack=w.s.pack.size()
 local(w,Vector2(387,378))
 check(w.s.oaths[role]==1 and w.s.xp==oldxp+85 and w.s.pack.size()==oldpack+1,"old oath reward once")
 w.s.xp=w.threshold(10)
 var baseline=stats(w)
 print("ELIGIBLE_NONE ",role," ",baseline)
 # Other class's completed trial cannot qualify.
 var own=w.s.trials[role];w.s.trials[role]=0;w.s.trials[(role+1)%3]=10
 check(not w.specialization_eligible(),"own trial gate")
 w.s.trials[role]=own;w.s.trials[(role+1)%3]=-1
 open_master(w,false);local(w,Vector2(576,562))
 check(w.menu=="specialization" and not w.can_choose_specialization(),"village teacher cannot bind")
 local(w,Vector2(387,340));local(w,Vector2(576,514))
 check(w.s.get("specialization",0)==0,"remote/village no choice")
 local(w,Vector2(576,565));check(w.menu=="oath","back returns oath")
 open_master(w,true);local(w,Vector2(576,562))
 check(w.menu=="specialization" and w.can_choose_specialization(),"city teacher eligible")
 local(w,Vector2(387,340))
 check(w.specialization_pending==1 and w.s.get("specialization",0)==0,"tap selection uncommitted")
 capture(w,"selection")
 local(w,Vector2(576,565))
 check(w.menu=="oath" and w.specialization_pending==0 and w.s.get("specialization",0)==0,"cancel no choice")
 local(w,Vector2(576,562));local(w,Vector2(387 if expected==1 else 765,340))
 local(w,Vector2(576,514))
 check(w.menu=="" and w.s.specialization==expected and w.active_specialization()==expected,"confirmed specialization")
 check(SaveStore.read_record(SaveStore.CURRENT,true).specialization==expected,"actual durable record")
 var chosen=stats(w)
 print("CHOSEN_ROLE ",role," ",expected," ",chosen)
 if expected==1:
  check(absf(chosen[5][0]/baseline[5][0]-1.06)<0.01,"dash distance +6 percent")
  check(is_equal_approx(chosen[5][1],baseline[5][1]) and is_equal_approx(chosen[5][2],baseline[5][2]),"dash inv and cooldown exactly same")
  check(chosen[6]==baseline[6],"damage unchanged on Atılım")
 else:
  check(chosen[5]==baseline[5],"dash unchanged on Direnç")
  for i in chosen[6].size():
   check(chosen[6][i]==maxi(1,ceili(baseline[6][i]*0.92)),"bounded real incoming damage "+str(i))
 check(chosen.slice(0,5)==baseline.slice(0,5) and chosen.slice(7)==baseline.slice(7),"all other class gear combat stats exact")
 open_master(w,true);local(w,Vector2(576,562))
 check(not w.can_choose_specialization(),"exclusive")
 local(w,Vector2(765 if expected==1 else 387,340));local(w,Vector2(576,514))
 check(w.s.specialization==expected,"cannot replace selection")
 capture(w,"choice")
 w.close_specialization();w.menu="";w.save()
 var data=SaveStore.read_record(SaveStore.CURRENT,true)
 check(data.specialization==expected and data.oaths[role]==1 and data.pack.size()==oldpack+1,"final persistence")
 for v in [null,3,-1,"1",1.0]:
  var invalid=data.duplicate(true);invalid.specialization=v
  check(not SaveStore.valid_record(invalid,true),"reject mistyped specialization "+str(v))
 var legacy=data.duplicate(true);legacy.erase("specialization")
 check(SaveStore.valid_record(legacy,true),"legacy optional field missing valid")
 vp.free();print("RESULT ",checks," / ",bad);quit(1 if bad else 0)
