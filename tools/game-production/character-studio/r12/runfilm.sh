set -e
export OPENBLAS_NUM_THREADS=1 OMP_THREAD_LIMIT=1
seq 0 11 | xargs -P 5 -n1 python3 film.py
