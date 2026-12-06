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
while connections.len>1:
  var toRemove: HashSet[string]
  for k, v in connections:
    if v.len < 4:
      toRemove.incl(k)
  for k in toRemove: connections.del(k)
  for v in connections.mvalues:  v = v - toRemove
echo "p1: ",connections
