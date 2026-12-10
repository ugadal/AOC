import std/[math, sequtils, strutils, tables, sets,unicode,complex]
#~ import utils
import sugar
import memo
import strscans
proc cp(r,c:int):Complex64=
  return complex(c.float,r.float)
type 
  pos = Complex64
  spot = ref object
    pos: pos
    val: char
    t,r,d,l:bool=true
    st,sr,sd,sl:spot
  grid = Table[pos,spot]
let top=cp(-1,0)
let down=cp(1,0)
let left=cp(0,-1)
let right=cp(0,1)
var G:grid
var AS,pl,cl:seq[spot]
proc initspot(c,r:int,v:char)=
  dump((c,r,v))
  #~ let p=cp(c,r)
  let p=cp(r,c)
  var result=spot(pos:p,val:v)
  if p+top in G:
    let t=G[p+top]
    result.st=t
    t.sd=result
  if p+left in G:
    let l=G[p+left]
    result.sl=l
    l.sr=result
  if p + right in G:
    let r = G[p + right]
    result.sr = r
    r.sl = result
  if p + down in G:
    let d = G[p + down]
    result.sd = d
    d.st = result   
  G[p]=result
  AS.add result
proc notnil(s:spot):seq[spot]=
  [s.st,s.sr,s.sd,s.sl].filterit(it != nil)
proc `$`(s: spot): string =
  #~ result = fmt"Spot(pos: ({s.pos}), val: '{s.val}', murs: [t:{s.t}, r:{s.r}, d:{s.d},
  result = "Spot " & $s.pos & " " & $s.val
#~ let data="""...#..
#~ ......
#~ F...F.
#~ L..7..
#~ ......
#~ ...#..""".splitlines
#~ let data="""F-7
#~ |#|
#~ L-J""".splitlines
#~ let data="""..........
#~ .|.F..|...
#~ ..|....-..
#~ ...L.F-..J
#~ L...#...-.
#~ .....-...|
#~ ..7#L..|..
#~ |.........
#~ ..||..-.-.
#~ ..........""".splitlines
let data="d9.txt".readfile.splitlines
var R=data.len
var C=data[0].len
let dirs=[top,down,left,right]
for r,line in data:
  for c,s in line:
    initspot(c,r,s)
proc time(s:spot):int=
  case s.val
    of '|':result=2
    of '-':result=3
    of 'F':result=5
    of '7':result=7
    of 'L':result=11
    of 'J':result=13
    else: return 0
  let pf=1+s.pos.im.int+1000*s.pos.re.int
  return result*pf
proc isvert(s:spot):bool=
  if s.sl.isnil or s.sl.val in "|7J#":
    if s.sr.isnil or s.sr.val in "|#LF":
      return true
  if s.st != nil and s.st.val in "|7F":
    if s.sd != nil and s.sd.val in "|JL":
      return true
  return false
proc ishoriz(s:spot):bool=
  if s.st.isnil or s.st.val in "-#JL":
    if s.sd.isnil or s.sd.val in "-#7F":
      return true
  if s.sl != nil and s.sl.val in "-LF":
    if s.sr != nil and s.sr.val in "-J7":
      return true
  return false
proc isF(s:spot):bool=
  if s.sl.isnil or s.sl.val in "|7J#":
    if s.st.isnil or s.st.val in "#-LJ":
      return true
  if s.sr != nil and s.sr.val in "J-7":
    if s.sd != nil and s.sd.val in "J|L":
       return true
  return false
proc isL(s:spot):bool=
  if s.sl.isnil or s.sl.val in "|7J#":
    if s.sd.isnil or s.sd.val in "#-7F":
      return true
  if s.sr != nil and s.sr.val in "J-7":
    if s.st != nil and s.st.val in "7|F":
      return true
  return false
proc isJ(s:spot):bool=
  if s.sr.isnil or s.sr.val in "|#LF":
    if s.sd.isnil or s.sd.val in "#-7F":
      return true
  if s.st != nil and s.st.val in "|7F":
    if s.sl != nil and s.sl.val in "-LF":
       return true
  return false
proc is7(s:spot):bool=
  if s.sr.isnil or s.sr.val in "|#LF":
    if s.st.isnil or s.st.val in "#-LJ":
      return true
  if s.sl != nil and s.sl.val in "-LF":
    if s.sd != nil and s.sd.val in "|LJ":
      return true
  return false
var changed=true
while changed:
  changed=false
  for spot in AS.mitems:
    if spot.val!='.':continue
    if spot.ishoriz:
      spot.val='-'
      changed=true
    if spot.isvert:
      spot.val='|'
      changed=true
    if spot.isJ:
      spot.val='J'
      changed=true
    if spot.isL:
      spot.val='L'
      changed=true
    if spot.isF:
      spot.val='F'
      changed=true
    if spot.is7:
      spot.val='7'
      changed=true
  #~ echo spot," ",spot.isvert
  #~ let connec=spot.notnil
  #~ if connec.len==2:
    #~ echo spot,":",spot.notnil
for s in AS:
  echo s, " ",s.time
echo "p1 : ",AS.mapit(it.time).sum

# --- PARTIE 2 : DFS avec vérification de boucle unique ---

# 1. Fonction pour vérifier si une pièce s'accorde avec ses 4 voisins déjà posés
proc isValidPlacement(s: spot, ch: char): bool =
  let up    = ch in "|LJ"
  let down  = ch in "|7F"
  let left  = ch in "-7J"
  let right = ch in "-LF"

  # Vérification vers le haut (st)
  if s.st == nil or s.st.val == '#':
    if up: return false
  elif s.st.val != '.':
    if up != (s.st.val in "|7F"): return false

  # Vérification vers le bas (sd)
  if s.sd == nil or s.sd.val == '#':
    if down: return false
  elif s.sd.val != '.':
    if down != (s.sd.val in "|LJ"): return false

  # Vérification vers la gauche (sl)
  if s.sl == nil or s.sl.val == '#':
    if left: return false
  elif s.sl.val != '.':
    if left != (s.sl.val in "-LF"): return false

  # Vérification vers la droite (sr)
  if s.sr == nil or s.sr.val == '#':
    if right: return false
  elif s.sr.val != '.':
    if right != (s.sr.val in "-7J"): return false

  return true

# 2. Récupérer toutes les cases actives (non '#') et les cases encore inconnues ('.')
let activeSpots = AS.filterit(it.val != '#')
let unknowns = AS.filterit(it.val == '.')

# 3. Vérifier si poser 'ch' sur 's' ferme une petite boucle trop tôt
proc createsPrematureLoop(s: spot, ch: char, remainingUnknowns: int): bool =
  # On regarde les deux voisins connectés par cette pièce
  var neighbors: seq[spot] = @[]
  if ch in "|LJ" and s.st != nil: neighbors.add(s.st)
  if ch in "|7F" and s.sd != nil: neighbors.add(s.sd)
  if ch in "-7J" and s.sl != nil: neighbors.add(s.sl)
  if ch in "-LF" and s.sr != nil: neighbors.add(s.sr)

  if neighbors.len != 2: return true

  # On suit le fil depuis le premier voisin pour voir s'il rejoint le deuxième
  var curr = neighbors[0]
  var prev = s
  var steps = 1

  while curr != nil and curr.val notin ".#":
    steps += 1
    if curr == neighbors[1]:
      # Les deux bouts se rejoignent !
      # C'est valide UNIQUEMENT si on vient de visiter TOUTES les cases actives de la grille
      return steps != activeSpots.len

    # Avancer vers le voisin suivant du tuyau
    var nextSpot: spot = nil
    if curr.val in "|LJ" and curr.st != prev: nextSpot = curr.st
    elif curr.val in "|7F" and curr.sd != prev: nextSpot = curr.sd
    elif curr.val in "-7J" and curr.sl != prev: nextSpot = curr.sl
    elif curr.val in "-LF" and curr.sr != prev: nextSpot = curr.sr
    prev = curr
    curr = nextSpot

  return false
# 4. Propagation rapide des déductions forcées (version légère de votre Partie 1)
proc propagate(modified: var seq[spot]): bool =
  var changed = true
  while changed:
    changed = false
    for s in unknowns:
      if s.val != '.': continue
      var validChar = '\0'
      var count = 0
      for ch in ['|', '-', 'F', '7', 'L', 'J']:
        if isValidPlacement(s, ch):
          validChar = ch
          count += 1
          if count > 1: break
      
      # Si aucune pièce n'est possible : impasse !
      if count == 0:
        return false
      # Si une seule pièce est possible : on la pose d'office !
      if count == 1:
        s.val = validChar
        modified.add(s)
        if createsPrematureLoop(s, validChar, 0):
          return false
        changed = true
  return true

# 5. DFS Itératif avec pile (aucune limite de profondeur !)
type State = object
  chosen: spot
  candidates: seq[char]
  candIdx: int
  propagated: seq[spot]

proc solveP2Iterative(): bool =
  var stack: seq[State] = @[]
  var initialProp: seq[spot] = @[]
  if not propagate(initialProp): return false

  while true:
    # Choisir la case '.' qui a le moins d'options possibles (heuristique MRV)
    var bestSpot: spot = nil
    var bestCands: seq[char] = @[]
    for s in unknowns:
      if s.val == '.':
        var cands: seq[char] = @[]
        for ch in ['|', '-', 'F', '7', 'L', 'J']:
          if isValidPlacement(s, ch):
            cands.add(ch)
        if cands.len == 0:
          bestSpot = s
          bestCands = @[]
          break
        if bestSpot == nil or cands.len < bestCands.len:
          bestSpot = s
          bestCands = cands
          if bestCands.len == 1: break

    # Si plus aucune case '.' n'est vide, la grille est résolue !
    if bestSpot == nil:
      return true

    # Si une case est en impasse, on dépile (backtrack)
    if bestCands.len == 0:
      var backtracked = false
      while stack.len > 0:
        var topState = stack.pop()
        # Annuler toutes les cases posées lors de cette étape
        for p in topState.propagated: p.val = '.'
        topState.chosen.val = '.'
        topState.propagated = @[]

        # Passer au candidat suivant pour cette case
        topState.candIdx += 1
        while topState.candIdx < topState.candidates.len:
          let nextCh = topState.candidates[topState.candIdx]
          if isValidPlacement(topState.chosen, nextCh):
            topState.chosen.val = nextCh
            if not createsPrematureLoop(topState.chosen, nextCh, 0) and propagate(topState.propagated):
              stack.add(topState)
              backtracked = true
              break
            # Si échec de la propagation, on nettoie et on essaie le candidat suivant
            for p in topState.propagated: p.val = '.'
            topState.chosen.val = '.'
            topState.propagated = @[]
          topState.candIdx += 1

        if backtracked: break
      if not backtracked: return false
    else:
      # Tester le premier candidat valide pour bestSpot
      var pushed = false
      for i, ch in bestCands:
        bestSpot.val = ch
        var prop: seq[spot] = @[]
        if not createsPrematureLoop(bestSpot, ch, 0) and propagate(prop):
          stack.add(State(chosen: bestSpot, candidates: bestCands, candIdx: i, propagated: prop))
          pushed = true
          break
        for p in prop: p.val = '.'
        bestSpot.val = '.'
      if not pushed:
        # Aucun candidat ne fonctionne : forcer un backtrack au tour suivant
        bestSpot.val = '.'
        # On déclenche le backtrack en simulant une impasse via la pile
        var backtracked = false
        while stack.len > 0:
          var topState = stack.pop()
          for p in topState.propagated: p.val = '.'
          topState.chosen.val = '.'
          topState.propagated = @[]
          topState.candIdx += 1
          while topState.candIdx < topState.candidates.len:
            let nextCh = topState.candidates[topState.candIdx]
            if isValidPlacement(topState.chosen, nextCh):
              topState.chosen.val = nextCh
              if not createsPrematureLoop(topState.chosen, nextCh, 0) and propagate(topState.propagated):
                stack.add(topState)
                backtracked = true
                break
              for p in topState.propagated: p.val = '.'
              topState.chosen.val = '.'
              topState.propagated = @[]
            topState.candIdx += 1
          if backtracked: break
        if not backtracked: return false

if solveP2Iterative():
  echo "p2 : ", AS.mapit(it.time).sum
else:
  echo "Aucune boucle unique trouvée."
