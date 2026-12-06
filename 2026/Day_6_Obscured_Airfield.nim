import std/[math, sequtils, strutils, tables, sets]
#~ import utils
import sugar
import memo
import strscans
var intxt = readfile("d6.txt").strip
proc add(t: var Table[string, HashSet[string]], key, val: string) =
  t.mgetOrPut(key, default(HashSet[string])).incl(val)

var connections: Table[string, HashSet[string]]
for l in intxt.splitlines:
  let parts = l.split('-')
  let a=parts[0]
  for b in parts[1].split(','):
    connections.add(a,b)
    connections.add(b,a)
var copies = connections
    
while connections.len>1:
  var toRemove: HashSet[string]
  for k, v in connections:
    if v.len < 4:
      toRemove.incl(k)
  for k in toRemove: connections.del(k)
  for v in connections.mvalues:  v = v - toRemove
echo "p1: ",connections
#~ The light with ID 1 goes at coordinates 47,30.
#~ The light with ID 2 goes at coordinates 29,59.
#~ The light with ID 3 goes at coordinates 56,35.
proc getmd(a,b:string):int=
  var visited = initHashSet[string]()
  var tovisit = [a].toHashSet
  var run=0
  while true:
    inc run
    #~ dump((run,tovisit,tovisit.len))
    var newstack = initHashSet[string]()
    for origin in tovisit:
      for x in copies[origin]:
        newstack.incl(x)
      visited.incl(origin)  
    tovisit = newstack-visited
    if b in tovisit:return run
#~ echo getmd($1,$2026)
#~ echo getmd($2,$2026)
#~ echo getmd($3,$2026)
#~ echo getmd($1,$2)
#~ echo getmd($1,$3)
#~ echo getmd($2,$3)
proc losange(x,y,d:int):HashSet[(int,int)]=
  for l in 0 .. d:
    result.incl ((x-d+l,y+l))
    result.incl ((x-d+l,y-l))
    result.incl ((x+d-l,y+l))
    result.incl ((x+d-l,y-l))
var p2=losange(47,30,getmd($1,$2026))
echo p2
p2= p2 * losange(29,59,getmd($2,$2026))
echo p2
p2= p2 * losange(56,35,getmd($3,$2026))
echo p2
var coin=0
for k,v in copies:
  if v.len!=2:continue
  inc coin
  echo "dist coin :",coin," sommet 1 :",getmd(k,$1)
  echo "dist coin :",coin," sommet 2 :",getmd(k,$2)
  echo "dist coin :",coin," sommet 3 :",getmd(k,$3)
  echo "dist coin :",coin," cible :",getmd(k,$2026)

#~ import std/algorithm

#~ # 1. On récupère les 4 nœuds de degré 2 (les coins du graphe)
#~ var coinsId: seq[string]
#~ for k, v in copies:
  #~ if v.len == 2:
    #~ coinsId.add(k)

#~ # Fonction utilitaire pour calculer les 4 distances triées d'un point (px, py) aux coins d'un carré 41x41
#~ proc getCornerDists(px, py, xmin, ymin: int): seq[int] =
  #~ let xmax = xmin + 40
  #~ let ymax = ymin + 40
  #~ result = @[
    #~ abs(px - xmin) + abs(py - ymin),
    #~ abs(px - xmin) + abs(py - ymax),
    #~ abs(px - xmax) + abs(py - ymin),
    #~ abs(px - xmax) + abs(py - ymax)
  #~ ]
  #~ result.sort()

#~ # 2. On trouve l'origine (xmin, ymin) de la grille en utilisant les 3 sommets connus
#~ let d1 = coinsId.mapIt(getmd(it, "1")).sorted()
#~ let d2 = coinsId.mapIt(getmd(it, "2")).sorted()
#~ let d3 = coinsId.mapIt(getmd(it, "3")).sorted()

#~ var xmin, ymin: int
#~ for x in (56 - 40) .. 29:
  #~ for y in (59 - 40) .. 30:
    #~ if getCornerDists(47, 30, x, y) == d1 and
       #~ getCornerDists(29, 59, x, y) == d2 and
       #~ getCornerDists(56, 35, x, y) == d3:
      #~ xmin = x
      #~ ymin = y

#~ # 3. On filtre les candidats de p2 avec les distances réelles de la cible (2026) aux coins
#~ let dCible = coinsId.mapIt(getmd(it, "2026")).sorted()

#~ for candidat in p2:
  #~ if getCornerDists(candidat[0], candidat[1], xmin, ymin) == dCible:
    #~ echo "p2 (coordonnée unique) : ", candidat

