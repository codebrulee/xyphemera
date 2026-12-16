/* earthshine_native_gather: native/gather.hpp's gather_reference on the device.
   R0 = out (i16*), R1 = words (const i32*), R2 = mask (2^k - 1),
   [SP + 12] = index, [SP + 16] = n, [SP + 20] = dir (+1/-1), [SP + 24] = shift (0..20).
   Uses DAG0 circular buffer (B0/L0/I0/M0); restores L0 = 0 before returning. */
.section .text
.align 4
.global _earthshine_native_gather
.type _earthshine_native_gather, STT_FUNC
_earthshine_native_gather:
    P1 = [SP + 16];             /* n */
    CC = P1 <= 0;
    IF CC JUMP .Ldone;
    R3 = [SP + 12];             /* index */
    P0 = R0;                    /* out */
    B0 = R1;                    /* words base */
    R3 = R3 & R2;               /* index & mask */
    R3 <<= 2;
    R3 = R3 + R1;
    I0 = R3;                    /* words + (index & mask) * 4 */
    R2 += 1;
    R2 <<= 2;
    L0 = R2;                    /* circular length in bytes */
    R3 = [SP + 20];             /* dir */
    R3 <<= 2;
    M0 = R3;                    /* dir * 4 */
    R2 = [SP + 24];             /* shift */
    R2 = -R2;                   /* negative for arithmetic right shift */
    [--SP] = R4;
    [--SP] = R5;
    R4 = 2047 (X);
    R5 = -2047 (X);
    LSETUP (.Lloop, .Lend) LC0 = P1;
.Lloop:
    R0 = [I0++M0];
    R0 = ASHIFT R0 BY R2.L;
    R0 = MIN(R0, R4);
    R0 = MAX(R0, R5);
.Lend:
    W[P0++] = R0;
    R5 = [SP++];
    R4 = [SP++];
    L0 = 0;                     /* ABI requires L0 = 0 on return */
.Ldone:
    RTS;
.size _earthshine_native_gather, .-_earthshine_native_gather
