"""Verify the standalone d3-brush release pin without requiring Flutter."""
from pathlib import Path
import re
import subprocess

root = Path(__file__).resolve().parents[1]
home = root / 'packages/flutter_d3_brush_port'
version = re.search(r"d3BrushVersion = '([^']+)'", (home / 'lib/src/upstream.dart').read_text())[1]
manifest = (home / 'tool/port_sources.yaml').read_text()


def field(key):
    return re.search(r'^ +' + key + r': "?([^"\n]+)"?$', manifest, re.M)[1]


def git(*args):
    return subprocess.check_output(['git', *args], cwd=root, text=True).strip()


path, ref, commit = field('path'), field('ref'), field('commit')
index = git('ls-files', '--stage', '--', path)
tags = git('ls-remote', field('url'), 'refs/tags/' + ref, 'refs/tags/' + ref + '^{}')
remote = tags.splitlines()[-1].split()[0]
if (path != 'third_party/d3-brush' or ref != 'v' + version or
        not index.startswith('160000 ' + commit + ' ') or remote != commit):
    raise SystemExit('d3-brush version, tag, gitlink and manifest must agree')
print(f'd3-brush {version}: {commit} matches {ref}')
