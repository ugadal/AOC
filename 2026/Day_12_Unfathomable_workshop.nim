import std/[math, sequtils, strutils, tables, sets, unicode, complex]
#~ import utils
import sugar
import memo
import strscans
import algorithm
#~ let parts = "d12ex.txt".readfile.strip.split("\n\n\n")
let parts="d12.txt".readfile.strip.split("\n\n\n")
const st = r"""Room "$c":

$*

$*$."""

type
  rock = (int, int)
  conn = (rock, rock, int)
  path = seq[rock]
  crossing = tuple[L,R,T,D: seq[conn]]
  map = object
    mp: string
    w: int
    #~ C: seq[seq[conn]] 
    C: seq[conn]
    CL: Table[int,seq[conn]]
    G: Table[rock, char]
proc nice(t: map) =
  for r in 0 ..< t.w:
    for c in 0 ..< t.w:
      stdout.write t.G[(r, c)]
    echo ""
  echo ""

proc flood(m: var map, sp: rock,lvl=0) =
  if m.G[sp] == '#': return
  var newstack, tovisit, visited: Hashset[rock]
  var cl = 0
  tovisit.incl sp
  while tovisit.len > 0:
    newstack.clear
    for p in tovisit:
      let (row, col) = p
      if p!=sp:
        if row == 0: m.CL[lvl].add (sp, p, cl)
        if row == m.w-1: m.CL[lvl].add (sp, p, cl)
        if col == 0: m.CL[lvl].add (sp, p, cl)
        if col == m.w-1: m.CL[lvl].add (sp, p, cl)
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
  for c in 0 ..< tz.w:
    NG.mgetorput((-1,c)).D= @[(tz.w-1,tz.w div 2),0)]
  for row in 0 ..< tz.w:
    dump(row)
    NG.mgetorput((row,-1)).R= @[(tz.w div 2,tz.w),0)]  
    for col in 0 ..< tz.w:
      let cc=tm.G[(row,col)]
      dump((col,cc))
      var tszc=ATZ[cc].CL[lvl-1] 
      dump(tszc)
      dump(NG[(row-1,col)])
      dump(NG[(row-1,col)].D)
      dump(NG[(row-1,col)].D.len)
      if NG[(row-1,col)].D.len==0:
        echo "top empty"
        tszc.keepitif(it[0][0]!=0)
        dump(tszc)
        tszc.keepitif(it[1][0]!=0)
        dump(tszc)
      if NG[(row,col-1)].R.len==0:
        echo "from left empty"
        tszc.keepitif(it[0][1]!=0)
        dump(tszc)
        tszc.keepitif(it[1][1]!=0)
        dump(tszc)
   NG[(row,col)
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
connect('T',1)
