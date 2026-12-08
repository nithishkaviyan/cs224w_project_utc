#!/usr/bin/env bash
# New top three by the Task 2 score error for both teams: ps_rgcn_nw and pg_sage_sum (ps_rgcn already run).
cd "$(dirname "$0")/../.."
export OMP_NUM_THREADS=2 MKL_NUM_THREADS=2 PYTHONWARNINGS=ignore
for d in 0 1 2 3 4; do
  ( .venv/bin/python -m utcgnn ranking run --models ps_rgcn_nw --draw $d > artifacts/ranking/logs/ps_rgcn_nw_$d.log 2>&1; echo "exit=$?" >> artifacts/ranking/logs/ps_rgcn_nw_$d.log ) &
done
( .venv/bin/python -m utcgnn ranking run --models pg_sage_sum > artifacts/ranking/logs/pg_sage_sum.log 2>&1; echo "exit=$?" >> artifacts/ranking/logs/pg_sage_sum.log ) &
wait
echo ALL_DONE
