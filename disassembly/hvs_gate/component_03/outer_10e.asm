000b43cc 2246     mov       r2, r4
000b43ce 4a48     ldr       r0, [pc, #0x128] ; [000b44f8]=0001f0e4
000b43d0 12f8041b ldrb      r1, [r2], #4
000b43d4 6388     ldrh      r3, [r4, #2]
000b43d6 0068     ldr       r0, [r0]
000b43d8 02b0     add       sp, #8
000b43da bde8f041 pop.w     {r4, r5, r6, r7, r8, lr}
000b43de fdf7e3ba b.w       #0xb19a8
