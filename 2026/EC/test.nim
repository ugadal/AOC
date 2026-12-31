import heapqueue
import tables
import algorithm
var tt = initcounttable[(char,char)]()
tt.inc(('a','b'))
tt.inc(('a','b'))
tt.inc(('a','c'))
tt.inc(('b','a'))
tt.inc(('b','a'))
tt.inc(('c','a'))
#~ echo tt
#~ var pq=initheapqueue[(int,char)]()
#~ for k,v in tt: pq.push((v,k))
#~ echo pq
#~ for t in pq:
  #~ echo t
#~ while pq.len>0:
  #~ echo pq.pop()
tt.sort(SortOrder.Ascending)
for k,v in tt:echo k,v
