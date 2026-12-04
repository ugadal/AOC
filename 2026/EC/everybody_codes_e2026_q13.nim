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
  stpos: int
  moves:  int
  step:  int

proc initAiguilles(t: string): seq[Aiguille] =
  for l in t.splitlines:
    let parts = l.split(" ")
    let items = parts[1].split(":")
    case parts[0]:
    of "hands":
      #~ N = items.mapIt(it.parseInt).foldl(lcm(a, b))
      #~ result = items.mapit(Aiguille(speed: N div it.parseint))
      result = items.mapit(Aiguille(step: it.parseint))
    of "direction":
      for i, d in items:
        if d == "CCW": result[i].step *= -1
    of "current":
      for i, v in items:
        #~ result[i].pos = v.parseint * result[i].speed.abs
        result[i].stpos = v.parseint
    of "move":
      for i, v in items:
        result[i].moves = v.parseint
    of "meetings":
      #~ dump(items)
      meetings=items[0].parseint
      #~ for i, v in items:
        #~ result[i].move = v.parseint
    else: discard
proc advance(a: Aiguille, dt: int): Aiguille =
  result = a
  result.stpos = euclMod(a.stpos + dt * sgn(a.step), abs(a.step))
  result.moves -= dt

proc mirror(a: Aiguille): Aiguille =
  # Symétrie miroir pour ramener les rotations CCW en CW
  result = a
  result.step = -a.step
  result.stpos = euclMod(-a.stpos, abs(a.step))

proc cross(x, y: Aiguille): int =
  # 1. Cas d'arrêt complet
  if x.moves == 0 and y.moves == 0:
    return 0

  # 2. Normalisation du mouvement : x a toujours des pas restants (x.moves > 0)
  if x.moves == 0:
    return cross(y, x)

  # 3. Normalisation du sens : x tourne toujours en CW (x.step > 0)
  if x.step < 0:
    return cross(mirror(x), mirror(y))

  let N = abs(x.step * y.step)

  # 4. Phase 2 : y est figée, x tourne seule autour d'elle
  if y.moves == 0:
    var delta = euclMod(y.stpos * x.step - x.stpos * abs(y.step), N)
    if delta == 0: delta = N # Le point de départ de la phase ne compte pas
    let distrel = x.moves * abs(y.step)
    return if distrel < delta: 0 else: 1 + (distrel - delta) div N

  let tm = min(x.moves, y.moves)

  # 5. Phase 1 - Sens inverses (x est CW > 0, y est CCW < 0)
  if y.step < 0:
    let
      ay = abs(y.step)
      dv = x.step + ay
    var delta = euclMod(y.stpos * x.step - x.stpos * ay, N)
    if delta == 0: delta = N
    let distrel = tm * dv
    let p1 = if distrel < delta: 0 else: 1 + (distrel - delta) div N
    return p1 + cross(advance(x, tm), advance(y, tm))

  # 6. Phase 1 - Même sens et même vitesse : 0 croisement tant que les deux bougent
  if x.step == y.step:
    return cross(advance(x, tm), advance(y, tm))

  # 7. Phase 1 - Même sens et vitesses différentes (x est la plus rapide)
  if x.step > y.step:
    return cross(y, x)

  let dv = y.step - x.step
  var delta = euclMod(y.stpos * x.step - x.stpos * y.step, N)
  if delta == 0: delta = N
  let distrel = tm * dv
  let p1 = if distrel < delta: 0 else: 1 + (distrel - delta) div N

  return p1 + cross(advance(x, tm), advance(y, tm))
proc cta(aiguilles: seq[Aiguille]): int =
  for i in 0 ..< aiguilles.len:
    for j in i + 1 ..< aiguilles.len:
      result += cross(aiguilles[i], aiguilles[j])

when isMainModule:
  echo "examples:"
  var v=initaiguilles(dex1)
  dump(dex1)
  echo cross(v[0],v[1])
  echo cross(v[0],v[2])
  echo cross(v[1],v[2])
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
  echo "\nMain:"
  echo initaiguilles(dp1).cta
  let p2=readfile(nfs&"_p2.txt")
  #~ for blok in p2.split("\n\n"):
    #~ echo blok.initaiguilles.cta
  echo p2.split("\n\n").mapit(it.initaiguilles.cta).sum
  let p3=readfile(nfs&"_p3.txt")
  #~ for blok in p2.split("\n\n"):
    #~ echo blok.initaiguilles.cta
  echo p3.split("\n\n").mapit(it.initaiguilles.cta).sum
  #~ let p3=readfile(nfs&"_p3.txt")
  #~ for blok in p3.split("\n\n"):
    #~ echo blok.initaiguilles.cta
  #~ echo p2.split("\n\n").mapit(it.initaiguilles.cta).sum
