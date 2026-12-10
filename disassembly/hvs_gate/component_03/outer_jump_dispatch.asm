000b4300 ed28     cmp       r0, #0xed
000b4302 2de9f341 push.w    {r0, r1, r4, r5, r6, r7, r8, lr}
000b4306 0c46     mov       r4, r1
000b4308 00f08d80 beq.w     #0xb4426
000b430c 36d8     bhi       #0xb437c
000b430e d438     subs      r0, #0xd4
000b4310 83b2     uxth      r3, r0
000b4312 072b     cmp       r3, #7
000b4314 1cd9     bls       #0xb4350
000b4316 02b0     add       sp, #8
000b4318 bde8f081 pop.w     {r4, r5, r6, r7, r8, pc}
000b431c a0f58773 sub.w     r3, r0, #0x10e
000b4320 082b     cmp       r3, #8
000b4322 f8d8     bhi       #0xb4316
000b4324 01a2     adr       r2, #4
000b4326 52f823f0 ldr.w     pc, [r2, r3, lsl #2]
000b432a 00bf     nop       
