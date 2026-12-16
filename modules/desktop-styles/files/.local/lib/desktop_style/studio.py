"""Palette studio transforms: where accents come from and how the result is tuned."""
import colorsys
import re

from desktop_style import collage
from desktop_style.colors import contrast_ratio, contrasting_tone, hexcolor, rgb

MODES = ('wallpaper', 'style', 'color', 'duo', 'pair', 'harmony')
# Modes whose background tint is seeded from the chosen colour instead of the wallpaper.
SEEDED = ('color', 'duo', 'harmony')
# Hue offsets (in turns) of the secondary and tertiary accents from the base colour.
RULES = {'complement': (.5, .25), 'analogous': (.083, -.083), 'triad': (.333, .667),
         'split': (.417, .583), 'square': (.25, .5), 'mono': (0, 0)}
ROLES = ('primary', 'secondary', 'tertiary')
EDITABLE = ROLES + ('background',)
SURFACES = {'surface': 0, 'background': 0, 'surface_dim': 0, 'surface_container_lowest': -.03,
            'surface_container_low': .025, 'surface_container': .05, 'surface_container_high': .085,
            'surface_container_highest': .12, 'surface_variant': .12, 'surface_bright': .16}
TEXT = (('on_surface', 'surface_container_highest', 7.0), ('on_surface_variant', 'surface_container', 7.0),
        ('outline', 'surface_container_highest', 3.2))


def is_hex(value):
    return isinstance(value, str) and re.fullmatch(r'#[0-9a-fA-F]{6}', value) is not None


def _number(value, default, low, high):
    if isinstance(value, bool) or not isinstance(value, (int, float)) or value != value:
        return default
    return max(low, min(high, value))


def clean(recipe):
    r = recipe if isinstance(recipe, dict) else {}
    return dict(mode=r.get('mode') if r.get('mode') in MODES else 'wallpaper',
                color=r['color'].lower() if is_hex(r.get('color')) else '#8a5cd6',
                color2=r['color2'].lower() if is_hex(r.get('color2')) else '#2fbf9b',
                rule=r.get('rule') if r.get('rule') in RULES else 'complement',
                lead=int(_number(r.get('lead'), 0, 0, 2)),
                intensity=_number(r.get('intensity'), 100, 0, 150),
                tint=_number(r.get('tint'), 100, 0, 250),
                contrast=_number(r.get('contrast'), 0, 0, 100))


def _hls(color):
    return colorsys.rgb_to_hls(*rgb(color))


def _make(hue, light, sat):
    return hexcolor(colorsys.hls_to_rgb(hue, max(0, min(1, light)), max(0, min(1, sat))))


def _readable(background, color, minimum):
    return color if contrast_ratio(background, color) >= minimum else contrasting_tone(background, color)


def blend(a, b):
    """The colour halfway between two, kept as lively as the livelier of them."""
    mixed = [(x + y) / 2 for x, y in zip(rgb(a), rgb(b))]
    hue, light, _ = colorsys.rgb_to_hls(*mixed)
    return _make(hue, light, max(_hls(a)[2], _hls(b)[2]) * .9)


def harmony(base, rule):
    """Primary, secondary and tertiary built from one colour by a colour-wheel rule."""
    hue, light, sat = _hls(base)
    light, sat = max(.5, min(.72, light)), max(.45, sat)
    if rule == 'mono':
        return [base, _make(hue, light - .1, sat * .55), _make(hue + .03, light + .12, sat * .8)]
    first, second = RULES[rule]
    return [base, _make(hue + first, light, sat), _make(hue + second, light, sat)]


def paint(colors, role, chosen):
    """Put `chosen` in a role, exact unless it could not be read, and rebuild the colours around it."""
    accent = _readable(colors['surface_container_highest'], chosen.lower(), 3.0)
    hue, _, sat = _hls(chosen)
    on_accent = _readable(accent, _make(hue, .08, min(sat, .12)), 4.8)
    container = _make(hue, .30, min(.42, sat * .6))
    on_container = _readable(container, _make(hue, .96, min(.14, sat * .2)), 4.8)
    colors.update({role: accent, 'on_' + role: on_accent, role + '_container': container,
                   'on_' + role + '_container': on_container, role + '_fixed': accent,
                   role + '_fixed_dim': accent, 'on_' + role + '_fixed': on_accent,
                   'on_' + role + '_fixed_variant': on_accent})
    if role == 'primary':
        colors['surface_tint'] = accent
        colors['inverse_primary'] = _readable(colors['surface_container_highest'], on_accent, 3.0)


def _text(colors):
    for name, behind, minimum in TEXT:
        colors[name] = _readable(colors[behind], colors[name], minimum)
    colors['on_background'] = colors['inverse_surface'] = colors['on_surface']
    colors['inverse_on_surface'] = colors['surface']


def paint_background(colors, chosen):
    # The desktop styles are dark: lighter picks are pulled down so text stays readable.
    hue, light, sat = _hls(chosen)
    base = max(.04, min(.2, light))
    for name, offset in SURFACES.items():
        colors[name] = _make(hue, base + offset, min(.5, sat))
    _text(colors)
    for role in ROLES:
        if contrast_ratio(colors['surface_container_highest'], colors[role]) < 3:
            paint(colors, role, colors[role])


def _tune(colors, recipe):
    intensity, tint, contrast = recipe['intensity'] / 100, recipe['tint'] / 100, recipe['contrast'] / 100
    if (intensity, tint, contrast) == (1, 1, 0):
        return
    for name in list(colors):
        if name.startswith('wallpaper_'):
            continue
        factor = intensity if any(role in name for role in ROLES) else None
        if name in SURFACES or name.startswith('outline'):
            factor = tint
        hue, light, sat = _hls(colors[name])
        if factor is not None:
            sat *= factor
        if name in SURFACES:
            light *= 1 - .6 * contrast
        elif name in ('on_surface', 'on_surface_variant', 'outline'):
            light += (1 - light) * .8 * contrast
        colors[name] = _make(hue, light, sat)
    _text(colors)


def generate(source, recipe, accents=None):
    """Final colours for a recipe. In `color` mode `source` must come from the chosen colour."""
    r = clean(recipe)
    if r['mode'] == 'wallpaper':
        if accents is None and r['lead']:
            accents = collage._wallpaper_accents()
        if accents and r['lead'] < len(accents):
            accents = [accents[r['lead']]] + [a for i, a in enumerate(accents) if i != r['lead']]
        colors, _ = collage.palette(source, accents)
    else:
        chosen = {role: source.get(role, source['primary']) for role in ROLES}
        if r['mode'] == 'color':
            chosen['primary'] = r['color']
        elif r['mode'] == 'duo':
            chosen = dict(zip(ROLES, (r['color'], r['color2'], blend(r['color'], r['color2']))))
        elif r['mode'] == 'harmony':
            chosen = dict(zip(ROLES, harmony(r['color'], r['rule'])))
        elif r['mode'] == 'pair':
            # The wallpaper's two main tones; without them the style's own first two accents stand in.
            first = source.get('wallpaper_dominant', chosen['primary'])
            second = source.get('wallpaper_contrast', chosen['secondary'])
            chosen = dict(zip(ROLES, (first, second, blend(first, second))))
        colors, _ = collage.palette(source, [chosen[role] for role in ROLES])
        if _hls(chosen['primary'])[2] <= .04:
            for name in SURFACES:
                hue, light, _ = _hls(colors[name])
                colors[name] = _make(hue, light, 0)
        for role in ROLES:
            paint(colors, role, chosen[role])
    _tune(colors, r)
    return colors


def with_edits(colors, edits):
    """A pinned palette plus the colours the user retouched."""
    result = dict(colors)
    if is_hex(edits.get('background')):
        paint_background(result, edits['background'])
    for role in ROLES:
        if is_hex(edits.get(role)):
            paint(result, role, edits[role])
    return result


def swatches(colors):
    return {role: colors['surface' if role == 'background' else role] for role in EDITABLE}
