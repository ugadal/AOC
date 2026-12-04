import std/[enumerate, math, os, sequtils, sets, strutils, tables]
import utils
import sugar
import memo
import algorithm
import strscans
import complex
let nfs = currentSourcePath.extractFilename.splitFile.name
var dex1 = rex(nfs, 1).splitlines
#~ var dex2 = rex(nfs, 2)
#~ var dex3 = rex(nfs, 3)
var dp1 = rp(nfs, 1).splitlines
proc c(a,b:int):Complex64=
  complex(a.float,b.float)
const Dirs = [c(1,0),c(-1,0),c(0,1),c(0,-1)]

type
  cgrid = Table[Complex64,char]
var N: cgrid
var R=dp1.len
var C=dp1[0].len
let perimeter=2*R+2*C
for r,row in dp1:
  for col,s in row:
    N[c(col,r)]=s
let alphabet=N.values.toseq.toset
iterator around(pos:Complex64):Complex64=
  for d in Dirs:
    yield pos+d
var res=perimeter
for k,v in N:
  for ap in k.around:
    if N.getOrDefault(ap, '.')!=v:inc res
echo "p1: ",res div 2
