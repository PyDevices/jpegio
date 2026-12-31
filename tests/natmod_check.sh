#!/bin/bash
# jpegio's tests against a native .mpy on a stock Unix port: the example, the
# golden corpus, the encoder round trip with Pillow reading every file back,
# and the LVGL-less contract. MICROPYTHON is the port and NATMOD_RUN the folder
# holding jpegio.mpy; the release workflow sets both.
set -euo pipefail
root=$PWD
mkdir -p "$NATMOD_RUN/enc" "$NATMOD_RUN/simple"
cp "$NATMOD_RUN/jpegio.mpy" "$NATMOD_RUN/simple/"
(cd "$NATMOD_RUN/simple" && MICROPYPATH=. "$MICROPYTHON" "$root/examples/jpegio_simpletest.py")
export MICROPYPATH="$NATMOD_RUN"
"$MICROPYTHON" tests/test_jpegio.py
"$MICROPYTHON" -X heapsize=16M tests/test_jpegio_encode.py --out "$NATMOD_RUN/enc"
python3 tests/check_encode_pil.py "$MICROPYTHON" "$NATMOD_RUN/enc"
"$MICROPYTHON" tests/test_jpegio_lvgl.py | tee "$NATMOD_RUN/lvgl.out"
grep -q 'register_lvgl_decoder() -> RuntimeError' "$NATMOD_RUN/lvgl.out"
grep -q 'lvgl_decoders() == ()' "$NATMOD_RUN/lvgl.out"
