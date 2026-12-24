#!/bin/bash
# all.sh OUT : paints every surface and band again, four at a time
cd "$(dirname "$0")"; export OMP_NUM_THREADS=1
python3 -c "import surfaces, bands, grounds; print('\n'.join(['surfaces.py ' + n for n in surfaces.ALL] + ['bands.py ' + n for n in bands.ALL] + ['grounds.py ' + n for n in grounds.ALL]))" | xargs -P 4 -L 1 sh -c 'python3 $0 '"$1"' $1'
