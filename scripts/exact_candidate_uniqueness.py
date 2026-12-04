import os
from collections import Counter
from pathlib import Path

p = os.environ.get(
    "CORRECTMATCH_CENSUS_PATH",
    str(Path(__file__).resolve().parents[1] / "data" / "Amostra_Pessoas_43.txt"),
)
sets={k:set() for k in ('6','7','8','9')}
counts={k:Counter() for k in sets}
n=0
for line in open(p,encoding='ascii'):
    n+=1
    def v(a,b):
        s=line[a-1:b].strip()
        return int(s) if s else 0
    base=(v(62,64),v(58,58),v(68,68),v(158,158),v(3,7),v(200,203))
    for k,extra in [('6',()),('7',(v(53,53),)),('8',(v(53,53),v(54,55))),('9',(v(53,53),v(54,55),v(132,138)))]:
        sets[k].add(base+extra)
        counts[k][base+extra]+=1
print('N',n)
for k in sets:
    print(k,'unique count',len(sets[k]),'fraction',len(sets[k])/n,'exact unique records',sum(c==1 for c in counts[k].values()),'unique record frac',sum(c==1 for c in counts[k].values())/n)
