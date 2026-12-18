set -euo pipefail
mkdir -p capture ../out
g++ -O3 -std=c++17 compositor.cpp -o cpu
bash render.sh inspect
bash render.sh check
bash render.sh bench
for job in peaks stills views trial crowd; do bash render.sh "$job"; done
for i in 0 1 2; do bash render.sh "realm$i" "$i"; bash render.sh "extra$i" "$i"; done
