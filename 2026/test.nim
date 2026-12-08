import std/[math, sequtils, strutils, tables, sets,re,strformat,hashes]
#~ import utils
import sugar
import memo
import strscans
import std/algorithm
var Lines = "d7.txt".readfile.strip.splitlines
type 
  node = ref object
    name: string
    pos:  (int,int)
    #~ links:  HashSet[node]
  Betweenrule = object
    mid,a,b:node
  distrule = object
    target,source:node
    dr,dc:int
var betweens: seq[Betweenrule]
var distrules: seq[distrule]
proc hash(n: node): Hash =
  result = hash(cast[pointer](n))
proc `$`(n: node): string =
  #~ result = n.name & " " & $n.pos & " -> " & $n.links.len & " links"
  result = n.name & " " & $n.pos

var AN: Table[string, node]
var r,c:int
var spot,refa,refb:string
#~ proc linkto(a,b:node)=
  #~ a.links.incl(b)
  #~ b.links.incl(a)
proc kp(n:node):bool=
  return n.pos!=(0,0)
proc nkp(n:node):bool=
  return not n.kp
for line in Lines:
  if line.scanf("$w is at $i,$i",spot,r,c):
    AN.mgetOrPut(spot, node(name: spot)).pos = (r, c)
  if line.scanf("$w is between $w and $w",spot,refa,refb):
    let sn=AN.mgetOrPut(spot,node(name: spot))
    let an=AN.mgetOrPut(refa,node(name: refa))
    let bn=AN.mgetOrPut(refb,node(name: refb))
    betweens.add Betweenrule(mid:sn,a:an,b:bn)
  if line.scanf("$w is $i,$i from $w",spot,r,c,refa):
    let sn=AN.mgetOrPut(spot,node(name: spot))
    let an=AN.mgetOrPut(refa,node(name: refa))
    distrules.add distrule(target:sn,source:an,dr:r,dc:c)
proc applydist():bool=
  result=false
  for rule in distrules:
    if rule.target.kp and rule.source.kp:continue
    if rule.target.kp and rule.source.nkp:
      let r=rule.target.pos[0]-rule.dr
      let c=rule.target.pos[1]-rule.dc
      rule.source.pos=(r,c)
      result=true
    elif rule.target.nkp and rule.source.kp:
      let r=rule.source.pos[0]+rule.dr
      let c=rule.source.pos[1]+rule.dc
      rule.target.pos=(r,c)
      result=true
proc applymid():bool=
  result=false
  for rule in betweens:
    if rule.mid.nkp and rule.a.kp and rule.b.kp:
      let r=(rule.a.pos[0]+rule.b.pos[0]) div 2
      let c=(rule.a.pos[1]+rule.b.pos[1]) div 2
      rule.mid.pos=(r,c)
      result=true
    if rule.mid.kp and rule.a.kp and rule.b.nkp:
      let r=2*rule.mid.pos[0]-rule.a.pos[0]
      let c=2*rule.mid.pos[1]-rule.a.pos[1]
      rule.b.pos=(r,c)
      result=true
    if rule.mid.kp and rule.a.nkp and rule.b.kp:
      let r=2*rule.mid.pos[0]-rule.b.pos[0]
      let c=2*rule.mid.pos[1]-rule.b.pos[1]
      rule.a.pos=(r,c)
      result=true
proc repab(r: var distrule,a,b:node)=
  if r.source==b:r.source=a
  if r.target==b:r.target=a
proc repab(r: var Betweenrule,a,b:node)=
  if r.a==b:r.a=a
  if r.b==b:r.b=a
  if r.mid==b:r.mid=a
proc repinrules(keep,drop:node)=
  if keep==drop: return
  for rule in distrules.mitems:rule.repab(keep,drop)
  for rule in betweens.mitems:rule.repab(keep,drop)
  if keep.nkp and drop.kp:keep.pos=drop.pos
  for val in AN.mvalues:
    if val==drop:val=keep  

proc distresolution():bool=
  for i in 0 ..< distrules.len-1:
    let da=distrules[i]
    for j in i+1 ..< distrules.len:
      let db=distrules[j]
      if da.dr==db.dr and da.dc==db.dc:
        if da.source==db.source and da.target!=db.target:
          echo "dist Hit ",da," ",db
          repinrules(da.target,db.target)
          return true
        if da.source!=db.source and da.target==db.target:
          echo "dist Hit ",da," ",db
          repinrules(da.source,db.source)
          return true
      if da.dr == -db.dr and da.dc == -db.dc:
        if da.source==db.target and da.target!=db.source:
          echo "dist Hit ",da," ",db
          repinrules(da.target,db.source)
          return true
        if da.source!=db.target and da.target==db.source:
          echo "dist Hit ",da," ",db
          repinrules(da.source,db.target)
          return true

proc betweenresolution():bool=
  for i,ra in betweens[0 ..< ^1]:
    for rb in betweens[i+1 .. ^1]:
      #~ ABX ABY
      if ra.a == rb.a and ra.mid == rb.mid and ra.b!=rb.b:
        repinrules(ra.b, rb.b)
        echo "Hit ",ra," ",rb
        return true
      #~ ABX YBA
      if ra.a == rb.b and ra.mid == rb.mid and ra.b!=rb.a:
        repinrules(ra.b, rb.a)
        echo "Hit ",ra," ",rb
        return true
      #~ XBC YBC
      if ra.a != rb.a and ra.mid == rb.mid and ra.b==rb.b:
        repinrules(ra.a, rb.a)
        echo "Hit ",ra," ",rb
        return true
      #~ XBC CBY
      if ra.a != rb.b and ra.mid == rb.mid and ra.b==rb.a:
        repinrules(ra.a, rb.b)
        echo "Hit ",ra," ",rb
        return true
      #~ AXB AYB
      if ra.a == rb.a and ra.mid != rb.mid and ra.b==rb.b:
        repinrules(ra.mid, rb.mid)
        echo "Hit ",ra," ",rb
        return true
      #~ AXB BYA
      if ra.a == rb.b and ra.mid != rb.mid and ra.b==rb.a:
        repinrules(ra.mid, rb.mid)
        echo "Hit ",ra," ",rb
        return true
  return false
proc posresolution():bool=
  var bypos:Table[(int,int),node]
  for n in AN.values:
    if n.kp:
      if n.pos in bypos:
        let original=bypos[n.pos]
        if original != n:
          echo "same pos hit ",original, " ",n
          repinrules(original,n)
          return true
      else: bypos[n.pos]=n
  return false
proc addable(da:distrule):bool=
  if da.target==da.source: return false
  let t=da.target
  let s=da.source
  let dr=da.dr
  let dc=da.dc
  for db in distrules:
    if (db.target == t and db.source == s and db.dr == dr and db.dc == dc) or (db.target == s and db.source == t and db.dr == -dr and db.dc == -dc):
      return false
  return true
proc newrules():bool=
  for mr in betweens:
    for dr in distrules:
      if dr.source==mr.a and dr.target==mr.b:
        let tdr=dr.dr div 2
        let tdc=dr.dc div 2
        let nra=distrule(target:mr.mid,source:mr.a,dr:tdr,dc:tdc)
        if addable(nra):
          distrules.add nra
          return true
        let nrb=distrule(target: mr.mid, source: mr.b, dr: -tdr, dc: -tdc)
        if addable(nrb):
          distrules.add nrb
          return true
      if dr.source==mr.b and dr.target==mr.a:
        let tdr=dr.dr div 2
        let tdc=dr.dc div 2
        let nra=distrule(target:mr.mid,source:mr.a,dr: -tdr,dc: -tdc)
        if addable(nra):
          distrules.add nra
          return true
        let nrb=distrule(target: mr.mid, source: mr.b, dr: tdr, dc: tdc)
        if addable(nrb):
          distrules.add nrb
          return true
      if dr.source==mr.a and dr.target==mr.mid:
        let nra=distrule(target:mr.b,source:mr.mid,dr:dr.dr,dc:dr.dc)
        if addable(nra):
          distrules.add nra
          return true
      if dr.source==mr.mid and dr.target==mr.a:
        let nra=distrule(target: mr.mid, source: mr.b, dr: dr.dr,dc: dr.dc)
        if addable(nra):
          distrules.add nra
          return true
      if dr.source==mr.b and dr.target==mr.mid:
        let nra=distrule(target:mr.a,source:mr.mid,dr:dr.dr,dc:dr.dc)
        if addable(nra):
          distrules.add nra
          return true
      if dr.source==mr.mid and dr.target==mr.b:
        let nra=distrule(target: mr.mid, source: mr.a, dr: dr.dr,dc: dr.dc)
        if addable(nra):
          distrules.add nra
          return true
  return false      
proc simplify():bool=
  result=false
  while applydist() : 
    echo "dist "
    result=true
  while applymid() : 
    echo "between "
    result=true
  while betweenresolution() : 
    echo "between extraction"
    result=true
  while posresolution() : 
    echo "same pos simplified"
    result=true
  while distresolution() : 
    echo "dist simplified"
    result=true
  while newrules():
    echo "new rule "
    result = true  
while simplify():
  echo "simplified"
echo AN["SHOVEL"]
echo AN["X"]
let targetX = AN["X"]
echo "Node final pour X : ", targetX
for b in betweens:
  if b.mid == targetX or b.a == targetX or b.b == targetX:
    echo "BETWEEN sur X : ", b
for d in distrules:
  if d.target == targetX or d.source == targetX:
    echo "DIST sur X : ", d
