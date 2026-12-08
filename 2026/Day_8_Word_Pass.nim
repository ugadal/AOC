import std/[math, sequtils, strutils, tables, sets,unicode]
#~ import utils
import sugar
import memo
import strscans
let data="d8.txt".readfile.splitlines
let seed=data[0].split(": ")[1] 
let spos=data[1].split(": ")[1].parseint - 1
let ls=data[2].split(": ")[1].parseint
let epos=spos+ls-1
#~ let seed="abcde"
#~ let spos=60-1
#~ let epos=67-1
dump((seed,spos,epos))
var t=seed
var run=0
echo t
while t.len<epos:
  inc run
  let sub=t[run-1 ..< (2*run-1) ]
  t= t & sub.reversed()
echo "p1: ",t[spos .. epos]
while t.len < 500:
  inc run
  let sub=t[run-1 ..< (2*run-1) ]
  t= t & sub.reversed()
echo t

#~ t=seed
#~ t="AB"
#~ run=0
#~ echo t
#~ while t.len<350:
  #~ inc run
  #~ let sub=t[0 ..< run ]
  #~ t= t[1 .. ^1] & sub.reversed()
  #~ echo run, " ", t," ",t.len
#~ echo seed
#~ echo t," ",t.len," ",run
