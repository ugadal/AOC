import std/[math, sequtils, strutils, tables, sets, unicode, complex]
#~ import utils
import sugar
import memo
import strscans
import algorithm

type
  pos = Complex64
  grid = Table[pos, char]
var G: grid
proc cp(r, c: int): Complex64 =
  return complex(c.float, r.float)
const Dirs = [cp(1,0),cp(0,1),cp(-1,0),cp(0,-1)]
let data = "d10ex.txt".readfile.split("\n\n")[2].splitlines
proc mkgrid(data:string):grid=
  let Lines=data.splitlines
  #~ let R = Lines.len
  #~ let C = Lines[0].len
  for r, row in Lines:
    for c, s in row:
      let p=cp(r,c)
      result[p] = s
proc extract(G: var grid,s:char):seq[pos]=
  for k,v in G.mpairs:
    if v==s:
      result.add k
      v='.'
  return result.sortedByIt(it.re)
  
proc around(G:grid,p:pos):seq[pos]=
  return Dirs.filterit(G[p+it]!='#').mapit(it+p)
#~ il y a une stupide association entre les robots et leur shelters
#~ ils ne peuvent pas se croiser car ils sont isolés
#~ il suffit de trouver le bfs pour chacun
proc bfs(G:grid, sp,ep:pos):int=
  var visited:seq[pos]
  var tovisit,newstack:seq[(pos,int)]
  tovisit.add (sp,0)
  while tovisit.len>0:
    newstack = @[]
    for (p,t) in tovisit:
      if p==ep:return t
      for nxp in G.around(p):
        if nxp in visited:continue
        newstack.add (nxp,t+1)
      visited.add p
    swap newstack,tovisit
var res=1
for txtblock in "d10.txt".readfile.split("\n\n"):
  echo txtblock
  var G=mkgrid(txtblock)
  let rob=G.extract('@')
  let she=G.extract('S')
  res*=(0 ..< rob.len).mapit(bfs(G,rob[it],she[it])).sum
echo "p1: ",res
#~ p2
proc trymove(G:grid,sp:seq[pos],d:pos):seq[pos]=
  for p in sp:
    if G[p+d]=='.':result.add p+d
    else:result.add p
proc bfsp2(G:grid, sp,ep:seq[pos]):int=
  var visited:seq[seq[pos]]
  var tovisit,newstack: seq[(seq[pos],int)]
  tovisit.add (sp,0)
  while tovisit.len>0:
    newstack = @[]
    for (currp,t) in tovisit:
      if currp==ep:return t
      if currp in visited:continue
      for d in Dirs:
        newstack.add (G.trymove(currp,d),t+1)
      visited.add currp
    swap tovisit,newstack
import deques
proc bfsp2_fast(G: grid, sp, ep: seq[pos]): int =
  if sp == ep: return 0
  var visited = [sp].toHashSet
  var tovisit = [(sp, 0)].toDeque
  while tovisit.len > 0:
    let (currp, t) = tovisit.popFirst() # BFS (FIFO) au lieu de popLast (DFS)
    for d in Dirs:
      let np = G.trymove(currp, d)
      if np == ep:
        return t + 1 # Premier trouvé = plus court chemin garanti
      if np notin visited:
        visited.incl(np) # On marque visité dès la découverte
        tovisit.addLast((np, t + 1))
  return -1



proc dfs(G:grid, sp,ep:seq[pos]):int=
  var currp:seq[pos]
  var t:int
  var visited:Table[seq[pos],int]
  var tovisit = @[(sp,0)]
  var rec=high(int)
  while tovisit.len>0:
    (currp,t)=tovisit.pop()
    #~ dump (currp,t)
    if currp in visited and visited[currp]<=t:continue
    if t>rec:continue
    if currp==ep:
      if t<=rec:
        rec=t
        echo "current rec: ",rec
        continue
    for d in Dirs:
      let np=G.trymove(currp,d)
      if np!=currp:
        tovisit.add (np,t+1)
    visited[currp]=t
  return rec
res=1
for txtblock in "d10.txt".readfile.split("\n\n"):
  echo txtblock
  var G=mkgrid(txtblock)
  let rob=G.extract('@')
  let she=G.extract('S')
  #~ var t=G.bfsp2_fast(rob,she)
  var t=G.dfs(rob,she)
  res*=t
  echo res," ",t
echo "p2:",res
