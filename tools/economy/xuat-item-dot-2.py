"""Sinh dữ liệu vật phẩm thật GĐ4.0 đợt 2 (tiêu hao, trang bị, đạn, bản vẽ, cận chiến, đồ ném)
từ docs/design/GD4/kinh-te/so-kinh-te.json và các chỉ số đã duyệt trong danh-muc/*.md.
"""

import json
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]
ECON = json.loads((ROOT / "docs/design/GD4/kinh-te/so-kinh-te.json").read_text(encoding="utf-8"))
BY_CODE = {m["id"]: m for m in ECON["mon"]}

# Các mã đã có sẵn trong ItemGroups cũ (giữ ID cũ để không hỏng hồ sơ đã lưu)
EXISTING_CODES = {
    "CT1": "med_gauze",
    "CT2": "med_splint",
    "CT3": "med_painkillers",
    "CT4": "med_bandage",
    "CT7": "med_first_aid",
    "CT11": "med_trauma_kit",
    "CT15": "med_surgical_kit",
    "DA9": "item_canned_food",
    "NU2": "item_water_bottle",
    "NU6": "item_energy_drink",
    "BL1": "gear_backpack_small",
    "BL5": "gear_backpack_sample",
    "BL8": "gear_backpack_large",
    "BL13": "gear_backpack_xl",
    "TN1A": "gear_rig_light",
    "TN3A": "gear_rig_standard",
    "TN5A": "gear_rig_heavy",
    "GT1": "gear_armor_t1",
    "GT2": "gear_armor_t2",
    "GT3": "gear_armor_t3",
    "GT5": "gear_armor_t4",
    "GT7": "gear_armor_t5",
    "GT9": "gear_armor_t6",
    "GT11": "gear_armor_t7",
    "MU1": "gear_helmet_t1",
    "MU2": "gear_helmet_t2",
    "MU3": "gear_helmet_t3",
    "MU5": "gear_helmet_t4",
    "MU7": "gear_helmet_t5",
    "MU9": "gear_helmet_t6",
    "MU11": "gear_helmet_t7",
    "CC1": "wpn_knife",
}

# Chỉ số đã duyệt trong docs/design/GD4/danh-muc/do-tieu-hao.md
MED_SPECS = {
    "CT5":  (0.2, 1, {"stamina": 50, "duration": 2}),
    "CT6":  (0.9, 2, {"health": 75, "duration": 5, "cures": ["bleeding"]}),
    "CT8":  (1.0, 2, {"duration": 5, "cures": ["fracture", "pain", "heavy_wound"]}),
    "CT9":  (0.2, 2, {"health": 40, "stamina": 50, "duration": 2.5}),
    "CT10": (1.2, 3, {"health": 100, "duration": 6, "cures": ["bleeding", "pain", "heavy_wound"]}),
    "CT12": (0.3, 3, {"health": 80, "stamina": 70, "duration": 3, "cures": ["pain", "heavy_wound"]}),
    "CT13": (1.8, 4, {"health": 100, "duration": 7, "cureAll": True}),
    "CT14": (1.6, 4, {"health": 100, "stamina": 100, "duration": 6, "cures": ["bleeding", "pain", "heavy_wound"]}),
    "CN1":  (0.1, 3, {"health": 25, "duration": 1, "cures": ["bleeding"]}),
    "CN2":  (0.1, 3, {"health": 60, "duration": 1}),
    "CN3":  (0.1, 4, {"health": 60, "duration": 1, "cures": ["bleeding", "pain", "heavy_wound"]}),
    "CN4":  (0.15, 5, {"health": 80, "duration": 1.2, "cureAll": True}),
    "TS1":  (0.1, 3, {"stamina": 25, "duration": 1.5}),
    "TS2":  (0.1, 4, {"stamina": 40, "duration": 1.5}),
    "TS3":  (0.1, 3, {"stamina": 35, "duration": 1.5}),
    "TS4":  (0.1, 4, {"stamina": 50, "duration": 1.5}),
    "TS5":  (0.1, 3, {"duration": 1.5, "cures": ["pain"]}),
    "TS6":  (0.1, 3, {"duration": 1.5, "cures": ["bleeding"]}),
    "TS7":  (0.1, 3, {"stamina": 20, "duration": 1.5}),
    "TS8":  (0.1, 4, {"stamina": 30, "duration": 1.5}),
    "TS9":  (0.1, 5, {"health": 60, "duration": 1.5}),
}

# (weight, rank, stack, duration, hunger, thirst, stamina)
FOOD_SPECS = {
    "DA1":  (0.2, 1, 3, 1.0, 15, 10, 0),
    "DA2":  (0.3, 1, 3, 1.5, 20, 0, 0),
    "DA3":  (0.2, 1, 3, 1.0, 25, 0, 0),
    "DA4":  (0.4, 1, 2, 1.5, 35, 0, 0),
    "DA5":  (0.1, 1, 2, 1.5, 35, 0, 0),
    "DA6":  (0.1, 2, 3, 1.0, 20, 0, 30),
    "DA7":  (0.1, 2, 3, 1.0, 30, 0, 0),
    "DA8":  (0.3, 2, 2, 1.5, 50, 0, 0),
    "DA10": (0.4, 3, 2, 1.5, 60, 0, 0),
    "DA11": (0.7, 3, 2, 1.5, 75, 0, 0),
    "DA12": (0.6, 4, 2, 2.0, 80, 20, 0),
    "DA13": (0.8, 4, 2, 2.0, 100, 30, 0),
    "NU1":  (0.3, 1, 3, 1.0, 0, 25, 0),
    "NU3":  (0.35, 1, 2, 1.0, 0, 30, 20),
    "NU4":  (0.5, 2, 2, 1.0, 20, 30, 0),
    "NU5":  (0.5, 2, 2, 1.0, 15, 40, 0),
    "NU7":  (0.25, 2, 2, 1.0, 0, 0, 50),
    "NU8":  (0.6, 3, 2, 1.0, 0, 50, 40),
    "NU9":  (0.9, 3, 2, 1.5, 0, 75, 0),
    "NU10": (0.8, 4, 2, 1.5, 0, 70, 50),
    "NU11": (1.1, 4, 2, 1.5, 0, 100, 0),
}

# Bản nặng giáp & mũ (trang-bi.md)
ARMOR_HEAVY = {
    "GT4":  ("armor", 3, 7.5, 105, "gear_armor_t3"),
    "GT6":  ("armor", 4, 9.8, 125, "gear_armor_t4"),
    "GT8":  ("armor", 5, 12.0, 145, "gear_armor_t5"),
    "GT10": ("armor", 6, 14.3, 170, "gear_armor_t6"),
    "GT12": ("armor", 7, 16.5, 195, "gear_armor_t7"),
    "MU4":  ("helmet", 3, 2.1, 50, "gear_helmet_t3"),
    "MU6":  ("helmet", 4, 2.6, 55, "gear_helmet_t4"),
    "MU8":  ("helmet", 5, 3.0, 70, "gear_helmet_t5"),
    "MU10": ("helmet", 6, 3.6, 80, "gear_helmet_t6"),
    "MU12": ("helmet", 7, 4.2, 90, "gear_helmet_t7"),
}

# Balo còn lại (trang-bi.md): (rank, cells, capacity, weight, model)
BACKPACK_SPECS = {
    "BL2":  (1, 10, 9, 0.9, "gear_backpack_small"),
    "BL3":  (1, 13, 14, 1.8, "gear_backpack_sample"),
    "BL4":  (2, 9, 7, 0.6, "gear_backpack_small"),
    "BL6":  (2, 16, 19, 2.2, "gear_backpack_large"),
    "BL7":  (3, 11, 9, 0.7, "gear_backpack_sample"),
    "BL9":  (3, 20, 25, 2.7, "gear_backpack_large"),
    "BL10": (4, 13, 12, 0.8, "gear_backpack_sample"),
    "BL11": (4, 19, 21, 1.7, "gear_backpack_large"),
    "BL12": (4, 24, 31, 3.3, "gear_backpack_xl"),
    "BL14": (5, 22, 25, 2.0, "gear_backpack_large"),
    "BL15": (5, 28, 37, 4.0, "gear_backpack_xl"),
    "BL16": (6, 17, 18, 1.0, "gear_backpack_large"),
    "BL17": (6, 25, 29, 2.3, "gear_backpack_xl"),
    "BL18": (6, 32, 43, 4.6, "gear_backpack_xl"),
    "BL19": (7, 20, 21, 1.2, "gear_backpack_large"),
    "BL20": (7, 28, 34, 2.6, "gear_backpack_xl"),
    "BL21": (7, 36, 50, 5.2, "gear_backpack_xl"),
}

# Túi ngực còn lại (trang-bi.md): (rank, pouches, weight) — giới hạn <= quickMax - quickSlots (3) cho Config/Inventory hiện tại
RIG_SPECS = {
    "TN1B": (1, 1, 0.3),
    "TN2A": (2, 1, 0.5),
    "TN2B": (2, 1, 0.5),
    "TN3B": (3, 2, 0.8),
    "TN4A": (4, 2, 1.1),
    "TN4B": (4, 2, 1.1),
    "TN5B": (5, 3, 1.4),
}

# 8 Đồ ném (do-nem-can-chien.md): (id, kindType, rank, stack, weight, fuse, radius, damage, duration, stunSec, dps)
THROWABLE_SPECS = {
    "NM1": ("item_nm1_can_grenade", "frag", 1, 3, 0.5, 4.0, 12, 85, 0, 0, 0),
    "NM2": ("item_nm2_frag_grenade", "frag", 3, 2, 0.4, 3.0, 16, 110, 0, 0, 0),
    "NM3": ("item_nm3_paint_smoke", "smoke", 1, 3, 0.5, 1.5, 9, 0, 8, 0, 0),
    "NM4": ("item_nm4_smoke_grenade", "smoke", 3, 2, 0.5, 1.2, 14, 0, 15, 0, 0),
    "NM5": ("item_nm5_firecracker", "stun", 1, 3, 0.3, 1.8, 10, 0, 0, 1.8, 0),
    "NM6": ("item_nm6_stun_grenade", "stun", 3, 2, 0.4, 1.5, 14, 0, 0, 3.0, 0),
    "NM7": ("item_nm7_fire_bottle", "fire", 1, 3, 0.6, 0.0, 6, 0, 6, 0, 10),
    "NM8": ("item_nm8_incendiary", "fire", 3, 2, 0.6, 0.0, 8, 0, 10, 0, 12),
}

AMMO_FAMILIES = [
    (1, "pistol", 0.01, 120),
    (2, "smg", 0.01, 120),
    (3, "shotgun", 0.04, 60),
    (4, "rifle", 0.02, 120),
    (5, "sniper", 0.05, 40),
    (6, "mg", 0.02, 120),
]

EXISTING_AMMO = {
    "ammo_pistol_t1", "ammo_pistol_t3", "ammo_pistol_t5",
    "ammo_smg_t1", "ammo_smg_t3", "ammo_smg_t5",
    "ammo_shotgun_t1", "ammo_shotgun_t3", "ammo_shotgun_t5",
    "ammo_rifle_sample", "ammo_rifle_t2", "ammo_rifle_t3", "ammo_rifle_t4", "ammo_rifle_t5", "ammo_rifle_t6", "ammo_rifle_t7",
    "ammo_sniper_t1", "ammo_sniper_t3", "ammo_sniper_t5",
    "ammo_mg_t1", "ammo_mg_t3", "ammo_mg_t5",
}


def q(s: str) -> str:
    return json.dumps(s, ensure_ascii=False)


def fmt_use(u: dict) -> str:
    parts = []
    for k in ("health", "stamina", "hunger", "thirst", "duration"):
        if k in u and u[k]:
            parts.append(f"{k} = {u[k]}")
    if "cures" in u:
        cures = ", ".join(q(c) for c in u["cures"])
        parts.append(f"cures = {{ {cures} }}")
    if u.get("cureAll"):
        parts.append("cureAll = true")
    return "{ " + ", ".join(parts) + " }"


def main():
    items_out = []
    strings_out = {}
    code_map = {}

    def add_str(item_id: str, code: str):
        row = BY_CODE[code]
        strings_out[f"item.{item_id}.name"] = (row["en"], row["ten"])

    # 1. Medical (21)
    for code, (weight, rank, use) in MED_SPECS.items():
        row = BY_CODE[code]
        item_id = f"med_{code.lower()}"
        code_map[code] = item_id
        add_str(item_id, code)
        items_out.append(
            f'\t{{\n\t\tid = {q(item_id)},\n\t\tkind = "med",\n\t\tnameKey = {q("item." + item_id + ".name")},\n'
            f'\t\tweight = {weight},\n\t\tvalue = {row["giaTri"]},\n\t\tstack = 1,\n\t\trank = {rank},\n'
            f'\t\tuse = {fmt_use(use)},\n\t}},'
        )

    # 2. Food & Drink (21)
    for code, (weight, rank, stack, dur, hunger, thirst, stamina) in FOOD_SPECS.items():
        row = BY_CODE[code]
        item_id = f"item_{code.lower()}"
        code_map[code] = item_id
        add_str(item_id, code)
        use = {"duration": dur}
        if hunger:
            use["hunger"] = hunger
        if thirst:
            use["thirst"] = thirst
        if stamina:
            use["stamina"] = stamina
        items_out.append(
            f'\t{{\n\t\tid = {q(item_id)},\n\t\tkind = "food",\n\t\tnameKey = {q("item." + item_id + ".name")},\n'
            f'\t\tweight = {weight},\n\t\tvalue = {row["giaTri"]},\n\t\tstack = {stack},\n\t\trank = {rank},\n'
            f'\t\tuse = {fmt_use(use)},\n\t}},'
        )

    # 3. Heavy Armor & Helmets (10)
    for code, (kind, rank, weight, dur, model) in ARMOR_HEAVY.items():
        row = BY_CODE[code]
        item_id = f"gear_{kind}_{code.lower()}"
        code_map[code] = item_id
        add_str(item_id, code)
        items_out.append(
            f'\t{{\n\t\tid = {q(item_id)},\n\t\tkind = {q(kind)},\n\t\tnameKey = {q("item." + item_id + ".name")},\n'
            f'\t\tmodel = {q(model)},\n\t\tweight = {weight},\n\t\tvalue = {row["giaTri"]},\n'
            f'\t\tstack = 1,\n\t\trank = {rank},\n\t\tdurability = {dur},\n\t}},'
        )

    # 4. Backpacks (17)
    for code, (rank, cells, cap, weight, model) in BACKPACK_SPECS.items():
        row = BY_CODE[code]
        item_id = f"gear_backpack_{code.lower()}"
        code_map[code] = item_id
        add_str(item_id, code)
        items_out.append(
            f'\t{{\n\t\tid = {q(item_id)},\n\t\tkind = "backpack",\n\t\tnameKey = {q("item." + item_id + ".name")},\n'
            f'\t\tmodel = {q(model)},\n\t\tweight = {weight},\n\t\tvalue = {row["giaTri"]},\n'
            f'\t\tstack = 1,\n\t\trank = {rank},\n\t\tcells = {cells},\n\t\tcapacity = {cap},\n\t}},'
        )

    # 5. Chest Rigs (7)
    for code, (rank, pouches, weight) in RIG_SPECS.items():
        row = BY_CODE[code]
        item_id = f"gear_rig_{code.lower()}"
        code_map[code] = item_id
        add_str(item_id, code)
        items_out.append(
            f'\t{{\n\t\tid = {q(item_id)},\n\t\tkind = "rig",\n\t\tnameKey = {q("item." + item_id + ".name")},\n'
            f'\t\tweight = {weight},\n\t\tvalue = {row["giaTri"]},\n\t\tstack = 1,\n\t\trank = {rank},\n'
            f'\t\tpouches = {pouches},\n\t}},'
        )

    # 6. Missing Ammo (20)
    for fam_idx, fam, weight, stack in AMMO_FAMILIES:
        for tier in range(1, 8):
            item_id = "ammo_rifle_sample" if (fam == "rifle" and tier == 1) else f"ammo_{fam}_t{tier}"
            code = f"D{fam_idx}-{tier}"
            if item_id in EXISTING_AMMO:
                continue
            row = BY_CODE[code]
            code_map[code] = item_id
            add_str(item_id, code)
            unit_val = round(row["giaTri"] / 10.0, 2)
            items_out.append(
                f'\t{{\n\t\tid = {q(item_id)},\n\t\tkind = "ammo",\n\t\tnameKey = {q("item." + item_id + ".name")},\n'
                f'\t\tweight = {weight},\n\t\tvalue = {unit_val},\n\t\tstack = {stack},\n\t\trank = {tier},\n'
                f'\t\tammoType = {q(fam)},\n\t}},'
            )

    # 7. Blueprints (20)
    for i in range(1, 21):
        code = f"BV{i}"
        row = BY_CODE[code]
        item_id = f"item_bp_{code.lower()}"
        code_map[code] = item_id
        add_str(item_id, code)
        val = row["giaTri"]
        rank = 2 if val < 60 else (3 if val < 150 else (4 if val < 280 else 5))
        items_out.append(
            f'\t{{\n\t\tid = {q(item_id)},\n\t\tkind = "loot",\n\t\tnameKey = {q("item." + item_id + ".name")},\n'
            f'\t\tweight = 0.1,\n\t\tvalue = {val},\n\t\tstack = 1,\n\t\trank = {rank},\n\t}},'
        )

    # 8. Melee (2)
    for code, item_id, weight, rank in [
        ("CC2", "wpn_hatchet", 0.9, 2),
        ("CC3", "wpn_shovel", 1.2, 3),
    ]:
        row = BY_CODE[code]
        code_map[code] = item_id
        add_str(item_id, code)
        items_out.append(
            f'\t{{\n\t\tid = {q(item_id)},\n\t\tkind = "melee",\n\t\tnameKey = {q("item." + item_id + ".name")},\n'
            f'\t\tmodel = "wpn_knife",\n\t\tweight = {weight},\n\t\tvalue = {row["giaTri"]},\n'
            f'\t\tstack = 1,\n\t\trank = {rank},\n\t\tweapon = {q(item_id)},\n\t}},'
        )

    # 9. Throwables (8)
    for code, (item_id, effect, rank, stack, weight, fuse, radius, dmg, dur, stun, dps) in THROWABLE_SPECS.items():
        row = BY_CODE[code]
        code_map[code] = item_id
        add_str(item_id, code)
        items_out.append(
            f'\t{{\n\t\tid = {q(item_id)},\n\t\tkind = "throwable",\n\t\tnameKey = {q("item." + item_id + ".name")},\n'
            f'\t\tweight = {weight},\n\t\tvalue = {row["giaTri"]},\n\t\tstack = {stack},\n\t\trank = {rank},\n'
            f'\t\tthrowable = {{ effect = {q(effect)}, fuse = {fuse}, radius = {radius}, damage = {dmg}, '
            f'duration = {dur}, stun = {stun}, dps = {dps} }},\n\t}},'
        )

    catalog_path = ROOT / "src/Shared/Data/ItemGroups/CatalogGD4.luau"
    catalog_lines = [
        "--!strict",
        "-- Danh mục vật phẩm thật GĐ4.0 đợt 2 (sinh bởi tools/economy/xuat-item-dot-2.py).",
        "-- Gồm: 21 y tế, 21 ăn uống, 10 giáp/mũ nặng, 17 balo, 7 túi ngực, 20 đạn, 20 bản vẽ, 2 cận chiến, 8 đồ ném.",
        "",
        'local Types = require("../../Contracts/Types")',
        "",
        "local list: { Types.ItemDef } = {",
        *items_out,
        "}",
        "",
        "local codeToId: { [string]: string } = {",
    ]
    for code in sorted(code_map):
        catalog_lines.append(f"\t[{q(code)}] = {q(code_map[code])},")
    catalog_lines.extend([
        "}",
        "",
        "return {",
        "\tlist = list,",
        "\tcodeToId = table.freeze(codeToId),",
        "}",
    ])
    catalog_path.write_text("\n".join(catalog_lines) + "\n", encoding="utf-8", newline="\n")

    # Localization strings
    strings_out["kind.throwable"] = ("Throwable", "Đồ ném")
    strings_out["throw.action"] = ("Throw", "Ném")
    strings_out["throw.base_blocked"] = ("Cannot throw grenades at the base.", "Không ném đồ ném ở căn cứ.")
    strings_out["throw.none"] = ("No throwable equipped in quick slot.", "Không có đồ ném để ném.")
    strings_out["throw.stunned"] = ("Stunned!", "Bị choáng!")

    str_path = ROOT / "src/Shared/Localization/CatalogGD4Strings.luau"
    str_lines = [
        "--!strict",
        "-- Chuỗi đa ngôn ngữ en/vi cho GĐ4.0 đợt 2 (sinh bởi tools/economy/xuat-item-dot-2.py).",
        "",
        "export type Entry = { en: string, vi: string, context: string? }",
        "",
        "local CatalogGD4Strings: { [string]: Entry } = {",
    ]
    for key in sorted(strings_out):
        en, vi = strings_out[key]
        str_lines.append(f"\t[{q(key)}] = {{ en = {q(en)}, vi = {q(vi)} }},")
    str_lines.extend([
        "}",
        "",
        "return table.freeze(CatalogGD4Strings)",
    ])
    str_path.write_text("\n".join(str_lines) + "\n", encoding="utf-8", newline="\n")
    print(f"Generated {len(items_out)} items and {len(strings_out)} strings.")


if __name__ == "__main__":
    main()
