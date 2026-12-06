0x100d6780  bff7e2f9    bl       #0x10095b48
0x100d6784  bde80840    pop.w    {r3, lr}
0x100d6788  0422        movs     r2, #4
0x100d678a  0349        ldr      r1, [pc, #0xc]
0x100d678c  0348        ldr      r0, [pc, #0xc]
0x100d678e  c2f7b1be    b.w      #0x100994f4
0x100d6792  00bf        nop      
0x100d6794  251a        subs     r5, r4, r0
0x100d6796  0c00        movs     r4, r1
0x100d6798  30f80100    ldrh.w   r0, [r0, r1]
0x100d679c  fc8d        ldrh     r4, [r7, #0x2e]
0x100d679e  05ff30b5    vqrshl.u8 d11, d16, d5
0x100d67a2  224b        ldr      r3, [pc, #0x88]
0x100d67a4  85b0        sub      sp, #0x14
0x100d67a6  0446        mov      r4, r0
0x100d67a8  1b68        ldr      r3, [r3]
0x100d67aa  0393        str      r3, [sp, #0xc]
0x100d67ac  4ff00003    mov.w    r3, #0
0x100d67b0  0023        movs     r3, #0
0x100d67b2  0d46        mov      r5, r1
0x100d67b4  0e20        movs     r0, #0xe
0x100d67b6  6946        mov      r1, sp
0x100d67b8  adf80030    strh.w   r3, [sp]
0x100d67bc  fef7fafc    bl       #0x100d51b4
0x100d67c0  24b1        cbz      r4, #0x100d67cc
0x100d67c2  9df80030    ldrb.w   r3, [sp]
0x100d67c6  13f0180f    tst.w    r3, #0x18
0x100d67ca  2ad0        beq      #0x100d6822
0x100d67cc  0023        movs     r3, #0
0x100d67ce  3324        movs     r4, #0x33
0x100d67d0  adf80830    strh.w   r3, [sp, #8]
0x100d67d4  0125        movs     r5, #1
0x100d67d6  0223        movs     r3, #2
0x100d67d8  8df80440    strb.w   r4, [sp, #4]
0x100d67dc  8df80550    strb.w   r5, [sp, #5]
0x100d67e0  8df80730    strb.w   r3, [sp, #7]
0x100d67e4  8df80630    strb.w   r3, [sp, #6]
0x100d67e8  0299        ldr      r1, [sp, #8]
0x100d67ea  0198        ldr      r0, [sp, #4]
0x100d67ec  c2f728fd    bl       #0x10099240
0x100d67f0  68b1        cbz      r0, #0x100d680e
0x100d67f2  0422        movs     r2, #4
0x100d67f4  0e49        ldr      r1, [pc, #0x38]
0x100d67f6  0f48        ldr      r0, [pc, #0x3c]
0x100d67f8  c2f77cfe    bl       #0x100994f4
0x100d67fc  0b4b        ldr      r3, [pc, #0x2c]
0x100d67fe  1a68        ldr      r2, [r3]
0x100d6800  039b        ldr      r3, [sp, #0xc]
0x100d6802  5a40        eors     r2, r3
0x100d6804  4ff00003    mov.w    r3, #0
0x100d6808  0ed0        beq      #0x100d6828
0x100d680a  e8f76dff    bl       #0x100bf6e8
0x100d680e  2946        mov      r1, r5
0x100d6810  2046        mov      r0, r4
0x100d6812  c2f75dfd    bl       #0x100992d0
0x100d6816  0028        cmp      r0, #0
0x100d6818  f0d0        beq      #0x100d67fc
0x100d681a  0422        movs     r2, #4
0x100d681c  0449        ldr      r1, [pc, #0x10]
0x100d681e  0648        ldr      r0, [pc, #0x18]
0x100d6820  eae7        b        #0x100d67f8
0x100d6822  2046        mov      r0, r4
0x100d6824  a847        blx      r5
0x100d6826  e9e7        b        #0x100d67fc
0x100d6828  05b0        add      sp, #0x14
0x100d682a  30bd        pop      {r4, r5, pc}
0x100d682c  0c1f        subs     r4, r1, #4
0x100d682e  0020        movs     r0, #0
0x100d6830  10f80100    ldrb.w   r0, [r0, r1]
0x100d6834  158e        ldrh     r5, [r2, #0x30]
