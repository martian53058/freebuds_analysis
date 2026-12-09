10155690 f0b5     push      {r4, r5, r6, r7, lr}
10155692 234b     ldr       r3, [pc, #0x8c] ; [10155720]=20001f0c
10155694 85b0     sub       sp, #0x14
10155696 1b68     ldr       r3, [r3]
10155698 0393     str       r3, [sp, #0xc]
1015569a 4ff00003 mov.w     r3, #0
1015569e 0446     mov       r4, r0
101556a0 fcf7a2fd bl        #0x101521e8
101556a4 0646     mov       r6, r0
101556a6 fcf79ffd bl        #0x101521e8
101556aa 2178     ldrb      r1, [r4]
101556ac 01f02efa bl        #0x10156b0c
101556b0 2046     mov       r0, r4
101556b2 10f8011b ldrb      r1, [r0], #1
101556b6 f9f7bbfa bl        #0x1014ec30
101556ba 0127     movs      r7, #1
101556bc 8df80b00 strb.w    r0, [sp, #0xb]
101556c0 24f02cfd bl        #0x1017a11c
101556c4 0823     movs      r3, #8
101556c6 2246     mov       r2, r4
101556c8 0221     movs      r1, #2
101556ca 3820     movs      r0, #0x38
101556cc 79f09cfa bl        #0x101cec08
101556d0 f8f7e6f8 bl        #0x1014d8a0
101556d4 2822     movs      r2, #0x28
101556d6 0df10b03 add.w     r3, sp, #0xb
101556da 3c21     movs      r1, #0x3c
101556dc 0097     str       r7, [sp]
101556de f7f725fd bl        #0x1014d12c
101556e2 3a46     mov       r2, r7
101556e4 0546     mov       r5, r0
101556e6 9df80b30 ldrb.w    r3, [sp, #0xb]
101556ea 60b1     cbz       r0, #0x10155706
101556ec 0d49     ldr       r1, [pc, #0x34] ; [10155724]=0001f511
101556ee 0e48     ldr       r0, [pc, #0x38] ; [10155728]=ff01d58a
101556f0 78f0c2ff bl        #0x101ce678
101556f4 0a4b     ldr       r3, [pc, #0x28] ; [10155720]=20001f0c
101556f6 1a68     ldr       r2, [r3]
101556f8 039b     ldr       r3, [sp, #0xc]
101556fa 5a40     eors      r2, r3
101556fc 4ff00003 mov.w     r3, #0
10155700 0bd0     beq       #0x1015571a
10155702 79f091fa bl        #0x101cec28
10155706 0949     ldr       r1, [pc, #0x24] ; [1015572c]=0001f541
10155708 0948     ldr       r0, [pc, #0x24] ; [10155730]=ff01d5d9
1015570a 78f0b5ff bl        #0x101ce678
1015570e 2a46     mov       r2, r5
10155710 3046     mov       r0, r6
10155712 2178     ldrb      r1, [r4]
10155714 fff79efb bl        #0x10154e54
10155718 ece7     b         #0x101556f4
1015571a 05b0     add       sp, #0x14
1015571c f0bd     pop       {r4, r5, r6, r7, pc}
1015571e 00bf     nop       
