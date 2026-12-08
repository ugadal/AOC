import std/[math, sequtils, strutils, tables, sets,re,strformat]
#~ import utils
import sugar
import memo
import strscans
import std/algorithm
var Lines = "d7.txt".readfile.strip.splitlines
var BR,OR:seq[string] = @[]
type
  pos = (int,int)
var vect : seq[seq[string]]
var ta,tb,tc:string
proc intersec(va,vb:seq[string]):int=
  return (va.tohashset * vb.tohashset).len
for l in Lines:
    if l.scanf("$w is between $w and $w",ta,tb,tc):
      BR.add l
      let tv=[ta,tb,tc].toseq
      vect.add tv
    else:OR.add l
echo BR.len
echo OR.len
var subst=0
var SUBS:seq[Hashset[string]]
proc link(a,b:string)=
  var ida= -1
  var idb= -1
  for i,s in SUBS:
    if a in s:ida=i
    if b in s:idb=i
  if ida == -1 and idb == -1:SUBS.add [a, b].toHashSet
  elif ida != -1 and idb == -1:SUBS[ida].incl b
  elif ida == -1 and idb != -1:SUBS[idb].incl a
  elif ida!=idb:
    SUBS[ida].incl(SUBS[idb])
    SUBS.del(idb)
  else:
    assert ida==idb

for ia,va in vect:
  for vb in vect[ia+1 .. ^1]:
    let ints=va.intersec(vb)
    if ints==2: 
      echo va," ",vb
      if va[0]==vb[0] and va[1]==vb[1]: link(va[2],vb[2])
      elif va[0]==vb[0] and va[2]==vb[2]: link(va[1],vb[1])
      elif va[0]==vb[0] and va[2]==vb[1]: link(va[1],vb[2])
      elif va[0]==vb[0] and va[1]==vb[2]: link(va[2],vb[1])
      elif va[1]==vb[2] and va[2]==vb[1]: link(va[0],vb[0])
      elif va[1]==vb[1] and va[2]==vb[2]: link(va[0],vb[0])
      else:
        echo "unknown situation ",va," ",vb
        quit()
    #~ elif ints==1:
      #~ if va[0]==vb[2]:continue
      #~ if va[2]==vb[1]:continue
      #~ if va[1]==vb[0]:continue
      #~ echo "unknown situation ",va," ",vb
      #~ quit()
let target="X"
for i,s in SUBS:
  echo i," ",s
echo SUBS.len
var conver:Table[string,string]
for i,s in SUBS:
  let nn="SUBST" & $i
  for k in s:
    conver[k]=nn
#~ echo conver
echo conver[target]
proc gsn(s:string):string=
  return conver.getordefault(s,s)
var r,c:int
var spot,refa,refb:string
var Newrules:seq[string] = @[]
for line in Lines:
  if line.scanf("$w is at $i,$i",spot,r,c):
    Newrules.add line.replace(spot,spot.gsn)
  if line.scanf("$w is between $w and $w",spot,refa,refb):
    Newrules.add &"{spot.gsn} is between {refa.gsn} and {refb.gsn}"
  if line.scanf("$w is $i,$i from $w",spot,r,c,refa):
    Newrules.add &"{spot.gsn} is {r},{c} from {refa.gsn}"
Newrules=Newrules.tohashset.toseq
for i,r in Newrules:
  echo i," ",r
#~ quit()

var M:Table[string, pos]

var loop=0
while target notin M:
  inc loop
  echo "looping ",loop
  var torem:seq[string] = @[]
  for l in Newrules:
    if l.scanf("$w is at $i,$i",spot,r,c):
      M[spot.gsn]=(r,c)
      torem.add l
    if l.scanf("$w is between $w and $w",spot,refa,refb):
      refa=refa.gsn
      refb=refb.gsn
      spot=spot.gsn
      if refa in M and refb in M:
        let nr=(M[refa][0]+M[refb][0]) div 2
        let nc=(M[refa][1]+M[refb][1]) div 2
        M[spot]=(nr,nc)
        torem.add l
      elif spot in M and refa in M:
        let nr=2*M[spot][0]-M[refa][0]
        let nc=2*M[spot][1]-M[refa][1]
        M[refb]=(nr,nc)
        torem.add l
      elif spot in M and refb in M:
        let nr=2*M[spot][0]-M[refb][0]
        let nc=2*M[spot][1]-M[refb][1]
        M[refa]=(nr,nc)
        torem.add l
    #~ B is +17,-161 from A
    if l.scanf("$w is $i,$i from $w",spot,r,c,refa):
      refa=refa.gsn
      refb=refb.gsn
      spot=spot.gsn
      if refa in M :
        let nr=M[refa][0]+r
        let nc=M[refa][1]+c
        M[spot]=(nr,nc)
        torem.add l
      elif spot in M :
        let nr=M[spot][0]-r
        let nc=M[spot][1]-c
        M[refa]=(nr,nc)
        torem.add l
  Newrules.keepitif(it notin torem)
  if torem.len==0:
    echo "nothing added ",M.len
    break
echo "p1: shovel: ",M["SHOVEL"]
if "X" in M or "X".gsn in M:
  echo M["X".gsn]
else:
  for i,line in Newrules:
    echo "remnant : ",i," ",line
echo "p1: shovel: ",M["SHOVEL"]
