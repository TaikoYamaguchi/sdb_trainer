"""Add the recovery observer only to the device-test projection."""
from pathlib import Path

root = Path.cwd()
if root.name != "product-checkout":
    raise SystemExit("Expected a synthetic product checkout")
here = Path(__file__).resolve().parent
lib = root / "flutter/lib"
probe = lib / "u2_product_probe.dart"
source = probe.read_text()
anchor = "        final routine = workout.routinedatas.single;"
if source.count(anchor) != 1:
    raise SystemExit("Authenticated workout observation point changed")
probe.write_text("import 'u9_forward_probe.dart';\n" + source.replace(anchor, """
        if (stage == 'forward-write' || stage == 'forward-read') {
          await observeForward(app, stage, client);
          return;
        }
""" + anchor))
(lib / "u9_forward_probe.dart").write_bytes((here / "probe.dart").read_bytes())
