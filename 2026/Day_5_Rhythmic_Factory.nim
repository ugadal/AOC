import std/[math, sequtils, strutils, tables, sets]
#~ import utils
import sugar
import memo
import strscans
proc nullproc (s:string):string=
  return "null"
var intxt = readfile("d5.txt").strip
proc butmaker(s:string): proc (s:string):string=
  var a,b:char
  var i:int
  if s.scanf("[$c->$c]",a,b):
    return proc (v:string):string=
      return v.replace(a,b)
  if s.scanf("[/$i]",i):
    return proc (v:string):string =
      let x=v.parseint div i
      return $x
  if s.scanf("[*$i]",i):
    return proc (v:string):string =
      let x=v.parseint * i
      if ($x).len>4:return v
      return $x
  if s=="[bksp]":
    return proc (v:string):string =
      var s=v[0 ..< ^1]
      if s.len==0:return "0"
      return s
  if s=="[oct]":
    return proc (v:string):string =
      if v=="0":return v
      let x=v.parseint.toOct(22).strip(leading = true, trailing = false, chars = {'0'})
      if x.len>4:return v
      return x
  if s.scanf("[$i]",i):
    return proc (v:string):string=
      if v=="0":return $i
      let x=v & $i
      if x.len>4:return v
      return x

let FP=intxt.split.mapit(butmaker(it))

var visited = initHashSet[string]()
var tovisit = ["0"].toHashSet
var run=0
while true:
  inc run
  var newstack = initHashSet[string]()
  for origin in tovisit:
    for fun in FP:
      newstack.incl(origin.fun)
    visited.incl(origin)  
  tovisit = newstack-visited
  if tovisit.len==0:
    echo "p2: ",visited.mapit(it.parseint).sum
    break
  if run==3:echo "p1: ",(tovisit+visited).mapit(it.parseint).sum

