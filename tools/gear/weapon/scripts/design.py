"""Portable template registry, immutable design parameters and replay format."""
from pathlib import Path
import hashlib
import json
import math

ROOT = Path(__file__).resolve().parents[1]
GAME_DIR = Path(r'<THU_MUC_LAM_VIEC>\WEAPON_ROBLOX')
VERSION = '1.0.0'
FORMAT = 1
MODELS = {
    'ak47': {
        'version': 'V2.3',
        'file': 'assets/ak47.blend',
        'sha256': '99084a09af80172b4af458c99014dbe344be638d30bef3f575b8750bdd309417',
        'source_sha256': '6683ed23f611e15748fcdb51e8983c2913c92b1da77ef665a9885f4c52108645',
        'atlas': 'assets/textures/palette.png',
        'atlas_sha256': '0ba33c8ed15c05814388667b11a6c813eb0eeca894b5d00ca10ae5838873339a',
        'root': 'WP_AK47_Grip', 'collection': 'LOW', 'prefix': 'WP_AK47_',
        'limits': [0.8, 1.2], 'target_ratio': 1.30, 'base_ratio': 1.0,
        'controls': {
            'outer_bevel': 'Body RearSight GripSeat MagazineSeat Shoe Forewood Bridge ForwardBlock SideBand'.split(),
            'profile': 'Heel Handle Ferrule SightBase'.split(),
            'end_cuts': ['Stock', 'Cover'],
        },
        'size_studs': [0.3273, 3.5996, 1.4165],
        'counts': [31, 1632, 3144],
        'views': {'preview': ['Three-quarter',1672,941], 'side': ['Side A',1672,941],
                  'opposite': ['Side B',1672,941], 'top': ['Overhead',1672,480]},
    },
}
FILES = ('weapon.blend', 'weapon.fbx', 'palette.png', 'preview.png', 'side.png', 'opposite.png', 'top.png')


def sha(path):
    return hashlib.sha256(path.read_bytes()).hexdigest()


def digest(value):
    return hashlib.sha256(json.dumps(value, sort_keys=True, separators=(',', ':'), allow_nan=False).encode()).hexdigest()


def design(model='ak47', seed=0, scale=1.0):
    if model not in MODELS:
        raise ValueError('Model not registered')
    spec = MODELS[model]
    if type(seed) is not int or seed != 0:
        raise ValueError('V1 only supports --seed 0. Random generation is unavailable.')
    lo, hi = spec['limits']
    if type(scale) not in (int, float) or not math.isfinite(scale) or not lo <= scale <= hi:
        raise ValueError(f'--chamfer-scale must be in [{lo}, {hi}]')
    return dict(kind='weapon', model=model, seed=seed, template_version=spec['version'],
                template_sha256=spec['sha256'], palette_sha256=spec['atlas_sha256'],
                geometry=dict(chamfer_scale=float(scale), bevel_segments=1, controlled=spec['controls'],
                              pivot=spec['root'], forward='+Y', up='+Z', meters_per_stud=0.28),
                render=dict(views=spec['views'], side_floor_scale_x=3.0, engine='CYCLES', samples=16, view_transform='Standard'))


def load_recipe(path):
    record = json.loads(path.read_text(encoding='utf-8-sig'))
    if (record.get('recipe_version'), record.get('skill_version')) != (FORMAT, VERSION):
        raise ValueError('Unsupported recipe or skill version')
    d = record['design']
    if d != design(d['model'], d['seed'], d['geometry']['chamfer_scale']):
        raise ValueError('Incompatible design or template')
    if record.get('record_hash') != digest({k: v for k, v in record.items() if k != 'record_hash'}):
        raise ValueError('Edited or incomplete recipe')
    return record


def output_parent(args, parser):
    if args.full and args.out is None:
        parser.error('--full requires an explicit --out outside the game library')
    path = (args.out or GAME_DIR).resolve()
    if args.full and GAME_DIR.resolve() in (path, *path.parents):
        parser.error('Keep full builds outside the game library')
    if path == ROOT or ROOT in path.parents:
        raise ValueError('Choose --out outside the skill folder')
    path.mkdir(parents=True, exist_ok=True)
    return path

