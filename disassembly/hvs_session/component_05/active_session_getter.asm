1014ea9c 37b5     push      {r0, r1, r2, r4, r5, lr}
1014ea9e 0546     mov       r5, r0
1014eaa0 38b1     cbz       r0, #0x1014eab2
1014eaa2 134c     ldr       r4, [pc, #0x4c] ; [1014eaf0]=002abef4
1014eaa4 0122     movs      r2, #1
1014eaa6 6378     ldrb      r3, [r4, #1]
1014eaa8 3bb9     cbnz      r3, #0x1014eaba
1014eaaa 1249     ldr       r1, [pc, #0x48] ; [1014eaf4]=0001f520
1014eaac 1248     ldr       r0, [pc, #0x48] ; [1014eaf8]=ff015baa
1014eaae 7ff0e3fd bl        #0x101ce678
1014eab2 4ff0ff30 mov.w     r0, #-1
1014eab6 03b0     add       sp, #0xc
1014eab8 30bd     pop       {r4, r5, pc}
1014eaba 1049     ldr       r1, [pc, #0x40] ; [1014eafc]=0001f540
1014eabc 1048     ldr       r0, [pc, #0x40] ; [1014eb00]=ff015bcd
1014eabe 7ff0dbfd bl        #0x101ce678
1014eac2 237a     ldrb      r3, [r4, #8]
1014eac4 0022     movs      r2, #0
1014eac6 0193     str       r3, [sp, #4]
1014eac8 2379     ldrb      r3, [r4, #4]
1014eaca 0e49     ldr       r1, [pc, #0x38] ; [1014eb04]=0001f443
1014eacc 0e48     ldr       r0, [pc, #0x38] ; [1014eb08]=ff015be7
1014eace 0093     str       r3, [sp]
1014ead0 e378     ldrb      r3, [r4, #3]
1014ead2 7ff0d1fd bl        #0x101ce678
1014ead6 0623     movs      r3, #6
1014ead8 2846     mov       r0, r5
1014eada 1946     mov       r1, r3
1014eadc e21c     adds      r2, r4, #3
1014eade 7ff0e3fd bl        #0x101ce6a8
1014eae2 0028     cmp       r0, #0
1014eae4 e7d0     beq       #0x1014eab6
1014eae6 0122     movs      r2, #1
1014eae8 0849     ldr       r1, [pc, #0x20] ; [1014eb0c]=0001f510
1014eaea 0948     ldr       r0, [pc, #0x24] ; [1014eb10]=ff015c06
1014eaec dfe7     b         #0x1014eaae
1014eaee 00bf     nop       
