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

iterator filhigrev(v: seg, i, a: int): seg =
  let z=i-a
  if v[0]<z : yield ( max(i-v[1],a+1), i-v[0] )
  if v[0]<=a : yield (v[0], min(a,v[1]))
iterator fillowrev(v: seg, i, a: int): seg =
  let z=i-a
  if v[1]>z: yield(i-v[1],min(a-1,i-v[0]))
  if v[1]>=a: yield(max(v[0],a),v[1])  
proc shv(v:seg,a:int):seg=
  return (v[0]-a,v[1]-a)
proc shrv(v:seg,a:int):seg=
  return (a-v[1],a-v[0])
iterator filtlow(v: seg, i, a: int): seg =
  let z=a+i
  if v[0]<z:     yield (v[0]-i,min(a-1,v[1]-i))
  if v[1]>=a:    yield (max(a,v[0]),v[1])
iterator filthigh(v: seg, i, a: int): seg =
  let z=a+i
  if v[1] > z : yield ( max(a+1, v[0]-i), v[1]-i )
  if v[0] <= a : yield ( v[0], min(a,v[1]))
 
proc p2(txt:string)=
  var i,j:int
  var valid:seq[(int,int)]
  valid.add (2026,2026)
  echo valid
  var AL =txt.splitlines
  AL.reverse()
  proc simplify()=
    var i=0
    block go:
      echo "entry: ", valid.len
      #~ for i in 0 ..< valid.len - 1:
      while i < valid.len-1:
        let (a,b)=valid[i]
        var j=i+1
        while j < valid.len:
        #~ for j in i+1 ..< valid.len:
          #~ let (a,b)=valid[i]
          let (c,d)=valid[j]
          if c == b+1:
            valid.del(j)
            valid.del(i)
            valid.add (a,d)
            echo "simplified concat a"
            dump((a,b,c,d))
            break go
          if b == c:
            valid.del(j)
            valid.del(i)
            valid.add (a,d)
            echo "simplified concat b"
            dump((a,b,c,d))
            break go
          if d == a:
            valid.del(j)
            valid.del(i)
            valid.add (c,b)
            echo "simplified concat c"
            dump((a,b,c,d))
            break go
          if a == d+1:
            valid.del(j)
            valid.del(i)
            valid.add (c,b)
            echo "simplified concat d "
            dump((a,b,c,d))
            break go
          if a<c and b>c:
            valid.del(j)
            valid.del(i)
            valid.add (a,d)
            echo "simplified overlap a"
            dump((a,b,c,d))
            break go
          if c<a and d>a:
            valid.del(j)
            valid.del(i)
            valid.add (c,b)
            echo "simplified overlap b"
            dump((a,b,c,d))
            break go
          inc j
        inc i
            
  for l in AL:
    #~ echo l
    if l.scanf("acc = acc + $i$.", i ):
      valid=valid.mapit(it.shv(i))
      #~ echo valid
    if l.scanf("acc = $i - acc$.", i ):
      valid=valid.mapit(it.shrv(i))
      #~ echo valid
    if l.scanf("acc = acc + $i if acc > $i", i,j ):
     valid = collect(newSeq):
       for s in valid:
         for part in filthigh(s,i,j): part
     #~ echo valid
    if l.scanf("acc = acc + $i if acc < $i", i,j ):
     valid = collect(newSeq):
       for s in valid:
         for part in filtlow(s,i,j): part
     #~ echo valid
    if l.scanf("acc = $i - acc if acc < $i", i,j ):
     valid = collect(newSeq):
       for s in valid:
         for part in fillowrev(s,i,j): part
     #~ echo valid
    if l.scanf("acc = $i - acc if acc > $i", i,j ):
     valid = collect(newSeq):
       for s in valid:
         for part in filhigrev(s,i,j): part
     #~ echo valid
    valid=valid.toset.toseq
    #~ echo valid
    simplify()
    #~ echo valid
  valid.sort
  echo valid.mapit(it[1]-it[0]+1).sum
for data in "d11.txt".readfile.split("\n\n"):
  p1(data.strip)
  p2(data.strip)
#~ for data in "d11.txt".readfile.split("\n\n"):
  #~ p1(data.strip)
  
#~ let v=(1,1)
#~ echo v.shv(5)
#~ for p in filtlow((80,110),-6,100):
  #~ echo p
