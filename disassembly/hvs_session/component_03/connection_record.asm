000a7be0 70b5     push      {r4, r5, r6, lr}
000a7be2 0546     mov       r5, r0
000a7be4 094e     ldr       r6, [pc, #0x24] ; [000a7c0c]=0001ef34
000a7be6 3468     ldr       r4, [r6]
000a7be8 503c     subs      r4, #0x50
000a7bea 04f15003 add.w     r3, r4, #0x50
000a7bee 9e42     cmp       r6, r3
000a7bf0 02d1     bne       #0xa7bf8
000a7bf2 0024     movs      r4, #0
000a7bf4 2046     mov       r0, r4
000a7bf6 70bd     pop       {r4, r5, r6, pc}
000a7bf8 0622     movs      r2, #6
000a7bfa 2146     mov       r1, r4
000a7bfc 2846     mov       r0, r5
000a7bfe 7bf045fa bl        #0x12308c
000a7c02 0028     cmp       r0, #0
000a7c04 f6d0     beq       #0xa7bf4
000a7c06 246d     ldr       r4, [r4, #0x50]
000a7c08 eee7     b         #0xa7be8
000a7c0a 00bf     nop       
