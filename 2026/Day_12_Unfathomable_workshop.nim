import std/[math, sequtils, strutils, tables, sets, unicode, complex]
#~ import utils
import sugar
import memo
import strscans
import algorithm
#~ let parts = "d12ex.txt".readfile.strip.split("\n\n\n")
let parts="d12.txt".readfile.strip.split("\n\n\n")
let pw=parts[0].splitlines[2].len
let left=(pw div 2,0)
let right=(pw div 2,pw-1)
let top=(0,pw div 2)
let bottom=(pw-1,pw div 2)
const 
  Down = 'D'
  Left = 'L'
  Right = 'R'
  Top = 'T'
  Bottom = 'B'

const st = r"""Room "$c":

$*

$*$."""

type
  rock = (int, int)
  conn = (char, char, int)
  path = seq[rock]
  simpleconnec= (char,int)
  crossing = tuple[L,R,T,D: seq[simpleconnec]]
  map = object
    mp: string
    w: int
    #~ C: seq[seq[conn]] 
    C: seq[conn]
    CL: Table[int,seq[conn]]
    G: Table[rock, char]
proc getlabel(p:rock):char=
  if p==top:return 'T'
  if p==bottom:return 'B'
  if p==left:return 'L'
  if p==right:return 'R'
  

proc nice(t: map) =
  for r in 0 ..< t.w:
    for c in 0 ..< t.w:
      stdout.write t.G[(r, c)]
    echo ""
  echo ""

proc flood(m: var map, sp: rock,lvl=0) =
  if m.G[sp] == '#': return
  var newstack, tovisit, visited: Hashset[rock]
  var cl = 1
  tovisit.incl sp
  while tovisit.len > 0:
    newstack.clear
    for p in tovisit:
      let (row, col) = p
      if p!=sp:
        if row == 0: m.CL[lvl].add (sp.getlabel, p.getlabel, cl)
        if row == m.w-1: m.CL[lvl].add (sp.getlabel, p.getlabel, cl)
        if col == 0: m.CL[lvl].add (sp.getlabel, p.getlabel, cl)
        if col == m.w-1: m.CL[lvl].add (sp.getlabel, p.getlabel, cl)
      let around = [(row-1, col), (row+1, col), (row, col+1), (row, col-1)]
      for np in around.filterit(it in m.G).filterit(m.G[it] == '.'):
        newstack.incl np
      visited.incl p
    tovisit = newstack - visited
    inc cl
proc fill(m: var map) =
  for row in 0 ..< m.w:
    for col in 0 ..< m.w:
      if m.G[(row, col)] == '.':
        let around = [(row-1, col), (row+1, col), (row, col+1), (row, col-1)]
        let car = around.filterit(it in m.G).mapit(m.G[it])
        if car.count('#') == 3:
          m.G[(row, col)] = '#'
          m.fill
proc mkmap(t: string): map =
  let d = t.splitlines
  result.w = d.len
  for r, row in d:
    for col, c in row:
      result.G[(r, col)] = c
proc integrate(tz:var map,lvl:int)=
  tz.CL[lvl]= @[]
  tz.flood ((tz.w div 2,0))
  tz.flood ((tz.w div 2,tz.w-1 ))
  tz.flood ((tz.w-1,tz.w div 2))
  tz.flood ((0,tz.w div 2))
  echo tz.CL[0]
var ATM,ATZ:Table[char,map]
proc connect(name:char,lvl:int)=
  var tz=ATZ[name]
  var tm=ATM[name]
  var NG: Table[(int,int),crossing]
  for c in 0 ..< pw:
    NG.mgetorput((-1,c)).D= @[(Down,0)]
  for row in 0 ..< pw:
    dump(row)
    NG.mgetorput((row,-1)).R= @[(Right,0)]  
    for col in 0 ..< tz.w:
      dump(col)
      NG[(row,col)]= (L: @[], R: @[], T: @[], D: @[])
      let cc=tm.G[(row,col)]
      var tszc=ATZ[cc].CL[lvl-1] 
      if NG[(row-1,col)].D.len==0:
        tszc.keepitif(it[0]!=Top)
        tszc.keepitif(it[1]!=Top)
      if NG[(row,col-1)].R.len==0:
        tszc.keepitif(it[0]!=Left)
        tszc.keepitif(it[1]!=Left)
      for (source,target,dist) in tszc:
        case source
          of Top: NG[(row,col)].T.add (target,dist)
          of Right: NG[(row,col)].R.add (target,dist)
          of Left: NG[(row,col)].L.add (target,dist)
          of Bottom: NG[(row,col)].D.add (target,dist)
          else:discard
      dump(("final res ",row,col,NG[(row,col)]))
    NG[(row,pw)] = (L: @[(Left,0)], R: @[], T: @[], D: @[])
  for c in 0 ..< pw:
    NG.mgetorput((pw,c)).T= @[(Top,0)]
  for c in 0 ..< pw:
    dump (("faketop",c,NG[(-1,c)].D))
  for r in 0 ..< pw:
    dump (("fakeleft",r,NG[(r,-1)].R))
    for c in 0 ..< pw:
      dump ((r,c,NG[(r,c)]))
  var changed=true
  while changed:
    echo "in change loop"
    changed=false
    #~ pas de R elimine L a droite
    for row in 0 ..< pw:
      for col in 0 ..< pw:
        if NG[(row,col)].R.len==0 and NG[(row,col+1)].L.len>0: 
          NG[(row,col+1)].L = @[]
          NG[(row,col+1)].T.keepitif(it[0]!=Left)
          NG[(row,col+1)].R.keepitif(it[0]!=Left)
          NG[(row,col+1)].D.keepitif(it[0]!=Left)
          changed=true
          echo "clean left of ",row," ",col+1
    #~ pas de L elimine R a gauche
    for row in 0 ..< pw:
      for col in 0 ..< pw:
        if NG[(row,col)].L.len==0 and NG[(row,col-1)].R.len>0: 
          NG[(row,col-1)].R = @[]
          NG[(row,col-1)].T.keepitif(it[0]!=Right)
          NG[(row,col-1)].L.keepitif(it[0]!=Right)
          NG[(row,col-1)].D.keepitif(it[0]!=Right)          
          changed=true
          echo "clean right of ",row," ",col-1," ",NG[(row,col)]
    #~ pas de T elimine D au dessus
    for row in 0 ..< pw:
      for col in 0 ..< pw:
        if NG[(row,col)].T.len==0 and NG[(row-1,col)].D.len>0: 
          NG[(row-1,col)].D = @[]
          NG[(row-1,col)].T.keepitif(it[0]!=Bottom)
          NG[(row-1,col)].L.keepitif(it[0]!=Bottom)
          NG[(row-1,col)].R.keepitif(it[0]!=Bottom)          
          changed=true
          echo "clean down of ",row-1," ",col
    #~ pas de D elimine T en dessous
    for row in 0 ..< pw:
      for col in 0 ..< pw:
        if NG[(row,col)].D.len==0 and NG[(row+1,col)].T.len>0: 
          NG[(row+1,col)].T = @[]
          NG[(row+1,col)].D.keepitif(it[0]!=Top)
          NG[(row+1,col)].L.keepitif(it[0]!=Top)
          NG[(row+1,col)].R.keepitif(it[0]!=Top)                    
          changed=true
          echo "clean top of ",row+1," ",col
          
          
  #~ for c in 0 ..< pw:
    #~ dump (("faketop",c,NG[(-1,c)].D))
  for r in 0 ..< pw:
    #~ dump (("fakeleft",r,NG[(r,-1)].R))
    for c in 0 ..< pw:
      if NG[(r,c)] != (L: @[], R: @[], T: @[], D: @[]) : dump ((r,c,NG[(r,c)]))
proc extractinfo(t: string) =
  let (found, roomname, b, c) = t.scantuple(st)
  let tm = mkmap(b)
  ATM[roomname]=tm
  var tz = mkmap(c)
  echo "=============== ",roomname
  tz.fill
  tz.nice
  tz.integrate(0)
  ATZ[roomname]=tz
  
for i, p in parts:
  p.extractinfo
connect('2',1)
#~ let zzz=('A','T',45)
#~ let zzz = @['A','T',45]
#~ dump('A' in zzz)
#~ dump('T' in zzz)
#~ dump('B' in zzz)
#~ dump(45 in zzz)
#~ dump(4 in zzz)
