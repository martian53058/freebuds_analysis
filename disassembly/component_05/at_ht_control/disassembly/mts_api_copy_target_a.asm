0x100994f4  0cb4        push     {r2, r3}
0x100994f6  73b5        push     {r0, r1, r4, r5, r6, lr}
0x100994f8  0c46        mov      r4, r1
0x100994fa  124b        ldr      r3, [pc, #0x48]
0x100994fc  0546        mov      r5, r0
0x100994fe  1b68        ldr      r3, [r3]
0x10099500  0193        str      r3, [sp, #4]
0x10099502  4ff00003    mov.w    r3, #0
0x10099506  fff71aff    bl       #0x1009933e
0x1009950a  0698        ldr      r0, [sp, #0x18]
0x1009950c  c4f30311    ubfx     r1, r4, #4, #4
0x10099510  43f0ccfa    bl       #0x100dcaac
0x10099514  0646        mov      r6, r0
0x10099516  fff714ff    bl       #0x10099342
0x1009951a  2eb1        cbz      r6, #0x10099528
0x1009951c  07aa        add      r2, sp, #0x1c
0x1009951e  2146        mov      r1, r4
0x10099520  2846        mov      r0, r5
0x10099522  0092        str      r2, [sp]
0x10099524  09f040fb    bl       #0x100a2ba8
0x10099528  064b        ldr      r3, [pc, #0x18]
0x1009952a  1a68        ldr      r2, [r3]
0x1009952c  019b        ldr      r3, [sp, #4]
0x1009952e  5a40        eors     r2, r3
0x10099530  4ff00003    mov.w    r3, #0
0x10099534  01d0        beq      #0x1009953a
0x10099536  26f0d7f8    bl       #0x100bf6e8
0x1009953a  02b0        add      sp, #8
0x1009953c  bde87040    pop.w    {r4, r5, r6, lr}
0x10099540  02b0        add      sp, #8
0x10099542  7047        bx       lr
0x10099544  0c1f        subs     r4, r1, #4
0x10099546  0020        movs     r0, #0
0x10099548  30b5        push     {r4, r5, lr}
0x1009954a  214b        ldr      r3, [pc, #0x84]
0x1009954c  89b0        sub      sp, #0x24
0x1009954e  1428        cmp      r0, #0x14
0x10099550  0c46        mov      r4, r1
0x10099552  1546        mov      r5, r2
0x10099554  1b68        ldr      r3, [r3]
0x10099556  0793        str      r3, [sp, #0x1c]
0x10099558  4ff00003    mov.w    r3, #0
0x1009955c  2cd1        bne      #0x100995b8
0x1009955e  06f0b7fb    bl       #0x1009fcd0
0x10099562  0328        cmp      r0, #3
0x10099564  28d1        bne      #0x100995b8
0x10099566  2378        ldrb     r3, [r4]
0x10099568  0a20        movs     r0, #0xa
0x1009956a  0193        str      r3, [sp, #4]
0x1009956c  e368        ldr      r3, [r4, #0xc]
0x1009956e  01a9        add      r1, sp, #4
0x10099570  adf81030    strh.w   r3, [sp, #0x10]
0x10099574  a368        ldr      r3, [r4, #8]
0x10099576  0295        str      r5, [sp, #8]
0x10099578  0393        str      r3, [sp, #0xc]
0x1009957a  a378        ldrb     r3, [r4, #2]
0x1009957c  8df81230    strb.w   r3, [sp, #0x12]
0x10099580  6368        ldr      r3, [r4, #4]
0x10099582  e278        ldrb     r2, [r4, #3]
0x10099584  0593        str      r3, [sp, #0x14]
0x10099586  9df81330    ldrb.w   r3, [sp, #0x13]
0x1009958a  62f38713    bfi      r3, r2, #6, #2
0x1009958e  8df81330    strb.w   r3, [sp, #0x13]
0x10099592  2369        ldr      r3, [r4, #0x10]
0x10099594  227d        ldrb     r2, [r4, #0x14]
0x10099596  adf81a30    strh.w   r3, [sp, #0x1a]
0x1009959a  9df81330    ldrb.w   r3, [sp, #0x13]
0x1009959e  62f34513    bfi      r3, r2, #5, #1
0x100995a2  8df81330    strb.w   r3, [sp, #0x13]
0x100995a6  06f0dffe    bl       #0x100a0368
0x100995aa  0346        mov      r3, r0
0x100995ac  20b1        cbz      r0, #0x100995b8
0x100995ae  0222        movs     r2, #2
0x100995b0  0849        ldr      r1, [pc, #0x20]
0x100995b2  0948        ldr      r0, [pc, #0x24]
0x100995b4  fff79eff    bl       #0x100994f4
0x100995b8  054b        ldr      r3, [pc, #0x14]
0x100995ba  1a68        ldr      r2, [r3]
0x100995bc  079b        ldr      r3, [sp, #0x1c]
0x100995be  5a40        eors     r2, r3
0x100995c0  4ff00003    mov.w    r3, #0
0x100995c4  01d0        beq      #0x100995ca
0x100995c6  26f08ff8    bl       #0x100bf6e8
0x100995ca  0120        movs     r0, #1
0x100995cc  09b0        add      sp, #0x24
0x100995ce  30bd        pop      {r4, r5, pc}
0x100995d0  0c1f        subs     r4, r1, #4
0x100995d2  0020        movs     r0, #0
