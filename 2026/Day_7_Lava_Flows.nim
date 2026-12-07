import std/[math, sequtils, strutils, tables, sets]
#~ import utils
import sugar
import memo
import strscans
var Lines = "d7.txt".readfile.strip.splitlines
type
  pos = (int,int)
var M:Table[string, pos]
var r,c:int
var spot,refa,refb:string
var loop=0
while "SHOVEL" notin M:
  inc loop
  echo "looping ",loop
  var torem:seq[string] = @[]
  for l in Lines:
    if l.scanf("$w is at $i,$i",spot,r,c):
      M[spot]=(r,c)
      torem.add l
    if l.scanf("$w is between $w and $w",spot,refa,refb):
      if refa in M and refb in M:
        let nr=(M[refa][0]+M[refb][0]) div 2
        let nc=(M[refa][1]+M[refb][1]) div 2
        M[spot]=(nr,nc)
        torem.add l
    #~ B is +17,-161 from A
    if l.scanf("$w is $i,$i from $w",spot,r,c,refa):
      if refa in M :
        let nr=M[refa][0]+r
        let nc=M[refa][1]+c
        M[spot]=(nr,nc)
        torem.add l
  Lines.keepitif(it notin torem)
  if torem.len==0:
    echo "nothing added ",M.len
    break
echo "p1: ",M["SHOVEL"]
