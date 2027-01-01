import std/[enumerate, math, os, sequtils, sets, strutils, tables]
import utils
import sugar
import memo
import deques
import algorithm
import strscans
import complex
let nfs = currentSourcePath.extractFilename.splitFile.name
var dex1 = rex(nfs, 1).splitlines
 #~ var dex2 = rex(nfs, 2).splitlines
var dp1 = rp(nfs, 1).splitlines
var dp2 = rp(nfs, 2).splitlines
 #~ var dp3 = rp(nfs, 3).splitlines
 #~ const Dirs = [(1, 0), (-1, 0), (0, 1), (0, -1)]
type
  couple = (int, int)
  pos = couple
  dir = couple
  map = object
    G: Table[pos, char]
    NR, NC: int
    startpos: pos
    endpos: pos
    sulphurs: seq[pos]
#~ var NR, NC: int

proc parsemap(txt: seq[string]): map =
  result.NR = txt.len
  result.NC = txt[0].len
  for r, row in txt:
    for col, c in row:
      let p = (r, col)
      result.G[p] = c
      case c
        of 'S': result.startpos = p
        of 'E': result.endpos = p
        of '@': result.sulphurs.add p
        else: discard
  for c in -1 .. result.NC:
    result.G[(-1,c)]='#'
    result.G[(result.NR,c)]='#'
  for r in -1 .. result.NR:
    result.G[(r,-1)]='#'
    result.G[(r,result.NC)]='#'
proc `+`(a,b:pos):pos=
  (a[0]+b[0],a[1]+b[1])
proc lef(p:pos):pos=
  let (x,y)=p
  return (y, -x)
proc rig(p:pos):pos=
  let (x,y)=p
  return (-y, x)
proc scan(m:map)=
  type 
    sit = object
      p : pos
      d : dir
      view : HashSet[pos]
  let sp = sit(p: m.startpos, d : (0,1))
  var stack = [(sp,0)].todeque
  var visited = inithashset[sit]()
  var rec=high(int)
  while stack.len>0:
    let (cp,dist)=stack.popfirst()
    if cp in visited:continue
    if dist > rec : continue
    var newsul=cp.view
    if cp.p in m.sulphurs: newsul.incl cp.p
    if m.G[cp.p]=='E' and m.sulphurs.tohashset==cp.view:
      rec=min(rec,dist)
      continue
    for dir in [cp.d, (cp.d).lef, (cp.d).rig]:
      if m.G[cp.p+dir] != '#':
        stack.addlast (sit(p:cp.p+dir, d:dir, view: newsul),dist+1)
    visited.incl cp
  echo "rec ",rec
proc scanp2(m:map)=
  type 
    sit = object
      p : pos
      d : dir
      view : int
  let sp = sit(p: m.startpos, d : (0,1))
  var stack = [(sp,0)].todeque
  var visited = inithashset[sit]()
  var rec=high(int)
  while stack.len>0:
    let (cp,dist)=stack.popfirst()
    if cp in visited:continue
    if dist > rec : continue
    var newsul=cp.view
    if cp.p in m.sulphurs: newsul += 1
    if m.G[cp.p]=='E' and cp.view>=2026 :
      rec=min(rec,dist)
      continue
    for dir in [cp.d, (cp.d).lef, (cp.d).rig]:
      if m.G[cp.p+dir] != '#':
        stack.addlast (sit(p:cp.p+dir, d:dir, view: newsul),dist+1)
    visited.incl cp
  echo "rec ",rec
when isMainModule:
  var M = dex1.parsemap
  #~ echo M.sulphurs
  M.scan
  M.scanp2
  #~ echo "ex1_p1 ", M.p1
  #~ echo "ex1_p2 ", M.p1(lvl=2)
  #~ echo "ex1_p3 ", M.p1(lvl=3)
  #~ assert M.p1(lvl=3) == 0
  #~ M = dex2.parsemap
  #~ echo "ex2_p2 ", M.p1(lvl=2)
  #~ echo "ex2_p3 ", M.p1(lvl=3)
  #~ assert M.p1(lvl=3)==21
  M = dp1.parsemap
  #~ echo M.sulphurs
  #~ echo M.NR
  #~ echo M.NC
  #~ echo M.startpos
  M.scan
  M = dp2.parsemap
  M.scanp2
  #~ echo "   p2 ", M.p1(lvl = 2)
  #~ M = dp3.parsemap
  #~ echo "   p3 ", M.p1(lvl=3)

