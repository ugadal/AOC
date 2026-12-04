import std/[math, sequtils, strutils, tables, sets]
#~ import utils
import sugar
import memo
#~ import algorithm
var intxt = readfile("d4.txt").strip.splitlines
var res=0
proc cutter(s:string,l:int):seq[string]=
  var pos=0
  while pos<=s.len:
    var sub=s[pos..<min(pos+l,s.len)]
    while sub.len<l:sub=sub & '?'
    result.add sub
    pos+=l
proc valid(S:seq[string]):bool=
  for p in 0..<S[0].len:
    let ls = S.mapIt(it[p]).filterIt(it != '?').toHashSet
    if ls.len > 1 : return false
  true
proc findrep(s:string):int=
  var ct=1
  while ct<s.len:
    let S=s.cutter(ct)
    if S.valid:return ct
    inc ct
  return s.len
for l in intxt:
  res+=l.findrep
echo "p1: ",res
echo "p2: ",intxt.join.findrep
#~ import std/[strutils]

#~ proc isValidPeriod(s: string, l: int): bool =
  #~ # un représentant par colonne (0 = pas encore vu)
  #~ var rep = newSeq[char](l)
  #~ for i, c in s:
    #~ if c == '?': continue
    #~ let r = i mod l
    #~ if rep[r] == '\0': rep[r] = c
    #~ elif rep[r] != c: return false
  #~ true

#~ proc findRep(s: string): int =
  #~ for l in 1 ..< s.len:
    #~ if s.isValidPeriod(l): return l
  #~ s.len

#~ let lines = readFile("d4.txt").strip.splitLines
#~ var p1 = 0
#~ for line in lines: p1 += line.findRep
#~ echo "p1: ", p1
#~ echo "p2: ", lines.join.findRep
