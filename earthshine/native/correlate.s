/* earthshine_native_correlate: native/correlate.hpp's correlate_reference on the device.
   R0 = r (const i16*), R1 = c (const i16*), R2 = sums (i32[2]: cs, es),
   [SP + 12] = n, [SP + 16] = step_bytes (2 * kStep).
   Uses Blackfin dual 16x16 MAC (A1 = cs, A0 = es) pipelined with parallel loads:
   2 instructions per sample pair, never reading past the end of r or c. */
.section .text
.align 4
.global _earthshine_native_correlate
.type _earthshine_native_correlate, STT_FUNC
_earthshine_native_correlate:
    R3 = [SP + 12];             /* n */
    CC = R3 <= 0;
    IF CC JUMP .Ldone;
    [--SP] = (P5:3);            /* 12 bytes pushed: caller's [SP+16] is now [SP+28] */
    P4 = [SP + 28];             /* +step_bytes (for r) */
    P1 = R0;                    /* r */
    P0 = R1;                    /* c */
    P2 = R2;                    /* sums */
    R0 = P4;
    R0 = -R0;
    P3 = R0;                    /* -step_bytes (for c) */
    R0 = [P2];                  /* cs */
    R1 = [P2 + 4];              /* es */
    A1 = R0;
    A0 = R1;
    R1 = W[P0++P3] (X);         /* v0 */
    R2 = W[P1++P4] (X);         /* u0 */
    R0 = PACK(R2.L, R1.L);      /* (u0, v0) */
    R3 += -1;
    CC = R3 == 0;
    IF CC JUMP .Llast1;
    R2 = W[P1++P4] (X);         /* u1 */
    R3 += -1;                   /* n - 2 pipelined iterations */
    CC = R3 == 0;
    IF CC JUMP .Llast2;
    P5 = R3;
    LSETUP (.Lloop, .Lend) LC0 = P5;
.Lloop:
    A1 += R0.H * R1.L, A0 += R0.L * R1.L (IS) || R1 = W[P0++P3] (X) || NOP;
.Lend:
    R0 = PACK(R2.L, R1.L) || R2 = W[P1++P4] (X) || NOP;
.Llast2:
    A1 += R0.H * R1.L, A0 += R0.L * R1.L (IS) || R1 = W[P0++P3] (X) || NOP;
    R0 = PACK(R2.L, R1.L);
.Llast1:
    A1 += R0.H * R1.L, A0 += R0.L * R1.L (IS);
    R0 = A1.W;
    R1 = A0.W;
    [P2] = R0;
    [P2 + 4] = R1;
    (P5:3) = [SP++];
.Ldone:
    RTS;
.size _earthshine_native_correlate, .-_earthshine_native_correlate
