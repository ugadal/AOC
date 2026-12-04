import sugar
type
  Aiguille = tuple [step, stpos, moves: int]
import std/[math, strutils, sequtils]

proc advance(a: Aiguille, dt: int): Aiguille =
  result = a
  result.stpos = euclMod(a.stpos + dt * sgn(a.step), abs(a.step))
  result.moves -= dt

proc mirror(a: Aiguille): Aiguille =
  # Symétrie miroir pour ramener les rotations CCW en CW
  result = a
  result.step = -a.step
  result.stpos = euclMod(-a.stpos, abs(a.step))

proc cross(x, y: Aiguille): int =
  # 1. Cas d'arrêt complet
  if x.moves == 0 and y.moves == 0:
    return 0

  # 2. Normalisation du mouvement : x a toujours des pas restants (x.moves > 0)
  if x.moves == 0:
    return cross(y, x)

  # 3. Normalisation du sens : x tourne toujours en CW (x.step > 0)
  if x.step < 0:
    return cross(mirror(x), mirror(y))

  let N = abs(x.step * y.step)

  # 4. Phase 2 : y est figée, x tourne seule autour d'elle
  if y.moves == 0:
    var delta = euclMod(y.stpos * x.step - x.stpos * abs(y.step), N)
    if delta == 0: delta = N # Le point de départ de la phase ne compte pas
    let distrel = x.moves * abs(y.step)
    return if distrel < delta: 0 else: 1 + (distrel - delta) div N

  let tm = min(x.moves, y.moves)

  # 5. Phase 1 - Sens inverses (x est CW > 0, y est CCW < 0)
  if y.step < 0:
    let
      ay = abs(y.step)
      dv = x.step + ay
    var delta = euclMod(y.stpos * x.step - x.stpos * ay, N)
    if delta == 0: delta = N
    let distrel = tm * dv
    let p1 = if distrel < delta: 0 else: 1 + (distrel - delta) div N
    return p1 + cross(advance(x, tm), advance(y, tm))

  # 6. Phase 1 - Même sens et même vitesse : 0 croisement tant que les deux bougent
  if x.step == y.step:
    return cross(advance(x, tm), advance(y, tm))

  # 7. Phase 1 - Même sens et vitesses différentes (x est la plus rapide)
  if x.step > y.step:
    return cross(y, x)

  let dv = y.step - x.step
  var delta = euclMod(y.stpos * x.step - x.stpos * y.step, N)
  if delta == 0: delta = N
  let distrel = tm * dv
  let p1 = if distrel < delta: 0 else: 1 + (distrel - delta) div N

  return p1 + cross(advance(x, tm), advance(y, tm))

proc totalMeetings(aiguilles: seq[Aiguille]): int =
  for i in 0 ..< aiguilles.len:
    for j in i + 1 ..< aiguilles.len:
      result += cross(aiguilles[i], aiguilles[j])

# --- Exemple d'utilisation (Clock 058) ---
let horloge58: seq[Aiguille] = @[
  (step: -4, stpos: 3, moves: 3296),
  (step: -4, stpos: 3, moves: 2722),
  (step: -32, stpos: 25, moves: 2476)
]

echo totalMeetings(horloge58) # Affiche 1492



var a, b, c: Aiguille
#~ hands 6:8:12
#~ direction CW:CCW:CW
#~ current 1:2:2
#~ move 10:12:15
a = (6,1,10)
b = (-8,2,12)
c = (12,2,15)
echo cross(a, b)
echo cross(a,c)
echo cross(b,c)
