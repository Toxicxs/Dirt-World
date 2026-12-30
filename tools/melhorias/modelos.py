import json, re, sys

s = open(sys.argv[1], encoding='utf-8').read()
m = re.search(r'id="mdl"[^>]*>(.*?)</script>', s, re.S) or re.search(r'id="mdl"[^>]*>(.*?)<', s, re.S)
if not m:
    print('bloco mdl nao encontrado')
    sys.exit(0)
D = json.loads(m.group(1).strip())
print('top keys:', [k for k in D.keys() if k != '_w'])
W = D.get('_w')
print('_w:', json.dumps(W)[:1500] if W is not None else None)
for k, v in D.items():
    if k == '_w':
        continue
    info = {kk: (len(vv) if isinstance(vv, str) else vv) for kk, vv in v.items() if kk in ('p', 'n', 'u', 'i', 'w')}
    print(k, info)

# Reexecucao manual do relatorio Melhorias Terra Bruta.
