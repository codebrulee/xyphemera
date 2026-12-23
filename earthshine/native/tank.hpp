#pragma once
#include <opxy/system/Native.hpp>
#include <opxy/math/Q31.hpp>
#include <opxy/core/Types.hpp>
#include "../tables.h"

namespace earthshine {
struct TankJob {
    opxy::i32 x;          // +0  input (mono + shimmer)
    opxy::i32 dc;         // +4  DC blocker state (updated)
    opxy::i32 damp[2];    // +8, +12  damping states (updated)
    opxy::i32 gain[2];    // +16, +20 decay gains
    opxy::i32 tone;       // +24 damping coeff
    opxy::i32 still;      // +28 Mod off & settled
    opxy::i32 offset[2];  // +32, +36 modulated read ages (updated when !still)
    opxy::i32 slide[2];   // +40, +44 read age steps
    opxy::i32 out[2];     // +48, +52 wet stereo out (written)
};
}

extern "C" void earthshine_native_tank(opxy::i32* words, opxy::u32 t, earthshine::TankJob* job);

namespace earthshine {
inline void tank_reference(opxy::i32* words, opxy::u32 t, TankJob* job) {
    using opxy::i32;
    using opxy::u32;
    using opxy::q31::add;
    using opxy::q31::multiply;
    using namespace tables;
    const auto rd = [&](u32 line, u32 age) {
        return words[kLineOffset[line] + ((t - age) & kLineMask[line])];
    };
    const auto wr = [&](u32 line, i32 v) {
        words[kLineOffset[line] + (t & kLineMask[line])] = v;
    };
    const auto lin = [&](u32 line, i32 age) {
        const u32 whole = static_cast<u32>(age) >> 16;
        const i32 a = rd(line, whole) >> 1, b = rd(line, whole + 1) >> 1;
        return add(a, multiply(b - a, (age & 0xffff) << 15)) * 2;
    };
    const auto onepole_r = [](i32& z, i32 x, i32 a) { return z = add(z, multiply(add(x, -z), a)); };
    const auto warm_r = [](i32 x) {
        const i32 cube = multiply(multiply(x, x), x);
        return add(x, -(cube >> 2));
    };
    i32 x = job->x;
    x = add(x, -onepole_r(job->dc, x, kDcBlock));
    static const i32 kApG[3] = {1610612736, 1610612736, 1342177280};
    for (u32 n = 0; n < 3; ++n) {
        const i32 d = rd(kAllpassLine + n, kAllpassLen[n]);
        const i32 w = add(x, -multiply(d, kApG[n]));
        wr(kAllpassLine + n, w);
        x = add(d, multiply(w, kApG[n]));
    }
    const i32 ends[2] = {rd(kTankLine + 3, kD2[0]), rd(kTankLine + 7, kD2[1])};
    const i32 kDiff1 = 1503238554;
    for (u32 h = 0; h < 2; ++h) {
        const u32 ap1 = kTankLine + h * 4, d1 = ap1 + 1, ap2 = ap1 + 2, d2 = ap1 + 3;
        i32 v = add(x, ends[1 - h]);
        {
            const i32 d = rd(ap1, kAp1[h]);
            const i32 w = add(v, multiply(d, kDiff1));
            wr(ap1, w);
            v = add(d, -multiply(w, kDiff1));
        }
        wr(d1, warm_r(v));
        i32 y;
        if (job->still) {
            y = rd(d1, kD1[h]);
        } else {
            const i32 age = job->offset[h] += job->slide[h];
            y = lin(d1, age);
        }
        y = multiply(onepole_r(job->damp[h], y, job->tone), job->gain[h]);
        {
            const i32 d = rd(ap2, kAp2[h]);
            const i32 w = add(y, -(d >> 1));
            wr(ap2, w);
            y = add(d, w >> 1);
        }
        wr(d2, y);
    }
    i32 out[2] = {0, 0};
    for (u32 n = 0; n < kTaps; ++n) {
        const i32 vl = rd(kTankLine + kTapsLeft[n][0], kTapsLeft[n][1]) >> 2;
        out[0] = add(out[0], kTapsLeft[n][2] > 0 ? vl : -vl);
        const i32 vr = rd(kTankLine + kTapsRight[n][0], kTapsRight[n][1]) >> 2;
        out[1] = add(out[1], kTapsRight[n][2] > 0 ? vr : -vr);
    }
    for (u32 ch = 0; ch < 2; ++ch)
        job->out[ch] = add(add(out[ch], out[ch]), multiply(out[ch], 347892350));
}
inline void tank_run(opxy::i32* words, opxy::u32 t, TankJob* job) {
    OPXY_NATIVE(earthshine_native_tank, tank_reference)(words, t, job);
}
}
