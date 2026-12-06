"""Read only the target package's Android 11 channel settings from a synthetic guest."""
import json
import re
import sys
from pathlib import Path
from xml.etree import ElementTree as ET

if sys.argv[1] == 'switch':
    nodes = [n for n in ET.parse(sys.argv[2]).iter('node')
             if n.get('class') == 'android.widget.Switch' and n.get('checked') == 'true']
    if len(nodes) != 1: raise SystemExit('Expected the enabled channel switch')
    x1,y1,x2,y2 = map(int, re.findall(r'\d+',nodes[0].get('bounds')))
    print((x1+x2)//2,(y1+y2)//2)
else:
    values = {}
    owned = False
    for line in Path(sys.argv[2]).read_text().splitlines():
        if 'AppSettings:' in line:
            owned = re.search(r'AppSettings:\s+com\.tk_lck\.supero(?:\s|\()',line) is not None
        if owned and 'NotificationChannel{' in line:
            channel = re.search(r"mId='([^']+)'",line)
            importance = re.search(r'mImportance=(-?\d+)',line)
            locked = re.search(r'mUserLockedFields=(\d+)',line)
            if channel and channel[1] in {'Supero','high_importance_channel'} and importance and locked:
                values[channel[1]] = [int(importance[1]), int(locked[1])]
    if len(values) != 2: raise SystemExit('Missing package-specific channels')
    print(json.dumps(values,sort_keys=True))
