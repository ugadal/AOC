import std/[math, sequtils, strutils, tables, sets,unicode]
#~ import utils
import sugar
import memo
import strscans
let data="d8.txt".readfile.splitlines
let seed=data[0].split(": ")[1] 
var spos=data[1].split(": ")[1].parseint - 1
spos+=100000000000000
let ls=data[2].split(": ")[1].parseint
let epos=spos+ls-1
proc geto(p:int):char=
  if p<seed.len:return seed[p]
  var A=seed.len
  var B=seed.len
  var C=0
  var D=0
  var run=0
  while p>B:
    inc run
    A+=run
    B+=run+1
    inc C
    D+=2
  return geto(D-p+A)
  
echo (spos..epos).mapit(it.geto).join
