000a2822 10b5     push      {r4, lr}
000a2824 0446     mov       r4, r0
000a2826 60b1     cbz       r0, #0xa2842
000a2828 fcf7f0fe bl        #0x9f60c
000a282c 48b1     cbz       r0, #0xa2842
000a282e fcf731fe bl        #0x9f494
000a2832 30b1     cbz       r0, #0xa2842
000a2834 2146     mov       r1, r4
000a2836 bde81040 pop.w     {r4, lr}
000a283a 9a22     movs      r2, #0x9a
000a283c 0520     movs      r0, #5
000a283e f9f77bb9 b.w       #0x9bb38
000a2842 10bd     pop       {r4, pc}
