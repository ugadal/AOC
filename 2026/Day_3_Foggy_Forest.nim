import std/[math, sequtils, strutils, tables, sets]
#~ import utils
import sugar
import memo
#~ import algorithm
var intxt = readfile("d3.txt").strip.splitlines.toseq
var R=intxt.len
var C=intxt[0].len
type
  pos = (int,int)
  grid = HashSet[pos]
  
var M: grid
for r,row in intxt:
  for c,s in row:
    if s=='#' : M.incl((r,c))
var mxt=min(R,C)
dump(mxt)
proc sq(p:pos,t:int):bool=
  var (r,c)=p
  if (r,c) notin M:return false
  if (r+t,c) notin M:return false
  if (r+t,c+t) notin M:return false
  if (r,c+t) notin M:return false
  true
var res=0
for tc in 1 .. mxt:
  for r in 0 .. R-tc:
    for c in 0 .. C-tc:
      if sq((r,c),tc):
        inc res
echo "p1: ",res
#~ for (r,c) in M:
  #~ echo r," ",c
  #~ for (b,d) in M:
    #~ if b<=r:continue
    #~ if d<=c:continue
    #~ echo b," ",d
