0x100b777c  2de9f045    push.w   {r4, r5, r6, r7, r8, sl, lr}
0x100b7780  334b        ldr      r3, [pc, #0xcc]
0x100b7782  89b0        sub      sp, #0x24
0x100b7784  1b68        ldr      r3, [r3]
0x100b7786  0793        str      r3, [sp, #0x1c]
0x100b7788  4ff00003    mov.w    r3, #0
0x100b778c  314f        ldr      r7, [pc, #0xc4]
0x100b778e  dff8d080    ldr.w    r8, [pc, #0xd0]
0x100b7792  314e        ldr      r6, [pc, #0xc4]
0x100b7794  0c23        movs     r3, #0xc
0x100b7796  3868        ldr      r0, [r7]
0x100b7798  0393        str      r3, [sp, #0xc]
0x100b779a  03aa        add      r2, sp, #0xc
0x100b779c  4ff0ff33    mov.w    r3, #-1
0x100b77a0  04a9        add      r1, sp, #0x10
0x100b77a2  fef741ff    bl       #0x100b6628
0x100b77a6  0028        cmp      r0, #0
0x100b77a8  f4d1        bne      #0x100b7794
0x100b77aa  039b        ldr      r3, [sp, #0xc]
0x100b77ac  0c2b        cmp      r3, #0xc
0x100b77ae  f1d1        bne      #0x100b7794
0x100b77b0  049b        ldr      r3, [sp, #0x10]
0x100b77b2  002b        cmp      r3, #0
0x100b77b4  eed0        beq      #0x100b7794
0x100b77b6  069b        ldr      r3, [sp, #0x18]
0x100b77b8  1b33        adds     r3, #0x1b
0x100b77ba  ebd8        bhi      #0x100b7794
0x100b77bc  03f08afa    bl       #0x100bacd4
0x100b77c0  3722        movs     r2, #0x37
0x100b77c2  069b        ldr      r3, [sp, #0x18]
0x100b77c4  3821        movs     r1, #0x38
0x100b77c6  b3fbf2f5    udiv     r5, r3, r2
0x100b77ca  02fb1532    mls      r2, r2, r5, r3
0x100b77ce  d8f80050    ldr.w    r5, [r8]
0x100b77d2  0446        mov      r4, r0
0x100b77d4  01fb0255    mla      r5, r1, r2, r5
0x100b77d8  ea68        ldr      r2, [r5, #0xc]
0x100b77da  9342        cmp      r3, r2
0x100b77dc  02d0        beq      #0x100b77e4
0x100b77de  03f081fa    bl       #0x100bace4
0x100b77e2  d7e7        b        #0x100b7794
0x100b77e4  6b79        ldrb     r3, [r5, #5]
0x100b77e6  13b9        cbnz     r3, #0x100b77ee
0x100b77e8  2846        mov      r0, r5
0x100b77ea  fff7a1ff    bl       #0x100b7730
0x100b77ee  2046        mov      r0, r4
0x100b77f0  03f078fa    bl       #0x100bace4
0x100b77f4  01f0c8fd    bl       #0x100b9388
0x100b77f8  0446        mov      r4, r0
0x100b77fa  dde90430    ldrd     r3, r0, [sp, #0x10]
0x100b77fe  8a46        mov      sl, r1
0x100b7800  9847        blx      r3
0x100b7802  01f0c1fd    bl       #0x100b9388
0x100b7806  041b        subs     r4, r0, r4
0x100b7808  61eb0a0a    sbc.w    sl, r1, sl
0x100b780c  2846        mov      r0, r5
0x100b780e  2146        mov      r1, r4
0x100b7810  03f09af9    bl       #0x100bab48
0x100b7814  022c        cmp      r4, #2
0x100b7816  7af10003    sbcs     r3, sl, #0
0x100b781a  bbd3        blo      #0x100b7794
0x100b781c  0320        movs     r0, #3
0x100b781e  fbf785fe    bl       #0x100b352c
0x100b7822  0546        mov      r5, r0
0x100b7824  0028        cmp      r0, #0
0x100b7826  b5d1        bne      #0x100b7794
0x100b7828  4ff47a7c    mov.w    ip, #0x3e8
0x100b782c  a4fb0c01    umull    r0, r1, r4, ip
0x100b7830  4ff47a72    mov.w    r2, #0x3e8
0x100b7834  0023        movs     r3, #0
0x100b7836  0cfb0a11    mla      r1, ip, sl, r1
0x100b783a  05f04bfc    bl       #0x100bd0d4
0x100b783e  2a46        mov      r2, r5
0x100b7840  0090        str      r0, [sp]
0x100b7842  3146        mov      r1, r6
0x100b7844  049b        ldr      r3, [sp, #0x10]
0x100b7846  0548        ldr      r0, [pc, #0x14]
0x100b7848  e1f754fe    bl       #0x100994f4
0x100b784c  a2e7        b        #0x100b7794
0x100b784e  00bf        nop      
0x100b7850  0c1f        subs     r4, r1, #4
0x100b7852  0020        movs     r0, #0
