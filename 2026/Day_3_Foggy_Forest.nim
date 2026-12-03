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
  square=seq[pos]
  
var M: grid
for r,row in intxt:
  for c,s in row:
    if s=='#' : M.incl((r,c))
var mxt=min(R,C)
dump(mxt)

proc genpos(p:pos,t:int):square=
  let (r,c)=p
  result.add((r,c))
  result.add((r,c+t))
  result.add((r+t,c+t))
  result.add((r+t,c))

proc genrpos(p:pos,t:int):seq[square]=
  let (r,c)=p
  for rot in 0 ..< t:
    var z:square= @[]
    z.add((r,c+rot))
    #~ discard
  
  
  
  
proc sq(p:pos,t:int):bool=
  return genpos(p,t).allIt(it in M)
var res=0
for tc in 1 .. mxt:
  for r in 0 .. R-tc:
    for c in 0 .. C-tc:
      if sq((r,c),tc):
        inc res
echo "p1: ",res
echo genrpos((1,1),4)
