import std/[math, sequtils, strutils, tables, sets, unicode, complex]
#~ import utils
import sugar
import memo
import strscans
import algorithm
let parts="d12ex.txt".readfile.strip.split("\n\n\n")
const st=r"""Room "$c":

$*

$*$."""

type map = object
  mp:string
  w:int
proc nice(t:map)=
  var p=0
  for r in 0 ..< t.w:
    for c in 0 ..< t.w:
      stdout.write t.mp[p]
      inc p
    echo ""
      
proc mkmap(t:string):map =
  let d=t.splitlines
  result.w=d.len
  result.mp=d.join("")
  
proc extractinfo(t:string)=
  let (found,roomname,b,c)=t.scantuple(st)
  let tm=mkmap(b)
  let tz=mkmap(c)
  tz.nice

for i,p in parts:
  p.extractinfo
