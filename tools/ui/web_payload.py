#!/usr/bin/env python3
"""Inspect standalone Godot 4.7.2 V4 PCK and produce an offline candidate.
Never overwrite input or publish. Only compact whitespace in five presentation JSONs.
"""
import argparse, collections, hashlib, json, pathlib, re, struct

TARGETS = frozenset('data/presentation/v63_'+x+'_presentation_manifest_v1.json' for x in
                    ('skill','dual_blade','talisman','curse','formation'))
TOKENS = re.compile(rb'"(?:[^"\\]|\\.)*"|[ \t\r\n]+', re.S)

def check(ok, message):
    if not ok:
        raise ValueError(message)

def compact(data):
    before = json.loads(data)
    out = TOKENS.sub(lambda m: m[0] if m[0].startswith(b'"') else b'', data)
    check(json.loads(out) == before, 'JSON values changed')
    return out

def directory(f):
    f.seek(0,2); size = f.tell(); f.seek(0)
    magic, ver, major, minor, patch, flags, base, offset = struct.unpack('<6I2Q',f.read(40))
    check((magic,ver,major,minor,patch,flags)==(0x43504447,4,4,7,2,2), 'unsupported or encrypted PCK')
    check(40 <= base <= 4096 and base <= offset < size and base % 16 == offset % 16 == 0, 'invalid offsets')
    f.seek(offset); count=struct.unpack('<I',f.read(4))[0]
    check(0<count<=100000,'invalid entry count')
    rows=[]; names=set()
    for _ in range(count):
        n=struct.unpack('<I',f.read(4))[0]; check(0<n<=4096,'invalid path length')
        name_bytes=f.read(n); name=name_bytes.rstrip(b'\0').decode('utf8')
        pos,length=struct.unpack('<QQ',f.read(16)); md5=f.read(16); flag=struct.unpack('<I',f.read(4))[0]
        check(name not in names and flag==0 and length>0 and base+pos+length<=offset and (base+pos)%16==0,'invalid entry')
        names.add(name); rows.append((name,name_bytes,pos,length,md5))
    check(f.tell()==size,'unexpected directory trailer')
    end=base
    for _,_,pos,length,_ in sorted(rows,key=lambda r:r[2]):
        gap=base+pos-end; check(0<=gap<16,'noncanonical padding/overlap')
        f.seek(end); check(not any(f.read(gap)),'nonzero padding'); end=base+pos+length
    check(0<=offset-end<16,'invalid final padding');f.seek(end);check(not any(f.read(offset-end)),'nonzero tail')
    return base,offset,rows,size

def payload(f,base,row):
    f.seek(base+row[2]); data=f.read(row[3]); check(len(data)==row[3] and hashlib.md5(data).digest()==row[4],'entry MD5 mismatch')
    return data

def inspect(path):
    with path.open('rb') as f:
        base,_,rows,size=directory(f); categories=collections.Counter(); hashes={}; dups=collections.Counter()
        for row in rows:
            data=payload(f,base,row); key=hashlib.sha256(data).hexdigest()
            hashes[row[0]]=key;dups[key]+=1;categories[pathlib.Path(row[0]).suffix]+=len(data)
        return {'bytes':size,'entries':len(rows),'entry_bytes':dict(categories.most_common()),'duplicate_groups':sum(v>1 for v in dups.values()),'sha256':hashes}

def candidate(source,dest):
    check(source.resolve()!=dest.resolve() and not dest.exists(),'candidate output must be new')
    changed={}
    try:
        with source.open('rb') as f, dest.open('xb') as o:
            base,_,rows,size=directory(f);f.seek(0);o.write(f.read(base));new={}
            for row in sorted(rows,key=lambda r:r[2]):
                name,nb,_,_,_=row;data=payload(f,base,row)
                if name in TARGETS:
                    small=compact(data)
                    if len(small)<len(data):changed[name]={'before':len(data),'after':len(small)};data=small
                pos=o.tell()-base;o.write(data);o.write(b'\0'*(-o.tell()%16));new[name]=(nb,pos,len(data),hashlib.md5(data).digest())
            offset=o.tell();o.write(struct.pack('<I',len(rows)))
            for name,*_ in rows:
                nb,pos,length,md5=new[name];o.write(struct.pack('<I',len(nb))+nb+struct.pack('<QQ',pos,length)+md5+struct.pack('<I',0))
            o.seek(32);o.write(struct.pack('<Q',offset))
        with source.open('rb') as a,dest.open('rb') as b:
            ba,_,ra,sa=directory(a);bb,_,rb,sb=directory(b)
            check([r[0] for r in ra]==[r[0] for r in rb],'path set/order changed')
            for x,y in zip(ra,rb):
                old=payload(a,ba,x);new=payload(b,bb,y)
                check(new==(compact(old) if x[0] in changed else old),'entry content changed unexpectedly')
        check(changed and sb<sa,'no measurable reduction')
        return {'baseline_bytes':sa,'candidate_bytes':sb,'saved_bytes':sa-sb,'entries':len(ra),'changed':changed,'unchanged_entries':len(ra)-len(changed),'all_entries_verified':True,'runtime':'NOT_TESTED'}
    except Exception:
        dest.unlink(missing_ok=True);raise

def main():
    p=argparse.ArgumentParser(description=__doc__);p.add_argument('source',type=pathlib.Path);p.add_argument('--candidate',type=pathlib.Path);a=p.parse_args()
    if a.candidate: result=candidate(a.source,a.candidate)
    else: result=inspect(a.source);result.pop('sha256')
    print(json.dumps(result,indent=2))

if __name__=='__main__':main()
