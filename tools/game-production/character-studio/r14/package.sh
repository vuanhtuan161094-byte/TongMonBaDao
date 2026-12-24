set -eu
export OPENBLAS_NUM_THREADS=1 OMP_THREAD_LIMIT=1
seq 0 15|xargs -P3 -n1 python3 sample.py
python3 rig.py
bash bake.sh
