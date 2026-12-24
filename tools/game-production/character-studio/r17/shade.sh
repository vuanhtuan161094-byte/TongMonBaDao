set -eu
sed -e 's/float light=.69f+.43f/float light=.64f+.54f/' -e 's/.91f+.21f/.94f+.20f/' -e 's/{55,89,111}/{72,98,129}/' -e 's/col=col\*light/col=(col-V{112,108,104})*1.11f+V{115,110,110};col=col*light/' ../r16/alpha.cpp > ink.cpp
cat >> ink.cpp <<'END'
static vector<float> Z0;
static vector<V> C0;
extern "C" void snapshot(){Z0=Z;C0=C;}
extern "C" void restore(){Z=Z0;C=C0;}
END
g++ -O3 -ffast-math -shared -fPIC -I../r14 ink.cpp -o ink.so
sed 's/alpha.so/ink.so/' ../r16/render.py > render.py
