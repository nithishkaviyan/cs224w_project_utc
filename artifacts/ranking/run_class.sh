#!/usr/bin/env bash
cd "$(dirname "$0")/../.."
export OMP_NUM_THREADS=2 MKL_NUM_THREADS=2 PYTHONWARNINGS=ignore
for d in 0 1 2 3 4; do
  ( .venv/bin/python -m utcgnn ranking run --models ps_rgcn --draw $d > artifacts/ranking/logs/ps_rgcn_$d.log 2>&1; echo "exit=$?" >> artifacts/ranking/logs/ps_rgcn_$d.log ) &
done
( .venv/bin/python -m utcgnn ranking run --models pg_rgcn_sum pg_rgcn_mean > artifacts/ranking/logs/pg.log 2>&1; echo "exit=$?" >> artifacts/ranking/logs/pg.log ) &
wait
echo ALL_DONE
