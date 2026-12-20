import json,pathlib,subprocess,hashlib,concurrent.futures as cf
root=pathlib.Path(__file__).parent/'KayKit'
doc=json.loads((root/'tree.json').read_text())
names='bench bush streetlight trafficlight_B firehydrant trash_A car_taxi car_police car_hatchback building_D_withoutBase building_G_withoutBase dumpster citybits_texture'.split()
def one(item):
 path=item['path']
 if '/gltf/' not in path or pathlib.Path(path).stem not in names:return
 target=root/pathlib.Path(path).name
 url='https://raw.githubusercontent.com/KayKit-Game-Assets/KayKit-City-Builder-Bits-1.0/'+doc['sha']+'/'+path
 if not target.exists():subprocess.run(['curl.exe','--retry','2','-fsSL','--max-time','40',url,'-o',str(target)],check=True)
 b=target.read_bytes()
 assert hashlib.sha1(f'blob {len(b)}\0'.encode()+b).hexdigest()==item['sha'],path
 print(target.name,len(b))
with cf.ThreadPoolExecutor(6) as pool:list(pool.map(one,doc['tree']))
