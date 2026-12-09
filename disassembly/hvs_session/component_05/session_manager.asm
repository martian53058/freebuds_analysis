1014ec30 2de9f047 push.w    {r4, r5, r6, r7, r8, sb, sl, lr}
1014ec34 0746     mov       r7, r0
1014ec36 794b     ldr       r3, [pc, #0x1e4] ; [1014ee1c]=20001f0c
1014ec38 794c     ldr       r4, [pc, #0x1e4] ; [1014ee20]=002abef4
1014ec3a 88b0     sub       sp, #0x20
1014ec3c 1b68     ldr       r3, [r3]
1014ec3e 0793     str       r3, [sp, #0x1c]
1014ec40 4ff00003 mov.w     r3, #0
1014ec44 6378     ldrb      r3, [r4, #1]
1014ec46 0d46     mov       r5, r1
1014ec48 0393     str       r3, [sp, #0xc]
1014ec4a 0378     ldrb      r3, [r0]
1014ec4c 0122     movs      r2, #1
1014ec4e 0293     str       r3, [sp, #8]
1014ec50 0379     ldrb      r3, [r0, #4]
1014ec52 0193     str       r3, [sp, #4]
1014ec54 4379     ldrb      r3, [r0, #5]
1014ec56 7348     ldr       r0, [pc, #0x1cc] ; [1014ee24]=ff015d1b
1014ec58 0093     str       r3, [sp]
1014ec5a 0b46     mov       r3, r1
1014ec5c 7249     ldr       r1, [pc, #0x1c8] ; [1014ee28]=0001f535
1014ec5e 7ff00bfd bl        #0x101ce678
1014ec62 3846     mov       r0, r7
1014ec64 fef76aff bl        #0x1014db3c
1014ec68 00b1     cbz       r0, #0x1014ec6c
1014ec6a 4575     strb      r5, [r0, #0x15]
1014ec6c 0023     movs      r3, #0
1014ec6e 0593     str       r3, [sp, #0x14]
1014ec70 adf81830 strh.w    r3, [sp, #0x18]
1014ec74 0623     movs      r3, #6
1014ec76 6d4a     ldr       r2, [pc, #0x1b4] ; [1014ee2c]=002abef7
1014ec78 1946     mov       r1, r3
1014ec7a 05a8     add       r0, sp, #0x14
1014ec7c 94f80090 ldrb.w    sb, [r4]
1014ec80 7ff012fd bl        #0x101ce6a8
1014ec84 022d     cmp       r5, #2
1014ec86 2ed1     bne       #0x1014ece6
1014ec88 0623     movs      r3, #6
1014ec8a 3a46     mov       r2, r7
1014ec8c 1946     mov       r1, r3
1014ec8e 6748     ldr       r0, [pc, #0x19c] ; [1014ee2c]=002abef7
1014ec90 7ff00afd bl        #0x101ce6a8
1014ec94 0646     mov       r6, r0
1014ec96 30bb     cbnz      r0, #0x1014ece6
1014ec98 0122     movs      r2, #1
1014ec9a 2b46     mov       r3, r5
1014ec9c 6449     ldr       r1, [pc, #0x190] ; [1014ee30]=0001f541
1014ec9e 6548     ldr       r0, [pc, #0x194] ; [1014ee34]=ff015d71
1014eca0 a270     strb      r2, [r4, #2]
1014eca2 2570     strb      r5, [r4]
1014eca4 7ff0e8fc bl        #0x101ce678
1014eca8 3246     mov       r2, r6
1014ecaa 237a     ldrb      r3, [r4, #8]
1014ecac 6249     ldr       r1, [pc, #0x188] ; [1014ee38]=0001f443
1014ecae 0193     str       r3, [sp, #4]
1014ecb0 2379     ldrb      r3, [r4, #4]
1014ecb2 6248     ldr       r0, [pc, #0x188] ; [1014ee3c]=ff015d9b
1014ecb4 0093     str       r3, [sp]
1014ecb6 e378     ldrb      r3, [r4, #3]
1014ecb8 7ff0defc bl        #0x101ce678
1014ecbc 5b48     ldr       r0, [pc, #0x16c] ; [1014ee2c]=002abef7
1014ecbe fff75ff8 bl        #0x1014dd80
1014ecc2 0622     movs      r2, #6
1014ecc4 0546     mov       r5, r0
1014ecc6 5949     ldr       r1, [pc, #0x164] ; [1014ee2c]=002abef7
1014ecc8 05a8     add       r0, sp, #0x14
1014ecca 7ff0f1fc bl        #0x101ce6b0
1014ecce 0028     cmp       r0, #0
1014ecd0 00f08d80 beq.w     #0x1014edee
1014ecd4 0021     movs      r1, #0
1014ecd6 05a8     add       r0, sp, #0x14
1014ecd8 fff760fe bl        #0x1014e99c
1014ecdc 2946     mov       r1, r5
1014ecde 5348     ldr       r0, [pc, #0x14c] ; [1014ee2c]=002abef7
1014ece0 fff75cfe bl        #0x1014e99c
1014ece4 86e0     b         #0x1014edf4
1014ece6 5148     ldr       r0, [pc, #0x144] ; [1014ee2c]=002abef7
1014ece8 fef728ff bl        #0x1014db3c
1014ecec 8046     mov       r8, r0
1014ecee 6278     ldrb      r2, [r4, #1]
1014ecf0 2669     ldr       r6, [r4, #0x10]
1014ecf2 002a     cmp       r2, #0
1014ecf4 36d1     bne       #0x1014ed64
1014ecf6 002e     cmp       r6, #0
1014ecf8 48d1     bne       #0x1014ed8c
1014ecfa a378     ldrb      r3, [r4, #2]
1014ecfc 012b     cmp       r3, #1
1014ecfe 6cd1     bne       #0x1014edda
1014ed00 b8f1000f cmp.w     r8, #0
1014ed04 03d0     beq       #0x1014ed0e
1014ed06 98f81530 ldrb.w    r3, [r8, #0x15]
1014ed0a 022b     cmp       r3, #2
1014ed0c 65d0     beq       #0x1014edda
1014ed0e 0023     movs      r3, #0
1014ed10 4b48     ldr       r0, [pc, #0x12c] ; [1014ee40]=002abefd
1014ed12 a370     strb      r3, [r4, #2]
1014ed14 fef712ff bl        #0x1014db3c
1014ed18 0623     movs      r3, #6
1014ed1a 494a     ldr       r2, [pc, #0x124] ; [1014ee40]=002abefd
1014ed1c 0646     mov       r6, r0
1014ed1e 1946     mov       r1, r3
1014ed20 901f     subs      r0, r2, #6
1014ed22 7ff0c1fc bl        #0x101ce6a8
1014ed26 20b1     cbz       r0, #0x1014ed32
1014ed28 0122     movs      r2, #1
1014ed2a 4649     ldr       r1, [pc, #0x118] ; [1014ee44]=0001f510
1014ed2c 4648     ldr       r0, [pc, #0x118] ; [1014ee48]=ff015e43
1014ed2e 7ff0a3fc bl        #0x101ce678
1014ed32 0122     movs      r2, #1
1014ed34 2378     ldrb      r3, [r4]
1014ed36 3e49     ldr       r1, [pc, #0xf8] ; [1014ee30]=0001f541
1014ed38 4448     ldr       r0, [pc, #0x110] ; [1014ee4c]=ff015e6b
1014ed3a 7ff09dfc bl        #0x101ce678
1014ed3e 237a     ldrb      r3, [r4, #8]
1014ed40 0022     movs      r2, #0
1014ed42 0193     str       r3, [sp, #4]
1014ed44 2379     ldrb      r3, [r4, #4]
1014ed46 3c49     ldr       r1, [pc, #0xf0] ; [1014ee38]=0001f443
1014ed48 0093     str       r3, [sp]
1014ed4a 4148     ldr       r0, [pc, #0x104] ; [1014ee50]=ff015e98
1014ed4c e378     ldrb      r3, [r4, #3]
1014ed4e 7ff093fc bl        #0x101ce678
1014ed52 002e     cmp       r6, #0
1014ed54 3ed1     bne       #0x1014edd4
1014ed56 0122     movs      r2, #1
1014ed58 3e49     ldr       r1, [pc, #0xf8] ; [1014ee54]=0001f540
1014ed5a 3f48     ldr       r0, [pc, #0xfc] ; [1014ee58]=ff015eb7
1014ed5c 2570     strb      r5, [r4]
1014ed5e 7ff08bfc bl        #0x101ce678
1014ed62 abe7     b         #0x1014ecbc
1014ed64 737d     ldrb      r3, [r6, #0x15]
1014ed66 013a     subs      r2, #1
1014ed68 022b     cmp       r3, #2
1014ed6a d2b2     uxtb      r2, r2
1014ed6c 30d1     bne       #0x1014edd0
1014ed6e 0122     movs      r2, #1
1014ed70 2f49     ldr       r1, [pc, #0xbc] ; [1014ee30]=0001f541
1014ed72 3a48     ldr       r0, [pc, #0xe8] ; [1014ee5c]=ff015dba
1014ed74 7ff080fc bl        #0x101ce678
1014ed78 727b     ldrb      r2, [r6, #0xd]
1014ed7a 337a     ldrb      r3, [r6, #8]
1014ed7c 0192     str       r2, [sp, #4]
1014ed7e 727a     ldrb      r2, [r6, #9]
1014ed80 2d49     ldr       r1, [pc, #0xb4] ; [1014ee38]=0001f443
1014ed82 0092     str       r2, [sp]
1014ed84 3648     ldr       r0, [pc, #0xd8] ; [1014ee60]=ff015dd5
1014ed86 0022     movs      r2, #0
1014ed88 7ff076fc bl        #0x101ce678
1014ed8c b8f1000f cmp.w     r8, #0
1014ed90 03d0     beq       #0x1014ed9a
1014ed92 98f81530 ldrb.w    r3, [r8, #0x15]
1014ed96 022b     cmp       r3, #2
1014ed98 afd0     beq       #0x1014ecfa
1014ed9a 0623     movs      r3, #6
1014ed9c 2348     ldr       r0, [pc, #0x8c] ; [1014ee2c]=002abef7
1014ed9e 1946     mov       r1, r3
1014eda0 06f10802 add.w     r2, r6, #8
1014eda4 7ff080fc bl        #0x101ce6a8
1014eda8 8246     mov       sl, r0
1014edaa 0028     cmp       r0, #0
1014edac a5d1     bne       #0x1014ecfa
1014edae 0122     movs      r2, #1
1014edb0 737d     ldrb      r3, [r6, #0x15]
1014edb2 1f49     ldr       r1, [pc, #0x7c] ; [1014ee30]=0001f541
1014edb4 2b48     ldr       r0, [pc, #0xac] ; [1014ee64]=ff015df4
1014edb6 2370     strb      r3, [r4]
1014edb8 a270     strb      r2, [r4, #2]
1014edba 7ff05dfc bl        #0x101ce678
1014edbe 237a     ldrb      r3, [r4, #8]
1014edc0 5246     mov       r2, sl
1014edc2 0193     str       r3, [sp, #4]
1014edc4 2379     ldrb      r3, [r4, #4]
1014edc6 1c49     ldr       r1, [pc, #0x70] ; [1014ee38]=0001f443
1014edc8 0093     str       r3, [sp]
1014edca 2748     ldr       r0, [pc, #0x9c] ; [1014ee68]=ff015e24
1014edcc e378     ldrb      r3, [r4, #3]
1014edce 73e7     b         #0x1014ecb8
1014edd0 7668     ldr       r6, [r6, #4]
1014edd2 8ee7     b         #0x1014ecf2
1014edd4 737d     ldrb      r3, [r6, #0x15]
1014edd6 2370     strb      r3, [r4]
1014edd8 70e7     b         #0x1014ecbc
1014edda 0622     movs      r2, #6
1014eddc 3846     mov       r0, r7
1014edde 1349     ldr       r1, [pc, #0x4c] ; [1014ee2c]=002abef7
1014ede0 7ff066fc bl        #0x101ce6b0
1014ede4 0028     cmp       r0, #0
1014ede6 7ff469af bne.w     #0x1014ecbc
1014edea 2570     strb      r5, [r4]
1014edec 66e7     b         #0x1014ecbc
1014edee a945     cmp       sb, r5
1014edf0 7ff474af bne.w     #0x1014ecdc
1014edf4 0122     movs      r2, #1
1014edf6 2378     ldrb      r3, [r4]
1014edf8 1c48     ldr       r0, [pc, #0x70] ; [1014ee6c]=ff015ece
1014edfa 1d49     ldr       r1, [pc, #0x74] ; [1014ee70]=0001f531
1014edfc 7ff03cfc bl        #0x101ce678
1014ee00 064b     ldr       r3, [pc, #0x18] ; [1014ee1c]=20001f0c
1014ee02 2078     ldrb      r0, [r4]
1014ee04 1a68     ldr       r2, [r3]
1014ee06 079b     ldr       r3, [sp, #0x1c]
1014ee08 5a40     eors      r2, r3
1014ee0a 4ff00003 mov.w     r3, #0
1014ee0e 01d0     beq       #0x1014ee14
1014ee10 7ff00aff bl        #0x101cec28
1014ee14 08b0     add       sp, #0x20
1014ee16 bde8f087 pop.w     {r4, r5, r6, r7, r8, sb, sl, pc}
1014ee1a 00bf     nop       
