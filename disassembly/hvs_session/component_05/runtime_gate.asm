10163ae8 30b5     push      {r4, r5, lr}
10163aea 164c     ldr       r4, [pc, #0x58] ; [10163b44]=002ac708
10163aec 85b0     sub       sp, #0x14
10163aee 2378     ldrb      r3, [r4]
10163af0 0393     str       r3, [sp, #0xc]
10163af2 eaf703f8 bl        #0x1014dafc
10163af6 4578     ldrb      r5, [r0, #1]
10163af8 eaf700f8 bl        #0x1014dafc
10163afc c278     ldrb      r2, [r0, #3]
10163afe 039b     ldr       r3, [sp, #0xc]
10163b00 0192     str       r2, [sp, #4]
10163b02 1149     ldr       r1, [pc, #0x44] ; [10163b48]=0001f533
10163b04 0122     movs      r2, #1
10163b06 1148     ldr       r0, [pc, #0x44] ; [10163b4c]=ff02b65b
10163b08 0095     str       r5, [sp]
10163b0a 6af0b5fd bl        #0x101ce678
10163b0e 2378     ldrb      r3, [r4]
10163b10 012b     cmp       r3, #1
10163b12 11d1     bne       #0x10163b38
10163b14 e9f7f2ff bl        #0x1014dafc
10163b18 4378     ldrb      r3, [r0, #1]
10163b1a 012b     cmp       r3, #1
10163b1c 07d0     beq       #0x10163b2e
10163b1e 0122     movs      r2, #1
10163b20 0b49     ldr       r1, [pc, #0x2c] ; [10163b50]=0001f530
10163b22 0c48     ldr       r0, [pc, #0x30] ; [10163b54]=ff02b6b4
10163b24 05b0     add       sp, #0x14
10163b26 bde83040 pop.w     {r4, r5, lr}
10163b2a 6af0a5bd b.w       #0x101ce678
10163b2e e9f7e5ff bl        #0x1014dafc
10163b32 c378     ldrb      r3, [r0, #3]
10163b34 012b     cmp       r3, #1
10163b36 f2d1     bne       #0x10163b1e
10163b38 2078     ldrb      r0, [r4]
10163b3a 05b0     add       sp, #0x14
10163b3c bde83040 pop.w     {r4, r5, lr}
10163b40 fff7a6bf b.w       #0x10163a90
