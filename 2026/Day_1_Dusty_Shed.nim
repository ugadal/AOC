import std/[enumerate, math, os, sequtils, sets, strutils, tables]
#~ import utils
import sugar
import memo
import algorithm
var intxt=readfile("d1.txt").strip
var data=initCountTable[int]()

when isMainModule:
  for l in intxt.splitlines: data.inc(l.parseint)
  data.sort
  echo "p1: ",data.keys.toSeq[0 .. 2].foldl(a*b)
  echo "p2: ",data.keys.toSeq[^3 .. ^1].foldl(a*b)
