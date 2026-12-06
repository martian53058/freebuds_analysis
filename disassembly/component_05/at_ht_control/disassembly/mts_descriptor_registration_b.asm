0x10107900  1c08        lsrs     r4, r3, #0x20
0x10107902  2000        movs     r0, r4
0x10107904  27f40200    bic      r0, r7, #0x820000
0x10107908  15e4        b        #0x10107136
0x1010790a  1e00        movs     r6, r3
0x1010790c  53c7        stm      r7!, {r0, r1, r4, r6}
0x1010790e  0200        movs     r2, r0
0x10107910  d7cf        ldm      r7, {r0, r1, r2, r4, r6, r7}
0x10107912  1d00        movs     r5, r3
0x10107914  a595        str      r5, [sp, #0x294]
0x10107916  0200        movs     r2, r0
0x10107918  05cc        ldm      r4!, {r0, r2}
0x1010791a  1c00        movs     r4, r3
0x1010791c  b360        str      r3, [r6, #8]
0x1010791e  0200        movs     r2, r0
0x10107920  05d7        bvc      #0x1010792e
0x10107922  1b00        movs     r3, r3
0x10107924  fe27        movs     r7, #0xfe
0x10107926  0200        movs     r2, r0
0x10107928  dbf11a00    rsbs.w   r0, fp, #0x1a
0x1010792c  a7ee0100    cdp      p0, #0xa, c0, c7, c1, #0
0x10107930  2f1a        subs     r7, r5, r0
0x10107932  1a00        movs     r2, r3
0x10107934  c0b3        cbz      r0, #0x101079a8
0x10107936  0100        movs     r1, r0
0x10107938  3f4f        ldr      r7, [pc, #0xfc]
0x1010793a  1900        movs     r1, r3
0x1010793c  1e79        ldrb     r6, [r3, #4]
0x1010793e  0100        movs     r1, r0
0x10107940  5b91        str      r1, [sp, #0x16c]
0x10107942  1800        movs     r0, r3
0x10107944  fe3f        subs     r7, #0xfe
0x10107946  0100        movs     r1, r0
0x10107948  3ddf        svc      #0x3d
0x1010794a  1700        movs     r7, r2
0x1010794c  1107        lsls     r1, r2, #0x1c
0x1010794e  0100        movs     r1, r0
0x10107950  8e37        adds     r7, #0x8e
0x10107952  1700        movs     r7, r2
0x10107954  fcd0        beq      #0x10107950
0x10107956  0000        movs     r0, r0
0x10107958  429a        ldr      r2, [sp, #0x108]
0x1010795a  1600        movs     r6, r2
0x1010795c  d69c        ldr      r4, [sp, #0x358]
0x1010795e  0000        movs     r0, r0
0x10107960  6905        lsls     r1, r5, #0x15
0x10107962  1600        movs     r6, r2
0x10107964  f46a        ldr      r4, [r6, #0x2c]
0x10107966  0000        movs     r0, r0
0x10107968  6b78        ldrb     r3, [r5, #1]
0x1010796a  1500        movs     r5, r2
0x1010796c  033c        subs     r4, #3
0x1010796e  0000        movs     r0, r0
