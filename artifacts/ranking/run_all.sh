#!/usr/bin/env bash
cd "$(dirname "$0")/../.."
export OMP_NUM_THREADS=2 MKL_NUM_THREADS=2 PYTHONWARNINGS=ignore
for d in 0 1 2 3 4; do
  ( .venv/bin/python -m utcgnn ranking run --draw $d > artifacts/ranking/logs/draw_$d.log 2>&1; echo "exit=$?" >> artifacts/ranking/logs/draw_$d.log ) &
done
( PYTHONPATH=. .venv/bin/python - > artifacts/ranking/logs/check.log 2>&1 <<'PY'
import numpy as np, pandas as pd
from utcgnn.data import load_data
from utcgnn.ranking import train_heldout
pl,m,a=load_data('data/morphed_players.xlsx','data/morphed_matches.csv')
train_heldout(pl,m,[], 'artifacts/ranking/check_no_holdout', seeds=(42,))
new=pd.read_csv('artifacts/ranking/check_no_holdout/test_predictions.csv'); old=pd.read_csv('artifacts/hetero_rgcn_score/test_predictions.csv')
print('same order', new.match_id.equals(old.match_id), 'max abs diff', float(np.abs(new.rgcn_seed42-old.rgcn_seed42).max()))
PY
echo "exit=$?" >> artifacts/ranking/logs/check.log ) &
wait
echo ALL_DONE
