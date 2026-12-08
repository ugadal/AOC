import std/[math, sequtils, strutils, tables, sets, re, strformat, hashes, algorithm]
import sugar, memo, strscans

var Lines = "d7.txt".readfile.strip.splitlines
type 
  node = ref object
    name: string
    pos:  (int, int)
    links: HashSet[node]
  Betweenrule = object
    mid, a, b: node
  OffsetRule = object
    target, origin: node
    dr, dc: int

var betweens: seq[Betweenrule]
var offsets: seq[OffsetRule]

proc hash(n: node): Hash =
  result = hash(cast[pointer](n))

proc `$`(n: node): string =
  result = n.name & " " & $n.pos & " -> " & $n.links.len & " links"

var AN: Table[string, node]
var r, c: int
var spot, refa, refb: string

proc linkto(a, b: node) =
  a.links.incl(b)
  b.links.incl(a)

for line in Lines:
  if line.scanf("$w is at $i,$i", spot, r, c):
    AN.mgetOrPut(spot, node(name: spot)).pos = (r, c)
  elif line.scanf("$w is between $w and $w", spot, refa, refb):
    let sn = AN.mgetOrPut(spot, node(name: spot))
    let an = AN.mgetOrPut(refa, node(name: refa))
    let bn = AN.mgetOrPut(refb, node(name: refb))
    sn.linkto(an)
    sn.linkto(bn)
    an.linkto(bn)
    betweens.add Betweenrule(mid: sn, a: an, b: bn)
  elif line.scanf("$w is $i,$i from $w", spot, r, c, refa):
    let sn = AN.mgetOrPut(spot, node(name: spot))
    let an = AN.mgetOrPut(refa, node(name: refa))
    sn.linkto(an)
    offsets.add OffsetRule(target: sn, origin: an, dr: r, dc: c)

proc mergeNodes(c, d: node) =
  if c == d: return
  if c.pos == (0, 0) and d.pos != (0, 0):
    c.pos = d.pos
  for neighbor in d.links.toSeq:
    neighbor.links.excl(d)
    if neighbor != c:
      c.linkto(neighbor)
  d.links.clear()
  for rule in betweens.mitems:
    if rule.mid == d: rule.mid = c
    if rule.a == d: rule.a = c
    if rule.b == d: rule.b = c
  for rule in offsets.mitems:
    if rule.target == d: rule.target = c
    if rule.origin == d: rule.origin = c
  for k, v in AN.mpairs:
    if v == d: v = c

# Boucle globale : alterne fusions logiques et calculs géométriques jusqu'au point fixe
var globalChanged = true
while globalChanged:
  globalChanged = false

  # A. Fusions via "between"
  for i in 0 ..< betweens.len:
    for j in i + 1 ..< betweens.len:
      let (m1, a1, b1) = (betweens[i].mid, betweens[i].a, betweens[i].b)
      let (m2, a2, b2) = (betweens[j].mid, betweens[j].a, betweens[j].b)

      template unify(n1, n2: node) =
        if n1 != n2:
          mergeNodes(n1, n2)
          globalChanged = true

      if m1 == m2:
        if a1 == a2: unify(b1, b2)
        elif a1 == b2: unify(b1, a2)
        elif b1 == a2: unify(a1, b2)
        elif b1 == b2: unify(a1, a2)

      if (a1 == a2 and b1 == b2) or (a1 == b2 and b1 == a2):
        unify(m1, m2)

  # B. Fusions via "from" (mêmes décalages depuis la même origine, ou vers la même cible)
  for i in 0 ..< offsets.len:
    for j in i + 1 ..< offsets.len:
      let (o1, o2) = (offsets[i], offsets[j])
      if o1.dr == o2.dr and o1.dc == o2.dc:
        if o1.origin == o2.origin and o1.target != o2.target:
          mergeNodes(o1.target, o2.target)
          globalChanged = true
        elif o1.target == o2.target and o1.origin != o2.origin:
          mergeNodes(o1.origin, o2.origin)
          globalChanged = true

  # C. Propagation géométrique des positions (r, c)
  for o in offsets:
    if o.origin.pos != (0, 0) and o.target.pos == (0, 0):
      o.target.pos = (o.origin.pos[0] + o.dr, o.origin.pos[1] + o.dc)
      globalChanged = true
    elif o.target.pos != (0, 0) and o.origin.pos == (0, 0):
      o.origin.pos = (o.target.pos[0] - o.dr, o.target.pos[1] - o.dc)
      globalChanged = true

  for b in betweens:
    let (pm, pa, pb) = (b.mid.pos != (0, 0), b.a.pos != (0, 0), b.b.pos != (0, 0))
    if pa and pb and not pm:
      b.mid.pos = ((b.a.pos[0] + b.b.pos[0]) div 2, (b.a.pos[1] + b.b.pos[1]) div 2)
      globalChanged = true
    elif pm and pa and not pb:
      b.b.pos = (2 * b.mid.pos[0] - b.a.pos[0], 2 * b.mid.pos[1] - b.a.pos[1])
      globalChanged = true
    elif pm and pb and not pa:
      b.a.pos = (2 * b.mid.pos[0] - b.b.pos[0], 2 * b.mid.pos[1] - b.b.pos[1])
      globalChanged = true

  # D. Fusions des nœuds ayant exactement les mêmes coordonnées calculées
  var posMap: Table[(int, int), node]
  for n in AN.values.toSeq:
    if n.pos != (0, 0):
      if n.pos in posMap:
        let existing = posMap[n.pos]
        if existing != n:
          mergeNodes(existing, n)
          globalChanged = true
      else:
        posMap[n.pos] = n

echo "Position de X : ", AN["X"].pos
echo "Position de SHOVEL : ", AN["SHOVEL"].pos
