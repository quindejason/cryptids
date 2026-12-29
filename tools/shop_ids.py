# Puts the asset ids of plan/SHOP-UPLOADS.md into scripts/ServerStorage/CinemaBuilders/ShopIds.luau:  python3 tools/shop_ids.py
import re, os
R = os.path.join(os.path.dirname(os.path.abspath(__file__)), '..')
rows = re.findall(r'^\| (\w+) \| `([^`]+)` \| ?(\d*) ?\|$', open(R + '/plan/SHOP-UPLOADS.md', encoding='utf8').read(), re.M)
p = R + '/scripts/ServerStorage/CinemaBuilders/ShopIds.luau'
s = open(p, encoding='utf8').read()
a, b = s.index('--BEGIN\n') + 8, s.index('--END')
s = s[:a] + ''.join('\t%s = %s, -- %s\n' % (n, i or 0, f) for n, f, i in rows) + s[b:]
open(p, 'w', encoding='utf8').write(s)
print(len(rows), 'names,', sum(not i for _, _, i in rows), 'without an id')
