import std/[math, sequtils, strutils, tables]
#~ import utils
import sugar
import memo
#~ import algorithm
var intxt = readfile("d2.txt").strip
const O = "roygbvroygbv"

proc d(a, b: char): int {.memoized.} =
  let pa = O.find(a)
  let pb = O.find(b, pa+1)
  return pb-pa

proc p1(t: string): int =
  var p = 'r'
  for n in t:
    result+=d(p, n)
    p = n

proc p2(t: string): int =
  var data = t.toCountTable
  result+=6*t.count('r')
  var p = 'r'
  data.del('r')
  while data.len > 0:
    let nex = data.keys.toseq.foldl(if d(p, b) > d(p, a): b else: a)
    result+=d(p, nex)+6*(data[nex]-1)
    data.del(nex)
    p = nex


when isMainModule:
  # Exemples de l'énoncé
  doAssert "rybryb".p2 == 32
  doAssert "vrvbvg".p2 == 33
  doAssert "groovyyoyo".p2 == 55
  doAssert "roygbvroygbvroygbv".p2 == 103
  #~ for l in intxt.splitlines:
    #~ echo "p1 : ", l.p1
  #~ echo "p2 : ", "rybryb".p2
  #~ echo "p2 : ", "vrvbvg".p2
  #~ echo "p2 : ", "groovyyoyo".p2
  #~ echo "p2 : ", "roygbvroygbvroygbv".p2
  echo "rp1: ", intxt.splitlines[^1].p1
  echo "rp2: ", intxt.splitlines[^1].p2
