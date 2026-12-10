import std/[sets, strutils, sequtils, algorithm]

type Robot = object
  trans: seq[array[4, int]]   # id local -> id local après chaque direction
  dist: seq[int]              # id local -> distance à l'abri
  start: int                  # id local de départ
  off: int                    # décalage de ses bits dans l'état
  mask: uint64                # masque de ses bits

proc hOf(robots: seq[Robot], s: uint64): int =
  for r in robots:
    result = max(result, r.dist[int((s shr r.off) and r.mask)])

proc solveP2(txt: string): int =
  let L = txt.splitLines.filterIt(it.len > 0)
  let W = L[0].len
  let N = L.len * W
  var wall = newSeq[bool](N)
  var rob, she: seq[(int, int)]          # (colonne, index)
  for r, row in L:
    for c, ch in row:
      let i = r * W + c
      case ch
      of '#': wall[i] = true
      of '@': rob.add (c, i)
      of 'S': she.add (c, i)
      else: discard
  rob.sort; she.sort                     # même appariement que ton extract()
  let deltas = [1, -1, W, -W]

  # Un petit "labyrinthe" par robot : BFS depuis son abri
  var robots: seq[Robot]
  var off = 0
  for k in 0 ..< rob.len:
    var lid = newSeqWith(N, -1)
    var order = @[she[k][1]]
    var dist = @[0]
    lid[she[k][1]] = 0
    var h = 0
    while h < order.len:
      let p = order[h]
      for d in deltas:
        let q = p + d
        if not wall[q] and lid[q] < 0:
          lid[q] = order.len
          order.add q
          dist.add dist[h] + 1
      inc h
    doAssert lid[rob[k][1]] >= 0, "robot hors de la région de son abri"
    var tr = newSeq[array[4, int]](order.len)
    for idx, cell in order:
      for di, d in deltas:
        let q = cell + d
        tr[idx][di] = if wall[q]: idx else: lid[q]
    var nb = 1
    while (1 shl nb) < order.len: inc nb
    robots.add Robot(trans: tr, dist: dist, start: lid[rob[k][1]],
                     off: off, mask: (1'u64 shl nb) - 1)
    off += nb
  doAssert off <= 64, "état trop grand pour un uint64"

  var s0 = 0'u64
  for r in robots: s0 = s0 or (uint64(r.start) shl r.off)
  if s0 == 0: return 0                   # but = tous à l'id local 0 = état 0

  let useBits = off <= 26                # tableau de bool si l'état est petit
  var T = if robots.len <= 3: high(int) else: hOf(robots, s0)

  while true:
    var bits = newSeq[bool](if useBits: 1 shl off else: 0)
    var hs: HashSet[uint64]
    template isSeen(x: uint64): bool =
      (if useBits: bits[int(x)] else: x in hs)
    template setSeen(x: uint64) =
      if useBits: bits[int(x)] = true
      else: hs.incl x

    setSeen(s0)
    var cur = @[s0]
    var g = 0
    while cur.len > 0 and g < T:
      inc g
      var nxt: seq[uint64]
      for s in cur:
        for d in 0 .. 3:
          var ns = 0'u64
          for r in robots:
            let l = int((s shr r.off) and r.mask)
            ns = ns or (uint64(r.trans[l][d]) shl r.off)
          if ns == 0: return g
          if isSeen(ns): continue
          setSeen(ns)
          if g + hOf(robots, ns) <= T: nxt.add ns
      cur = nxt
    if T == high(int): return -1         # BFS épuisé sans trouver le but
    inc T

var res = 1
for txt in "d10.txt".readFile.split("\n\n"):
  let tp = solveP2(txt)
  echo tp
  res *= tp
echo "p2: ", res
