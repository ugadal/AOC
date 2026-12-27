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
proc getcid(pa,pb:pos):int=
  #~ echo "getcid ",pa," ",pb
  let cw = [left,top,right,bottom]
  var a=0
  var b=0
  while cw[a] != pa : inc a
  while cw[b] != pb : inc b
  if a>b : swap(a,b)
  if a==0 : return b-1
  return a+b
#~ proc newconnect(name:char)=
iterator newconnect(name:char):(int,int)=
  echo name
  var tz=ATZ[name]
  tz.ndis = [0,0,0,0,0,0]
  var tm=ATM[name]
  var NG: Table[(int,int),simcross]
  proc blocked(p:pos,c:seq[int]):bool=
   return c.allit(NG[p][it]==0)
  for p in cover(0,pw-1,0,pw-1): 
    NG[p] = ATZ[tm.G[p]].dis
  iterator lflood(sp:pos,dir:char):(int,int)=
    var tovisit,newstack : seq[(pos,char,int)]
    tovisit.add (sp,dir,0)
    var visited:Hashset[pos]
    while tovisit.len > 0 :
      newstack = @[]
      for (p,d,l) in tovisit:   
        if p in visited:continue
        if p == left and p != sp :
            let tc=getcid(sp,p)
            let lastmove= lefset.mapit(NG[p][it]).sum
            #~ echo "ndis pos ",tc," ",l+lastmove
            #~ tz.ndis[tc]=l+lastmove
            yield (tc,l+lastmove)
            continue
        if p == bottom and p != sp :
            let tc=getcid(sp,p)
            let lastmove= botset.mapit(NG[p][it]).sum
            #~ echo "ndis pos ",tc," ",l+lastmove
            tz.ndis[tc]=l+lastmove
            yield (tc,l+lastmove)
            continue
        if p == right and p != sp :
            let tc=getcid(sp,p)
            let lastmove= rigset.mapit(NG[p][it]).sum
            #~ echo "ndis pos ",tc," ",l+lastmove
            tz.ndis[tc]=l+lastmove
            yield (tc,l+lastmove)
            continue
        if p == top and p != sp :
            let tc=getcid(sp,p)
            let lastmove= topset.mapit(NG[p][it]).sum
            #~ echo "ndis pos ",tc," ",l+lastmove
            tz.ndis[tc]=l+lastmove
            yield (tc,l+lastmove)
            continue
             
        case d
          of 'L':
            if NG[p][0]>0:newstack.add (p.up,'D',l+NG[p][0])
            if NG[p][1]>0:newstack.add (p.rig,'L',l+NG[p][1])
            if NG[p][2]>0:newstack.add (p.bot,'T',l+NG[p][2])
          of 'T':
            #~ echo "in T : ",p," ",NG[p]
            if NG[p][0]>0:newstack.add (p.lef,'R',l+NG[p][0])
            if NG[p][3]>0:newstack.add (p.rig,'L',l+NG[p][3])
            if NG[p][4]>0:newstack.add (p.bot,'T',l+NG[p][4])
          of 'R':
            if NG[p][1]>0:newstack.add (p.lef,'R',l+NG[p][1])
            if NG[p][3]>0:newstack.add (p.up,'D',l+NG[p][3] )
            if NG[p][5]>0:newstack.add (p.bot,'T',l+NG[p][5])
          of 'D':
            if NG[p][2]>0:newstack.add (p.lef,'R',l+NG[p][2])
            if NG[p][4]>0:newstack.add (p.up,'D',l+NG[p][4] )
            if NG[p][5]>0:newstack.add (p.rig,'L',l+NG[p][5])
          else:
            discard
        visited.incl p
      #~ echo "visited", visited
      #~ echo tovisit
      #~ echo "newstack", newstack
      swap(tovisit, newstack)
      #~ quit()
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

  #~ for p in cover(0,pw-1,0,pw-1): echo p," ",NG[p]
  #~ echo left
  for x in lflood(left,'L'):yield x
  for x in lflood(top,'T'):yield x
  for x in lflood(right,'R'):yield x
  for x in lflood(bottom,'D'):yield x
  echo "ndis ",tz.ndis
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
for run in 0 .. 8:
  for k,v in ATZ.mpairs:
    #~ echo k, ' ',v.dis
    #~ echo "pre ",k, ' ',v.ndis
    for (co,lv) in newconnect(k):
      v.ndis[co]=lv
    #~ echo "aft ",k, ' ',v.ndis
  for k,v in ATZ.mpairs:
    #~ echo k
    swap(v.dis,v.ndis)
echo "T ", ATZ['T'].dis  
