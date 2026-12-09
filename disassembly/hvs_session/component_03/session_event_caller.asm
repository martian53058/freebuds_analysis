0009cc64 882d     cmp       r5, #0x88
0009cc66 54d0     beq       #0x9cd12
0009cc68 40f2f513 movw      r3, #0x1f5
0009cc6c 9d42     cmp       r5, r3
0009cc6e 7ff401ac bne.w     #0x9c474
0009cc72 2146     mov       r1, r4
0009cc74 e079     ldrb      r0, [r4, #7]
0009cc76 21f083fa bl        #0xbe180
0009cc7a 2846     mov       r0, r5
0009cc7c e11d     adds      r1, r4, #7
0009cc7e 27f02bfa bl        #0xc40d8
