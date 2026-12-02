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
  echo "rp1: ", intxt.splitlines[^1].p1
  echo "rp2: ", intxt.splitlines[^1].p2



#~ améliorations par claude.ai; peu de changements 
#~ nom de variables/proc plus explicites

#~ import std/[sequtils, strutils, tables]

#~ const Order = "roygbv"

#~ proc dist(a, b: char): int =
  #~ ## Distance parcourue en allant de `a` à `b` sur le cercle des 6 couleurs.
  #~ ## Même couleur = tour complet (6), jamais 0.
  #~ result = (Order.find(b) - Order.find(a)) mod 6
  #~ if result <= 0: result += 6

#~ proc part1(program: string): int =
  #~ var prev = 'r'
  #~ for cur in program:
    #~ result += dist(prev, cur)
    #~ prev = cur

#~ proc part2(program: string): int =
  #~ ## Glouton : à chaque étape on prend la couleur la plus éloignée, puis on
  #~ ## épuise toutes ses occurrences (rester sur place vaut 6, le maximum).
  #~ var remaining = program.toCountTable
  #~ var prev = 'r'
  #~ # Les 'r' d'abord : chacun vaut 6 depuis le point de départ rouge.
  #~ result = 6 * program.count('r')
  #~ remaining.del('r')
  #~ while remaining.len > 0:
    #~ # Pas d'égalité possible entre couleurs distinctes (distances 1 à 5).
    #~ let best = toSeq(remaining.keys).foldl(
      #~ if dist(prev, b) > dist(prev, a): b else: a)
    #~ result += dist(prev, best) + 6 * (remaining[best] - 1)
    #~ remaining.del(best)
    #~ prev = best

#~ when isMainModule:
  #~ # Exemples de l'énoncé
  #~ doAssert "rybryb".part2 == 32
  #~ doAssert "vrvbvg".part2 == 33
  #~ doAssert "groovyyoyo".part2 == 55
  #~ doAssert "roygbvroygbvroygbv".part2 == 103

  #~ let lines = readFile("d2.txt").strip.splitLines
  #~ let program = lines[^1]
  #~ echo "part 1: ", part1(program)
  #~ echo "part 2: ", part2(program)
