extends RefCounted
# Only local game dictionaries; never deserialize full objects.
const CURRENT = "user://canardi_20.save"
const BACKUP = CURRENT + ".bak"
const MANUAL_BACKUP = "user://canardi_20.manual.bak"
const VERSION = 20
const LEGACY = [19,18,17,16,15,14,13,12,11,10,9,8,6,5]

static func int_range(value, low, high):
 return typeof(value)==TYPE_INT and value>=low and value<=high

static func integer_list(value, low, high, length=-1):
 if typeof(value)!=TYPE_ARRAY or (length>=0 and value.size()!=length):return false
 for number in value:
  if not int_range(number,low,high):return false
 return true

static func number(value):
 return typeof(value) in [TYPE_INT,TYPE_FLOAT] and is_finite(float(value))

static func valid_item(item):
 if typeof(item)!=TYPE_DICTIONARY:return false
 for r in [["slot",0,2],["lv",1,20],["grade",0,3],["power",0,2147483647]]:
  if not int_range(item.get(r[0]),r[1],r[2]):return false
 for field in ["school","heirloom"]:
  if item.has(field) and not int_range(item[field],0,2):return false
 if item.has("locked") and typeof(item.locked)!=TYPE_BOOL:return false
 if item.has("forge") and not int_range(item.forge,0,3):return false
 if item.has("talisman_trait") and (not int_range(item.talisman_trait,1,2) or item.slot!=2 or item.lv<5 or item.grade<1 or item.has("heirloom")):return false
 return true

static func valid_record(data, current=false):
 if typeof(data)!=TYPE_DICTIONARY:return false
 # These are the original required state fields. Unknown fields are retained.
 for r in [["q",0,5],["xp",0,2147483647],["coin",0,2147483647],["ore",0,2147483647],["leaf",0,2147483647],["pot",0,2147483647],["blade",0,2],["round",1,2147483647]]:
  if not int_range(data.get(r[0]),r[1],r[2]):return false
 if not integer_list(data.get("skill"),0,2147483647,3):return false
 if not integer_list(data.get("marks"),0,5):return false
 var last=data.get("last")
 if typeof(last)!=TYPE_ARRAY or last.size()!=2 or not number(last[0]) or not number(last[1]):return false
 if absf(last[0])>100000 or absf(last[1])>100000:return false
 if typeof(data.get("used"))!=TYPE_DICTIONARY:return false
 if current and (data.get("save_version")!=VERSION or not data.has("player_hp")):return false
 if data.has("player_hp") and not int_range(data.player_hp,1,2147483647):return false
 if data.has("save_version") and (typeof(data.save_version)!=TYPE_INT or data.save_version>VERSION):return false
 for r in [["role",0,2],["discipline",0,2],["level_curve",1,VERSION],["training_stage",0,3],["cargo",-1,28],["grain",0,2147483647],["bad_luck",0,2147483647],["delivered",-1,2147483647],["bread_day",-1,2147483647]]:
  if data.has(r[0]) and not int_range(data[r[0]],r[1],r[2]):return false
 if data.has("clock") and (not number(data.clock) or data.clock<0):return false
 if data.has("difficulty") and not int_range(data.difficulty,0,2):return false
 if data.has("specialization") and not int_range(data.specialization,0,2):return false
 if data.has("onboarding") and not int_range(data.onboarding,0,4):return false
 if data.has("root_debt") and not int_range(data.root_debt,0,10):return false
 for name in ["intro_done","rescued","tips","reduced_fx","letter","citadel"]:
  if data.has(name) and typeof(data[name])!=TYPE_BOOL:return false
 for r in [["paths",0,23,-1],["loadout",0,2,3],["mastery",0,2,9],["trained",0,8,-1],["practice",0,2147483647,3],["deep",0,5,3],["trials",-1,2147483647,3],["oaths",0,2,3],["known_paths",0,23,-1],["known_skills",0,8,-1],["legacy_roots",0,14,-1],["fallen",0,2147483647,-1],["cleared",0,20,-1],["hunt_done",0,3,-1],["shipments",0,28,-1],["visited",0,6,-1],["shrines",0,6,-1],["towers",0,6,-1],["vaults",0,6,-1],["towns",0,6,-1]]:
  if data.has(r[0]) and not integer_list(data[r[0]],r[1],r[2],r[3]):return false
 if data.has("paths") and not data.has("loadout"):return false
 if data.has("discipline") and not data.has("deep"):return false
 if data.has("deep") and (data.deep[0]>4 or data.deep[1]>4):return false
 for name in ["harvest","field_notes","encounters"]:
  if not data.has(name):continue
  if typeof(data[name])!=TYPE_DICTIONARY:return false
  for key in data[name]:
   if not int_range(data[name][key],0,3 if name=="encounters" else 2147483647):return false
   if name=="encounters" and not int_range(key,0,20):return false
 for name in ["equipped","pack"]:
  if not data.has(name):continue
  if typeof(data[name])!=TYPE_ARRAY:return false
  if name=="equipped" and data[name].size()!=3:return false
  for item in data[name]:
   if name=="equipped" and item==null:continue
   if not valid_item(item):return false
 if data.has("drops"):
  if typeof(data.drops)!=TYPE_ARRAY:return false
  for drop in data.drops:
   if typeof(drop)!=TYPE_DICTIONARY or drop.get("k")!="drop" or not valid_item(drop.get("item")):return false
   var p=drop.get("p")
   if typeof(p)!=TYPE_VECTOR2 or not p.is_finite() or not int_range(drop.get("h"),1,1000):return false
 return true

static func read_record(path, current=false):
 var f=FileAccess.open(path,FileAccess.READ)
 if f==null:return null
 # FileAccess.store_var writes a four-byte length prefix. Reject incomplete records.
 if f.get_length()<8 or f.get_length()>40*1024*1024:return null
 var expected=f.get_32()
 if expected!=f.get_length()-4:return null
 var data=bytes_to_var(f.get_buffer(expected))
 f.close()
 return data if valid_record(data,current) else null

static func exists(path):
 return FileAccess.file_exists(path) or DirAccess.dir_exists_absolute(ProjectSettings.globalize_path(path))

# Optional metadata only: old V18/19/20 records without a generation remain valid.
static func generation(data):
 if data==null:return 0
 var n=data.get("save_generation",0)
 return n if int_range(n,1,9223372036854775806) else 0

static func newer_backup(candidate,selected):
 var a=generation(candidate.data)
 var b=generation(selected.data)
 if a>0 and b>0 and a!=b:return a>b
 # Unstamped legacy backups have only whole-second file timestamps.
 var am=FileAccess.get_modified_time(candidate.source)
 var bm=FileAccess.get_modified_time(selected.source)
 if am!=bm:return am>bm
 if (a>0)!=(b>0):return a>0
 # Ambiguous old tie: honor the explicitly requested checkpoint deterministically.
 return candidate.source==MANUAL_BACKUP

static func load_latest():
 var bad=[]
 if exists(CURRENT):
  var primary=read_record(CURRENT,true)
  if primary!=null:return {"data":primary,"source":CURRENT,"bad":bad,"recovered":false}
  bad.append(CURRENT.get_file())
 var chosen={}
 for path in [BACKUP,MANUAL_BACKUP]:
  if not exists(path):continue
  var data=read_record(path,true)
  if data==null:
   bad.append(path.get_file())
   continue
  var candidate={"data":data,"source":path}
  if chosen.is_empty() or newer_backup(candidate,chosen):chosen=candidate
 if not chosen.is_empty():
  return {"data":chosen.data,"source":chosen.source,"bad":bad,"recovered":true}
 # Older-format migration keeps the established newest-version-first fallback.
 for v in LEGACY:
  var path="user://canardi_%d.save"%v
  if not exists(path):continue
  var data=read_record(path,false)
  if data==null:
   bad.append(path.get_file())
   continue
  return {"data":data,"source":path,"bad":bad,"recovered":not bad.is_empty()}
 return {"data":null,"source":"","bad":bad,"recovered":false}

static func copy_file(source,target):
 return DirAccess.copy_absolute(ProjectSettings.globalize_path(source),ProjectSettings.globalize_path(target))==OK

static func rename_file(source,target):
 return DirAccess.rename_absolute(ProjectSettings.globalize_path(source),ProjectSettings.globalize_path(target))==OK

# Recheck at confirmation: a valid record found meanwhile must never be reset.
# Copies are verified byte-for-byte and kept even if a later copy/save fails.
static func archive_unreadable():
 var scan=load_latest()
 if scan.data!=null:return {"ok":false,"valid_found":true}
 var files=scan.bad.duplicate()
 for staged in [CURRENT+".tmp",BACKUP+".tmp",MANUAL_BACKUP+".tmp"]:
  if exists(staged):files.append(staged.get_file())
 var stem="user://canardi_recovery_"+str(Time.get_unix_time_from_system()).replace(".","_")
 var suffix=0
 while exists(stem+"_"+str(suffix)):suffix+=1
 var folder=stem+"_"+str(suffix)
 if DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(folder))!=OK:return {"ok":false}
 for name in files:
  var source="user://"+name
  var dest=folder+"/"+name
  if not FileAccess.file_exists(source) or not copy_file(source,dest):return {"ok":false}
  var digest=FileAccess.get_sha256(source)
  if digest.is_empty() or FileAccess.get_sha256(dest)!=digest:return {"ok":false}
 return {"ok":true,"folder":folder,"count":files.size()}

static func preserve_unreadable(path):
 var stem=path+".unreadable."+str(Time.get_unix_time_from_system())
 var suffix=0
 while exists(stem+str(suffix)):suffix+=1
 var dest=stem+str(suffix)
 if not copy_file(path,dest):return false
 var digest=FileAccess.get_sha256(path)
 return not digest.is_empty() and FileAccess.get_sha256(dest)==digest

static func write_record(state):
 var primary=read_record(CURRENT,true) if exists(CURRENT) else null
 var backup=read_record(BACKUP,true) if exists(BACKUP) else null
 var manual=read_record(MANUAL_BACKUP,true) if exists(MANUAL_BACKUP) else null
 var record=state.duplicate()
 var newest=maxi(maxi(generation(state),generation(primary)),maxi(generation(backup),generation(manual)))
 record.save_generation=mini(newest+1,9223372036854775806)
 var tmp=CURRENT+".tmp"
 var f=FileAccess.open(tmp,FileAccess.WRITE)
 if not f:return false
 f.store_var(record)
 f.flush()
 var ok=f.get_error()==OK
 f.close()
 if not ok or read_record(tmp,true)==null:return false
 # Stage the last readable primary in a separate file; the existing backup
 # remains untouched if copying or validating the staged backup fails.
 var primary_valid=primary!=null
 var backup_valid=backup!=null
 if primary_valid:
  if exists(BACKUP) and not backup_valid and not preserve_unreadable(BACKUP):return false
  if not copy_file(CURRENT,BACKUP+".tmp") or read_record(BACKUP+".tmp",true)==null:return false
  if not rename_file(BACKUP+".tmp",BACKUP):return false
 else:
  # Preserve unreadable bytes before replacing them, including a corrupt backup.
  if exists(CURRENT) and not preserve_unreadable(CURRENT):return false
  if not backup_valid:
   if exists(BACKUP) and not preserve_unreadable(BACKUP):return false
   # The first saved state has a usable backup too.
   if not copy_file(tmp,BACKUP+".tmp") or read_record(BACKUP+".tmp",true)==null:return false
   if not rename_file(BACKUP+".tmp",BACKUP):return false
 if not rename_file(tmp,CURRENT):return false
 state.save_generation=record.save_generation
 return true


static func copy_manual_backup():
 # Explicit player request only; never overwrite the automatic .bak or legacy records.
 if read_record(CURRENT,true)==null:return false
 var staged=MANUAL_BACKUP+".tmp"
 if not copy_file(CURRENT,staged) or read_record(staged,true)==null:return false
 return rename_file(staged,MANUAL_BACKUP)
