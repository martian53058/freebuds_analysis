10163a90 1fb5     push      {r0, r1, r2, r3, r4, lr}
10163a92 8df80f00 strb.w    r0, [sp, #0xf]
10163a96 f2f7affe bl        #0x101567f8
10163a9a 9df80f30 ldrb.w    r3, [sp, #0xf]
10163a9e 4278     ldrb      r2, [r0, #1]
10163aa0 0093     str       r3, [sp]
10163aa2 0823     movs      r3, #8
10163aa4 3ab1     cbz       r2, #0x10163ab6
10163aa6 0122     movs      r2, #1
10163aa8 0c49     ldr       r1, [pc, #0x30] ; [10163adc]=0001f532
10163aaa 0d48     ldr       r0, [pc, #0x34] ; [10163ae0]=ff02b5cc
10163aac 6af0e4fd bl        #0x101ce678
10163ab0 05b0     add       sp, #0x14
10163ab2 5df804fb ldr       pc, [sp], #4
10163ab6 0122     movs      r2, #1
10163ab8 0849     ldr       r1, [pc, #0x20] ; [10163adc]=0001f532
10163aba 0a48     ldr       r0, [pc, #0x28] ; [10163ae4]=ff02b60f
10163abc 6af0dcfd bl        #0x101ce678
10163ac0 9df80f30 ldrb.w    r3, [sp, #0xf]
10163ac4 012b     cmp       r3, #1
10163ac6 01d1     bne       #0x10163acc
10163ac8 fff792ff bl        #0x101639f0
10163acc 0122     movs      r2, #1
10163ace 0820     movs      r0, #8
10163ad0 0df10f01 add.w     r1, sp, #0xf
10163ad4 fff7d2fe bl        #0x1016387c
10163ad8 eae7     b         #0x10163ab0
10163ada 00bf     nop       
