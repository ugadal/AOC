import std/[enumerate, math, os, sequtils, sets, strutils, tables]
import utils
import sugar
import memo
import algorithm
import strscans
#~ type
  #~ pos = (int, int)
  #~ stack = (pos, pos)
  #~ pack = HashSet[pos]
type Aiguille = object
  pos: int
  move: int
  speed: int
  #~ lastshift:(int,int)
  pp: int
#~ proc step(a: var Aiguille)=
  #~ if a.move>0:
    #~ let f=a.pos+a.speed
    #~ if a.speed>0:
      #~ a.lastshift=(a.pos,f mod a.pp)
    #~ else:  
      #~ a.lastshift=(f mod a.pp,a.pos)
    #~ a.move.dec 1
    #~ a.pos=f
  #~ else:
    #~ a.lastshift=(a.pos,a.pos)
let nfs = currentSourcePath.extractFilename.splitFile.name
var dex1 = rex(nfs, 1)
var dex2 = rex(nfs, 2)
var dex3 = rex(nfs, 3)
  #~ var dex4 = rex(nfs, 4)
  #~ var dex5 = rex(nfs, 5)
  #~ var dex6 = rex(nfs, 6)
  #~ var dex7 = rex(nfs, 7)
var dp1 = rp(nfs, 1)
  #~ var dp2 = rp(nfs, 2)
  #~ var dp3 = rp(nfs, 3)

proc pgcd(a,b:int):int=
  var (x,y)=(a,b)
  while y>0:
    (x,y)=(y,x mod y)
  return x
proc ppcm(a,b:int):int=
  return a*b div pgcd(a,b)
proc initAiguilles(t: string): seq[Aiguille] =
  for l in t.splitlines:
    let parts = l.split(" ")
    let items = parts[1].split(":")
    #~ dump(items)
    case parts[0]:
    of "hands":
      var pp=items.mapit(it.parseint).foldl(ppcm(a,b))
      #~ dump(pp)
      result = items.mapit(Aiguille(speed: pp div it.parseint,pp:pp))
    of "direction":
      for i, d in items:
        if d == "CCW": result[i].speed *= -1
    of "current":
      for i, v in items:
        result[i].pos = v.parseint * result[i].speed.abs
    of "move":
      for i, v in items:
        result[i].move = v.parseint
    else: discard

proc posatt(a:Aiguille,t:int):int=
  let v=(a.pos+a.speed*min(a.move,t)).euclmod a.pp
  return v
proc easn(a:int,pp:int):int=
  if a > (pp div 2) : return a-pp
  if a <= -(pp div 2) : return a+pp
  a
proc cross(a,b:Aiguille,t:int):bool=
  let i=(a.posatt(t)-b.posatt(t)).easn(a.pp)
  dump(i)
  let j=(a.posatt(t+1)-b.posatt(t+1)).easn(a.pp)
  dump(j)
  #~ dump((a.posatt(t),b.posatt(t)))
  #~ dump((a.posatt(t+1),b.posatt(t+1)))
  if i<0 and j>=0:return true
  #~ if i*j<0:return true
  #~ if i*j>0:return false
  #~ if i!=0 and j==0 :return true
  false
proc cta(v:seq[Aiguille]):int=
  let mxt=v.mapit(it.move).max
  let(a,b,c)=(v[0],v[1],v[2])
  for t in 0 .. mxt:
    #~ if cross(a,b,t):
      #~ result.inc
      #~ echo "ab ",t," ",result
    if cross(a,c,t):
      result.inc 
      echo "ac ",t," ",result
    #~ if cross(b,c,t):
      #~ result.inc
      #~ echo "bc ",t," ",result
when isMainModule:
  echo "examples\n"
  var v=initaiguilles(dex1)
  #~ for t in 0 .. 10:
    #~ echo v[0].posatt(t)," ",v[1].posatt(t)," ",v[2].posatt(t)
    #~ echo v[0].posatt(t)-v[1].posatt(t)," ",(v[0].posatt(t)-v[1].posatt(t)).easn(24)
    
  #~ echo v
  #~ echo v.cta
  #~ echo initaiguilles(dex1).cta
  echo initaiguilles(dex2).cta
  #~ let mxt=v.mapit(it.move).max
  #~ echo(mxt)
  #~ for t in 0 .. mxt:
    #~ echo t," ",t+1," 1 2 ",cross(v[0],v[1],t)
    #~ echo t," ",t+1," 1 3 ",cross(v[0],v[2],t)
    #~ echo t," ",t+1," 2 3 ",cross(v[1],v[2],t)
    #~ echo "t0: ",v[0].posatt(t)
    #~ echo "t1: ",v[1].posatt(t)
    #~ echo "t2: ",v[2].posatt(t)
  #~ echo "exp1: ", p1(dex1)
  #~ echo "exp2_1: ",p2(dex2)
  #~ echo "exp2_2: ",p2(dex3)
  #~ echo "exp3_1: ",p2(dex4)
  #~ echo "exp3_2: ",p2(dex5)
  #~ echo "exp3_3: ",p2(dex6)
  #~ echo "exp3_t: ",p2(dex7)

  echo "Main:\n"
  #~ echo "p1: ", p1(dp1)
  #~ echo "p2: ", p2(dp2)
  #~ echo "p3: ", p2(dp3)
  #~ var (a,b)=(7,8)
  #~ (b,a)=(a,b)
  #~ dump((a,b))
  #~ dump(pgcd(518,30))
  #~ dump(ppcm(518,30))
  
