set -eu
export OPENBLAS_NUM_THREADS=1 OMP_THREAD_LIMIT=1
mkdir -p out
printf '%s\n' 14 13 12 7 8 4 5 6 0 1 2 3 9 10 11 15 | xargs -P 6 -n1 python3 reel.py
