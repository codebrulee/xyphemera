/* earthshine_native_halo: native/halo.hpp's halo_reference on the device.
   R0 = h (earthshine::Halo*: phase +0, ic1 +4, ic2 +20, a1 +36, a2 +52, a3 +68, gain +84),
   R1 = x (Q31). Returns Q31 in R0. */
.section .text
.align 4
.global _earthshine_native_halo
.type _earthshine_native_halo, STT_FUNC
_earthshine_native_halo:
    [--SP] = (R7:4);
    P0 = R0;
    P0 += 4;                    /* &h->ic1[0] */
    R2 = 68 (X);
    R2 = R0 + R2;
    I0 = R2;                    /* &h->a3[0] */
    R2 = 84 (X);
    R2 = R0 + R2;
    I1 = R2;                    /* &h->gain[0] */
    R7 = R1 >>> 4;              /* in = x >> 4 */
    R6 = 0;                     /* out */
    P1 = 4 (X);
    LSETUP (.Lband, .Lend) LC0 = P1;
.Lband:
    R0 = [P0];                  /* ic1[b] */
    R1 = [P0 + 16];             /* ic2[b] */
    R2 = [P0 + 32];             /* a1[b] */
    R3 = [P0 + 48];             /* a2[b] */
    R4 = R7 - R1 (NS);          /* v3 = in - ic2 */
    R2 = R2 * R0 (T) || R5 = [I0++] || NOP;     /* a1*ic1, load a3 */
    R5 = R5 * R4 (T);                           /* a3*v3 */
    R4 = R4 * R3 (T);                           /* a2*v3 */
    R2 = R2 + R4 (S);                           /* v1 */
    R3 = R3 * R0 (T) || R4 = [I1++] || NOP;     /* a2*ic1, load gain */
    R3 = R1 + R3 (S);                           /* ic2 + a2*ic1 */
    R3 = R3 + R5 (S);                           /* v2 */
    R5 = R2 + R2 (S);
    R0 = R5 - R0 (NS);                          /* new ic1 */
    R5 = R3 + R3 (S) || [P0] = R0 || NOP;       /* store ic1 */
    R1 = R5 - R1 (NS);                          /* new ic2 */
    R2 = R2 * R4 (T) || [P0 + 16] = R1 || NOP;  /* v1*gain, store ic2 */
    R6 = R6 + R2 (S);                           /* out */
.Lend:
    P0 += 4;
    R6 = R6 + R6 (S);
    R6 = R6 + R6 (S);
    R6 = R6 + R6 (S);
    R6 = R6 + R6 (S);
    R0 = R6 + R6 (S);
    (R7:4) = [SP++];
    RTS;
.size _earthshine_native_halo, .-_earthshine_native_halo
