#!/usr/bin/env bash
# Main-split 14-class runs (no results-log writes; sections are written afterwards), then the Task 3 folds.
cd "$(dirname "$0")/../.."
export OMP_NUM_THREADS=2 MKL_NUM_THREADS=2 PYTHONWARNINGS=ignore
L=artifacts/task2_class_logs
main() { name=$1; shift; .venv/bin/python -m utcgnn "$@" > $L/$name.log 2>&1; echo "exit=$?" >> $L/$name.log; }
main h_gat_score_class train-hetero --models gat --task score-class --no-log &
main h_rgcn_score_class train-hetero --models rgcn --task score-class --no-log &
main h_sage_score_class train-hetero --models sage --task score-class --no-log &
( for d in sum concat mean; do main pg_score_class_$d train --task score-class --decoder $d --no-log; done ) &
scripts/task3_rolling_folds.sh 5 > $L/folds.log 2>&1 &
wait
echo ALL_DONE
