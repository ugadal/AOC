import std/[math, sequtils, strutils, tables, sets, unicode, complex]
#~ import utils
import sugar
import memo
import strscans
import algorithm
#~ let parts="d12ex.txt".readfile.strip.split("\n\n\n")
let parts="d12.txt".readfile.strip.split("\n\n\n")
const st=r"""Room "$c":

$*

$*$."""

type 
  rock = (int,int)
  conn = (int,int)
  map = object
    mp : string
    w : int
    C : seq[conn]
    G : Table[rock,char]

proc nice(t:map)=
  for r in 0 ..< t.w:
    for c in 0 ..< t.w:
      stdout.write t.G[(r,c)]
    echo ""
  echo ""
proc fill(m:var map)=
  for row in 0 ..< m.w:
    for col in 0 ..< m.w:
      if m.G[(row,col)]=='.':
        let around=[(row-1,col),(row+1,col),(row,col+1),(row,col-1)]
        let car=around.filterit(it in m.G).mapit(m.G[it])
        if car.count('#')==3:
          m.G[(row,col)]='#'
          m.fill
  
proc mkmap(t:string):map =
  let d=t.splitlines
  result.w=d.len
  for r,row in d:
    for col,c in row:
      result.G[(r,col)]=c
  
proc extractinfo(t:string)=
  let (found,roomname,b,c)=t.scantuple(st)
  let tm=mkmap(b)
  var tz=mkmap(c)
  echo "==============="
  tz.nice
  tz.fill
  tz.nice

for i,p in parts:
  p.extractinfo
