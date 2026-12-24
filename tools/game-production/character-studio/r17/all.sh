set -eu
export PYTHONPATH=../r14 OPENBLAS_NUM_THREADS=1 OMP_THREAD_LIMIT=1
for k in 7 1 0 2 3 4 5 6; do for n in 14 13 12 15 0 1 2 3 4 5 6 7 8 9 10 11;do echo "$n:$k"; done; done|xargs -n 16 -P 8 python3 bake.py
