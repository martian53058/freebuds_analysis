000b4510 38b5     push      {r3, r4, r5, lr}
000b4512 0546     mov       r5, r0
000b4514 0c46     mov       r4, r1
000b4516 02f0edfd bl        #0xb70f4
000b451a 0128     cmp       r0, #1
000b451c 00f08180 beq.w     #0xb4622
000b4520 b5f5817f cmp.w     r5, #0x102
000b4524 05d2     bhs       #0xb4532
000b4526 e62d     cmp       r5, #0xe6
000b4528 09d8     bhi       #0xb453e
000b452a c92d     cmp       r5, #0xc9
000b452c 6dd0     beq       #0xb460a
000b452e ca2d     cmp       r5, #0xca
000b4530 72d0     beq       #0xb4618
000b4532 2146     mov       r1, r4
000b4534 2846     mov       r0, r5
000b4536 bde83840 pop.w     {r3, r4, r5, lr}
000b453a fff7e1be b.w       #0xb4300
