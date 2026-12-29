extends RefCounted
# One optional post-rescue case; progress is separate from main hunt and vault awards.
var w
const BRIDGE=Vector2(2025,900)
const CROSSROADS=Vector2(3440,980)
const SLUICE=Vector2(8910,-742)
const REWARD_GOLD=40
const REWARD_XP=60
const ORE_COST=3
var pending=0
var speaker=""
var feedback=""
func _init(owner):w=owner
func stage():return int(w.s.get("root_debt",0))
func available():return w.s.get("rescued",false) and w.s.q==5
func active():return available() and stage()>0 and stage()<9
func button(menu):
 return available() and ((menu=="ada" and stage() in [0,6,8,9,10]) or (menu=="smith" and stage()==5))
func open(who):
 pending=0
 feedback=""
 speaker=who
 w.menu="root_debt"
 w.clear_controls()
func transition(next,gold=0,xp=0,ore=0):
 if not available():return false
 if w.save_warning or w.save_unavailable:
  feedback="Önce kayıt sorununu çöz."
  w.say(feedback)
  return false
 if w.s.ore<ore:
  feedback="Üç cevher gerekli. Seçim değişmedi."
  w.say(feedback)
  return false
 var prior=w.s.duplicate(true)
 var old_hp=w.hp
 var old_note=w.note_left
 w.s.root_debt=next
 w.s.coin+=gold
 w.s.ore-=ore
 if xp>0:w.award_xp(xp)
 if not w.save():
  w.s=prior
  w.hp=old_hp
  w.note_left=old_note
  feedback="Kayıt başarısız; hiçbir şey değişmedi."
  return false
 return true

func choose(n):
 var q=stage()
 feedback=""
 if pending!=0:
  var decision=pending
  if n!=1:
   pending=0
   return
  if q!=3:return
  if decision==5 and w.s.ore<ORE_COST:
   feedback="Üç cevher gerekli. Taş toplayabilirsin."
   w.say(feedback)
   pending=0
   return
  if transition(decision):
   pending=0
   w.menu=""
   w.say("Boran ile konuş." if decision==5 else ("Suyu yeniden aç." if 1 in w.s.vaults else "Kök Labirenti'nin muhafızını yen."))
  return
 if q==3 and speaker=="sluice":
  if n==2 and w.s.ore<ORE_COST:
   feedback="Üç cevher gerekli. Taş toplayabilirsin."
   w.say(feedback)
   return
  pending=4 if n==1 else 5
  return
 if n!=1:
  w.menu=""
  return
 var next=-1
 var coin=0
 var xp=0
 var ore=0
 var message=""
 match q:
  0:
   if speaker=="ada":
    next=1
    message="Doğu köprüsündeki reçine izini incele."
  1:
   if speaker=="bridge":
    next=2
    message="İz Kök Labirenti'ne uzanıyor."
  2:
   if speaker=="sluice":
    next=3
    message="Köklerin Borcu • Bir çözüm seç."
  4:
   if speaker=="sluice" and 1 in w.s.vaults:
    next=6
    message="Su eski yatağına döndü. Ada'ya haber ver."
  5:
   if speaker=="smith":
    next=7
    ore=ORE_COST
    message="Boran taş kanalı hazırladı. Kök Labirenti'ne dön."
  7:
   if speaker=="sluice":
    next=8
    message="Yan kanal kuruldu. Ada'ya haber ver."
  6,8:
   if speaker=="ada":
    next=9 if q==6 else 10
    coin=REWARD_GOLD
    xp=REWARD_XP
    message="Köklerin Borcu tamamlandı • +40 altın • +60 TP"
 if next<0:
  w.menu=""
  return
 if transition(next,coin,xp,ore):
  w.sound(845)
  w.say(message)
  if next!=3:w.menu=""

func target():
 match stage():
  1:return BRIDGE
  2,3,7:return SLUICE
  4:return SLUICE if 1 in w.s.vaults else w.LANDMARKS[1][0]
  5:return w.town[1].p
  6,8:return w.travellers[0].p
 return Vector2.ZERO

func step():
 match stage():
  0:return "Ulak Ada'yı bul"
  1:return "Köprüdeki reçine izi"
  2:return "Kök Labirenti'nin su ağzı"
  3:return "Su yoluna karar ver"
  4:return "Suyu aç" if 1 in w.s.vaults else "Kök muhafızını yen"
  5:return "Boran • taş kanal"
  6,8:return "Ada'ya haber ver"
  7:return "Taş kanalı yerleştir"
  9:return "Su eski yatağında • Ödül alındı"
  10:return "Taş kanal açık • Ödül alındı"
 return ""

func goal():
 var p=target()
 if p==Vector2.ZERO:return ""
 if (p.x-1780)*(w.player.x-1780)<0 and abs(w.player.x-1780)>108:p=w.nearest_bridge()
 var d=p-w.player
 var arrow=""
 if d.length()>95:arrow=" "+("→" if d.x>0 else "←") if abs(d.x)>abs(d.y) else " "+("↓" if d.y>0 else "↑")
 return step()+arrow

func route_tip():
 # Use only existing unlocked destinations; never force travel, open a stop, or override a pin.
 var from=w.local_stop()
 if from<0 or w.s.cargo>=0:return ""
 var best=-1
 var gap=w.player.distance_to(SLUICE)
 for i in range(1,29):
  if i==from or not w.stop_open(i):continue
  var d=w.stop_p(i).distance_to(SLUICE)
  if d+150<gap:
   gap=d
   best=i
 if best<0:return ""
 return "%s • Kervan %d altın"%[w.stop_name(best),w.route_fee(from,best)]

func objects():
 var result=[]
 if w.vault>=0 or stage()==0 or not w.s.get("rescued",false):return result
 if not available() and stage() not in [6,8,9,10]:return result
 result.append({"k":"root_case","part":"bridge","p":BRIDGE,"h":18})
 # Route clue is optional: fast travel can bypass it, and it grants no repeat resources.
 if stage() in [2,3,4,5,7]:result.append({"k":"root_case","part":"crossroads","p":CROSSROADS,"h":24})
 if stage()>=2:result.append({"k":"root_case","part":"sluice","p":SLUICE,"h":88})
 if stage() in [6,8,9,10]:result.append({"k":"root_case","part":"village","p":w.MILL+Vector2(70,145),"h":54})
 return result.filter(func(a):return a.p.distance_squared_to(w.player)<950000)

func nearest():
 if not available():return null
 var best=null
 var gap=82.0
 for a in objects():
  if a.part=="village":continue
  var d=w.player.distance_to(a.p)
  if d<gap:best=a;gap=d
 return best

func interact(a):
 if not available() or a.part=="village":return
 if not w.at_rest() or w.cast>0:
  w.say("Önce savaş bitmeli.")
  return
 if a.part=="village":return
 if a.part=="crossroads":
  w.say("Kervan izi: reçine kokusu doğudaki eski su yolundan geliyor.")
  return
 if a.part=="bridge" and stage()!=1:
  w.say("Su izinin başlangıcı.")
  return
 if a.part=="sluice" and stage()<2:return
 open(a.part)

func add_actors(actors):
 if w.menu=="intro":return
 actors.append_array(objects())

func paint(a):
 var p=a.p
 var q=stage()
 if a.part=="bridge":
  # Small rooted resin stain; after resolution it becomes the restored flow/stone bypass sign.
  if q in [6,9]:
   w.put("wave",p+Vector2(0,6),18,false,48)
   w.put("i7",p+Vector2(-25,4),20)
  elif q in [8,10]:
   w.put("i6",p+Vector2(-12,2),24)
   w.put("i6",p+Vector2(12,2),24)
   w.put("wave",p+Vector2(0,8),10,false,22)
  else:
   w.put("shade",p+Vector2(0,4),12,false,42)
   w.put("i6",p+Vector2(0,1),20)
  if w.player.distance_to(p)<150:w.label_at("Reçine izi" if q<6 or q==7 else "Onarılan su",p-Vector2(0,42))
 elif a.part=="village":
  # Persistent result beside the village well/field; uses the same coherent pixel art.
  var clean=q in [6,9]
  w.put("rootDebt"+str(1 if clean else 2),p+Vector2(0,4),44,false,64)
 elif a.part=="crossroads":
  w.put("roadFlag0",p,37)
  if w.player.distance_to(p)<150:w.label_at("Kervan izi",p-Vector2(0,48))
 else:
  # Original 64×44px sprite states; shallow bank prop stays off the road.
  var clean=q in [6,9]
  var stone=q in [8,10]
  var image_key="rootDebt"+str(1 if clean else (2 if stone else 0))
  w.put(image_key,p+Vector2(-28,6),88,false,128)
  if clean or stone:
   w.put("wave",p+Vector2(-24,-10+2*sin(w.t*4)),12,false,36 if clean else 20)
  if w.player.distance_to(p)<170:
   w.label_at("Açılan su yatağı" if clean else ("Taş kanal" if stone else "Köklerin su ağzı"),p-Vector2(28,74))
func render():
 var q=stage()
 var title="Köklerin Borcu"
 var line1=""
 var line2=""
 var yes="Tamam"
 var no="Kapat"
 if pending!=0 and q==3:
  line1="Kök muhafızından sonra eski yatağı aç." if pending==4 else "Boran üç cevherle taş yan kanal yapacak."
  line2="Kararın kalıcı. Ödül: 40 altın + 60 TP."
  yes="Onayla";no="Vazgeç"
 elif speaker=="ada":
  match q:
   0:
    line1="Çocuklar güvende; köyün suyuna reçine karışmış."
    line2="Doğu köprüsündeki ıslak izi incele."
    yes="İzi araştır"
   6,8:
    line1="Su eski yatağına döndü." if q==6 else "Boran'ın taşı suyu yeniden köye taşıyor."
    line2="Köyün suyu kullanılabilir. 40 altın + 60 TP."
    yes="Ödülü al"
   9,10:
    line1="Su artık temiz akıyor." if q==9 else "Taş kanal hâlâ çalışıyor."
    line2="Teşekkürler, borcumuzu ödedik."
 elif speaker=="bridge":
  line1="Kök reçinesi nehir çakıllarına yapışmış."
  line2="Doğu yolunda kervancı izini takip et."
  yes="İzi kaydet"
 elif speaker=="smith":
  line1="Taş yan kanal, kökleri sökmeden suyu ayırır."
  line2="Üç cevher gerekli. Heybende %d taş var."%w.s.ore
  yes="Yap • 3 taş";no="Daha sonra"
 elif speaker=="sluice":
  match q:
   2:
    line1="Kökler eski su ağzını sıkıştırmış."
    line2="Kökü açmak ya da taş kanal kurmak mümkün."
    yes="Çözümleri gör"
   3:
    line1="Eski yatağı aç: muhafız yenilmeli."
    line2="Taş kanal: Boran'dan üç cevherle yapım."
    yes="Eski yatağı aç";no="Taş kanal (3)"
   4:
    line1="Muhafız düştü; su ağzı açılabilir." if 1 in w.s.vaults else "Kök muhafızı hâlâ derinlerde."
    line2="Su akışını geri getir." if 1 in w.s.vaults else "Zindanın üç odasını tamamla."
    yes="Suyu aç" if 1 in w.s.vaults else "Geri dön"
   5:
    line1="Boran kanalı hazırlamadan çalışmaz."
    line2="Üç cevherle köye git."
   7:
    line1="Boran'ın hazırladığı taş kanal burada kurulabilir."
    line2="Suyu köklere dokunmadan ayır."
    yes="Kanalı kur"
   6,9:
    line1="Eski yatağın suyu temiz akıyor."
    line2="Köklerin çevresi yeniden yeşeriyor."
   8,10:
    line1="Taş yan kanal kökleri yerinde bırakıyor."
    line2="Su yeniden köye doğru gidiyor."
 w.speech(title,line1,feedback if feedback!="" else line2,yes,no)
