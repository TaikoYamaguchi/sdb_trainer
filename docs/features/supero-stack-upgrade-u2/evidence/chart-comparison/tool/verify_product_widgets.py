"""Replay the frozen chart cases through the product widget libraries in a fresh scratch directory."""
from pathlib import Path
import argparse
import shutil
import subprocess

parser = argparse.ArgumentParser(description=__doc__)
parser.add_argument('repo', type=Path)
parser.add_argument('scratch', type=Path)
parser.add_argument('flutter', type=Path)
opts = parser.parse_args()
repo = opts.repo.resolve()
scratch = opts.scratch.resolve()
scratch.mkdir(parents=True, exist_ok=False)
reference = repo/'docs/features/supero-stack-upgrade-u2/evidence/chart-comparison'
for name in ['pubspec.yaml', 'pubspec.lock']:
    shutil.copyfile(reference/name, scratch/name)
for name in ['lib', 'test']:
    shutil.copytree(reference/name, scratch/name)
subprocess.run(['python3', str(reference/'tool/compose.py'), str(repo)], cwd=scratch, check=True)
shutil.copyfile(repo/'flutter/lib/src/widgets/history_chart.dart', scratch/'lib/history_chart.dart')
shutil.copyfile(repo/'flutter/lib/providers/chartIndexState.dart', scratch/'lib/chart_index.dart')
composition = scratch/'lib/composition.dart'
source = composition.read_text().replace('package:flutter/material.dart', 'package:material_ui/material_ui.dart')
dialog = '    showDialog(\n        context: context,'
product = (repo/'flutter/lib/pages/statistics/statics.dart').read_text()
tracked_dialog = '    showDialog(\n        barrierColor: Colors.black54,\n        context: context,'
if source.count(dialog) != 1 or tracked_dialog not in product:
    raise ValueError('Unexpected chart dialog or scrim')
composition.write_text(source.replace(dialog, tracked_dialog))
cases = scratch/'test/comparison_test.dart'
content = cases.read_text().replace('package:flutter/material.dart', 'package:material_ui/material_ui.dart')
cases.write_text(content.replace("import 'package:flutter_localizations/flutter_localizations.dart';\n", ''))
for args in [['pub','get','--offline','--enforce-lockfile'], ['test','--no-pub','--reporter','expanded','test/comparison_test.dart']]:
    subprocess.run([str(opts.flutter.resolve()),*args], cwd=scratch, check=True)
expected = {p.name for p in (reference/'traces').glob('*.png')} | {'observations.json'}
for name in sorted(expected):
    if (scratch/'traces'/name).read_bytes() != (reference/'traces'/name).read_bytes():
        raise ValueError(f'Changed chart evidence: {name}')
print(f'{len(expected)} measured traces and captures identical to the frozen chart comparison')
