10156298 f7f730fc bl        #0x1014dafc
1015629c 8470     strb      r4, [r0, #2]
1015629e f7f72dfc bl        #0x1014dafc
101562a2 c570     strb      r5, [r0, #3]
101562a4 0df058fc bl        #0x10163b58
101562a8 8df81a40 strb.w    r4, [sp, #0x1a]
101562ac f7f7f8fa bl        #0x1014d8a0
101562b0 2322     movs      r2, #0x23
101562b2 3c21     movs      r1, #0x3c
101562b4 0094     str       r4, [sp]
101562b6 0df11a03 add.w     r3, sp, #0x1a
101562ba f6f737ff bl        #0x1014d12c
101562be 5b4e     ldr       r6, [pc, #0x16c] ; [1015642c]=002ac5e1
101562c0 fff76cff bl        #0x1015619c
101562c4 3578     ldrb      r5, [r6]
101562c6 00f097fa bl        #0x101567f8
101562ca 4378     ldrb      r3, [r0, #1]
101562cc 0bb9     cbnz      r3, #0x101562d2
101562ce 09f083f8 bl        #0x1015f3d8
101562d2 f7f713fc bl        #0x1014dafc
101562d6 4378     ldrb      r3, [r0, #1]
101562d8 0593     str       r3, [sp, #0x14]
101562da f7f70ffc bl        #0x1014dafc
101562de c778     ldrb      r7, [r0, #3]
101562e0 f1f79af8 bl        #0x10147418
101562e4 0295     str       r5, [sp, #8]
101562e6 827a     ldrb      r2, [r0, #0xa]
101562e8 059b     ldr       r3, [sp, #0x14]
101562ea 5149     ldr       r1, [pc, #0x144] ; [10156430]=0001f534
101562ec 5148     ldr       r0, [pc, #0x144] ; [10156434]=ff01e228
101562ee 0192     str       r2, [sp, #4]
101562f0 0097     str       r7, [sp]
101562f2 0122     movs      r2, #1
101562f4 78f0c0f9 bl        #0x101ce678
101562f8 78f00ef9 bl        #0x101ce518
101562fc 0128     cmp       r0, #1
101562fe 0246     mov       r2, r0
10156300 41d1     bne       #0x10156386
10156302 4d49     ldr       r1, [pc, #0x134] ; [10156438]=0001f530
10156304 4d48     ldr       r0, [pc, #0x134] ; [1015643c]=ff01e28e
10156306 78f0b7f9 bl        #0x101ce678
1015630a 4d4d     ldr       r5, [pc, #0x134] ; [10156440]=002a0da5
1015630c 01f052fc bl        #0x10157bb4
10156310 0df04cfc bl        #0x10163bac
10156314 2b78     ldrb      r3, [r5]
10156316 dff84c81 ldr.w     r8, [pc, #0x14c] ; [10156464]=002ac5e0
1015631a 002b     cmp       r3, #0
1015631c 6dd1     bne       #0x101563fa
1015631e f7f7edfb bl        #0x1014dafc
10156322 98f80030 ldrb.w    r3, [r8]
10156326 8278     ldrb      r2, [r0, #2]
10156328 1343     orrs      r3, r2
1015632a 66d1     bne       #0x101563fa
1015632c 0122     movs      r2, #1
1015632e 4549     ldr       r1, [pc, #0x114] ; [10156444]=0001f540
10156330 4548     ldr       r0, [pc, #0x114] ; [10156448]=ff01e3c5
10156332 78f0a1f9 bl        #0x101ce678
10156336 f7f7e1fb bl        #0x1014dafc
1015633a 8378     ldrb      r3, [r0, #2]
1015633c 2b70     strb      r3, [r5]
1015633e f7f7ddfb bl        #0x1014dafc
10156342 c378     ldrb      r3, [r0, #3]
10156344 3370     strb      r3, [r6]
10156346 384b     ldr       r3, [pc, #0xe0] ; [10156428]=20001f0c
10156348 1a68     ldr       r2, [r3]
1015634a 079b     ldr       r3, [sp, #0x1c]
1015634c 5a40     eors      r2, r3
1015634e 4ff00003 mov.w     r3, #0
10156352 66d0     beq       #0x10156422
10156354 78f068fc bl        #0x101cec28
10156358 022c     cmp       r4, #2
1015635a 09d1     bne       #0x10156370
1015635c f7f7cefb bl        #0x1014dafc
10156360 8570     strb      r5, [r0, #2]
10156362 f7f7cbfb bl        #0x1014dafc
10156366 0123     movs      r3, #1
10156368 c370     strb      r3, [r0, #3]
1015636a 8df81a50 strb.w    r5, [sp, #0x1a]
1015636e a6e7     b         #0x101562be
