import std/[math, sequtils, strutils, tables, sets, unicode, complex]
#~ import utils
import sugar
import memo
import strscans
import algorithm
proc p1(txt:string)=
  var i,j,v=2026
  var c:char
  for line in txt.splitlines:
    if line.scanf("acc = acc + $i if acc $c $i",i,c,j):
      case c
        of '<':
          if v<j:v+=i
        of '>':
          if v>j:v+=i
        else:discard
    elif line.scanf("acc = acc + $i$.",i):
      v+=i
    elif line.scanf("acc = $i - acc if acc $c $i",i,c,j):
      case c:
        of '<':
          if v<j:v=i-v
        of '>':
          if v>j:v=i-v
        else:discard
    elif line.scanf("acc = $i - acc",i):
      v=i-v
    else:
      echo "unknown ",line
  echo "p1: ",v
type seg=(int,int)
proc shv(v:seg,a:int):seg=
  return (v[0]-a,v[1]-a)
iterator filtlow(v: seg, i, a: int): seg =
  let d0 = v[0] - i
  let d1 = v[1] - i

  if v[0] >= a:
    yield v
  elif d1 < a and v[1] < a:
    yield (d0, d1)
  else:
    # Branche basse (x < a) : s'arrête à min(d1, a - 1)
    let lowEnd = min(d1, a - 1)
    if d0 <= lowEnd:
      yield (d0, lowEnd)

    # Branche haute (x >= a) : évite le doublon si i > 0
    let highStart = max(v[0], a + max(0, i))
    if highStart <= v[1]:
      yield (highStart, v[1])

 
proc p2(txt:string)=
  var i,j:int
  var valid:seq[(int,int)]
  valid.add (2026,2026)
  var AL =txt.splitlines
  AL.reverse()
  for l in AL:
    echo l
    if l.scanf("acc = acc + $i$.", i ):
      valid=valid.mapit(it.shv(i))
    if l.scanf("acc = acc + $i if acc < $i", i,j ):
     valid = collect(newSeq):
       for s in valid:
         for part in filtlow(s,i,j): part
     echo valid
for data in "d11ex.txt".readfile.split("\n\n"):
  p1(data.strip)
  p2(data.strip)
for data in "d11.txt".readfile.split("\n\n"):
  p1(data.strip)
  
let v=(1,1)
echo v.shv(5)
