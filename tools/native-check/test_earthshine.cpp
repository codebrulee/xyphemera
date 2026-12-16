// Checks earthshine/native/correlate.s and gather.s against their C references on the simulator.
#include "native/correlate.hpp"
#include "native/gather.hpp"
#include "native/halo.hpp"
#include "native/tank.hpp"
static opxy::i16 buf_a[1600], buf_b[1600];
static opxy::i32 line[4096];
static opxy::i32 tank_w1[earthshine::tables::kWords], tank_w2[earthshine::tables::kWords];
static opxy::i16 out1[256], out2[256];
static opxy::u32 seed = 54321;
static opxy::u32 rnd() { seed ^= seed << 13; seed ^= seed >> 17; seed ^= seed << 5; return seed; }

extern "C" int main() {
    int bad = 0;
    // Test correlate: n = 0, 1, 2, .. 110, step = 4 and 8
    for (int t = 0; t < 1000; ++t) {
        const opxy::i32 step = (t & 1) ? 4 : 8;
        const opxy::i32 n = t < 5 ? t : static_cast<opxy::i32>(1 + rnd() % 110);
        for (int i = 0; i < n * step + 16; ++i) {
            buf_a[i] = static_cast<opxy::i16>((static_cast<opxy::i32>(rnd()) >> 20));  // 12-bit signed
            buf_b[i] = static_cast<opxy::i16>((static_cast<opxy::i32>(rnd()) >> 20));
        }
        const opxy::i16* r = buf_a + (rnd() % 8);
        const opxy::i16* c = buf_b + (n * step) + (rnd() % 8);
        opxy::i32 s1[2] = {static_cast<opxy::i32>(rnd()) >> 10, static_cast<opxy::i32>(rnd()) >> 10};
        opxy::i32 s2[2] = {s1[0], s1[1]};
        earthshine::correlate_reference(r, c, s1, n, step * 2);
        earthshine_native_correlate(r, c, s2, n, step * 2);
        if (s1[0] != s2[0] || s1[1] != s2[1]) ++bad;
    }
    // Test gather: wrapping forward and backward, n = 0, 1, .. 200, shift = 0..20
    for (int i = 0; i < 4096; ++i) line[i] = static_cast<opxy::i32>(rnd());
    for (int t = 0; t < 1000; ++t) {
        const opxy::u32 mask = (t & 2) ? 4095u : 255u;
        const opxy::i32 n = t < 5 ? t : static_cast<opxy::i32>(1 + rnd() % 200);
        const opxy::i32 dir = (t & 1) ? 1 : -1;
        const opxy::i32 shift = static_cast<opxy::i32>(rnd() % 21);
        const opxy::u32 index = (t < 20) ? (mask - 2 + (t % 6)) : rnd();
        for (int i = 0; i < 256; ++i) out1[i] = out2[i] = 0x1234;
        earthshine::gather_reference(out1, line, mask, index, n, dir, shift);
        earthshine_native_gather(out2, line, mask, index, n, dir, shift);
        bool same = true;
        for (int i = 0; i < 256; ++i) same = same && out1[i] == out2[i];
        if (!same) ++bad;
    }
    // Test halo: 500 random states & inputs
    for (int t = 0; t < 500; ++t) {
        earthshine::Halo h1, h2;
        h1.phase = rnd();
        for (int b = 0; b < 4; ++b) {
            h1.ic1[b] = static_cast<opxy::i32>(rnd()) >> 3;
            h1.ic2[b] = static_cast<opxy::i32>(rnd()) >> 3;
            h1.a1[b] = static_cast<opxy::i32>(rnd()) >> 2;
            h1.a2[b] = static_cast<opxy::i32>(rnd()) >> 2;
            h1.a3[b] = static_cast<opxy::i32>(rnd()) >> 2;
            h1.gain[b] = static_cast<opxy::i32>(rnd()) >> 2;
        }
        h2 = h1;
        const opxy::i32 x = static_cast<opxy::i32>(rnd());
        const opxy::i32 y1 = earthshine::halo_reference(&h1, x);
        const opxy::i32 y2 = earthshine_native_halo(&h2, x);
        bool same = (y1 == y2);
        for (int b = 0; b < 4; ++b) same = same && h1.ic1[b] == h2.ic1[b] && h1.ic2[b] == h2.ic2[b];
        if (!same) ++bad;
    }
    // Test tank: 200 modulated + 200 still ticks
    for (opxy::u32 i = 0; i < earthshine::tables::kWords; ++i)
        tank_w1[i] = tank_w2[i] = static_cast<opxy::i32>(rnd()) >> 3;
    earthshine::TankJob j1{}, j2{};
    j1.dc = static_cast<opxy::i32>(rnd()) >> 4;
    j1.damp[0] = static_cast<opxy::i32>(rnd()) >> 4;
    j1.damp[1] = static_cast<opxy::i32>(rnd()) >> 4;
    j1.gain[0] = 1500000000;
    j1.gain[1] = 1400000000;
    j1.tone = 1200000000;
    j1.offset[0] = 6598 << 16;
    j1.offset[1] = 6249 << 16;
    j1.slide[0] = 17321;
    j1.slide[1] = -21453;
    j2 = j1;
    for (opxy::u32 t = 0; t < 400; ++t) {
        j1.x = j2.x = static_cast<opxy::i32>(rnd()) >> 2;
        j1.still = j2.still = (t >= 200) ? 1 : 0;
        if (t % 32 == 0) {
            j1.slide[0] = j2.slide[0] = static_cast<opxy::i32>(rnd()) >> 15;
            j1.slide[1] = j2.slide[1] = static_cast<opxy::i32>(rnd()) >> 15;
        }
        earthshine::tank_reference(tank_w1, 100000u + t, &j1);
        earthshine_native_tank(tank_w2, 100000u + t, &j2);
        bool same = j1.dc == j2.dc && j1.damp[0] == j2.damp[0] && j1.damp[1] == j2.damp[1] &&
            j1.offset[0] == j2.offset[0] && j1.offset[1] == j2.offset[1] &&
            j1.out[0] == j2.out[0] && j1.out[1] == j2.out[1];
        if (!same) ++bad;
    }
    for (opxy::u32 i = 0; i < earthshine::tables::kWords; ++i)
        if (tank_w1[i] != tank_w2[i]) { ++bad; break; }
    return bad > 255 ? 255 : bad;
}
