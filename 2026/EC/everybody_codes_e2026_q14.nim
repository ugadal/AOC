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
var dp1 = rp(nfs, 1).splitlines
var dp2 = rp(nfs, 2).splitlines
var dp3 = rp(nfs, 3).splitlines
const Dirs = [(1, 0), (-1, 0), (0, 1), (0, -1)]
type
  gridpos = (int, int)
  map = Table[gridpos, char]
var NR, NC: int

proc parsemap(txt: seq[string]): map =
  NR = txt.len + 2
  NC = txt[0].len + 2
  for r, row in txt:
    for col, c in row:
      let p = (r+1, col+1)
      result[p] = c
  for c in 0 ..< NC:
    result[(0, c)] = ' '
    result[(NR-1, c)] = ' '
  for r in 0 ..< NR:
    result[(r, 0)] = ' '
    result[(r, NC-1)] = ' '

iterator newaround(p: gridpos): gridpos =
  let (r, c) = p
  for (dr, dc) in Dirs:
    let nr = r+dr
    let nc = c+dc
    if 0 <= nr and nr < NR and 0 <= nc and nc < NC:
      yield (nr, nc)



proc p1(m: map, lvl: int = 1): int =
  var conn = initCountTable[(char, char)]()
  for r in 0 ..< NR:
    for c in 0 ..< NC:
      let p = (r, c)
      for v in p.newaround:
        if m[p] < m[v]:
          conn.inc((m[p], m[v]))

  if lvl == 1:
    return conn.values.toSeq.sum

  conn.sort(SortOrder.Ascending)

  var voisins: Table[char, seq[char]]
  for k in conn.keys:
    voisins.mgetOrPut(k[0], @[]).add(k[1])
    voisins.mgetOrPut(k[1], @[]).add(k[0])

  var mstBase: seq[(char, char, int)]
  var coutBase = 0
  block:
    var ng = 0
    var G: Table[char, int]
    for k, cout in conn:
      let (a, b) = k
      if a in G and b in G:
        if G[a] == G[b]: continue
        let newid = G[a]
        let oldid = G[b]
        for _, v in G.mpairs:
          if v == oldid: v = newid
      elif a in G: G[b] = G[a]
      elif b in G: G[a] = G[b]
      else:
        inc ng
        G[a] = ng
        G[b] = ng
      coutBase += cout
      mstBase.add((a, b, cout))

  if lvl == 2:
    return coutBase

  proc evalPaire(ta, tb: char): int =
    var ng = 0
    var G: Table[char, int]

    template unionGratuite(x, y: char) =
      if x in G and y in G:
        if G[x] != G[y]:
          let newid = G[x]
          let oldid = G[y]
          for _, v in G.mpairs:
            if v == oldid: v = newid
      elif x in G: G[y] = G[x]
      elif y in G: G[x] = G[y]
      else:
        inc ng
        G[x] = ng
        G[y] = ng

    for v in voisins.getOrDefault(ta): unionGratuite(ta, v)
    for v in voisins.getOrDefault(tb): unionGratuite(tb, v)

    for (a, b, cout) in mstBase:
      if a in G and b in G:
        if G[a] == G[b]: continue
        let newid = G[a]
        let oldid = G[b]
        for _, v in G.mpairs:
          if v == oldid: v = newid
      elif a in G: G[b] = G[a]
      elif b in G: G[a] = G[b]
      else:
        inc ng
        G[a] = ng
        G[b] = ng
      result += cout

  result = high(int)
  let alph = voisins.keys.toSeq
  for i in 0 ..< alph.len:
    if alph[i] == ' ': continue
    for j in i + 1 ..< alph.len:
      if alph[j] == ' ': continue
      result = min(result, evalPaire(alph[i], alph[j]))





#~ proc p1(m: map, lvl: int = 1): int =

  #~ var conn = initcounttable[(char, char)]()
  #~ for r in 0 ..< NR:
    #~ for c in 0 ..< NC:
      #~ let p = (r, c)
      #~ for v in p.newaround:
        #~ if m[p] < m[v]:
          #~ conn.inc((m[p], m[v]))
  #~ if lvl == 1: return conn.values.toseq.sum 

  #~ proc kruskal(telep: (char, char) = ('\0', '\0')): int =
    #~ var tconn=conn.pairs.toseq.totable
    #~ var ng = 0
    #~ var G: Table[char, int]
    #~ if telep != ('\0', '\0'):
      #~ let (ta,tb) = telep
      #~ for k,v in tconn.mpairs:
        #~ let (ca,cb) = k
        #~ if ca == telep[0] or ca == telep[1] or cb == telep[0] or cb == telep[1] :v = 0
      
    #~ let trieesconn=tconn.pairs.toseq.sortedbyit(it[1])
    #~ var ttl = 0
    #~ for (k, cout) in trieesconn:
      #~ let (a, b) = k
      #~ if a in G and b in G:
        #~ if G[a] == G[b]: continue
        #~ let newid = G[a]
        #~ let oldid = G[b]
        #~ for k, v in G.mpairs:
          #~ if v == oldid: v = newid
      #~ elif a in G: G[b] = G[a]
      #~ elif b in G: G[a] = G[b]
      #~ else:
        #~ ng+=1
        #~ G[a] = ng
        #~ G[b] = ng
      #~ ttl+=cout
    #~ return ttl
  #~ if lvl == 2: return kruskal()
  #~ var mr=high(int)
  #~ var alph=m.values.toseq.deduplicate
  #~ if lvl == 3:
    #~ for a in alph:
      #~ if a==' ':continue
      #~ for b in alph:
        #~ if b==' ':continue
        #~ if a < b :
          #~ mr=min(mr,kruskal((a,b)))
    #~ return mr
when isMainModule:
  var M = dex1.parsemap
  echo "ex1_p1 ", M.p1
  echo "ex1_p2 ", M.p1(lvl=2)
  echo "ex1_p3 ", M.p1(lvl=3)
  assert M.p1(lvl=3) == 0
  M = dex2.parsemap
  echo "ex2_p2 ", M.p1(lvl=2)
  echo "ex2_p3 ", M.p1(lvl=3)
  assert M.p1(lvl=3)==21
  M = dp1.parsemap
  echo "   p1 ", M.p1
  M = dp2.parsemap
  echo "   p2 ", M.p1(lvl = 2)
  M = dp3.parsemap
  echo "   p3 ", M.p1(lvl=3)

