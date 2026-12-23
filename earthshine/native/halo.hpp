#pragma once
#include <opxy/system/Native.hpp>
#include <opxy/math/Q31.hpp>
#include <opxy/core/Types.hpp>

namespace earthshine {
// The halo's state: its bands' filter states, and this block's coefficients
// (the state-variable filter's a1..a3 and each band's gain, with its fade).
struct Halo {
    opxy::u32 phase;                   // where the bands are in their sweep, 2^32 a sweep
    opxy::i32 ic1[4], ic2[4];
    opxy::i32 a1[4], a2[4], a3[4], gain[4];
};
}

extern "C" opxy::i32 earthshine_native_halo(earthshine::Halo* h, opxy::i32 x);

namespace earthshine {
inline opxy::i32 halo_reference(Halo* h, opxy::i32 x) {
    using opxy::i32;
    using opxy::u32;
    using opxy::q31::add;
    using opxy::q31::multiply;
    const i32 in = x >> 4;
    i32 out = 0;
    for (u32 b = 0; b < 4; ++b) {
        const i32 v3 = in - h->ic2[b];
        const i32 v1 = add(multiply(h->a1[b], h->ic1[b]), multiply(h->a2[b], v3));
        const i32 v2 = add(add(h->ic2[b], multiply(h->a2[b], h->ic1[b])), multiply(h->a3[b], v3));
        h->ic1[b] = add(v1, v1) - h->ic1[b];
        h->ic2[b] = add(v2, v2) - h->ic2[b];
        out = add(out, multiply(v1, h->gain[b]));
    }
    for (u32 n = 0; n < 5; ++n) out = add(out, out);
    return out;
}
inline opxy::i32 halo_run(Halo* h, opxy::i32 x) {
    return OPXY_NATIVE(earthshine_native_halo, halo_reference)(h, x);
}
}
