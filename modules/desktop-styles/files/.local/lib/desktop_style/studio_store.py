"""The user's palette choices. Without this file the engine behaves as if the studio did not exist."""
import json

from desktop_style import studio
from desktop_style.context import Context

NAME_LIMIT = 24


def path(ctx=None):
    return Context(ctx).HOME / '.config/raccon/palette.json'


def _valid(entry):
    colors = entry.get('colors') if isinstance(entry, dict) else None
    return (isinstance(colors, dict) and {'surface', 'surface_container', 'surface_container_highest',
            'on_surface', 'primary', 'secondary', 'tertiary'} <= colors.keys()
            and all(studio.is_hex(v) for v in colors.values()))


def load(ctx=None):
    """Raises on an unreadable file, so saving never overwrites palettes it could not parse."""
    target = path(ctx)
    data = json.loads(target.read_text()) if target.exists() else {}
    if not isinstance(data, dict):
        raise ValueError(f'{target} must contain a JSON object.')
    palettes = {}
    for name, entry in (data.get('palettes') or {}).items():
        if _valid(entry):
            edits = entry.get('edits') if isinstance(entry.get('edits'), dict) else {}
            palettes[name] = dict(colors=entry['colors'],
                                  edits={k: v for k, v in edits.items() if k in studio.EDITABLE and studio.is_hex(v)})
    fixed = data.get('fixed') if data.get('fixed') in palettes else None
    return dict(recipe=studio.clean(data.get('recipe')), fixed=fixed, palettes=palettes)


def save(data, ctx=None):
    Context(ctx).save(path(ctx), data)


def name_of(text):
    name = ' '.join(str(text).split())[:NAME_LIMIT]
    if not name:
        raise ValueError('Give the palette a name.')
    return name
