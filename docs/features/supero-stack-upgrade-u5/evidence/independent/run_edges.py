import sys
from pathlib import Path
sys.path.insert(0,str(Path.cwd()/"docs/features/supero-stack-upgrade-u5/evidence"))
import run_product
run_product.HERE=Path(__file__).resolve().parent/"pinned-fixtures"
sys.exit(run_product.main())
