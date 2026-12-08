import std/[math, strutils, tables, strscans]

type
  Eq = object
    coeffs: seq[int64]
    rhsR, rhsC: int64

var
  lines = "d7.txt".readFile.strip.splitLines
  nameToId: Table[string, int]
  rawEqs: seq[(seq[(int, int64)], int64, int64)]

proc getId(name: string): int =
  if name notin nameToId:
    nameToId[name] = nameToId.len
  return nameToId[name]

proc simplifyRow(eq: var Eq) =
  var g: int64 = 0
  for c in eq.coeffs:
    if c != 0: g = gcd(g, abs(c))
  if eq.rhsR != 0: g = gcd(g, abs(eq.rhsR))
  if eq.rhsC != 0: g = gcd(g, abs(eq.rhsC))
  if g > 1:
    for c in eq.coeffs.mitems: c = c div g
    eq.rhsR = eq.rhsR div g
    eq.rhsC = eq.rhsC div g

# 1. Lecture et traduction en équations entières
var r, c: int
var spot, refa, refb: string

for line in lines:
  if line.scanf("$w is at $i,$i", spot, r, c):
    let s = getId(spot)
    rawEqs.add((@[(s, 1'i64)], int64(r), int64(c)))
  elif line.scanf("$w is $i,$i from $w", spot, r, c, refa):
    let s = getId(spot)
    let a = getId(refa)
    rawEqs.add((@[(s, 1'i64), (a, -1'i64)], int64(r), int64(c)))
  elif line.scanf("$w is between $w and $w", spot, refa, refb):
    let s = getId(spot)
    let a = getId(refa)
    let b = getId(refb)
    rawEqs.add((@[(s, 2'i64), (a, -1'i64), (b, -1'i64)], 0'i64, 0'i64))

# 2. Construction de la matrice
let nVars = nameToId.len
var eqs = newSeq[Eq](rawEqs.len)
for i, (terms, rR, rC) in rawEqs:
  eqs[i].coeffs = newSeq[int64](nVars)
  for (id, coef) in terms:
    eqs[i].coeffs[id] += coef
  eqs[i].rhsR = rR
  eqs[i].rhsC = rC

# 3. Élimination de Gauss-Jordan entière
var pRow = 0
var pCols: seq[int]
for col in 0 ..< nVars:
  var sel = -1
  for row in pRow ..< eqs.len:
    if eqs[row].coeffs[col] != 0:
      sel = row
      break
  if sel == -1: continue

  swap(eqs[pRow], eqs[sel])
  if eqs[pRow].coeffs[col] < 0:
    for k in 0 ..< nVars: eqs[pRow].coeffs[k] = -eqs[pRow].coeffs[k]
    eqs[pRow].rhsR = -eqs[pRow].rhsR
    eqs[pRow].rhsC = -eqs[pRow].rhsC
  simplifyRow(eqs[pRow])

  let piv = eqs[pRow].coeffs[col]
  for row in 0 ..< eqs.len:
    if row != pRow and eqs[row].coeffs[col] != 0:
      let target = eqs[row].coeffs[col]
      let g = gcd(piv, abs(target))
      let multRow = piv div g
      let multPiv = target div g
      for k in 0 ..< nVars:
        eqs[row].coeffs[k] = eqs[row].coeffs[k] * multRow - eqs[pRow].coeffs[k] * multPiv
      eqs[row].rhsR = eqs[row].rhsR * multRow - eqs[pRow].rhsR * multPiv
      eqs[row].rhsC = eqs[row].rhsC * multRow - eqs[pRow].rhsC * multPiv
      simplifyRow(eqs[row])

  pCols.add(col)
  inc pRow

# 4. Extraction exacte des positions
var pos = newSeq[(int64, int64)](nVars)
for rIdx, col in pCols:
  var freeDep = false
  for k in col + 1 ..< nVars:
    if eqs[rIdx].coeffs[k] != 0:
      freeDep = true
      break
  if not freeDep:
    let piv = eqs[rIdx].coeffs[col]
    pos[col] = (eqs[rIdx].rhsR div piv, eqs[rIdx].rhsC div piv)

let pX = pos[nameToId["X"]]
let pShovel = pos[nameToId["SHOVEL"]]
echo "X      : ", pX
echo "SHOVEL : ", pShovel
