0x100a5320  2de9f04f    push.w   {r4, r5, r6, r7, r8, sb, sl, fp, lr}
0x100a5324  9b46        mov      fp, r3
0x100a5326  7d4b        ldr      r3, [pc, #0x1f4]
0x100a5328  8db0        sub      sp, #0x34
0x100a532a  1b68        ldr      r3, [r3]
0x100a532c  0b93        str      r3, [sp, #0x2c]
0x100a532e  4ff00003    mov.w    r3, #0
0x100a5332  0c23        movs     r3, #0xc
0x100a5334  0446        mov      r4, r0
0x100a5336  0a20        movs     r0, #0xa
0x100a5338  8846        mov      r8, r1
0x100a533a  9146        mov      sb, r2
0x100a533c  ddf858a0    ldr.w    sl, [sp, #0x58]
0x100a5340  8df81630    strb.w   r3, [sp, #0x16]
0x100a5344  8df81730    strb.w   r3, [sp, #0x17]
0x100a5348  0af018fa    bl       #0x100af77c
0x100a534c  0028        cmp      r0, #0
0x100a534e  00f0db80    beq.w    #0x100a5508
0x100a5352  2046        mov      r0, r4
0x100a5354  03f0ccfe    bl       #0x100a90f0
0x100a5358  0028        cmp      r0, #0
0x100a535a  00f0d780    beq.w    #0x100a550c
0x100a535e  2046        mov      r0, r4
0x100a5360  03f096fe    bl       #0x100a9090
0x100a5364  4a46        mov      r2, sb
0x100a5366  0646        mov      r6, r0
0x100a5368  0346        mov      r3, r0
0x100a536a  4146        mov      r1, r8
0x100a536c  2046        mov      r0, r4
0x100a536e  fff719fc    bl       #0x100a4ba4
0x100a5372  0028        cmp      r0, #0
0x100a5374  40f0cc80    bne.w    #0x100a5510
0x100a5378  3346        mov      r3, r6
0x100a537a  5246        mov      r2, sl
0x100a537c  5946        mov      r1, fp
0x100a537e  2046        mov      r0, r4
0x100a5380  fff710fc    bl       #0x100a4ba4
0x100a5384  0028        cmp      r0, #0
0x100a5386  40f0c380    bne.w    #0x100a5510
0x100a538a  654f        ldr      r7, [pc, #0x194]
0x100a538c  2046        mov      r0, r4
0x100a538e  57f82410    ldr.w    r1, [r7, r4, lsl #2]
0x100a5392  fff7f3fc    bl       #0x100a4d7c
0x100a5396  2046        mov      r0, r4
0x100a5398  fff7d0fb    bl       #0x100a4b3c
0x100a539c  0546        mov      r5, r0
0x100a539e  78b1        cbz      r0, #0x100a53c0
0x100a53a0  2046        mov      r0, r4
0x100a53a2  57f82410    ldr.w    r1, [r7, r4, lsl #2]
0x100a53a6  fff7c1fc    bl       #0x100a4d2c
0x100a53aa  0420        movs     r0, #4
0x100a53ac  5b4b        ldr      r3, [pc, #0x16c]
0x100a53ae  1a68        ldr      r2, [r3]
0x100a53b0  0b9b        ldr      r3, [sp, #0x2c]
0x100a53b2  5a40        eors     r2, r3
0x100a53b4  4ff00003    mov.w    r3, #0
0x100a53b8  00f0ac80    beq.w    #0x100a5514
0x100a53bc  1af094f9    bl       #0x100bf6e8
0x100a53c0  bafbf6fa    udiv     sl, sl, r6
0x100a53c4  0af06cf9    bl       #0x100af6a0
0x100a53c8  2046        mov      r0, r4
0x100a53ca  03f031fd    bl       #0x100a8e30
0x100a53ce  0321        movs     r1, #3
0x100a53d0  2046        mov      r0, r4
0x100a53d2  03f0d7fd    bl       #0x100a8f84
0x100a53d6  0621        movs     r1, #6
0x100a53d8  2046        mov      r0, r4
0x100a53da  03f00dfe    bl       #0x100a8ff8
0x100a53de  5146        mov      r1, sl
0x100a53e0  2046        mov      r0, r4
0x100a53e2  03f021fe    bl       #0x100a9028
0x100a53e6  2046        mov      r0, r4
0x100a53e8  03f00efd    bl       #0x100a8e08
0x100a53ec  0af08ef9    bl       #0x100af70c
0x100a53f0  4ebb        cbnz     r6, #0x100a5446
0x100a53f2  0a25        movs     r5, #0xa
0x100a53f4  09f0c0ff    bl       #0x100af378
0x100a53f8  9df81700    ldrb.w   r0, [sp, #0x17]
0x100a53fc  00f0f8f9    bl       #0x100a57f0
0x100a5400  484b        ldr      r3, [pc, #0x120]
0x100a5402  4a46        mov      r2, sb
0x100a5404  53f82430    ldr.w    r3, [r3, r4, lsl #2]
0x100a5408  4146        mov      r1, r8
0x100a540a  0193        str      r3, [sp, #4]
0x100a540c  0df11603    add.w    r3, sp, #0x16
0x100a5410  0093        str      r3, [sp]
0x100a5412  2046        mov      r0, r4
0x100a5414  3346        mov      r3, r6
0x100a5416  fff7e5fc    bl       #0x100a4de4
0x100a541a  2843        orrs     r0, r5
0x100a541c  10f0ff05    ands     r5, r0, #0xff
0x100a5420  51d0        beq      #0x100a54c6
0x100a5422  2046        mov      r0, r4
0x100a5424  03f004fd    bl       #0x100a8e30
0x100a5428  0021        movs     r1, #0
0x100a542a  2046        mov      r0, r4
0x100a542c  03f0defe    bl       #0x100a91ec
0x100a5430  9df81700    ldrb.w   r0, [sp, #0x17]
0x100a5434  00f0def9    bl       #0x100a57f4
0x100a5438  2046        mov      r0, r4
0x100a543a  57f82410    ldr.w    r1, [r7, r4, lsl #2]
0x100a543e  fff775fc    bl       #0x100a4d2c
0x100a5442  0920        movs     r0, #9
0x100a5444  b2e7        b        #0x100a53ac
0x100a5446  384b        ldr      r3, [pc, #0xe0]
0x100a5448  0121        movs     r1, #1
0x100a544a  53f82420    ldr.w    r2, [r3, r4, lsl #2]
0x100a544e  374b        ldr      r3, [pc, #0xdc]
0x100a5450  2046        mov      r0, r4
0x100a5452  53f82430    ldr.w    r3, [r3, r4, lsl #2]
0x100a5456  0392        str      r2, [sp, #0xc]
0x100a5458  cde9063b    strd     r3, fp, [sp, #0x18]
0x100a545c  0223        movs     r3, #2
0x100a545e  adf82430    strh.w   r3, [sp, #0x24]
0x100a5462  4ff40073    mov.w    r3, #0x200
0x100a5466  8df82210    strb.w   r1, [sp, #0x22]
0x100a546a  adf82830    strh.w   r3, [sp, #0x28]
0x100a546e  8df82a10    strb.w   r1, [sp, #0x2a]
0x100a5472  adf820a0    strh.w   sl, [sp, #0x20]
0x100a5476  03f0b9fe    bl       #0x100a91ec
0x100a547a  2946        mov      r1, r5
0x100a547c  2046        mov      r0, r4
0x100a547e  03f0affd    bl       #0x100a8fe0
0x100a5482  2b4b        ldr      r3, [pc, #0xac]
0x100a5484  039a        ldr      r2, [sp, #0xc]
0x100a5486  13f83510    ldrb.w   r1, [r3, r5, lsl #3]
0x100a548a  a142        cmp      r1, r4
0x100a548c  12d1        bne      #0x100a54b4
0x100a548e  03ebc503    add.w    r3, r3, r5, lsl #3
0x100a5492  5b68        ldr      r3, [r3, #4]
0x100a5494  012e        cmp      r6, #1
0x100a5496  8df82330    strb.w   r3, [sp, #0x23]
0x100a549a  0fd1        bne      #0x100a54bc
0x100a549c  0023        movs     r3, #0
0x100a549e  0df11701    add.w    r1, sp, #0x17
0x100a54a2  06a8        add      r0, sp, #0x18
0x100a54a4  adf82630    strh.w   r3, [sp, #0x26]
0x100a54a8  00f0d6f9    bl       #0x100a5858
0x100a54ac  051e        subs     r5, r0, #0
0x100a54ae  18bf        it       ne
0x100a54b0  0925        movne    r5, #9
0x100a54b2  9fe7        b        #0x100a53f4
0x100a54b4  0135        adds     r5, #1
0x100a54b6  072d        cmp      r5, #7
0x100a54b8  e5d1        bne      #0x100a5486
0x100a54ba  9ae7        b        #0x100a53f2
0x100a54bc  042e        cmp      r6, #4
0x100a54be  98d1        bne      #0x100a53f2
0x100a54c0  40f20223    movw     r3, #0x202
0x100a54c4  ebe7        b        #0x100a549e
0x100a54c6  0321        movs     r1, #3
0x100a54c8  2046        mov      r0, r4
0x100a54ca  03f08ffe    bl       #0x100a91ec
0x100a54ce  0123        movs     r3, #1
0x100a54d0  184e        ldr      r6, [pc, #0x60]
0x100a54d2  9df81600    ldrb.w   r0, [sp, #0x16]
0x100a54d6  3355        strb     r3, [r6, r4]
0x100a54d8  00f08af9    bl       #0x100a57f0
0x100a54dc  164b        ldr      r3, [pc, #0x58]
0x100a54de  2046        mov      r0, r4
0x100a54e0  53f82410    ldr.w    r1, [r3, r4, lsl #2]
0x100a54e4  fff736fc    bl       #0x100a4d54
0x100a54e8  3555        strb     r5, [r6, r4]
0x100a54ea  09f053ff    bl       #0x100af394
0x100a54ee  2946        mov      r1, r5
0x100a54f0  2046        mov      r0, r4
0x100a54f2  03f07bfe    bl       #0x100a91ec
0x100a54f6  2046        mov      r0, r4
0x100a54f8  57f82410    ldr.w    r1, [r7, r4, lsl #2]
0x100a54fc  fff716fc    bl       #0x100a4d2c
0x100a5500  2046        mov      r0, r4
0x100a5502  fff71bfb    bl       #0x100a4b3c
0x100a5506  51e7        b        #0x100a53ac
0x100a5508  0220        movs     r0, #2
0x100a550a  4fe7        b        #0x100a53ac
0x100a550c  0320        movs     r0, #3
0x100a550e  4de7        b        #0x100a53ac
0x100a5510  0720        movs     r0, #7
0x100a5512  4be7        b        #0x100a53ac
0x100a5514  0db0        add      sp, #0x34
0x100a5516  bde8f08f    pop.w    {r4, r5, r6, r7, r8, sb, sl, fp, pc}
0x100a551a  00bf        nop      
0x100a551c  0c1f        subs     r4, r1, #4
0x100a551e  0020        movs     r0, #0
0x100a5520  8c95        str      r5, [sp, #0x230]
0x100a5522  0020        movs     r0, #0
0x100a5524  b017        asrs     r0, r6, #0x1e
0x100a5526  0020        movs     r0, #0
0x100a5528  9417        asrs     r4, r2, #0x1e
0x100a552a  0020        movs     r0, #0
0x100a552c  cc17        asrs     r4, r1, #0x1f
0x100a552e  0020        movs     r0, #0
0x100a5530  a042        cmp      r0, r4
0x100a5532  0020        movs     r0, #0
0x100a5534  8495        str      r5, [sp, #0x210]
0x100a5536  0020        movs     r0, #0
0x100a5538  6895        str      r5, [sp, #0x1a0]
0x100a553a  0020        movs     r0, #0
0x100a553c  0628        cmp      r0, #6
0x100a553e  05d8        bhi      #0x100a554c
0x100a5540  81f00102    eor      r2, r1, #1
0x100a5544  0146        mov      r1, r0
0x100a5546  0320        movs     r0, #3
0x100a5548  fbf7eab8    b.w      #0x100a0720
0x100a554c  7047        bx       lr
0x100a554e  0000        movs     r0, r0
0x100a5550  38b5        push     {r3, r4, r5, lr}
0x100a5552  0446        mov      r4, r0
0x100a5554  0a20        movs     r0, #0xa
0x100a5556  0af011f9    bl       #0x100af77c
0x100a555a  60b3        cbz      r0, #0x100a55b6
0x100a555c  062c        cmp      r4, #6
0x100a555e  2cd8        bhi      #0x100a55ba
0x100a5560  2046        mov      r0, r4
0x100a5562  03f0c5fd    bl       #0x100a90f0
0x100a5566  08b1        cbz      r0, #0x100a556c
0x100a5568  0a20        movs     r0, #0xa
0x100a556a  38bd        pop      {r3, r4, r5, pc}
0x100a556c  144b        ldr      r3, [pc, #0x50]
0x100a556e  1b5d        ldrb     r3, [r3, r4]
0x100a5570  43b1        cbz      r3, #0x100a5584
0x100a5572  0021        movs     r1, #0
0x100a5574  2046        mov      r0, r4
0x100a5576  fff7e1ff    bl       #0x100a553c
0x100a557a  2046        mov      r0, r4
0x100a557c  03f0aafd    bl       #0x100a90d4
0x100a5580  0020        movs     r0, #0
0x100a5582  f2e7        b        #0x100a556a
0x100a5584  0f4d        ldr      r5, [pc, #0x3c]
0x100a5586  55f82430    ldr.w    r3, [r5, r4, lsl #2]
0x100a558a  002b        cmp      r3, #0
0x100a558c  ecd1        bne      #0x100a5568
0x100a558e  10f0bbf8    bl       #0x100b5708
0x100a5592  45f82400    str.w    r0, [r5, r4, lsl #2]
0x100a5596  0028        cmp      r0, #0
0x100a5598  e6d0        beq      #0x100a5568
0x100a559a  0b4d        ldr      r5, [pc, #0x2c]
0x100a559c  55f82420    ldr.w    r2, [r5, r4, lsl #2]
0x100a55a0  002a        cmp      r2, #0
0x100a55a2  e1d1        bne      #0x100a5568
0x100a55a4  1146        mov      r1, r2
0x100a55a6  0120        movs     r0, #1
0x100a55a8  10f03cf9    bl       #0x100b5824
0x100a55ac  45f82400    str.w    r0, [r5, r4, lsl #2]
0x100a55b0  0028        cmp      r0, #0
0x100a55b2  ded1        bne      #0x100a5572
0x100a55b4  d8e7        b        #0x100a5568
0x100a55b6  0220        movs     r0, #2
0x100a55b8  d7e7        b        #0x100a556a
0x100a55ba  0620        movs     r0, #6
0x100a55bc  d5e7        b        #0x100a556a
0x100a55be  00bf        nop      
0x100a55c0  6095        str      r5, [sp, #0x180]
0x100a55c2  0020        movs     r0, #0
0x100a55c4  8c95        str      r5, [sp, #0x230]
0x100a55c6  0020        movs     r0, #0
0x100a55c8  6895        str      r5, [sp, #0x1a0]
0x100a55ca  0020        movs     r0, #0
0x100a55cc  84b0        sub      sp, #0x10
0x100a55ce  2de9f041    push.w   {r4, r5, r6, r7, r8, lr}
0x100a55d2  0446        mov      r4, r0
0x100a55d4  07a8        add      r0, sp, #0x1c
0x100a55d6  80e80e00    stm.w    r0, {r1, r2, r3}
0x100a55da  0a20        movs     r0, #0xa
0x100a55dc  1646        mov      r6, r2
0x100a55de  9df81c50    ldrb.w   r5, [sp, #0x1c]
0x100a55e2  0af0cbf8    bl       #0x100af77c
0x100a55e6  0028        cmp      r0, #0
0x100a55e8  4dd0        beq      #0x100a5686
0x100a55ea  062c        cmp      r4, #6
0x100a55ec  4dd8        bhi      #0x100a568a
0x100a55ee  2046        mov      r0, r4
0x100a55f0  03f07efd    bl       #0x100a90f0
0x100a55f4  0028        cmp      r0, #0
0x100a55f6  4ad0        beq      #0x100a568e
0x100a55f8  012d        cmp      r5, #1
0x100a55fa  ddf82880    ldr.w    r8, [sp, #0x28]
0x100a55fe  07d0        beq      #0x100a5610
0x100a5600  032c        cmp      r4, #3
0x100a5602  08f1ff33    add.w    r3, r8, #-1
0x100a5606  3cd8        bhi      #0x100a5682
0x100a5608  2f2b        cmp      r3, #0x2f
0x100a560a  42d8        bhi      #0x100a5692
0x100a560c  012d        cmp      r5, #1
0x100a560e  42d8        bhi      #0x100a5696
0x100a5610  1f2e        cmp      r6, #0x1f
0x100a5612  40d8        bhi      #0x100a5696
0x100a5614  072e        cmp      r6, #7
0x100a5616  01d0        beq      #0x100a561c
0x100a5618  1f2e        cmp      r6, #0x1f
0x100a561a  3cd1        bne      #0x100a5696
0x100a561c  1f4f        ldr      r7, [pc, #0x7c]
0x100a561e  2046        mov      r0, r4
0x100a5620  57f82410    ldr.w    r1, [r7, r4, lsl #2]
0x100a5624  fff7aafb    bl       #0x100a4d7c
0x100a5628  0021        movs     r1, #0
0x100a562a  2046        mov      r0, r4
0x100a562c  fff786ff    bl       #0x100a553c
0x100a5630  2046        mov      r0, r4
0x100a5632  03f0fdfb    bl       #0x100a8e30
0x100a5636  2946        mov      r1, r5
0x100a5638  2046        mov      r0, r4
0x100a563a  03f0abfd    bl       #0x100a9194
0x100a563e  2046        mov      r0, r4
0x100a5640  03f062fc    bl       #0x100a8f08
0x100a5644  3146        mov      r1, r6
0x100a5646  2046        mov      r0, r4
0x100a5648  03f000fd    bl       #0x100a904c
0x100a564c  0999        ldr      r1, [sp, #0x24]
0x100a564e  2046        mov      r0, r4
0x100a5650  03f02afd    bl       #0x100a90a8
0x100a5654  2046        mov      r0, r4
0x100a5656  9df81d10    ldrb.w   r1, [sp, #0x1d]
0x100a565a  03f04ffd    bl       #0x100a90fc
0x100a565e  1db9        cbnz     r5, #0x100a5668
0x100a5660  4146        mov      r1, r8
0x100a5662  2046        mov      r0, r4
0x100a5664  03f062fc    bl       #0x100a8f2c
0x100a5668  2046        mov      r0, r4
0x100a566a  03f0cdfb    bl       #0x100a8e08
0x100a566e  2046        mov      r0, r4
0x100a5670  57f82410    ldr.w    r1, [r7, r4, lsl #2]
0x100a5674  fff75afb    bl       #0x100a4d2c
0x100a5678  0020        movs     r0, #0
0x100a567a  bde8f041    pop.w    {r4, r5, r6, r7, r8, lr}
0x100a567e  04b0        add      sp, #0x10
