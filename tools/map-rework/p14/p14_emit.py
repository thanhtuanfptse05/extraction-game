"""Sinh script Luau dung P14 trong Studio tu bo cuc da duyet. Dung: python3 p14_emit.py <p14-bo-cuc-moi.json> <out.luau>"""
import json, sys
d = json.load(open(sys.argv[1]))
PADS = [[(3156, 124), (3288, 124), (3288, 178), (3240, 180), (3160, 181)], [(3204, 196), (3292, 192), (3292, 262), (3204, 262)],
        [(3100, 198), (3174, 198), (3174, 290), (3100, 290)], [(3126, 132), (3160, 132), (3160, 181), (3126, 181)]]
L = []
L.append('-- Dung diem mau P14 (Xuong may) theo bo cuc da duyet. SINH TU DONG tu p14-bo-cuc-moi.json, khong sua tay.')
L.append('-- Chay trong Studio o che do Edit (thanh lenh hoac MCP). Khong publish. Moi thay doi nam trong mot ChangeHistory, hoan tac duoc.')
L.append('-- MODE: "survey" chi doc va in; "build" go P14 cu (cat vao ServerStorage.P14_Cu) roi dat mon moi; "undo" tra lai nhu truoc.')
L.append('local MODE = "survey"')
L.append('local PLACES = { [136080559577270] = true }   -- chi place Marlow Lake')
L.append('local ZONE = { x0 = 3090, x1 = 3300, z0 = 115, z1 = 310 }')
L.append('local OLD_VISUALS = { "MP14Room06X000", "MP14Upper06X000", "MP14Roof06X000", "MP14YardX000", "MP14YardX001", "MP14YardX002" }')
L.append('-- Gia tri thuoc tinh Asset cua khoi va cham CU duoc giu lai (duong, dat, nuoc, da bien). Dien sau khi xem ket qua survey.')
L.append('local KEEP_ASSET = { "Bank", "Rock" }')
L.append('-- Ten nhom khoi va cham cay (thuoc tinh Asset) de trong lai cay kieu moi o ngoai cac san. Dien sau survey.')
L.append('local TREE_ASSET = { "Trunk" }')
L.append('-- O cay cu (luoi gop) phai go vi cay cua no dung trong san moi. Cay cua o do nam ngoai san duoc trong lai kieu moi.')
L.append('local OLD_GROVES = { "GroveCell109" }')
L.append('-- Da bien cu duoc giu (KEEP_ASSET) nhung mat hinh vi hinh nam trong luoi gop da cat: dat da kieu moi vao dung cho, chi hinh.')
L.append('local ROCK_AT = { {3249.8,126.6}, {3140.2,143.3}, {3141.6,140.2}, {3237,115}, {3250,123}, {3264,278}, {3273,274}, {3277,270}, {3293,270}, {3297,259} }')
L.append('-- Khoi than cay mang POI P14 nhung hinh thuoc o cay khac van con: khong trong lai o day.')
L.append('local SKIP_TREE_AT = { {3091,147}, {3122,147}, {3116,140}, {3092,223} }')
L.append('local STYLE = %s' % json.dumps(d['bo_phong_cach']))
L.append('local PADS = {')
for p in PADS: L.append('\t{ ' + ', '.join('{ %g, %g }' % q for q in p) + ' },')
L.append('}')
L.append('local ITEMS = {')
for m in d['mon']:
    L.append('\t{ %s, %g, %g, %g, %g, %s },' % (json.dumps(m['name']), m['x'], m['z'], m['rot'], m['y'], json.dumps(m.get('zone', ''))))
L.append('}')
L.append('local SLOTS = {')
for c in d['cho_dat']:
    L.append('\t{ %s, %g, %g, %s },' % (json.dumps(c['kind']), c['x'], c['z'], json.dumps(c.get('zone', ''))))
L.append('}')
L.append(open(__file__.replace('p14_emit.py', 'p14_body.luau.in')).read())
open(sys.argv[2], 'w').write('\n'.join(L))
print('items', len(d['mon']), 'slots', len(d['cho_dat']))
