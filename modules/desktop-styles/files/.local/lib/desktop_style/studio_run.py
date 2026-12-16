"""Connect the studio to Matugen, the wallpaper and the style pipeline."""
import json
import os

from desktop_style import collage, studio, studio_store
from desktop_style.context import Context

SCHEMES = ('tonal-spot', 'vibrant', 'expressive', 'rainbow', 'fruit-salad', 'content', 'fidelity',
           'neutral', 'monochrome', 'smart')
VIDEO = ('.mp4', '.webm', '.mkv', '.mov', '.gif')


def current_scheme(ctx=None):
    try:
        name = (Context(ctx).HOME / '.config/matugen/scheme').read_text().strip()
    except OSError:
        name = ''
    return name if name.startswith('scheme-') and name[7:] in SCHEMES else 'scheme-tonal-spot'


def _matugen(arguments, scheme, ctx):
    result = Context(ctx).run(['matugen', *arguments, '--dry-run', '--json', 'hex', '-m', 'dark', '-t', scheme])
    data = json.loads(result.stdout)['colors']
    if isinstance(data.get('dark'), dict):
        return data['dark']
    return {key: value['dark']['color'] for key, value in data.items() if isinstance(value, dict) and 'dark' in value}


def source_for(recipe, scheme, ctx=None):
    c = Context(ctx)
    base = c.source_palette()
    if recipe['mode'] in studio.SEEDED:
        return {**base, **_matugen(['color', 'hex', recipe['color']], scheme, ctx)}
    if scheme == current_scheme(ctx):
        return base
    image = (c.HOME / '.cache/current-wallpaper').read_text().strip()
    if image.lower().endswith(VIDEO):
        image = str(c.HOME / '.cache/wallpaper-frame.png')
    return {**base, **_matugen(['image', image, '--source-color-index', '0'], scheme, ctx)}


def resolve(source, ctx=None):
    """The colours the desktop should wear, given the wallpaper's source palette."""
    try:
        data = studio_store.load(ctx)
    except (OSError, ValueError):
        return collage.palette(source)[0]
    if data['fixed']:
        entry = data['palettes'][data['fixed']]
        return studio.with_edits(entry['colors'], entry['edits'])
    recipe = data['recipe']
    if recipe['mode'] in studio.SEEDED:
        source = source_for(recipe, current_scheme(ctx), ctx)
    return studio.generate(source, recipe)


def _request(draft, ctx):
    scheme = draft.get('scheme')
    if not (isinstance(scheme, str) and scheme.startswith('scheme-') and scheme[7:] in SCHEMES):
        scheme = current_scheme(ctx)
    recipe = studio.clean({**studio_store.load(ctx)['recipe'], **draft})
    return recipe, scheme


def preview(draft, ctx=None):
    data = studio_store.load(ctx)
    recipe, scheme = _request(draft, ctx)
    if data['fixed'] and not draft:
        entry = data['palettes'][data['fixed']]
        colors = studio.with_edits(entry['colors'], entry['edits'])
    else:
        colors = studio.generate(source_for(recipe, scheme, ctx), recipe)
    return dict(recipe=recipe, scheme=scheme, fixed=data['fixed'], palettes=sorted(data['palettes']),
                candidates=collage._wallpaper_accents(), swatches=studio.swatches(colors))


def change(action, argument, ctx=None):
    """Edit the stored choices; the caller re-applies the style afterwards."""
    c = Context(ctx)
    data = studio_store.load(ctx)
    palettes = data['palettes']

    def adopt():
        recipe, scheme = _request(argument, ctx)
        data['recipe'] = recipe
        c.write(c.HOME / '.config/matugen/scheme', scheme + '\n')
        return recipe, scheme

    def snapshot():
        recipe, scheme = adopt()
        return dict(colors=studio.generate(source_for(recipe, scheme, ctx), recipe), edits={})

    def fixed():
        if not data['fixed']:
            raise ValueError('No fixed palette is active.')
        return palettes[data['fixed']]

    if action == 'recipe':
        adopt()
        data['fixed'] = None
    elif action == 'pin':
        name = studio_store.name_of(argument['name'])
        if name in palettes:
            raise ValueError(f'"{name}" already exists. Use Update to overwrite it.')
        palettes[name] = snapshot()
        data['fixed'] = name
    elif action == 'use':
        if argument['name'] not in palettes:
            raise ValueError('Unknown palette.')
        data['fixed'] = argument['name']
    elif action == 'unpin':
        data['fixed'] = None
    elif action == 'update':
        fixed()
        palettes[data['fixed']] = snapshot()
    elif action == 'edit':
        if argument.get('role') not in studio.EDITABLE or not studio.is_hex(argument.get('color')):
            raise ValueError('Colours are written as #rrggbb.')
        fixed()['edits'][argument['role']] = argument['color'].lower()
    elif action == 'delete':
        palettes.pop(argument['name'], None)
        if data['fixed'] == argument['name']:
            data['fixed'] = None
    else:
        raise ValueError('Unknown palette action: ' + action)
    studio_store.save(data, ctx)


def command(args, apply, ctx=None):
    """desktop-style colors show|recipe|pin|use|unpin|update|edit|delete [json]"""
    action = args[0] if args else 'show'
    argument = json.loads(args[1]) if len(args) > 1 else {}
    if not isinstance(argument, dict):
        raise ValueError('The argument must be a JSON object.')
    if action != 'show':
        change(action, argument, ctx)
        apply()
        # Window colours live in the compositor config; reloading also keeps the user's own rules on top.
        if os.environ.get('HYPRLAND_INSTANCE_SIGNATURE'):
            Context(ctx).run(['hyprctl', 'reload'], False)
        argument = {}
    print(json.dumps(preview(argument, ctx)))
