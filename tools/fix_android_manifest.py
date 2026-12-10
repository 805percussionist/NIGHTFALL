import struct as st,sys,zipfile,re
from pathlib import Path
def fix(data):
 b=bytearray(data); u16=lambda p:st.unpack_from("<H",b,p)[0];u32=lambda p:st.unpack_from("<I",b,p)[0]
 strings=[]; pool=None; provider_attrs=[]; normalized=0;p=u16(2)
 while p<len(b):
  typ,header,size=st.unpack_from("<HHI",b,p)
  assert size>=header>=8 and p+size<=len(b)
  if typ==1:
   count,style_count,flags,start,styles_start=st.unpack_from("<IIIII",b,p+8)
   assert style_count==0, 'unexpected styled manifest string pool'
   pool=(p,header,size,count,flags,start,styles_start)
   for i in range(count):
    q=p+start+u32(p+header+4*i)
    if flags&256:
     def length(q):
      n=b[q];return (((n&127)<<8)|b[q+1],q+2) if n&128 else (n,q+1)
     _,q=length(q);n,q=length(q);strings.append(bytes(b[q:q+n]).decode("utf-8"))
    else:
     n=u16(q);q+=2
     if n&32768:n=((n&32767)<<16)|u16(q);q+=2
     strings.append(bytes(b[q:q+2*n]).decode("utf-16le"))
  elif typ==0x102:
   ext=p+header;tag=strings[u32(ext+4)];start,stride,count=st.unpack_from("<HHH",b,ext+8)
   attr={}
   for i in range(count):
    a=ext+start+i*stride;ns,name,raw=st.unpack_from("<III",b,a)
    if ns>=len(strings) or strings[ns]!="http://schemas.android.com/apk/res/android":continue
    key=strings[name];typval=b[a+15];val=u32(a+16)
    if tag=="provider" and typval==3:attr[key]=(strings[val],a)
    if tag=="uses-feature" and typval==3 and key in ("required","version"):
     v=strings[val];st.pack_into("<I",b,a+8,0xffffffff)
     if key=="required": assert v in ("true","false");b[a+15]=0x12;st.pack_into("<I",b,a+16,0xffffffff if v=="true" else 0)
     else: b[a+15]=0x11 if v.lower().startswith("0x") else 0x10;st.pack_into("<I",b,a+16,int(v,0) if v.lower().startswith("0x") else int(v))
     normalized+=1
   if tag=="provider":provider_attrs.append(attr)
  p+=size
 # Add package-specific AndroidX startup authority to string pool, then redirect it.
 assert pool
 seen=set(); new_strings=[]
 for attrs in provider_attrs:
  authority,a=attrs["authorities"];name,_=attrs["name"]
  if authority in seen:
   assert name=="androidx.startup.InitializationProvider",name
   new=authority.removesuffix(".fileprovider")+".androidx-startup"
   assert new not in seen
   idx=len(strings)+len(new_strings);new_strings.append(new)
   st.pack_into("<I",b,a+8,idx);st.pack_into("<I",b,a+16,idx);seen.add(new)
   print("Repaired duplicate provider:",name,new)
  else:seen.add(authority)
 if new_strings:
  p,header,size,count,flags,start,_=pool
  original_offsets=[u32(p+header+4*i) for i in range(count)]
  contents=bytes(b[p+start:p+size]); extra=bytearray();new_offsets=[]
  def enc8(n):
   assert n<32768
   return bytes([n]) if n<128 else bytes([128|(n>>8),n&255])
  for s in new_strings:
   new_offsets.append(len(contents)+len(extra))
   if flags&256:
    d=s.encode();extra.extend(enc8(len(s))+enc8(len(d))+d+b"\0")
   else:
    d=s.encode("utf-16le");extra.extend(st.pack("<H",len(d)//2)+d+b"\0\0")
  payload=contents+bytes(extra);payload+=b"\0"*((-len(payload))%4)
  nh=bytearray(b[p:p+header]);new_start=header+4*(count+len(new_strings));new_size=new_start+len(payload)
  st.pack_into("<I",nh,4,new_size);st.pack_into("<I",nh,8,count+len(new_strings));st.pack_into("<I",nh,20,new_start)
  # New strings are appended without maintaining sorted order.
  st.pack_into("<I",nh,16,flags & ~1)
  newpool=nh+st.pack("<"+"I"*(count+len(new_strings)),*(original_offsets+new_offsets))+payload
  b[p:p+size]=newpool;st.pack_into("<I",b,4,len(b))
 print("Normalized feature attributes:",normalized)
 return bytes(b)
if __name__=="__main__":
 src,dst=map(Path,sys.argv[1:3])
 with zipfile.ZipFile(src) as a,zipfile.ZipFile(dst,"w") as z:
  for entry in a.infolist():
   # Old signing records must not survive rewriting.
   if entry.filename.upper().startswith("META-INF/") and entry.filename.upper().endswith((".SF",".RSA",".DSA",".EC","MANIFEST.MF")):continue
   data=a.read(entry);z.writestr(entry,fix(data) if entry.filename=="AndroidManifest.xml" else data)
 with zipfile.ZipFile(dst) as z:assert z.testzip() is None
