10164904 30b5     push     {r4, r5, lr}
10164906 244b     ldr      r3, [pc, #0x90]
10164908 8db0     sub      sp, #0x34
1016490a 1b68     ldr      r3, [r3]
1016490c 0b93     str      r3, [sp, #0x2c]
1016490e 4ff00003 mov.w    r3, #0
10164912 0023     movs     r3, #0
10164914 adf81230 strh.w   r3, [sp, #0x12]
10164918 0df10f03 add.w    r3, sp, #0xf
1016491c 0693     str      r3, [sp, #0x18]
1016491e 0223     movs     r3, #2
10164920 8df81c30 strb.w   r3, [sp, #0x1c]
10164924 04ab     add      r3, sp, #0x10
10164926 0124     movs     r4, #1
10164928 0893     str      r3, [sp, #0x20]
1016492a 0323     movs     r3, #3
1016492c 0df11102 add.w    r2, sp, #0x11
10164930 0a92     str      r2, [sp, #0x28]
10164932 0df11202 add.w    r2, sp, #0x12
10164936 0092     str      r2, [sp]
10164938 5a21     movs     r1, #0x5a
1016493a 2b20     movs     r0, #0x2b
1016493c 05aa     add      r2, sp, #0x14
1016493e 8df80f40 strb.w   r4, [sp, #0xf]
10164942 8df81040 strb.w   r4, [sp, #0x10]
10164946 8df81140 strb.w   r4, [sp, #0x11]
1016494a 8df81440 strb.w   r4, [sp, #0x14]
1016494e adf81640 strh.w   r4, [sp, #0x16]
10164952 adf81e40 strh.w   r4, [sp, #0x1e]
10164956 8df82430 strb.w   r3, [sp, #0x24]
1016495a adf82640 strh.w   r4, [sp, #0x26]
1016495e fcf721fb bl       #0x10160fa4
10164962 0546     mov      r5, r0
10164964 68b9     cbnz     r0, #0x10164982
10164966 2246     mov      r2, r4
10164968 0c49     ldr      r1, [pc, #0x30]
1016496a 0d48     ldr      r0, [pc, #0x34]
1016496c 69f084fe bl       #0x101ce678
10164970 094b     ldr      r3, [pc, #0x24]
10164972 1a68     ldr      r2, [r3]
10164974 0b9b     ldr      r3, [sp, #0x2c]
10164976 5a40     eors     r2, r3
10164978 4ff00003 mov.w    r3, #0
1016497c 09d0     beq      #0x10164992
1016497e 6af053f9 bl       #0x101cec28
10164982 bdf81210 ldrh.w   r1, [sp, #0x12]
10164986 f9f711f9 bl       #0x1015dbac
1016498a 2846     mov      r0, r5
1016498c 69f0e4ff bl       #0x101ce958
10164990 eee7     b        #0x10164970
10164992 0db0     add      sp, #0x34
