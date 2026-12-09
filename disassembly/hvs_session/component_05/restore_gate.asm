10163bac 10b5     push      {r4, lr}
10163bae e9f7a5ff bl        #0x1014dafc
10163bb2 4378     ldrb      r3, [r0, #1]
10163bb4 012b     cmp       r3, #1
10163bb6 13d1     bne       #0x10163be0
10163bb8 e9f7a0ff bl        #0x1014dafc
10163bbc c378     ldrb      r3, [r0, #3]
10163bbe 012b     cmp       r3, #1
10163bc0 0ed1     bne       #0x10163be0
10163bc2 084b     ldr       r3, [pc, #0x20] ; [10163be4]=002ac715
10163bc4 1c78     ldrb      r4, [r3]
10163bc6 012c     cmp       r4, #1
10163bc8 0ad1     bne       #0x10163be0
10163bca 2246     mov       r2, r4
10163bcc 0649     ldr       r1, [pc, #0x18] ; [10163be8]=0001f530
10163bce 0748     ldr       r0, [pc, #0x1c] ; [10163bec]=ff02b72e
10163bd0 6af052fd bl        #0x101ce678
10163bd4 064b     ldr       r3, [pc, #0x18] ; [10163bf0]=002ac708
10163bd6 1c70     strb      r4, [r3]
10163bd8 bde81040 pop.w     {r4, lr}
10163bdc fff784bf b.w       #0x10163ae8
10163be0 10bd     pop       {r4, pc}
10163be2 00bf     nop       
