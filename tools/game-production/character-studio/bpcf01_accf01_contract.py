import json,math,pathlib,struct,subprocess,sys
p=pathlib.Path(sys.argv[1]);exe=sys.argv[2]
data=(p/"fixture.f32").read_bytes()
assert len(data)==31*2*12*4
rows=list(struct.iter_unpack("<12f",data))
max_t=max_q=max_s=0
for i,row in enumerate(rows):
    k,b=divmod(i,2);v=k/30;angle=(b+1)*v*.25
    assert all(math.isfinite(x) for x in row)
    max_t=max(max_t,abs(row[4]-v*(b+1))+abs(row[5]-b)+abs(row[6]))
    max_q=max(max_q,abs(1-abs(row[2]*math.sin(angle)+row[3]*math.cos(angle))))
    max_s=max(max_s,sum(abs(x-1) for x in row[8:11]))
    assert row[7]==row[11]==0
assert max_t<.005 and max_q<.001 and max_s<.001
bad=p/"truncated.acl";bad.write_bytes((p/"fixture.acl").read_bytes()[:-5])
ret=subprocess.run([exe,str(bad),str(p/"invalid.f32")],timeout=10,check=False).returncode
assert ret!=0 and not (p/"invalid.f32").exists()
bad.unlink()
(p/"adapter_receipt.json").write_text(json.dumps({"scope":"trusted synthetic ACL transform fixture, not NeoX compatibility","frames":31,"tracks":2,"floats_per_track":12,"output_bytes":len(data),"max_translation_l1":max_t,"max_quaternion_dot_error":max_q,"max_scale_l1":max_s,"truncated_input_rejected":True,"pass":True},indent=2))
