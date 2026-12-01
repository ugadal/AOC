#!/usr/bin/env python3
#
#  Day 1: Secret Entrance.py
fn,part="d1.txt",1
data=open(fn).read()

#meth 1
K={}
for l in data.splitlines():
	if l in K:K[l]+=1
	else:K[l]=1

#meth 2
K={}
for l in data.splitlines():
	K[l]=K.get(l,1)+1
print(K)

class ct():
	all={}
	def __init__(self,v):
		if v in ct.all:return None
		self.v=v
		self.c=0
		ct.all[v]=self
	def inc(self,v=1):
		self.c+=v
for l in data.splitlines():	ct(l)
for l in data.splitlines():ct.all[l].inc()
for k,v in ct.all.items():
	print(k,v,v.c)
# ~ print(ct.all)
flash=sorted(ct.all.items(),key=lambda it: it[1].c)
r=1
for k,v in flash[-3:]:
	print (k,v.c)
	r*=int(k)
print(r)
r=1
for k,v in flash[:3]:
	print (k,v.c)
	r*=int(k)
print(r)
