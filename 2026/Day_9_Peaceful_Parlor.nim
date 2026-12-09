import std/[math, sequtils, strutils, tables, sets,unicode,complex]
#~ import utils
import sugar
import memo
import strscans
proc cp(r,c:int):Complex64=
  return complex(c.float,r.float)
type 
  pos = Complex64
  grid = Table[pos,char]
let data="""...#..
......
F...F.
L..7..
......
...#..""".splitlines
var G:grid
var R=data.len
var C=data[0].len
for r,line in data:
  for c,s in line:
    G[cp(c,r)]=s
dump(G)
