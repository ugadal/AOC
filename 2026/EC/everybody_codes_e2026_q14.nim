import std/[enumerate, math, os, sequtils, sets, strutils, tables]
import utils
import sugar
import memo
import algorithm
import strscans
import complex
let nfs = currentSourcePath.extractFilename.splitFile.name
var dex1 = rex(nfs, 1).splitlines
var dex2 = rex(nfs, 2).splitlines
#~ var dex3 = rex(nfs, 3)
var dp1 = rp(nfs, 1).splitlines
var dp2 = rp(nfs, 2).splitlines
proc c(a,b:int):Complex64=
  complex(a.float,b.float)
const Dirs = [c(1,0),c(-1,0),c(0,1),c(0,-1)]
#~ let data=dex2
#~ let data=dp1
let data=dp2
#~ dump(data)
type
  cgrid = Table[Complex64,char]
var N: cgrid
var R=data.len
var C=data[0].len
let perimeter=2*R+2*C
#~ for r,row in dp1:
for r,row in data:
  for col,s in row:
    N[c(col,r)]=s
var alphabet=N.values.toseq.tohashset
alphabet.incl '.'
iterator around(pos:Complex64):Complex64=
  for d in Dirs:
    yield pos+d
var res=perimeter
var D=initTable[(char,char),int]()
for k,v in N:
  for ap in k.around:
    if N.getOrDefault(ap, '.')!=v:inc res
    let voisin=N.getOrDefault(ap, '.')
    if v==voisin:continue
    D.mgetorput((v,voisin),0)+=1    
#~ echo "p1: ",res div 2
#~ let ns=alphabet.len
let Dsorted = D.pairs.toSeq.sortedByIt(it[1])
var visited:HashSet[char]
var groups:seq[HashSet[char]]
res=0
for (k,v) in Dsorted:
  let (i,j)=k
  if i notin visited and j notin visited:
    groups.add [i,j].tohashset
    visited.incl(i)
    visited.incl(j)
    res.inc v
    continue
  if i in visited and j in visited:
    let involvedgroup=groups.filterit(i in it or j in it) 
    if involvedgroup.len==1:continue
    var mergedgroup=involvedgroup[0]+involvedgroup[1]
    groups.keepItIf(it notin involvedgroup)
    groups.add(mergedgroup)
    res.inc v
    continue
  if i notin visited:
    for g in groups.mitems:
      if j in g:
        g.incl i
        visited.incl i
        res.inc v
        break
  if j notin visited:
    for g in groups.mitems:
      if i in g:
        g.incl j
        visited.incl j
        res.inc v
        break
echo "p2: ",res
echo "rewritten"
type 
  gridpos = (int,int)
  map = Table[gridpos,char]
var NR,NC:int

proc parsemap(txt:seq[string]) : map =
  NR=txt.len + 2
  NC=txt[0].len + 2
  for r,row in txt:
    for col,c in row:
      let p=(r+1,col+1)
      result[p]=c
  for c in 0 .. NC: 
    result[(0,c)]='#'
    result[(NR-1,c)]='#'
  for r in 0 .. NR: 
    result[(r,0)]='#'
    result[(r,NC-1)]='#'
  #~ dump (NR,NC)

iterator newaround(p:gridpos):gridpos=
  let (r,c)=p
  for (dr,dc) in [(-1,0),(1,0),(0,-1),(0,1)]:
    let nr=r+dr
    let nc=c+dc
    if 0<=nr and nr<NR and 0<=nc and nc<NC:
      yield (nr,nc)
proc p1(m:map):int=
  var ttl=0
  for r in 0 ..< NR:
    for c in 0 ..< NC:
      let p=(r,c)
      for v in p.newaround:
        if m[p] != m[v]: inc ttl
  return ttl div 2

var M=dex1.parsemap
echo "ex_p1 ",M.p1
M=dp1.parsemap
echo "   p1 ",M.p1
proc moki(m:map)=
  let symb=m.values.toseq.toHashSet
  echo symb

M=dp2.parsemap
M.moki
#~ echo "p1 ",M.p1
