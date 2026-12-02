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
var meetings=0
type Aiguille = object
  pos: float
  move: float
  speed: float

proc initAiguilles(t: string): seq[Aiguille] =
  for l in t.splitlines:
    let parts = l.split(" ")
    let items = parts[1].split(":")
    case parts[0]:
    of "hands":
      #~ N = items.mapIt(it.parseInt).foldl(lcm(a, b))
      #~ result = items.mapit(Aiguille(speed: N div it.parseint))
      result = items.mapit(Aiguille(speed: it.parsefloat))
    of "direction":
      for i, d in items:
        if d == "CCW": result[i].speed *= -1
    of "current":
      for i, v in items:
        #~ result[i].pos = v.parseint * result[i].speed.abs
        result[i].pos = v.parsefloat
    of "move":
      for i, v in items:
        result[i].move = v.parsefloat
    of "meetings":
      #~ dump(items)
      meetings=items[0].parseint
      #~ for i, v in items:
        #~ result[i].move = v.parseint
    else: discard
proc meet(x,y:Aiguille):int=
  var a=x
  var b=y
  #~ cas simple b ne bouge plus
  if b.move==0 and a.speed>0:
    b.pos-a.pos
  if a.speed>0 and b.speed>0:
    let N=lcm(a.speed.int,b.speed.int).float
    a.speed = N / a.speed
    b.speed = N / b.speed
    a.pos*=a.speed
    b.pos*=b.speed
    if a.speed<b.speed:swap(a,b)
    let ds=a.speed-b.speed
    #~ first meeting
    let fm=(b.pos-a.pos)/ds
    let mxt=min(a.move,b.move).float
    #~ is the first meeting while both running  ?
    if fm>mxt : #no then just move them for mxt times
      a.pos+=mxt*a.speed.float
      b.pos+=mxt*b.speed.float
      # b stopped
      # will a ever catch b ?
      let rmnt=a.move - mxt
      dump(((a.speed*rmnt - (b.pos-a.pos).euclmod(N))/N).floor)
      
      
    dump((N,a,b,fm,fm<=mxt.float))
    let rmnt=max(a.move,b.move).float-fm
    dump((rmnt,rmnt*a.speed.float/N.float,(rmnt*a.speed.float/N.float).floor))
  
  N
when isMainModule:
  echo "examples:"
  var v=initaiguilles(dex1)
  dump(dex1)
  echo meet(v[0],v[1])
  echo meet(v[0],v[2])
  echo meet(v[1],v[2])
  #~ echo initaiguilles(dex1).cta
  #~ echo initaiguilles(dex2).cta
  #~ echo initaiguilles(dex3).cta
  #~ let be=readfile("q13bigsampleresults.txt").strip
  #~ for blok in be.split("\n\n"):
    #~ dump(blok)
    #~ if blok.initaiguilles.cta!=meetings:
      #~ dump(blok)
      #~ break
  #~ echo be.split("\n\n").mapit(it.initaiguilles.cta).sum
  #~ echo "\nMain:"
  #~ echo initaiguilles(dp1).cta
  #~ let p2=readfile(nfs&"_p2.txt")
  #~ for blok in p2.split("\n\n"):
    #~ echo blok.initaiguilles.cta
  #~ echo p2.split("\n\n").mapit(it.initaiguilles.cta).sum
  #~ let p3=readfile(nfs&"_p3.txt")
  #~ for blok in p3.split("\n\n"):
    #~ echo blok.initaiguilles.cta
  #~ echo p2.split("\n\n").mapit(it.initaiguilles.cta).sum
