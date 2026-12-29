## AoC, jour 12 : Unfathomable workshop
##
## Chaque salle a 4 portes. On ne retient d'une salle que les 6 distances
## porte à porte (en nombre de cases, 0 = pas de passage). Au niveau 0 elles
## se lisent dans le labyrinthe ; au niveau n+1, on les obtient en assemblant
## les salles de niveau n selon le plan de la salle.

import std/[strutils, sequtils, tables, heapqueue, os]

const
  Levels = 9
  # Portes : 0 = gauche, 1 = haut, 2 = droite, 3 = bas
  Pairs = [(0, 1), (0, 2), (0, 3), (1, 2), (1, 3), (2, 3)]

type
  Pos = tuple[r, c: int]
  Edge = tuple[to: Pos, cost: int]
  Dists = array[6, int]               # une distance par paire de Pairs
  Room = object
    name: char
    plan, maze: seq[string]

proc parseRoom(block_text: string): Room =
  let sections = block_text.split("\n\n")
  Room(name: sections[0].split('"')[1][0],
       plan: sections[1].splitLines,
       maze: sections[2].splitLines)

proc dijkstra(start: Pos, edges: proc (p: Pos): seq[Edge]): Table[Pos, int] =
  ## Plus courtes distances depuis `start`.
  result = {start: 0}.toTable
  var queue = [(0, start)].toHeapQueue
  while queue.len > 0:
    let (d, p) = queue.pop()
    if d > result[p]: continue        # entrée périmée
    for (next, cost) in edges(p):
      let nd = d + cost
      if nd < result.getOrDefault(next, int.high):
        result[next] = nd
        queue.push((nd, next))

proc mazeDists(maze: seq[string]): Dists =
  ## Niveau 0 : distances dans le labyrinthe lui-même.
  let
    n = maze.len
    mid = n div 2
    doors: array[4, Pos] = [(mid, 0), (0, mid), (mid, n-1), (n-1, mid)]

  proc isOpen(p: Pos): bool =
    p.r in 0 ..< n and p.c in 0 ..< n and maze[p.r][p.c] == '.'

  proc neighbours(p: Pos): seq[Edge] =
    for (dr, dc) in [(-1, 0), (1, 0), (0, -1), (0, 1)]:
      let q: Pos = (p.r + dr, p.c + dc)
      if q.isOpen: result.add((q, 1))

  for i, (a, b) in Pairs:
    if doors[a].isOpen:
      let dist = dijkstra(doors[a], neighbours)
      if doors[b] in dist:
        result[i] = dist[doors[b]] + 1   # +1 : on compte la case de départ

proc planDists(plan: seq[string], inner: Table[char, Dists]): Dists =
  ## Niveau n+1 : les sommets du graphe sont les portes entre sous-salles.
  ## En coordonnées doublées, deux salles voisines partagent la même porte.
  var graph: Table[Pos, seq[Edge]]
  for r, row in plan:
    for c, name in row:
      let doors: array[4, Pos] =
        [(2*r+1, 2*c), (2*r, 2*c+1), (2*r+1, 2*c+2), (2*r+2, 2*c+1)]
      for i, (a, b) in Pairs:
        let cost = inner[name][i]
        if cost > 0:
          graph.mgetOrPut(doors[a], @[]).add((doors[b], cost))
          graph.mgetOrPut(doors[b], @[]).add((doors[a], cost))

  proc neighbours(p: Pos): seq[Edge] = graph.getOrDefault(p)

  let
    n = plan.len
    outer: array[4, Pos] = [(n, 0), (0, n), (n, 2*n), (2*n, n)]
  for i, (a, b) in Pairs:
    result[i] = dijkstra(outer[a], neighbours).getOrDefault(outer[b], 0)

proc main() =
  let
    path = if paramCount() > 0: paramStr(1) else: "d12.txt"
    rooms = readFile(path).replace("\r", "").strip
              .split("\n\n\n").map(parseRoom)

  var dists: Table[char, Dists]
  for room in rooms:
    dists[room.name] = mazeDists(room.maze)

  for level in 1 .. Levels:
    var next: Table[char, Dists]
    for room in rooms:
      next[room.name] = planDists(room.plan, dists)
    dists = next

  echo "T ", dists['T']

main()
