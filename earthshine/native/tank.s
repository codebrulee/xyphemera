/* earthshine_native_tank: native/tank.hpp's tank_reference on the device.
   R0 = words (buffer.words), R1 = t, R2 = job (TankJob*):
     +0 x, +4 dc, +8 damp0, +12 damp1, +16 gain0, +20 gain1, +24 tone,
     +28 still, +32 offset0, +36 offset1, +40 slide0, +44 slide1, +48 out0, +52 out1.
   Stack: R7:4, P5:3 = 28 bytes (caller-saved I0..I3, M0..M1 hold bases/temps; L0..L3 untouched).
   Line offsets (in bytes, from tables.h * 4):
     ap0=2048 (m=255), ap1=3360 (m=255), ap2=4672 (m=1023)
     h0: ap1=9056 (m=1023), d1=13440 (m=8191), ap2=46496 (m=4095), d2=63168 (m=8191)
     h1: ap1=96224 (m=2047), d1=104704 (m=8191), ap2=137760 (m=4095), d2=154432 (m=8191) */
.section .text
.align 4
.global _earthshine_native_tank
.type _earthshine_native_tank, STT_FUNC
_earthshine_native_tank:
    [--SP] = (R7:4, P5:3);
    P5 = R0;                    /* words */
    R7 = R1;                    /* t */
    P4 = R2;                    /* job */

    /* ---- DC block: dc += (x - dc) * 9159348; x -= dc ---- */
    R0 = [P4];                  /* x */
    R1 = [P4 + 4];              /* dc */
    R2 = -R1;
    R2 = R0 + R2 (S);
    R3.H = 139; R3.L = 49844;   /* kDcBlock = 9159348 */
    R2 = R2 * R3 (T);
    R1 = R1 + R2 (S);
    R2 = -R1 (NS) || [P4 + 4] = R1 || NOP;
    R4 = R0 + R2 (S);           /* R4 = x */

    /* ---- Input all-pass 0: base +2048, mask 255, len 210, gain 0x60000000 ---- */
    P0 = 2048 (X);
    P3 = P5 + P0;               /* ap0 base */
    R6 = R7.B (Z);              /* t & 255 */
    P2 = R6;
    P2 = P3 + (P2 << 2);        /* ap0 write ptr */
    R0 = -210 (X);
    R0 = R7 + R0;
    R0 = R0.B (Z);
    P0 = R0;
    P0 = P3 + (P0 << 2);
    R5 = 3 (X);
    R5 = R5 << 29 || R1 = [P0] || NOP;         /* R5 = 0x60000000, R1 = d */
    R2 = R1 * R5 (T);
    R2 = -R2;
    R4 = R4 + R2 (S);           /* w */
    R2 = R4 * R5 (T) || [P2] = R4 || NOP;
    R4 = R1 + R2 (S);           /* x */

    /* ---- Input all-pass 1: base +3360 (ap0 + 1312), mask 255, len 159, gain 0x60000000 ---- */
    P0 = 1312 (X);
    P3 = P3 + P0;               /* ap1 base */
    P2 = R6;
    P2 = P3 + (P2 << 2);
    R0 = -159 (X);
    R0 = R7 + R0;
    R0 = R0.B (Z);
    P0 = R0;
    P0 = P3 + (P0 << 2);
    R1 = [P0];
    R2 = R1 * R5 (T);
    R2 = -R2;
    R4 = R4 + R2 (S);
    R2 = R4 * R5 (T) || [P2] = R4 || NOP;
    R4 = R1 + R2 (S);

    /* ---- Input all-pass 2: base +4672 (ap1 + 1312), mask 1023, len 562, gain 0x50000000 ---- */
    P0 = 1312 (X);
    P3 = P3 + P0;               /* ap2 base */
    R5 = 1023 (X);
    R6 = R7 & R5;               /* t & 1023 */
    P2 = R6;
    P2 = P3 + (P2 << 2);
    R0 = -562 (X);
    R0 = R7 + R0;
    R0 = R0 & R5;
    P0 = R0;
    P0 = P3 + (P0 << 2);
    R3 = 5 (X);
    R3 = R3 << 28 || R1 = [P0] || NOP;         /* R3 = 0x50000000, R1 = d */
    R2 = R1 * R3 (T);
    R2 = -R2;
    R4 = R4 + R2 (S);
    R2 = R4 * R3 (T) || [P2] = R4 || NOP;
    R4 = R1 + R2 (S);           /* R4 = diffused x */
    M0 = R4;                    /* save diffused x in M0 */

    /* ---- Read ends[0] (h0.d2 +63168, age 5512) and ends[1] (h1.d2 +154432, age 4687) ---- */
    R5 = 8191 (X);
    P1.H = 0; P1.L = 63168;     /* h0.d2 offset = 63168 */
    P1 = P5 + P1;               /* P1 = h0.d2 base */
    I2 = P1;                    /* save h0.d2 base for taps */
    R0 = -5512 (X);
    R0 = R7 + R0;
    R0 = R0 & R5;
    P0 = R0;
    P0 = P1 + (P0 << 2);

    P2.H = 2; P2.L = 23360;     /* 154432 = 2*65536 + 23360 */
    P2 = P5 + P2;               /* P2 = h1.d2 base */
    I3 = P2;                    /* save h1.d2 base for half 1 & taps */
    R0 = -4687 (X);
    R0 = R7 + R0 (NS) || R1 = [P0] || NOP;  /* R1 = ends[0] */
    M1 = R1;                    /* save ends[0] in M1 */
    R0 = R0 & R5;
    P0 = R0;
    P0 = P2 + (P0 << 2);

    /* ===================== HALF 0 ===================== */
    /* h0.ap1: base +9056 (ap2 + 4384), mask 1023, len 996, gain -0.7 */
    P2 = 4384 (X);
    P3 = P3 + P2;               /* h0.ap1 base (+9056) */
    P2 = R6;                    /* R6 still = t & 1023! */
    P2 = P3 + (P2 << 2);
    R2 = 1023 (X);
    R0 = -996 (X);
    R0 = R7 + R0 (NS) || R1 = [P0] || NOP;  /* R1 = ends[1] */
    R0 = R0 & R2;
    P0 = R0;
    P0 = P3 + (P0 << 2);
    R4 = R4 + R1 (S);           /* v = x + ends[1] */
    R3.H = 22937; R3.L = 39322; /* kDiffuse1 = 1503238554 */
    R1 = [P0];                  /* d */
    R2 = R1 * R3 (T);
    R4 = R4 + R2 (S);           /* w */
    R2 = R4 * R3 (T) || [P2] = R4 || NOP;
    R2 = -R2;
    R0 = R1 + R2 (S);           /* v = d - w*0.7 */
    /* warm(v) */
    R1 = R0 * R0 (T);
    R1 = R1 * R0 (T);
    R1 >>>= 2;
    R0 = R0 - R1 (S) || R1 = [P4 + 28] || NOP;  /* R1 = still */
    /* write h0.d1 (+13440 = h0.ap1 + 4384), mask 8191 (R5) */
    P0 = 4384 (X);
    P3 = P3 + P0;               /* P3 = h0.d1 base (+13440) */
    I0 = P3;                    /* save h0.d1 base for taps */
    R6 = R7 & R5;               /* R6 = t & 8191 */
    P2 = R6;
    P2 = P3 + (P2 << 2);
    [P2] = R0;
    /* read h0.d1 (still vs linear) */
    CC = R1 == 0;
    IF CC JUMP .Lh0_lin;
    R0 = -6598 (X);
    R0 = R7 + R0;
    R0 = R0 & R5;
    P0 = R0;
    P0 = P3 + (P0 << 2);
    R0 = [P0];
    JUMP .Lh0_damp;
.Lh0_lin:
    R0 = [P4 + 32];             /* offset[0] */
    R1 = [P4 + 40];             /* slide[0] */
    R0 = R0 + R1 (NS);
    R1 = R0 >> 16 || [P4 + 32] = R0 || NOP;    /* whole */
    R2 = R7 - R1 (NS);
    R3 = R2 & R5;
    P0 = R3;
    P0 = P3 + (P0 << 2);
    R2 += -1;
    R2 = R2 & R5;
    P2 = R2;
    P2 = P3 + (P2 << 2);
    R1 = [P0];
    R2 = [P2];
    R1 >>>= 1;                  /* a */
    R2 >>>= 1;                  /* b */
    R2 = R2 - R1 (NS);          /* b - a */
    R0 = R0.L (Z);
    R0 <<= 15;                  /* frac Q31 */
    R2 = R2 * R0 (T);
    R0 = R1 + R2 (S);
    R0 <<= 1;
.Lh0_damp:
    /* onepole(damp[0], y, tone) * gain[0] */
    R1 = [P4 + 8];              /* damp[0] */
    R2 = -R1 (NS) || R3 = [P4 + 24] || NOP;     /* R3 = tone */
    R0 = R0 + R2 (S);
    R0 = R0 * R3 (T);
    R0 = R1 + R0 (S) || R2 = [P4 + 16] || NOP;  /* R2 = gain[0] */
    R1 = R0 * R2 (T) || [P4 + 8] = R0 || NOP;
    /* h0.ap2: base +46496, mask 4095, len 2667, gain 0.5 */
    P0.H = 0; P0.L = 46496;
    P0 = P5 + P0;               /* P0 = h0.ap2 base */
    I1 = P0;                    /* save h0.ap2 base for taps */
    R3 = 4095 (X);
    R0 = -2667 (X);
    R0 = R7 + R0;
    R0 = R0 & R3;
    P2 = R0;
    P2 = P0 + (P2 << 2);
    R2 = R7 & R3;
    R0 = [P2];                  /* d */
    P2 = R2;
    P2 = P0 + (P2 << 2);
    R2 = R0 >>> 1;
    R1 = R1 - R2 (S);           /* w = y - (d >> 1) */
    R1 = R1 >>> 1 || [P2] = R1 || NOP;
    R0 = R0 + R1 (S);           /* y = d + (w >> 1) */
    /* write h0.d2 (P1 already = h0.d2 base!, R6 = t & 8191!) */
    P2 = R6;
    P2 = P1 + (P2 << 2);
    [P2] = R0;

    /* ===================== HALF 1 ===================== */
    R4 = M0;                    /* x */
    R1 = M1;                    /* ends[0] */
    R4 = R4 + R1 (S);           /* v = x + ends[0] */
    /* h1.ap1: base +96224 (1*65536 + 30688), mask 2047, len 1345, gain -0.7 */
    P3.H = 1; P3.L = 30688;
    P3 = P5 + P3;               /* h1.ap1 base */
    R2 = 2047 (X);
    R0 = -1345 (X);
    R0 = R7 + R0;
    R0 = R0 & R2;
    P0 = R0;
    P0 = P3 + (P0 << 2);
    R0 = R7 & R2;
    P2 = R0;
    P2 = P3 + (P2 << 2);
    R3.H = 22937; R3.L = 39322; /* kDiffuse1 */
    R1 = [P0];
    R2 = R1 * R3 (T);
    R4 = R4 + R2 (S);
    R2 = R4 * R3 (T) || [P2] = R4 || NOP;
    R2 = -R2;
    R0 = R1 + R2 (S);
    /* warm(v) */
    R1 = R0 * R0 (T);
    R1 = R1 * R0 (T);
    R1 >>>= 2;
    R0 = R0 - R1 (S) || R1 = [P4 + 28] || NOP;  /* R1 = still */
    /* write h1.d1 (+104704 = h1.ap1 + 8480), mask 8191 (R5) */
    P0 = 8480 (X);
    P3 = P3 + P0;               /* P3 = h1.d1 base (+104704) */
    P2 = R6;                    /* R6 = t & 8191 */
    P2 = P3 + (P2 << 2);
    [P2] = R0;
    /* read h1.d1 */
    CC = R1 == 0;
    IF CC JUMP .Lh1_lin;
    R0 = -6249 (X);
    R0 = R7 + R0;
    R0 = R0 & R5;
    P0 = R0;
    P0 = P3 + (P0 << 2);
    R0 = [P0];
    JUMP .Lh1_damp;
.Lh1_lin:
    R0 = [P4 + 36];             /* offset[1] */
    R1 = [P4 + 44];             /* slide[1] */
    R0 = R0 + R1 (NS);
    R1 = R0 >> 16 || [P4 + 36] = R0 || NOP;
    R2 = R7 - R1 (NS);
    R3 = R2 & R5;
    P0 = R3;
    P0 = P3 + (P0 << 2);
    R2 += -1;
    R2 = R2 & R5;
    P2 = R2;
    P2 = P3 + (P2 << 2);
    R1 = [P0];
    R2 = [P2];
    R1 >>>= 1;
    R2 >>>= 1;
    R2 = R2 - R1 (NS);
    R0 = R0.L (Z);
    R0 <<= 15;
    R2 = R2 * R0 (T);
    R0 = R1 + R2 (S);
    R0 <<= 1;
.Lh1_damp:
    /* onepole(damp[1], y, tone) * gain[1] */
    R1 = [P4 + 12];             /* damp[1] */
    R2 = -R1 (NS) || R3 = [P4 + 24] || NOP;     /* R3 = tone */
    R0 = R0 + R2 (S);
    R0 = R0 * R3 (T);
    R0 = R1 + R0 (S) || R2 = [P4 + 20] || NOP;  /* R2 = gain[1] */
    R1 = R0 * R2 (T) || [P4 + 12] = R0 || NOP;
    /* h1.ap2: base +137760 (2*65536 + 6688), mask 4095, len 3936, gain 0.5 */
    P0.H = 2; P0.L = 6688;
    P0 = P5 + P0;               /* P0 = h1.ap2 base */
    R3 = 4095 (X);
    R0 = -3936 (X);
    R0 = R7 + R0;
    R0 = R0 & R3;
    P2 = R0;
    P2 = P0 + (P2 << 2);
    R2 = R7 & R3;
    R0 = [P2];
    P2 = R2;
    P2 = P0 + (P2 << 2);
    R2 = R0 >>> 1;
    R1 = R1 - R2 (S);
    R1 = R1 >>> 1 || [P2] = R1 || NOP;
    R0 = R0 + R1 (S);
    /* write h1.d2 (saved in I3!) */
    P1 = I3;                    /* P1 = h1.d2 base */
    P2 = R6;                    /* t & 8191 */
    P2 = P1 + (P2 << 2);
    [P2] = R0;

    /* ===================== OUTPUT TAPS ===================== */
    /* P3 = h1.d1, P0 = h1.ap2, P1 = h1.d2, I0 = h0.d1, I1 = h0.ap2, I2 = h0.d2 */
    /* R5 = 8191, R3 = 4095. Each load is overlapped with ALU via parallel issue! */

    /* L0: +(h1.d1, 394) */
    R0 = -394 (X);  R0 = R7 + R0; R0 = R0 & R5; P2 = R0; P2 = P3 + (P2 << 2);
    R0 = -4407 (X);
    R0 = R7 + R0 (NS) || R6 = [P2] || NOP;      /* load L0 while adding L1 age */
    R0 = R0 & R5;   P2 = R0; P2 = P3 + (P2 << 2);
    /* L1: +(h1.d1, 4407) */
    R6 = R6 >>> 2 || R1 = [P2] || NOP;         /* L0 >>= 2 || load L1 */
    R0 = -2835 (X); R0 = R7 + R0; R0 = R0 & R3; P2 = R0; P2 = P0 + (P2 << 2);
    R1 >>>= 2;
    R6 = R6 + R1 (S) || R1 = [P2] || NOP;       /* L += L1 || load L2 -(h1.ap2, 2835) */

    /* L3: +(h1.d2, 2958) */
    R0 = -2958 (X); R0 = R7 + R0; R0 = R0 & R5; P2 = R0; P2 = P1 + (P2 << 2);
    R1 >>>= 2;
    R6 = R6 - R1 (S) || R1 = [P2] || NOP;       /* L -= L2 || load L3 */

    /* R4 (Right tap 5): -(h1.d1, 3128), load while P3 = h1.d1 */
    R0 = -3128 (X); R0 = R7 + R0; R0 = R0 & R5; P2 = R0; P2 = P3 + (P2 << 2);
    R1 >>>= 2;
    R6 = R6 + R1 (S) || R4 = [P2] || NOP;       /* L += L3 || load R4 */

    /* Switch P3 = h0.d1 (I0), P0 = h0.ap2 (I1), P1 = h0.d2 (I2) */
    P3 = I0;
    P0 = I1;
    P1 = I2;

    /* L4: -(h0.d1, 2949) */
    R0 = -2949 (X); R0 = R7 + R0; R0 = R0 & R5; P2 = R0; P2 = P3 + (P2 << 2);
    R4 = R4 >>> 2 || R1 = [P2] || NOP;         /* R4 >>= 2 || load L4 */

    /* R0_t: +(h0.d1, 523) */
    R0 = -523 (X);  R0 = R7 + R0; R0 = R0 & R5; P2 = R0; P2 = P3 + (P2 << 2);
    R1 >>>= 2;
    R6 = R6 - R1 (S) || R2 = [P2] || NOP;       /* final raw out_l || load R0 */

    /* R1_t: +(h0.d1, 5375) */
    R0 = -5375 (X); R0 = R7 + R0; R0 = R0 & R5; P2 = R0; P2 = P3 + (P2 << 2);
    R2 = R2 >>> 2 || R1 = [P2] || NOP;         /* R0 >>= 2 || load R1 */

    /* R2_t: -(h0.ap2, 1820) */
    R0 = -1820 (X); R0 = R7 + R0; R0 = R0 & R3; P2 = R0; P2 = P0 + (P2 << 2);
    R1 >>>= 2;
    R2 = R2 + R1 (S) || R1 = [P2] || NOP;       /* R += R1 || load R2 */

    /* R3_t: +(h0.d2, 3961) */
    R0 = -3961 (X); R0 = R7 + R0; R0 = R0 & R5; P2 = R0; P2 = P1 + (P2 << 2);
    R1 >>>= 2;
    R2 = R2 - R1 (S) || R1 = [P2] || NOP;       /* R -= R2 || load R3 */
    R1 >>>= 2;
    R2 = R2 + R1 (S);
    R2 = R2 - R4 (S);                           /* final raw out_r */

    /* Scale both by 2.16: add(add(v, v), multiply(v, 347892350)) */
    R3.H = 5308; R3.L = 27262;  /* 347892350 = 5308*65536 + 27262 */
    R0 = R6 * R3 (T);
    R6 = R6 + R6 (S);
    R6 = R6 + R0 (S);
    R0 = R2 * R3 (T) || [P4 + 48] = R6 || NOP;
    R2 = R2 + R2 (S);
    R2 = R2 + R0 (S);
    [P4 + 52] = R2;

    (R7:4, P5:3) = [SP++];
    RTS;
.size _earthshine_native_tank, .-_earthshine_native_tank
