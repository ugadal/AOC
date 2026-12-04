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

type
  cgrid = Table[Complex64,char]
var N: cgrid
var R=dp1.len
var C=dp1[0].len
for r,row in dp1:
  for c,s in row:
    N[complex(c.float,r.float)]=s
let alphabet=N.values.toseq.toset
iterator around(pos:Complex64):Complex64=
  yield pos+c(1,0)
  yield pos+c(-1,0)
  yield pos+c(0,1)
  yield pos+c(0,-1)
var res=0
for k,v in N:
  for ap in k.around:
    if N.getOrDefault(ap, '.')!=v:inc res
res+=R+C+R+C
echo "p1: ",res div 2
