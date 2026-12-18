import sys,re
for f in sys.argv[1:]:
    c={}; total=0; sec=None; per={}
    for line in open(f):
        if line.startswith('## '): sec=line.strip()
        if not line.startswith('| ') or line.startswith('| 기능') or line.startswith('| ---'): continue
        cells=[x.strip() for x in line.strip().strip('|').split('|')]
        if len(cells)<5: continue
        st=cells[2].replace('*','')
        total+=1; c[st]=c.get(st,0)+1
    print(f, total, dict(sorted(c.items(), key=lambda x:-x[1])))
