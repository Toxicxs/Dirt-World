import sys
src=open(sys.argv[1],encoding='utf-8').read()
out=src
open(sys.argv[2],'w',encoding='utf-8').write(out)
print('ok')
