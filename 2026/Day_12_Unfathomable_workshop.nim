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
  lefset = @[0,1,2]
  topset = @[0,3,4]
  rigset = @[1,3,5]
  botset = @[2,4,5]
const st = r"""Room "$c":

$*

$*$."""

type
  rock = (int, int)
  pos = rock
  conn = (char, char, int)
  path = seq[rock]
  simpleconnec= (char,int)
  crossing = tuple[L,R,T,D: seq[simpleconnec]]
  simcross = array[6, int]
  map = object
    mp: string
    w: int
    #~ C: seq[seq[conn]] 
    C: seq[conn]
    CL: Table[int,seq[conn]]
    G: Table[rock, char]
    dis,ndis: simcross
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
  #~ echo tz.CL[0]
  for (a,b,c)  in tz.CL[0]:
    #~ echo a,b,c
    if a=='L' and b=='T':tz.dis[0]=c
    elif a=='L' and b=='R':tz.dis[1]=c
    elif a=='L' and b=='B':tz.dis[2]=c
    elif a=='T' and b=='R':tz.dis[3]=c
    elif a=='T' and b=='B':tz.dis[4]=c
    elif a=='R' and b=='B':tz.dis[5]=c
var ATM,ATZ:Table[char,map]
iterator cover(rd,rf,cd,cf:int):pos=
  for row in rd .. rf :
    for col in cd .. cf :
      yield(row,col)
proc lef(p:pos):pos=
  let (r,c) = p
  return (r,c-1)
proc up(p:pos):pos=
  let (r,c) = p
  return (r-1,c)
proc bot(p:pos):pos=
  let (r,c) = p
  return (r+1,c)
proc rig(p:pos):pos=
  let (r,c) = p
  return (r,c+1)
proc newconnect(name:char)=
  echo name
  var tz=ATZ[name]
  var tm=ATM[name]
  var NG: Table[(int,int),simcross]
  proc blocked(p:pos,c:seq[int]):bool=
   return c.allit(NG[p][it]==0)
  for p in cover(0,pw-1,0,pw-1): 
    NG[p]=ATZ[tm.G[p]].dis
  #~ for p in cover(0,pw-1,0,pw-1):
    #~ echo p," pre ",NG[p]
  #~ proc flood(sp:pos,ed:seq[int])=
    #~ var newstack,tovisit=seq[pos,seq[int]]
    
  var changed=true
  while changed:
    changed=false
    #~ check left
    for p in cover(0,pw-1,1,pw-1):
      if p.lef.blocked(rigset):
        for z in lefset: 
          if NG[p][z]>0:
            NG[p][z]=0
            changed=true  
    #~ check right
    for p in cover(0,pw-1,0,pw-2):
      if p.rig.blocked(lefset):
        for z in rigset: 
          if NG[p][z]>0:
            NG[p][z]=0
            changed=true  
    #~ check top
    for p in cover(1,pw-1,0,pw-1):
      if p.up.blocked(botset):
        for z in topset: 
          if NG[p][z]>0:
            NG[p][z]=0
            changed=true  
    #~ check down
    for p in cover(0,pw-2,0,pw-1):
      if p.bot.blocked(topset):
        for z in botset: 
          if NG[p][z]>0:
            NG[p][z]=0
            changed=true  

  for p in cover(0,pw-1,0,pw-1):
    echo p," ",NG[p]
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
echo ATZ['T'].dis
echo ATM['T'].G
for k,v in ATZ:
  echo k, ' ',v.dis
  newconnect(k)  
#~ for k,v in ATZ.mpairs:
  #~ swap(v.dis,v.ndis)
  #~ newconnect(k)  
  
#~ connect('2',1)
#~ let zzz=('A','T',45)
#~ let zzz = @['A','T',45]
#~ dump('A' in zzz)
#~ dump('T' in zzz)
#~ dump('B' in zzz)
#~ dump(45 in zzz)
#~ dump(4 in zzz)
#~ echo (0,0).lef
