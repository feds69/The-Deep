"""Rebuilds docs/vault/Tech/Scripts Index.md from the first comment of every script in src/. Run it after an export from Studio."""
import os, re
ROOT = os.path.join(os.path.dirname(os.path.abspath(__file__)), '..')
GROUPS = [
    ('Server', 'ServerScriptService', 'ServerScriptService'),
    ('Player scripts', 'StarterPlayer/StarterPlayerScripts', 'StarterPlayerScripts'),
    ('Character', 'StarterPlayer/StarterCharacterScripts', 'StarterCharacterScripts'),
    ('Coral Pick (tool)', 'StarterPack/Coral Pick', 'StarterPack'),
    ('Shared modules', 'ReplicatedStorage', 'ReplicatedStorage'),
    ('Loading screen', 'ReplicatedFirst', 'ReplicatedFirst'),
    ('In the world', 'Workspace/Arena', 'Workspace.Arena'),
    ('Build tools (not running)', 'ServerStorage', 'ServerStorage'),
]
KIND = {'.server.luau': 'server', '.client.luau': 'client', '.luau': 'module'}
EXTRA = {
    'BuildLib': 'Old building helpers', 'CoralKit': 'First coral builder', 'CoralKit3': 'Coral builder used by the Golden Coral', 'IslandKit': 'Old island builder', 'OceanGen': 'Old ocean builder', 'WalkSpeedGain': 'Unused',
    'IslandFX': 'Turns the fountain pearl, its rings and the lighthouse lamp', 'RayToggle': 'Light rays only show while the camera is under water', 'AdminTools': 'Owner-only actions behind the Admin window. Every request is checked here', 'CoralConfig': 'Pick range, swing speed and the old shard tiers',
}
def first_comment(text):
    out = []
    for line in text.split('\n'):
        s = line.strip()
        if s.startswith('--') and not s.startswith('--[['):
            out.append(s.lstrip('-= ').rstrip('= '))
        elif out or s: break
    return ' '.join(x for x in out if x)
def summary(name, text):
    c = first_comment(text)
    c = re.sub(r'^' + re.escape(name) + r'\s*(\([^)]*\))?\s*[:.]\s*', '', c, flags=re.I)
    m = re.match(r'(.{25,}?[.!?])(\s|$)', c)
    c = (m.group(1) if m else c)[:230]
    return (c[:1].upper() + c[1:]) if c else EXTRA.get(name, '')
lines = ['---', 'tags: [tech]', '---', '# Scripts Index', 'Back to [[00 The Deep - Home]]', '', 'Made by `tools/build_scripts_index.py` from the first comment of each script. Don\'t edit by hand.', '']
for title, folder, where in GROUPS:
    d = os.path.join(ROOT, 'src', folder)
    if not os.path.isdir(d): continue
    lines += [f'## {title} (`{where}`)', '| Script | Kind | What it does |', '|---|---|---|']
    for f in sorted(os.listdir(d), key=str.lower):
        for e, k in KIND.items():
            if f.endswith(e):
                name = f[:-len(e)]
                lines.append(f"| {name} | {k} | {summary(name, open(os.path.join(d, f)).read()).replace('|', '/')} |")
                break
    lines.append('')
open(os.path.join(ROOT, 'docs/vault/Tech/Scripts Index.md'), 'w').write('\n'.join(lines))
print('\n'.join(l for l in lines if l.endswith('|  |')) or 'every script has a description')
