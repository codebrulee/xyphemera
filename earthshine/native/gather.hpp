#pragma once
#include <opxy/system/Native.hpp>
#include <opxy/core/Types.hpp>

// Copies `n` samples from a power-of-two circular line into 12-bit signed scratch,
// shifting right by `shift` and clamping to [-2047, 2047]. The device runs native/gather.s.
extern "C" void earthshine_native_gather(opxy::i16* out, const opxy::i32* words, opxy::u32 mask,
                                         opxy::u32 index, opxy::i32 n, opxy::i32 dir, opxy::i32 shift);

namespace earthshine {
inline void gather_reference(opxy::i16* out, const opxy::i32* words, opxy::u32 mask,
                             opxy::u32 index, opxy::i32 n, opxy::i32 dir, opxy::i32 shift) {
    for (opxy::i32 i = 0; i < n; ++i) {
        opxy::i32 v = words[index & mask] >> shift;
        v = v > 2047 ? 2047 : v;
        v = v < -2047 ? -2047 : v;
        out[i] = static_cast<opxy::i16>(v);
        index += static_cast<opxy::u32>(dir);
    }
}
inline void gather_run(opxy::i16* out, const opxy::i32* words, opxy::u32 mask,
                       opxy::u32 index, opxy::i32 n, opxy::i32 dir, opxy::i32 shift) {
    OPXY_NATIVE(earthshine_native_gather, gather_reference)(out, words, mask, index, n, dir, shift);
}
}
