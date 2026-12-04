import std/[math, sequtils, strutils, tables, sets]
#~ import utils
import sugar
import memo
#~ import algorithm
var intxt = readfile("d4.txt").strip.splitlines.toseq
import itertools
iterator ac(mx:int):string=
  let pool="roygvb"
  for z in 1 .. mx:
    for i in product(pool, repeat = z):
      yield i.join

proc match(x,y:string):bool=
  for i,c in x:
    if c=='?':continue
    let d=y[i mod y.len]
    if c!=d:return false
  true
var res=0
#~ for l in intxt:
  #~ for c in ac(l.len):
    #~ if l.match(c):
      #~ echo l," ",c
      #~ res+=c.len
      #~ break
echo "p1: ",res
let z="rro???g?g?????r???????g???yy?v?o???vb?g???y??v?or????r?o????????r??v?r"
let t="c"
let l="abcdefghij"
echo l[0..<4]
echo l[4..<8]
echo l[8..<min(12,l.len)]
proc cutter(s:string,l:int):seq[string]=
  var pos=0
  while pos<=s.len:
    result.add s[pos..<min(pos+l,s.len)]
    pos+=l
 
echo l.cutter(3)
echo l.cutter(4)
echo l.cutter(6)
for v in z.cutter(8):
  echo v
