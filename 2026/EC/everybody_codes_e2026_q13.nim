import std/[enumerate, math, os, sequtils, sets, strutils, tables]
import utils
import sugar
import memo
import algorithm
import strscans
let nfs = currentSourcePath.extractFilename.splitFile.name
var dex1 = rex(nfs, 1)
var dex2 = rex(nfs, 2)
var dex3 = rex(nfs, 3)
var dp1 = rp(nfs, 1)
var N=0
type Aiguille = object
  pos: int
  move: int
  speed: int

proc initAiguilles(t: string): seq[Aiguille] =
  for l in t.splitlines:
    let parts = l.split(" ")
    let items = parts[1].split(":")
    case parts[0]:
    of "hands":
      N = items.mapIt(it.parseInt).foldl(lcm(a, b))
      result = items.mapit(Aiguille(speed: N div it.parseint))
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

proc posBrute(a: Aiguille, t: int): int =
  return a.pos + a.speed * min(a.move, t)

proc posCadran(a: Aiguille, t: int): int =
  return posBrute(a, t).euclmod N

proc vaCroiser(a, b: Aiguille, t: int): bool =
  let pA0 = posBrute(a, t)
  let pB0 = posBrute(b, t)
  let pA1 = posBrute(a, t + 1)
  let pB1 = posBrute(b, t + 1)
  var d0 = (pA0 - pB0).euclmod N
  if d0 > N div 2:
    d0 -= N
  let deltaRel = (pA1 - pA0) - (pB1 - pB0)
  let d1 = d0 + deltaRel
  return (d0 < 0 and d1 >= 0) or (d0 > 0 and d1 <= 0)

proc cta(v:seq[Aiguille]):int=
  let mxt=v.mapit(it.move).max
  let(a,b,c)=(v[0],v[1],v[2])
  for t in 0 .. mxt:
    if vaCroiser(a,b,t):
      result.inc
      #~ echo "ab ",t," ",result
    if vaCroiser(a,c,t):
      result.inc 
      #~ echo "ac ",t," ",result
    if vaCroiser(b,c,t):
      result.inc
      #~ echo "bc ",t," ",result
when isMainModule:
  echo "examples:"
  #~ var v=initaiguilles(dex1)
  echo initaiguilles(dex1).cta
  echo initaiguilles(dex2).cta
  echo initaiguilles(dex3).cta


  echo "\nMain:"
  echo initaiguilles(dp1).cta
