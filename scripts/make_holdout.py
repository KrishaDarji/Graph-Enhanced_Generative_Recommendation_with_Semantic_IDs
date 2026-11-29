import argparse
from pathlib import Path

import numpy as np

from src.data import load_items

p = argparse.ArgumentParser()
p.add_argument("--data", default="data/beauty")
p.add_argument("--frac", type=float, default=0.05, help="share of items removed from all training data")
p.add_argument("--seed", type=int, default=0)
p.add_argument("--out", default="", help="default: <data>/holdout.npy")
a = p.parse_args()
d = Path(a.data)
n = len(load_items(d / "items.txt")[0])
cold = np.random.default_rng(a.seed).choice(n, int(a.frac * n), replace=False)
out = Path(a.out or d / "holdout.npy")
out.parent.mkdir(parents=True, exist_ok=True)
np.save(out, cold)
print("saved", len(cold), "items to", out)
