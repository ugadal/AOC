import std/[math, sequtils, strutils, tables, sets, unicode, complex]
#~ import utils
import sugar
import memo
import strscans
import algorithm
#~ type robot = object
  #~ trans: seq[array[4, int]]   
  #~ start: int              
proc exp(s,r,W:int,pat:seq[int]):Table[int,int]=
  var seen,tovisit,newstack:seq[int]
  tovisit.add(s)
  var d=0
  while tovisit.len>0:
    newstack= @[]
    for p in tovisit:
      for np in [p+1,p-1,p+W,p-W]:
        if (np in pat or np==r) and np notin seen:newstack.add np
      seen.add p
      result[p]=d
    swap tovisit,newstack
    inc d
proc precompmove(s,r,W:int,pat,roc:seq[int]): Table[int,array[4,int]]=
  var lpat=pat
  lpat.add r
  lpat.add s
  for p in lpat:
    #~ result[p]= [-W,1,W,-1].mapit(if (p+it) in lpat: p+it else: p)
    echo p," ",[-W,1,W,-1].mapit(if (p+it) in lpat: p+it else: p)
let data="d10ex.txt".readfile
proc p1(t:string)=
  var L=t.splitlines()
  #~ let H=L.len
  let W=L[0].len
  var rob,she,roc,pat:seq[int]
  var rd : seq[Table[int,int]]
  var p=0
  for r,row in L:
    for c,ch in row:
      case ch
        of '@': rob.add p
        of 'S': she.add p
        of '#': roc.add p
        of '.': pat.add p
        else:discard
      inc p
  for i in 0 ..< rob.len:
    rd.add exp(she[i],rob[i],W,pat)
  for d in rd:
    echo d
  echo precompmove(she[0],rob[0],W,pat,roc)
for txt in data.split("\n\n"):
  txt.p1
