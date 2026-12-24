set -eu
export PYTHONPATH=../r14 OMP_THREAD_LIMIT=1 OPENBLAS_NUM_THREADS=1
mkdir -p data out pack
ln -sf ../r16/{*.npz,*.npy,panels.py,alpha.so} .
cp ../r16/{actor.py,form.py,build.py,sample.py,alpha.cpp,render.py} .
python3 motion_patch.py
seq 0 15 | xargs -P5 -n1 python3 sample.py
python3 build.py
