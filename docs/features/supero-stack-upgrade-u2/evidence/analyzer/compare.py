"""Compare one-to-one diagnostics by severity, rule, explanation and unchanged source statement."""
import argparse
from collections import defaultdict
from difflib import SequenceMatcher
import gzip
import json
from pathlib import Path
import re

DIAGNOSTIC = re.compile(r'\s*(error|warning|info) • (.+?) • (.+?):(\d+):(\d+) • (\w+)\s*')

def parse(path):
    raw = gzip.decompress(path.read_bytes()).decode() if path.suffix == '.gz' else path.read_text()
    rows = []
    for line in raw.splitlines():
        m = DIAGNOSTIC.fullmatch(line)
        if m:
            severity, message, file, line_no, column, rule = m.groups()
            # Dart 3.14 names the invoked default constructor explicitly and appends fix suggestions.
            message = re.sub(r"'(\w+)\.new' is deprecated", r"'\1' is deprecated", message)
            explanation = re.split(r'\. (?:Try |Trying |Use |Consider )', message, maxsplit=1)[0].rstrip('.')
            rows.append((file, int(line_no), int(column), severity, rule, explanation))
    if not rows:
        raise ValueError(f'No analyzer diagnostics parsed in {path.name}')
    return rows

def statements(root, file):
    path = root / file
    return [line.strip() for line in path.read_text().splitlines()] if path.is_file() else []

def compare(baseline, candidate, baseline_root, candidate_root):
    prior = defaultdict(list)
    for file, row, column, severity, rule, reason in baseline:
        prior[file, row, severity, rule, reason].append(column)
    positions = {}
    mapped, unmatched = [], []
    for file, line, col, severity, rule, reason in candidate:
        if file not in positions:
            old = statements(baseline_root, file)
            new = statements(candidate_root, file)
            positions[file] = {j+k+1: i+k+1
                               for i,j,size in SequenceMatcher(None, old, new, autojunk=False).get_matching_blocks()
                               for k in range(size)}
        old_line = positions[file].get(line)
        if rule == 'file_names' and (baseline_root/file).is_file():
            old_line = 1   # This diagnostic is attached to the compilation unit and compares its path.
        columns = prior[file,old_line,severity,rule,reason]
        if columns:
            prior_col = min(columns, key=lambda c: abs(c-col))
            columns.remove(prior_col)
            mapped.append([file, line, col, rule, old_line, prior_col])
        else:
            unmatched.append([file, line, col, severity, rule, reason])
    return {'mapped': mapped, 'unclassified': unmatched}

if __name__ == '__main__':
    parser = argparse.ArgumentParser(description=__doc__)
    for name in ['baseline_root','candidate_root','baseline_log','candidate_log','out']:
        parser.add_argument(name, type=Path)
    opts = parser.parse_args()
    result = compare(parse(opts.baseline_log), parse(opts.candidate_log), opts.baseline_root, opts.candidate_root)
    data = json.dumps(result, ensure_ascii=False, separators=(',',':')).encode()
    opts.out.write_bytes(gzip.compress(data, mtime=0) if opts.out.suffix == '.gz' else data)
    print(f"Matched {len(result['mapped'])}, unclassified {len(result['unclassified'])}")
    raise SystemExit(bool(result['unclassified']))
