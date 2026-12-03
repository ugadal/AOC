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

#~ proc genrpos(p:pos,t:int):seq[square]=
  #~ let (r,c)=p
  #~ for rot in 0 ..< t:
    #~ var z : square= @[]
    #~ z.add((r,c+rot))
    #~ z.add((r+rot,c+t))
    #~ z.add((r+t-rot,c))
    #~ z.add((r+t,c+t-rot))
    #~ result.add z
 
  
  
  
proc sq(p:pos,t:int):bool=
  return genpos(p,t).allIt(it in M)
var res=0
for tc in 1 .. mxt:
  for r in 0 .. R-tc:
    for c in 0 .. C-tc:
      if sq((r,c),tc):
        inc res
echo "p1: ",res
#~ res=0
#~ for tc in 1 .. mxt:
  #~ for r in 0 .. R-tc:
    #~ for c in 0 .. C-tc:
      #~ for sq in genrpos((r,c),tc):
        #~ if sq.allIt(it in M):inc res
#~ echo "p2: ",res
#~ res=0
#~ for a in M:
  #~ for b in M:
    #~ if a==b:continue
    #~ let dr=b[0]-a[0]
    #~ let dc=b[1]-a[1]
    #~ let c=(a[0]-dc,a[1]+dr)
    #~ let d=(b[0]-dc,b[1]+dr)
    #~ if c in M and d in M: inc res
#~ echo "p2: ", res div 4

import complex
type 
  cgrid = HashSet[Complex64]
var N: cgrid
for r,row in intxt:
  for c,s in row:
    if s=='#' : N.incl(complex(r.float,c.float))
#~ var mxt=min(R,C)
#~ dump(mxt)
res=0
var right=complex(0.0,1.0)
for a in N:
  for b in N:
    if a==b:continue
    let dv=(b-a)*right
    if b+dv in N  and a+dv in N: inc res
echo "p2: ",res div 4
