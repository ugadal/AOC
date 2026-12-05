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
let data=dex1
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
var alphabet=N.values.toseq.tohashset.toseq
iterator around(pos:Complex64):Complex64=
  for d in Dirs:
    yield pos+d
var res=perimeter
var D=initTable[(char,char),int]()
for k,v in N:
  for ap in k.around:
    if N.getOrDefault(ap, '.')!=v:inc res
    let voisin=N.getOrDefault(ap, '.')
    D.mgetorput((v,voisin),0)+=1    
echo "p1: ",res div 2
let ns=alphabet.len
dump(ns)
dump(alphabet)
dump(D)
alphabet.add('.')

var dc: seq[int] = @[]
for i,a in alphabet[0 ..< ^1]:
  for b in alphabet[i+1 .. ^1]: 
    if (a,b) in D:
      dump((a,b,D[(a,b)]))
      #~ dc.add D.getordefault((a,b),high(int))
      dc.add D[(a,b)]
dump(dc)
dc.sort
dump(dc[ 0.. ns-1 ])
dump(dc[ 0.. ns-1 ].sum)
