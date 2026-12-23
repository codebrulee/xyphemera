#pragma once
#include <opxy/system/Native.hpp>
#include <opxy/math/Q15.hpp>
#include <opxy/core/Types.hpp>

// One lag's correlation products: `n` pairs `step` samples apart, reference forward
// and candidates back. The device runs native/correlate.s (dual 16x16 MAC).
extern "C" void earthshine_native_correlate(const opxy::i16* r, const opxy::i16* c,
                                            opxy::i32* sums, opxy::i32 n, opxy::i32 step_bytes);

namespace earthshine {
inline void correlate_reference(const opxy::i16* r, const opxy::i16* c,
                                opxy::i32* sums, opxy::i32 n, opxy::i32 step_bytes) {
    const opxy::i32 step = step_bytes >> 1;
    opxy::i32 cs = sums[0], es = sums[1];
    for (opxy::i32 i = 0; i < n; ++i) {
        const opxy::i32 u = *r, v = *c;
        cs += opxy::q15::product(u, v);
        es += opxy::q15::product(v, v);
        r += step;
        c -= step;
    }
    sums[0] = cs;
    sums[1] = es;
}
inline void correlate_run(const opxy::i16* r, const opxy::i16* c,
                          opxy::i32* sums, opxy::i32 n, opxy::i32 step_bytes) {
    OPXY_NATIVE(earthshine_native_correlate, correlate_reference)(r, c, sums, n, step_bytes);
}
}
