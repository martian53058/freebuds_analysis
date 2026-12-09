000be180 1fb5     push      {r0, r1, r2, r3, r4, lr}
000be182 431f     subs      r3, r0, #5
000be184 012b     cmp       r3, #1
000be186 98bf     it        ls
000be188 0320     movls     r0, #3
000be18a 0c46     mov       r4, r1
000be18c e2f7d0fc bl        #0xa0b30
000be190 0623     movs      r3, #6
000be192 8df80800 strb.w    r0, [sp, #8]
000be196 2246     mov       r2, r4
000be198 1946     mov       r1, r3
000be19a 0df10900 add.w     r0, sp, #9
000be19e 63f092fa bl        #0x1216c6
000be1a2 78b9     cbnz      r0, #0xbe1c4
000be1a4 2378     ldrb      r3, [r4]
000be1a6 0849     ldr       r1, [pc, #0x20] ; [000be1c8]=53203524
000be1a8 0193     str       r3, [sp, #4]
000be1aa 2379     ldrb      r3, [r4, #4]
000be1ac 0748     ldr       r0, [pc, #0x1c] ; [000be1cc]=ff044e74
000be1ae 0093     str       r3, [sp]
000be1b0 9df80820 ldrb.w    r2, [sp, #8]
000be1b4 6379     ldrb      r3, [r4, #5]
000be1b6 85f7f9ff bl        #0x441ac
000be1ba 4ff40440 mov.w     r0, #0x8400
000be1be 02a9     add       r1, sp, #8
000be1c0 fff7d8fe bl        #0xbdf74
000be1c4 04b0     add       sp, #0x10
000be1c6 10bd     pop       {r4, pc}
