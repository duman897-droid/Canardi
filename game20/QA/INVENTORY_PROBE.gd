extends SceneTree

var g
var checks=0

func _initialize():
 call_deferred("run")

func click(p):
 g.press_test(0,p,true)
 g.press_test(0,p,false)

func require(value,msg):
 if not value:
  push_error("INVENTORY_FAIL "+msg)
  quit(1)
  assert(value,msg)
 checks+=1

func sample(i):
 return {"lv":1+(i%20),"grade":i%4,"slot":i%3,"power":4+i}

func snap(name):
 g.display()
 require(g.frame.save_png(OS.get_environment("FILM")+"/"+name+".png")==OK,"capture")

func run():
 g=load("res://World.tscn").instantiate()
 root.add_child(g)
 g.set_process(false)
 g.menu=""
 g.s.pack=[]
 for i in 27:g.s.pack.append(sample(i))
 g.s.equipped=[sample(1),sample(5),sample(9)]
 # The equipment fixture must match actual slot semantics.
 for i in 3:g.s.equipped[i].slot=i
 g.s.coin=123
 click(g.BUTTONS[5])
 require(g.menu=="bag" and g.chosen==0 and g.pack_pages()==3,"open from real HUD")
 var next=Vector2(1031,365)
 var prev=Vector2(478,365)
 click(prev)
 require(g.chosen==0,"disabled previous")
 for page in 3:
  for j in 12:
   var index=page*12+j
   var old=g.chosen
   click(g.pack_grid_center(j))
   require(g.chosen==(index if index<27 else old),"cell "+str(index))
  if page<2:
   click(next)
   require(g.chosen==12*(page+1),"page "+str(page+1))
 click(next)
 require(g.chosen==26,"disabled next")
 click(prev)
 require(g.chosen==12,"previous")
 click(prev)
 require(g.chosen==0,"previous to first")
 click(g.pack_grid_center(3))
 require(g.chosen==3,"select epic card")
 snap("rich_grid")
 var a=g.s.pack[3]
 var coin=g.s.coin
 click(Vector2(954,145))
 require(a.locked,"lock")
 click(Vector2(892,481))
 click(Vector2(892,481))
 require(g.s.coin==coin and g.s.pack.size()==27 and not g.selling,"locked sale")
 snap("locked_selection")
 var old=g.s.equipped[a.slot]
 click(Vector2(609,481))
 require(g.s.equipped[a.slot]==a and g.s.pack[3]==old and g.s.pack.size()==27,"equip swaps old")
 require(g.s.equipped[a.slot].locked,"lock follows item")
 var sold=g.s.pack[3]
 click(Vector2(892,481))
 require(g.selling and g.s.coin==coin,"confirm armed, no sale")
 click(g.pack_grid_center(4))
 require(not g.selling and g.s.coin==coin,"selection cancels confirm")
 click(g.pack_grid_center(3))
 click(Vector2(892,481))
 click(Vector2(892,481))
 require(g.s.coin==coin+g.item_value(sold) and g.s.pack.size()==26 and not g.selling,"one confirmed sale")
 click(Vector2(532,145))
 require(g.chosen==0,"sort selection")
 for i in range(1,g.s.pack.size()):require(g.s.pack[i-1].power>=g.s.pack[i].power,"sort "+str(i))
 click(Vector2(1051,75))
 require(g.menu=="","close")
 g.s.pack=[]
 g.s.equipped=[null,null,null]
 click(g.BUTTONS[5])
 require(g.menu=="bag" and g.chosen==-1 and g.pack_pages()==1,"empty open")
 click(Vector2(609,481))
 click(Vector2(892,481))
 click(next)
 click(prev)
 require(g.chosen==-1 and g.s.pack.is_empty(),"empty interactions safe")
 snap("empty_grid")
 print("INVENTORY_TOUCH_GRID_COMPARE_SWAP_LOCK_SORT_SELL_OK checks=",checks)
 quit(0)
