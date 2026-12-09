000a451c 08b5     push      {r3, lr}
000a451e fbf7b1fe bl        #0xa0284
000a4522 fdf76dfc bl        #0xa1e00
000a4526 18b1     cbz       r0, #0xa4530
000a4528 90f83e00 ldrb.w    r0, [r0, #0x3e]
000a452c c0f30210 ubfx      r0, r0, #4, #3
000a4530 08bd     pop       {r3, pc}
