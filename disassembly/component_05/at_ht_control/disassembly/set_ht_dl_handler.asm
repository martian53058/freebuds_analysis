0x101bbe84  10b5        push     {r4, lr}
0x101bbe86  20b9        cbnz     r0, #0x101bbe92
0x101bbe88  0e48        ldr      r0, [pc, #0x38]
0x101bbe8a  eff73dfb    bl       #0x101ab508
0x101bbe8e  0020        movs     r0, #0
0x101bbe90  10bd        pop      {r4, pc}
0x101bbe92  0a22        movs     r2, #0xa
0x101bbe94  0021        movs     r1, #0
0x101bbe96  12f077fd    bl       #0x101ce988
0x101bbe9a  0128        cmp      r0, #1
0x101bbe9c  0446        mov      r4, r0
0x101bbe9e  f3d8        bhi      #0x101bbe88
0x101bbea0  02f042fe    bl       #0x101beb28
0x101bbea4  012c        cmp      r4, #1
0x101bbea6  0cbf        ite      eq
0x101bbea8  0022        moveq    r2, #0
0x101bbeaa  0122        movne    r2, #1
0x101bbeac  4ff40041    mov.w    r1, #0x8000
0x101bbeb0  4ff40e50    mov.w    r0, #0x2380
0x101bbeb4  fef756f9    bl       #0x101ba164
0x101bbeb8  2146        mov      r1, r4
0x101bbeba  0348        ldr      r0, [pc, #0xc]
0x101bbebc  eff724fb    bl       #0x101ab508
0x101bbec0  e5e7        b        #0x101bbe8e
0x101bbec2  00bf        nop      
