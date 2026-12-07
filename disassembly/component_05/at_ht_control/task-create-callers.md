# Component-05 task creation callsites

Source SHA-256: 7ef3570687d44f8e756c4f79888a9cdc250a44b4482fb0d934d501c9739005b9

## task_create_wrapper — 12 direct callsites

### 0x10094984
- r0: 0x0
- r0 task index if small: 0
- r0 inverse copy source: None
- r1: 0x803bd
- r1 inverse copy source: 0x10094884
- r2: 0x0
- r3: None

~~~text
0x10094904 054a ldr r2, [pc, #0x14]
0x10094906 0346 mov r3, r0
0x10094908 1068 ldr r0, [r2]
0x1009490a 9042 cmp r0, r2
0x1009490c 01d1 bne #0x10094912
0x1009490e 0020 movs r0, #0
0x10094910 7047 bx lr
0x10094912 017f ldrb r1, [r0, #0x1c]
0x10094914 9942 cmp r1, r3
0x10094916 fbd0 beq #0x10094910
0x10094918 0068 ldr r0, [r0]
0x1009491a f6e7 b #0x1009490a
0x1009491c 0055 strb r0, [r0, r4]
0x1009491e 0020 movs r0, #0
0x10094920 0a46 mov r2, r1
0x10094922 13b5 push {r0, r1, r4, lr}
0x10094924 0346 mov r3, r0
0x10094926 52f8100f ldr r0, [r2, #0x10]!
0x1009492a 9042 cmp r0, r2
0x1009492c 0bd1 bne #0x10094946
0x1009492e 91f85220 ldrb.w r2, [r1, #0x52]
0x10094932 0748 ldr r0, [pc, #0x1c]
0x10094934 0092 str r2, [sp]
0x10094936 1b7f ldrb r3, [r3, #0x1c]
0x10094938 0022 movs r2, #0
0x1009493a 0649 ldr r1, [pc, #0x18]
0x1009493c 04f0dafd bl #0x100994f4
0x10094940 0020 movs r0, #0
0x10094942 02b0 add sp, #8
0x10094944 10bd pop {r4, pc}
0x10094946 8468 ldr r4, [r0, #8]
0x10094948 9c42 cmp r4, r3
0x1009494a fad0 beq #0x10094942
0x1009494c 0068 ldr r0, [r0]
0x1009494e ece7 b #0x1009492a
0x10094950 2f02 lsls r7, r5, #8
0x10094952 00ff12f4 vqshl.u8 d15, d2, d0
0x10094956 0100 movs r1, r0
0x10094958 124b ldr r3, [pc, #0x48]
0x1009495a 07b5 push {r0, r1, r2, lr}
0x1009495c 1b60 str r3, [r3]
0x1009495e 5b60 str r3, [r3, #4]
0x10094960 114b ldr r3, [pc, #0x44]
0x10094962 0020 movs r0, #0
0x10094964 1b60 str r3, [r3]
0x10094966 5b60 str r3, [r3, #4]
0x10094968 0bf0befc bl #0x100a02e8
0x1009496c 0246 mov r2, r0
0x1009496e 38b1 cbz r0, #0x10094980
0x10094970 0022 movs r2, #0
0x10094972 0e49 ldr r1, [pc, #0x38]
0x10094974 0e48 ldr r0, [pc, #0x38]
0x10094976 03b0 add sp, #0xc
0x10094978 5df804eb ldr lr, [sp], #4
0x1009497c 04f0babd b.w #0x100994f4
0x10094980 0c49 ldr r1, [pc, #0x30]
0x10094982 0190 str r0, [sp, #4]
0x10094984 0bf060fc bl #0x100a0248
~~~

### 0x100956fa
- r0: 0x2
- r0 task index if small: 2
- r0 inverse copy source: None
- r1: 0x80f5d
- r1 inverse copy source: 0x10095424
- r2: 0x0
- r3: None

~~~text
0x100956da 0100 movs r1, r0
0x100956dc 0714 asrs r7, r0, #0x10
0x100956de 00ff08b5 vrshl.u8 d11, d8, d0
0x100956e2 aa20 movs r0, #0xaa
0x100956e4 0c49 ldr r1, [pc, #0x30]
0x100956e6 09f0f9fb bl #0x1009eedc
0x100956ea 3922 movs r2, #0x39
0x100956ec 0b49 ldr r1, [pc, #0x2c]
0x100956ee 0020 movs r0, #0
0x100956f0 fff732fc bl #0x10094f58
0x100956f4 0022 movs r2, #0
0x100956f6 0220 movs r0, #2
0x100956f8 0949 ldr r1, [pc, #0x24]
0x100956fa 0af0a5fd bl #0x100a0248
~~~

### 0x10095b08
- r0: 0x22
- r0 task index if small: 34
- r0 inverse copy source: None
- r1: 0x8142d
- r1 inverse copy source: 0x100958f4
- r2: 0x0
- r3: None

~~~text
0x10095aac 7057 ldrsb r0, [r6, r5]
0x10095aae 0020 movs r0, #0
0x10095ab0 7857 ldrsb r0, [r7, r5]
0x10095ab2 0020 movs r0, #0
0x10095ab4 11f40100 ands r0, r1, #0x810000
0x10095ab8 1540 ands r5, r2
0x10095aba 00ff10b5 vqrshl.u8 d11, d0, d0
0x10095abe 184b ldr r3, [pc, #0x60]
0x10095ac0 1c88 ldrh r4, [r3]
0x10095ac2 84b9 cbnz r4, #0x10095ae6
0x10095ac4 2c20 movs r0, #0x2c
0x10095ac6 fff76dfe bl #0x100957a4
0x10095aca 0346 mov r3, r0
0x10095acc 58b1 cbz r0, #0x10095ae6
0x10095ace 2246 mov r2, r4
0x10095ad0 1449 ldr r1, [pc, #0x50]
0x10095ad2 1548 ldr r0, [pc, #0x54]
0x10095ad4 03f00efd bl #0x100994f4
0x10095ad8 1448 ldr r0, [pc, #0x50]
0x10095ada 0022 movs r2, #0
0x10095adc 1449 ldr r1, [pc, #0x50]
0x10095ade 03f009fd bl #0x100994f4
0x10095ae2 0520 movs r0, #5
0x10095ae4 09e0 b #0x10095afa
0x10095ae6 134c ldr r4, [pc, #0x4c]
0x10095ae8 2378 ldrb r3, [r4]
0x10095aea 012b cmp r3, #1
0x10095aec 06d1 bne #0x10095afc
0x10095aee 1248 ldr r0, [pc, #0x48]
0x10095af0 0022 movs r2, #0
0x10095af2 0f49 ldr r1, [pc, #0x3c]
0x10095af4 03f0fefc bl #0x100994f4
0x10095af8 0020 movs r0, #0
0x10095afa 10bd pop {r4, pc}
0x10095afc 0f48 ldr r0, [pc, #0x3c]
0x10095afe 1df0c1f9 bl #0x100b2e84
0x10095b02 0022 movs r2, #0
0x10095b04 2220 movs r0, #0x22
0x10095b06 0e49 ldr r1, [pc, #0x38]
0x10095b08 0af09efb bl #0x100a0248
~~~

### 0x1009774e
- r0: 0x3
- r0 task index if small: 3
- r0 inverse copy source: None
- r1: 0x82d65
- r1 inverse copy source: 0x1009722c
- r2: 0x0
- r3: None

~~~text
0x10097718 342b cmp r3, #0x34
0x1009771a 00ff0023 vcgt.u8 d2, d0, d0
0x1009771e 07b5 push {r0, r1, r2, lr}
0x10097720 1a46 mov r2, r3
0x10097722 1946 mov r1, r3
0x10097724 0093 str r3, [sp]
0x10097726 0220 movs r0, #2
0x10097728 fff792ff bl #0x10097650
0x1009772c 03b0 add sp, #0xc
0x1009772e 5df804fb ldr pc, [sp], #4
0x10097732 0000 movs r0, r0
0x10097734 08b5 push {r3, lr}
0x10097736 0320 movs r0, #3
0x10097738 08f0d6fd bl #0x100a02e8
0x1009773c 20b1 cbz r0, #0x10097748
0x1009773e 0022 movs r2, #0
0x10097740 1f49 ldr r1, [pc, #0x7c]
0x10097742 2048 ldr r0, [pc, #0x80]
0x10097744 01f0d6fe bl #0x100994f4
0x10097748 0022 movs r2, #0
0x1009774a 0320 movs r0, #3
0x1009774c 1e49 ldr r1, [pc, #0x78]
0x1009774e 08f07bfd bl #0x100a0248
~~~

### 0x10097a8e
- r0: 0x1
- r0 task index if small: 1
- r0 inverse copy source: None
- r1: 0x83331
- r1 inverse copy source: 0x100977f8
- r2: 0x0
- r3: None

~~~text
0x10097a14 ed23 movs r3, #0xed
0x10097a16 00ff1e24 vqshl.u8 d2, d14, d0
0x10097a1a 00ff4a24 vshl.u8 q1, q5, q0
0x10097a1e 00ff8a23 vcgt.u8 d2, d16, d10
0x10097a22 00ff1fb5 vqrshl.u8 d11, d15, d0
0x10097a26 104b ldr r3, [pc, #0x40]
0x10097a28 0446 mov r4, r0
0x10097a2a 1b68 ldr r3, [r3]
0x10097a2c 0393 str r3, [sp, #0xc]
0x10097a2e 4ff00003 mov.w r3, #0
0x10097a32 0223 movs r3, #2
0x10097a34 0290 str r0, [sp, #8]
0x10097a36 01a9 add r1, sp, #4
0x10097a38 0120 movs r0, #1
0x10097a3a 8df80430 strb.w r3, [sp, #4]
0x10097a3e 08f093fc bl #0x100a0368
0x10097a42 30b1 cbz r0, #0x10097a52
0x10097a44 0022 movs r2, #0
0x10097a46 94f85230 ldrb.w r3, [r4, #0x52]
0x10097a4a 0849 ldr r1, [pc, #0x20]
0x10097a4c 0848 ldr r0, [pc, #0x20]
0x10097a4e 01f051fd bl #0x100994f4
0x10097a52 054b ldr r3, [pc, #0x14]
0x10097a54 1a68 ldr r2, [r3]
0x10097a56 039b ldr r3, [sp, #0xc]
0x10097a58 5a40 eors r2, r3
0x10097a5a 4ff00003 mov.w r3, #0
0x10097a5e 01d0 beq #0x10097a64
0x10097a60 27f042fe bl #0x100bf6e8
0x10097a64 04b0 add sp, #0x10
0x10097a66 10bd pop {r4, pc}
0x10097a68 0c1f subs r4, r1, #4
0x10097a6a 0020 movs r0, #0
0x10097a6c 21f40100 bic r0, r1, #0x810000
0x10097a70 b624 movs r4, #0xb6
0x10097a72 00ff08b5 vrshl.u8 d11, d8, d0
0x10097a76 0120 movs r0, #1
0x10097a78 08f036fc bl #0x100a02e8
0x10097a7c 20b1 cbz r0, #0x10097a88
0x10097a7e 0022 movs r2, #0
0x10097a80 0a49 ldr r1, [pc, #0x28]
0x10097a82 0b48 ldr r0, [pc, #0x2c]
0x10097a84 01f036fd bl #0x100994f4
0x10097a88 0022 movs r2, #0
0x10097a8a 0120 movs r0, #1
0x10097a8c 0949 ldr r1, [pc, #0x24]
0x10097a8e 08f0dbfb bl #0x100a0248
~~~

### 0x1009f75a
- r0: 0x9
- r0 task index if small: 9
- r0 inverse copy source: None
- r1: 0x8b105
- r1 inverse copy source: 0x1009f5cc
- r2: None
- r3: None

~~~text
0x1009f6da 2846 mov r0, r5
0x1009f6dc 1ff0deff bl #0x100bf69c
0x1009f6e0 40f22d12 movw r2, #0x12d
0x1009f6e4 0749 ldr r1, [pc, #0x1c]
0x1009f6e6 0848 ldr r0, [pc, #0x20]
0x1009f6e8 f9f704ff bl #0x100994f4
0x1009f6ec 044b ldr r3, [pc, #0x10]
0x1009f6ee 1a68 ldr r2, [r3]
0x1009f6f0 0b9b ldr r3, [sp, #0x2c]
0x1009f6f2 5a40 eors r2, r3
0x1009f6f4 4ff00003 mov.w r3, #0
0x1009f6f8 ddd1 bne #0x1009f6b6
0x1009f6fa 0db0 add sp, #0x34
0x1009f6fc f0bd pop {r4, r5, r6, r7, pc}
0x1009f6fe 00bf nop 
0x1009f700 0c1f subs r4, r1, #4
0x1009f702 0020 movs r0, #0
0x1009f704 1021 movs r1, #0x10
0x1009f706 0300 movs r3, r0
0x1009f708 ef08 lsrs r7, r5, #3
0x1009f70a 00ff10b5 vqrshl.u8 d11, d0, d0
0x1009f70e 40f2fb13 movw r3, #0x1fb
0x1009f712 40f22d12 movw r2, #0x12d
0x1009f716 1d49 ldr r1, [pc, #0x74]
0x1009f718 1d48 ldr r0, [pc, #0x74]
0x1009f71a f9f7ebfe bl #0x100994f4
0x1009f71e fff793fb bl #0x1009ee48
0x1009f722 28b1 cbz r0, #0x1009f730
0x1009f724 40f22d12 movw r2, #0x12d
0x1009f728 1a49 ldr r1, [pc, #0x68]
0x1009f72a 1b48 ldr r0, [pc, #0x6c]
0x1009f72c f9f7e2fe bl #0x100994f4
0x1009f730 f6f7b6fe bl #0x100964a0
0x1009f734 0920 movs r0, #9
0x1009f736 00f0d7fd bl #0x100a02e8
0x1009f73a 0246 mov r2, r0
0x1009f73c 58b1 cbz r0, #0x1009f756
0x1009f73e 40f20223 movw r3, #0x202
0x1009f742 40f22d12 movw r2, #0x12d
0x1009f746 1549 ldr r1, [pc, #0x54]
0x1009f748 1548 ldr r0, [pc, #0x54]
0x1009f74a f9f7d3fe bl #0x100994f4
0x1009f74e 4ff0ff34 mov.w r4, #-1
0x1009f752 2046 mov r0, r4
0x1009f754 10bd pop {r4, pc}
0x1009f756 0920 movs r0, #9
0x1009f758 1249 ldr r1, [pc, #0x48]
0x1009f75a 00f075fd bl #0x100a0248
~~~

### 0x1009fd0c
- r0: 0x1c
- r0 task index if small: 28
- r0 inverse copy source: None
- r1: 0x8b939
- r1 inverse copy source: 0x1009fe00
- r2: 0x0
- r3: None

~~~text
0x1009fc8c 2929 cmp r1, #0x29
0x1009fc8e 0020 movs r0, #0
0x1009fc90 f5b3 cbz r5, #0x1009fd10
0x1009fc92 0800 movs r0, r1
0x1009fc94 4d29 cmp r1, #0x4d
0x1009fc96 0020 movs r0, #0
0x1009fc98 a0bb cbnz r0, #0x1009fd04
0x1009fc9a 0d00 movs r5, r1
0x1009fc9c 6829 cmp r1, #0x68
0x1009fc9e 0020 movs r0, #0
0x1009fca0 8329 cmp r1, #0x83
0x1009fca2 0020 movs r0, #0
0x1009fca4 a629 cmp r1, #0xa6
0x1009fca6 0020 movs r0, #0
0x1009fca8 bd29 cmp r1, #0xbd
0x1009fcaa 0020 movs r0, #0
0x1009fcac dc29 cmp r1, #0xdc
0x1009fcae 0020 movs r0, #0
0x1009fcb0 f129 cmp r1, #0xf1
0x1009fcb2 0020 movs r0, #0
0x1009fcb4 e466 str r4, [r4, #0x6c]
0x1009fcb6 0020 movs r0, #0
0x1009fcb8 402a cmp r2, #0x40
0x1009fcba 0020 movs r0, #0
0x1009fcbc 232a cmp r2, #0x23
0x1009fcbe 0020 movs r0, #0
0x1009fcc0 0e2a cmp r2, #0xe
0x1009fcc2 0020 movs r0, #0
0x1009fcc4 014b ldr r3, [pc, #4]
0x1009fcc6 1860 str r0, [r3]
0x1009fcc8 7047 bx lr
0x1009fcca 00bf nop 
0x1009fccc dc66 str r4, [r3, #0x6c]
0x1009fcce 0020 movs r0, #0
0x1009fcd0 014b ldr r3, [pc, #4]
0x1009fcd2 93f90000 ldrsb.w r0, [r3]
0x1009fcd6 7047 bx lr
0x1009fcd8 3867 str r0, [r7, #0x70]
0x1009fcda 0020 movs r0, #0
0x1009fcdc 70b5 push {r4, r5, r6, lr}
0x1009fcde 0024 movs r4, #0
0x1009fce0 064d ldr r5, [pc, #0x18]
0x1009fce2 074e ldr r6, [pc, #0x1c]
0x1009fce4 3378 ldrb r3, [r6]
0x1009fce6 a342 cmp r3, r4
0x1009fce8 00d8 bhi #0x1009fcec
0x1009fcea 70bd pop {r4, r5, r6, pc}
0x1009fcec 41f28830 movw r0, #0x1388
0x1009fcf0 55f8043b ldr r3, [r5], #4
0x1009fcf4 9847 blx r3
0x1009fcf6 0134 adds r4, #1
0x1009fcf8 f4e7 b #0x1009fce4
0x1009fcfa 00bf nop 
0x1009fcfc 1467 str r4, [r2, #0x70]
0x1009fcfe 0020 movs r0, #0
0x1009fd00 1067 str r0, [r2, #0x70]
0x1009fd02 0020 movs r0, #0
0x1009fd04 10b5 push {r4, lr}
0x1009fd06 0022 movs r2, #0
0x1009fd08 1c20 movs r0, #0x1c
0x1009fd0a 0649 ldr r1, [pc, #0x18]
0x1009fd0c 00f09cfa bl #0x100a0248
~~~

### 0x100c627e
- r0: 0xd
- r0 task index if small: 13
- r0 inverse copy source: None
- r1: 0xb2189
- r1 inverse copy source: 0x100c6650
- r2: None
- r3: None

~~~text
0x100c61fe 052c cmp r4, #5
0x100c6200 01d0 beq #0x100c6206
0x100c6202 0f2c cmp r4, #0xf
0x100c6204 02d1 bne #0x100c620c
0x100c6206 0123 movs r3, #1
0x100c6208 0222 movs r2, #2
0x100c620a f3e7 b #0x100c61f4
0x100c620c 072c cmp r4, #7
0x100c620e dfd1 bne #0x100c61d0
0x100c6210 0123 movs r3, #1
0x100c6212 0322 movs r2, #3
0x100c6214 0b21 movs r1, #0xb
0x100c6216 2046 mov r0, r4
0x100c6218 eee7 b #0x100c61f8
0x100c621a 00bf nop 
0x100c621c 6c3a subs r2, #0x6c
0x100c621e 2b00 movs r3, r5
0x100c6220 1123 movs r3, #0x11
0x100c6222 0300 movs r3, r0
0x100c6224 1436 adds r6, #0x14
0x100c6226 04ff2de9 vmls.i8 d14, d4, d29
0x100c622a f04f ldr r7, [pc, #0x3c0]
0x100c622c 944b ldr r3, [pc, #0x250]
0x100c622e 8fb0 sub sp, #0x3c
0x100c6230 1422 movs r2, #0x14
0x100c6232 0021 movs r1, #0
0x100c6234 0446 mov r4, r0
0x100c6236 06a8 add r0, sp, #0x18
0x100c6238 1b68 ldr r3, [r3]
0x100c623a 0d93 str r3, [sp, #0x34]
0x100c623c 4ff00003 mov.w r3, #0
0x100c6240 f5f7c4fb bl #0x100bb9cc
0x100c6244 0023 movs r3, #0
0x100c6246 0d20 movs r0, #0xd
0x100c6248 0b93 str r3, [sp, #0x2c]
0x100c624a 0c93 str r3, [sp, #0x30]
0x100c624c daf74cf8 bl #0x100a02e8
0x100c6250 0246 mov r2, r0
0x100c6252 90b1 cbz r0, #0x100c627a
0x100c6254 40f22f12 movw r2, #0x12f
0x100c6258 237f ldrb r3, [r4, #0x1c]
0x100c625a 8a49 ldr r1, [pc, #0x228]
0x100c625c 8a48 ldr r0, [pc, #0x228]
0x100c625e d3f749f9 bl #0x100994f4
0x100c6262 4ff0ff35 mov.w r5, #-1
0x100c6266 864b ldr r3, [pc, #0x218]
0x100c6268 1a68 ldr r2, [r3]
0x100c626a 0d9b ldr r3, [sp, #0x34]
0x100c626c 5a40 eors r2, r3
0x100c626e 4ff00003 mov.w r3, #0
0x100c6272 00f00081 beq.w #0x100c6476
0x100c6276 f9f737fa bl #0x100bf6e8
0x100c627a 0d20 movs r0, #0xd
0x100c627c 8349 ldr r1, [pc, #0x20c]
0x100c627e d9f7e3ff bl #0x100a0248
~~~

### 0x100ccd82
- r0: 0x10
- r0 task index if small: 16
- r0 inverse copy source: None
- r1: 0xb7d81
- r1 inverse copy source: 0x100cc248
- r2: None
- r3: None

~~~text
0x100ccd02 022c cmp r4, #2
0x100ccd04 1146 mov r1, r2
0x100ccd06 0cbf ite eq
0x100ccd08 0123 moveq r3, #1
0x100ccd0a 0223 movne r3, #2
0x100ccd0c 8320 movs r0, #0x83
0x100ccd0e 1af063f9 bl #0x100e6fd8
0x100ccd12 2346 mov r3, r4
0x100ccd14 0022 movs r2, #0
0x100ccd16 4146 mov r1, r8
0x100ccd18 4846 mov r0, sb
0x100ccd1a ccf7ebfb bl #0x100994f4
0x100ccd1e 0136 adds r6, #1
0x100ccd20 d1e7 b #0x100cccc6
0x100ccd22 00bf nop 
0x100ccd24 9c26 movs r6, #0x9c
0x100ccd26 2b00 movs r3, r5
0x100ccd28 30f40100 bics r0, r0, #0x810000
0x100ccd2c 851e subs r5, r0, #2
0x100ccd2e 04ff11f4 vqshl.u8 d15, d1, d4
0x100ccd32 0100 movs r1, r0
0x100ccd34 511e subs r1, r2, #1
0x100ccd36 04ff2de9 vmls.i8 d14, d4, d29
0x100ccd3a f047 blx lr
0x100ccd3c 694b ldr r3, [pc, #0x1a4]
0x100ccd3e 8ab0 sub sp, #0x28
0x100ccd40 1422 movs r2, #0x14
0x100ccd42 0021 movs r1, #0
0x100ccd44 0546 mov r5, r0
0x100ccd46 02a8 add r0, sp, #8
0x100ccd48 0024 movs r4, #0
0x100ccd4a 1b68 ldr r3, [r3]
0x100ccd4c 0993 str r3, [sp, #0x24]
0x100ccd4e 4ff00003 mov.w r3, #0
0x100ccd52 eef73bfe bl #0x100bb9cc
0x100ccd56 1423 movs r3, #0x14
0x100ccd58 2246 mov r2, r4
0x100ccd5a 1946 mov r1, r3
0x100ccd5c 02a8 add r0, sp, #8
0x100ccd5e 0794 str r4, [sp, #0x1c]
0x100ccd60 0894 str r4, [sp, #0x20]
0x100ccd62 f1f700ff bl #0x100beb66
0x100ccd66 1020 movs r0, #0x10
0x100ccd68 d3f7befa bl #0x100a02e8
0x100ccd6c 0246 mov r2, r0
0x100ccd6e 28b1 cbz r0, #0x100ccd7c
0x100ccd70 2246 mov r2, r4
0x100ccd72 5d49 ldr r1, [pc, #0x174]
0x100ccd74 5d48 ldr r0, [pc, #0x174]
0x100ccd76 ccf7bdfb bl #0x100994f4
0x100ccd7a 89e0 b #0x100cce90
0x100ccd7c 0190 str r0, [sp, #4]
0x100ccd7e 5c49 ldr r1, [pc, #0x170]
0x100ccd80 1020 movs r0, #0x10
0x100ccd82 d3f761fa bl #0x100a0248
~~~

### 0x100d3902
- r0: 0x13
- r0 task index if small: 19
- r0 inverse copy source: None
- r1: 0xbf2a5
- r1 inverse copy source: 0x100d376c
- r2: None
- r3: None

~~~text
0x100d38cc f0b5 push {r4, r5, r6, r7, lr}
0x100d38ce 0022 movs r2, #0
0x100d38d0 4349 ldr r1, [pc, #0x10c]
0x100d38d2 85b0 sub sp, #0x14
0x100d38d4 0546 mov r5, r0
0x100d38d6 4348 ldr r0, [pc, #0x10c]
0x100d38d8 c5f70cfe bl #0x100994f4
0x100d38dc 1320 movs r0, #0x13
0x100d38de ccf703fd bl #0x100a02e8
0x100d38e2 0246 mov r2, r0
0x100d38e4 50b1 cbz r0, #0x100d38fc
0x100d38e6 0022 movs r2, #0
0x100d38e8 2b7f ldrb r3, [r5, #0x1c]
0x100d38ea 3f49 ldr r1, [pc, #0xfc]
0x100d38ec 3f48 ldr r0, [pc, #0xfc]
0x100d38ee c5f701fe bl #0x100994f4
0x100d38f2 4ff0ff34 mov.w r4, #-1
0x100d38f6 2046 mov r0, r4
0x100d38f8 05b0 add sp, #0x14
0x100d38fa f0bd pop {r4, r5, r6, r7, pc}
0x100d38fc 0190 str r0, [sp, #4]
0x100d38fe 3c49 ldr r1, [pc, #0xf0]
0x100d3900 1320 movs r0, #0x13
0x100d3902 ccf7a1fc bl #0x100a0248
~~~

### 0x100d3f36
- r0: 0x5
- r0 task index if small: 5
- r0 inverse copy source: None
- r1: 0xbfd79
- r1 inverse copy source: 0x100d4240
- r2: 0x4
- r3: None

~~~text
0x100d3eb6 04b0 add sp, #0x10
0x100d3eb8 bde8f081 pop.w {r4, r5, r6, r7, r8, pc}
0x100d3ebc 1fb5 push {r0, r1, r2, r3, r4, lr}
0x100d3ebe 8df80f30 strb.w r3, [sp, #0xf]
0x100d3ec2 06ab add r3, sp, #0x18
0x100d3ec4 0193 str r3, [sp, #4]
0x100d3ec6 0123 movs r3, #1
0x100d3ec8 0093 str r3, [sp]
0x100d3eca 0df10f03 add.w r3, sp, #0xf
0x100d3ece fff71bff bl #0x100d3d08
0x100d3ed2 05b0 add sp, #0x14
0x100d3ed4 5df804fb ldr pc, [sp], #4
0x100d3ed8 1fb5 push {r0, r1, r2, r3, r4, lr}
0x100d3eda 8df80f30 strb.w r3, [sp, #0xf]
0x100d3ede 06ab add r3, sp, #0x18
0x100d3ee0 0193 str r3, [sp, #4]
0x100d3ee2 0123 movs r3, #1
0x100d3ee4 0093 str r3, [sp]
0x100d3ee6 0df10f03 add.w r3, sp, #0xf
0x100d3eea fff755ff bl #0x100d3d98
0x100d3eee 05b0 add sp, #0x14
0x100d3ef0 5df804fb ldr pc, [sp], #4
0x100d3ef4 13b5 push {r0, r1, r4, lr}
0x100d3ef6 0023 movs r3, #0
0x100d3ef8 0121 movs r1, #1
0x100d3efa 1a46 mov r2, r3
0x100d3efc 1848 ldr r0, [pc, #0x60]
0x100d3efe 0191 str r1, [sp, #4]
0x100d3f00 0091 str r1, [sp]
0x100d3f02 e1f7e7fa bl #0x100b54d4
0x100d3f06 174b ldr r3, [pc, #0x5c]
0x100d3f08 1860 str r0, [r3]
0x100d3f0a 48b9 cbnz r0, #0x100d3f20
0x100d3f0c 0422 movs r2, #4
0x100d3f0e 1649 ldr r1, [pc, #0x58]
0x100d3f10 1648 ldr r0, [pc, #0x58]
0x100d3f12 c5f7effa bl #0x100994f4
0x100d3f16 4ff0ff34 mov.w r4, #-1
0x100d3f1a 2046 mov r0, r4
0x100d3f1c 02b0 add sp, #8
0x100d3f1e 10bd pop {r4, pc}
0x100d3f20 0520 movs r0, #5
0x100d3f22 ccf7e1f9 bl #0x100a02e8
0x100d3f26 0246 mov r2, r0
0x100d3f28 18b1 cbz r0, #0x100d3f32
0x100d3f2a 0422 movs r2, #4
0x100d3f2c 0e49 ldr r1, [pc, #0x38]
0x100d3f2e 1048 ldr r0, [pc, #0x40]
0x100d3f30 efe7 b #0x100d3f12
0x100d3f32 0520 movs r0, #5
0x100d3f34 0f49 ldr r1, [pc, #0x3c]
0x100d3f36 ccf787f9 bl #0x100a0248
~~~

### 0x100dca5a
- r0: 0xa
- r0 task index if small: 10
- r0 inverse copy source: None
- r1: 0xc8505
- r1 inverse copy source: 0x100dc9cc
- r2: 0x0
- r3: None

~~~text
0x100dca44 4dae add r6, sp, #0x134
0x100dca46 00ff20f5 vrshl.u8 d15, d16, d0
0x100dca4a 0100 movs r1, r0
0x100dca4c 88ae add r6, sp, #0x220
0x100dca4e 00ff38b5 vqrshl.u8 d11, d24, d0
0x100dca52 0022 movs r2, #0
0x100dca54 0546 mov r5, r0
0x100dca56 1149 ldr r1, [pc, #0x44]
0x100dca58 0a20 movs r0, #0xa
0x100dca5a c3f7f5fb bl #0x100a0248
~~~

## task_create_wrapper_veneer — 23 direct callsites

### 0x1013e5b0
- r0: 0xe
- r0 task index if small: 14
- r0 inverse copy source: None
- r1: 0x1013edc5
- r1 inverse copy source: 0x1013edc4
- r2: None
- r3: None

~~~text
0x1013e530 83f81080 strb.w r8, [r3, #0x10]
0x1013e534 c8f30728 ubfx r8, r8, #8, #8
0x1013e538 83f81180 strb.w r8, [r3, #0x11]
0x1013e53c 0123 movs r3, #1
0x1013e53e 87f82c30 strb.w r3, [r7, #0x2c]
0x1013e542 d4e7 b #0x1013e4ee
0x1013e544 2046 mov r0, r4
0x1013e546 0db0 add sp, #0x34
0x1013e548 bde8f08f pop.w {r4, r5, r6, r7, r8, sb, sl, fp, pc}
0x1013e54c 0c1f subs r4, r1, #4
0x1013e54e 0020 movs r0, #0
0x1013e550 edce ldm r6, {r0, r2, r3, r5, r6, r7}
0x1013e552 0e10 asrs r6, r1, #0x20
0x1013e554 d440 lsrs r4, r2
0x1013e556 0f10 asrs r7, r1, #0x20
0x1013e558 08b5 push {r3, lr}
0x1013e55a 08b9 cbnz r0, #0x1013e560
0x1013e55c 0020 movs r0, #0
0x1013e55e 08bd pop {r3, pc}
0x1013e560 0029 cmp r1, #0
0x1013e562 fbd0 beq #0x1013e55c
0x1013e564 91f90030 ldrsb.w r3, [r1]
0x1013e568 002b cmp r3, #0
0x1013e56a f7d0 beq #0x1013e55c
0x1013e56c fff79afd bl #0x1013e0a4
0x1013e570 0028 cmp r0, #0
0x1013e572 f3d0 beq #0x1013e55c
0x1013e574 90f90000 ldrsb.w r0, [r0]
0x1013e578 0038 subs r0, #0
0x1013e57a 18bf it ne
0x1013e57c 0120 movne r0, #1
0x1013e57e eee7 b #0x1013e55e
0x1013e580 13b5 push {r0, r1, r4, lr}
0x1013e582 0222 movs r2, #2
0x1013e584 2749 ldr r1, [pc, #0x9c]
0x1013e586 0446 mov r4, r0
0x1013e588 2748 ldr r0, [pc, #0x9c]
0x1013e58a 90f075f8 bl #0x101ce678
0x1013e58e 0e20 movs r0, #0xe
0x1013e590 8ff0cafe bl #0x101ce328
0x1013e594 0246 mov r2, r0
0x1013e596 48b1 cbz r0, #0x1013e5ac
0x1013e598 0222 movs r2, #2
0x1013e59a 2249 ldr r1, [pc, #0x88]
0x1013e59c 2348 ldr r0, [pc, #0x8c]
0x1013e59e 90f06bf8 bl #0x101ce678
0x1013e5a2 4ff0ff34 mov.w r4, #-1
0x1013e5a6 2046 mov r0, r4
0x1013e5a8 02b0 add sp, #8
0x1013e5aa 10bd pop {r4, pc}
0x1013e5ac 0e20 movs r0, #0xe
0x1013e5ae 2049 ldr r1, [pc, #0x80]
0x1013e5b0 90f092fb bl #0x101cecd8
~~~

### 0x1014b0bc
- r0: 0x1e
- r0 task index if small: 30
- r0 inverse copy source: None
- r1: 0x1014aed5
- r1 inverse copy source: 0x1014aed4
- r2: None
- r3: None

~~~text
0x1014b03c e278 ldrb r2, [r4, #3]
0x1014b03e 43ea0263 orr.w r3, r3, r2, lsl #24
0x1014b042 5a1e subs r2, r3, #1
0x1014b044 1c2a cmp r2, #0x1c
0x1014b046 06d9 bls #0x1014b056
0x1014b048 0122 movs r2, #1
0x1014b04a 3946 mov r1, r7
0x1014b04c 4046 mov r0, r8
0x1014b04e 83f013fb bl #0x101ce678
0x1014b052 0834 adds r4, #8
0x1014b054 e7e7 b #0x1014b026
0x1014b056 6179 ldrb r1, [r4, #5]
0x1014b058 2379 ldrb r3, [r4, #4]
0x1014b05a 43ea0123 orr.w r3, r3, r1, lsl #8
0x1014b05e a179 ldrb r1, [r4, #6]
0x1014b060 43ea0143 orr.w r3, r3, r1, lsl #16
0x1014b064 e179 ldrb r1, [r4, #7]
0x1014b066 43ea0163 orr.w r3, r3, r1, lsl #24
0x1014b06a 46f82230 str.w r3, [r6, r2, lsl #2]
0x1014b06e f0e7 b #0x1014b052
0x1014b070 f4bc pop {r2, r4, r5, r6, r7}
0x1014b072 2a00 movs r2, r5
0x1014b074 11f50100 adds.w r0, r1, #0x810000
0x1014b078 b82d cmp r5, #0xb8
0x1014b07a 01ff30b5 vqrshl.u8 d11, d16, d1
0x1014b07e 354b ldr r3, [pc, #0xd4]
0x1014b080 bdb0 sub sp, #0xf4
0x1014b082 0546 mov r5, r0
0x1014b084 1e20 movs r0, #0x1e
0x1014b086 1b68 ldr r3, [r3]
0x1014b088 3b93 str r3, [sp, #0xec]
0x1014b08a 4ff00003 mov.w r3, #0
0x1014b08e 83f04bf9 bl #0x101ce328
0x1014b092 0246 mov r2, r0
0x1014b094 80b1 cbz r0, #0x1014b0b8
0x1014b096 0122 movs r2, #1
0x1014b098 2b7f ldrb r3, [r5, #0x1c]
0x1014b09a 2f49 ldr r1, [pc, #0xbc]
0x1014b09c 2f48 ldr r0, [pc, #0xbc]
0x1014b09e 83f0ebfa bl #0x101ce678
0x1014b0a2 4ff0ff34 mov.w r4, #-1
0x1014b0a6 2b4b ldr r3, [pc, #0xac]
0x1014b0a8 1a68 ldr r2, [r3]
0x1014b0aa 3b9b ldr r3, [sp, #0xec]
0x1014b0ac 5a40 eors r2, r3
0x1014b0ae 4ff00003 mov.w r3, #0
0x1014b0b2 4bd0 beq #0x1014b14c
0x1014b0b4 83f0b8fd bl #0x101cec28
0x1014b0b8 1e20 movs r0, #0x1e
0x1014b0ba 2949 ldr r1, [pc, #0xa4]
0x1014b0bc 83f00cfe bl #0x101cecd8
~~~

### 0x1014d27a
- r0: 0xc
- r0 task index if small: 12
- r0 inverse copy source: None
- r1: 0x1014d831
- r1 inverse copy source: 0x1014d830
- r2: None
- r3: None

~~~text
0x1014d248 b94b ldr r3, [pc, #0x2e4]
0x1014d24a 01ff0022 vhsub.u8 d2, d1, d0
0x1014d24e 38b5 push {r3, r4, r5, lr}
0x1014d250 144b ldr r3, [pc, #0x50]
0x1014d252 0546 mov r5, r0
0x1014d254 1a70 strb r2, [r3]
0x1014d256 03f0d3f8 bl #0x10150400
0x1014d25a 0c20 movs r0, #0xc
0x1014d25c 81f064f8 bl #0x101ce328
0x1014d260 0246 mov r2, r0
0x1014d262 40b1 cbz r0, #0x1014d276
0x1014d264 0122 movs r2, #1
0x1014d266 1049 ldr r1, [pc, #0x40]
0x1014d268 1048 ldr r0, [pc, #0x40]
0x1014d26a 81f005fa bl #0x101ce678
0x1014d26e 4ff0ff34 mov.w r4, #-1
0x1014d272 2046 mov r0, r4
0x1014d274 38bd pop {r3, r4, r5, pc}
0x1014d276 0c20 movs r0, #0xc
0x1014d278 0d49 ldr r1, [pc, #0x34]
0x1014d27a 81f02dfd bl #0x101cecd8
~~~

### 0x1015043c
- r0: 0x29
- r0 task index if small: 41
- r0 inverse copy source: None
- r1: 0x101502e1
- r1 inverse copy source: 0x101502e0
- r2: None
- r3: None

~~~text
0x101503bc 2920 movs r0, #0x29
0x101503be 0495 str r5, [sp, #0x10]
0x101503c0 adf80e40 strh.w r4, [sp, #0xe]
0x101503c4 7ef0d0f9 bl #0x101ce768
0x101503c8 0028 cmp r0, #0
0x101503ca cdd0 beq #0x10150368
0x101503cc 2846 mov r0, r5
0x101503ce 7ef0c3fa bl #0x101ce958
0x101503d2 0122 movs r2, #1
0x101503d4 0749 ldr r1, [pc, #0x1c]
0x101503d6 0948 ldr r0, [pc, #0x24]
0x101503d8 7ef04ef9 bl #0x101ce678
0x101503dc c2e7 b #0x10150364
0x101503de 06b0 add sp, #0x18
0x101503e0 70bd pop {r4, r5, r6, pc}
0x101503e2 00bf nop 
0x101503e4 0c1f subs r4, r1, #4
0x101503e6 0020 movs r0, #0
0x101503e8 0c7d ldrb r4, [r1, #0x14]
0x101503ea 01ff11f5 vqrshl.u8 d15, d1, d1
0x101503ee 0100 movs r1, r0
0x101503f0 3c7d ldrb r4, [r7, #0x14]
0x101503f2 01ff10f5 vqrshl.u8 d15, d0, d1
0x101503f6 0100 movs r1, r0
0x101503f8 6c7d ldrb r4, [r5, #0x15]
0x101503fa 01ff957d vmul.f32 d7, d17, d5
0x101503fe 01ff00b5 vrshl.u8 d11, d0, d1
0x10150402 1f4b ldr r3, [pc, #0x7c]
0x10150404 89b0 sub sp, #0x24
0x10150406 2920 movs r0, #0x29
0x10150408 1b68 ldr r3, [r3]
0x1015040a 0793 str r3, [sp, #0x1c]
0x1015040c 4ff00003 mov.w r3, #0
0x10150410 7df08aff bl #0x101ce328
0x10150414 0246 mov r2, r0
0x10150416 78b1 cbz r0, #0x10150438
0x10150418 0122 movs r2, #1
0x1015041a 1a49 ldr r1, [pc, #0x68]
0x1015041c 1a48 ldr r0, [pc, #0x68]
0x1015041e 7ef02bf9 bl #0x101ce678
0x10150422 4ff0ff30 mov.w r0, #-1
0x10150426 164b ldr r3, [pc, #0x58]
0x10150428 1a68 ldr r2, [r3]
0x1015042a 079b ldr r3, [sp, #0x1c]
0x1015042c 5a40 eors r2, r3
0x1015042e 4ff00003 mov.w r3, #0
0x10150432 22d0 beq #0x1015047a
0x10150434 7ef0f8fb bl #0x101cec28
0x10150438 2920 movs r0, #0x29
0x1015043a 1449 ldr r1, [pc, #0x50]
0x1015043c 7ef04cfc bl #0x101cecd8
~~~

### 0x10163928
- r0: 0x26
- r0 task index if small: 38
- r0 inverse copy source: None
- r1: 0x10164061
- r1 inverse copy source: 0x10164060
- r2: None
- r3: None

~~~text
0x101638a8 1821 movs r1, #0x18
0x101638aa 019b ldr r3, [sp, #4]
0x101638ac 04a8 add r0, sp, #0x10
0x101638ae 6af0fbfe bl #0x101ce6a8
0x101638b2 68b1 cbz r0, #0x101638d0
0x101638b4 0122 movs r2, #1
0x101638b6 0d49 ldr r1, [pc, #0x34]
0x101638b8 0d48 ldr r0, [pc, #0x34]
0x101638ba 6af0ddfe bl #0x101ce678
0x101638be 0a4b ldr r3, [pc, #0x28]
0x101638c0 1a68 ldr r2, [r3]
0x101638c2 0d9b ldr r3, [sp, #0x34]
0x101638c4 5a40 eors r2, r3
0x101638c6 4ff00003 mov.w r3, #0
0x101638ca 0bd0 beq #0x101638e4
0x101638cc 6bf0acf9 bl #0x101cec28
0x101638d0 2520 movs r0, #0x25
0x101638d2 02a9 add r1, sp, #8
0x101638d4 6af048ff bl #0x101ce768
0x101638d8 0028 cmp r0, #0
0x101638da f0d0 beq #0x101638be
0x101638dc 0122 movs r2, #1
0x101638de 0349 ldr r1, [pc, #0xc]
0x101638e0 0448 ldr r0, [pc, #0x10]
0x101638e2 eae7 b #0x101638ba
0x101638e4 0fb0 add sp, #0x3c
0x101638e6 30bd pop {r4, r5, pc}
0x101638e8 0c1f subs r4, r1, #4
0x101638ea 0020 movs r0, #0
0x101638ec 10f50100 adds.w r0, r0, #0x810000
0x101638f0 87b4 push {r0, r1, r2, r7}
0x101638f2 02ffadb4 vshl.u8 d11, d29, d18
0x101638f6 02ff0148 vsub.i8 d4, d2, d1
0x101638fa 6af059bf b.w #0x101ce7b0
0x101638fe 00bf nop 
0x10163900 2c0e lsrs r4, r5, #0x18
0x10163902 2a00 movs r2, r5
0x10163904 38b5 push {r3, r4, r5, lr}
0x10163906 0546 mov r5, r0
0x10163908 2620 movs r0, #0x26
0x1016390a 6af00dfd bl #0x101ce328
0x1016390e 0246 mov r2, r0
0x10163910 40b1 cbz r0, #0x10163924
0x10163912 0122 movs r2, #1
0x10163914 0e49 ldr r1, [pc, #0x38]
0x10163916 0f48 ldr r0, [pc, #0x3c]
0x10163918 6af0aefe bl #0x101ce678
0x1016391c 4ff0ff34 mov.w r4, #-1
0x10163920 2046 mov r0, r4
0x10163922 38bd pop {r3, r4, r5, pc}
0x10163924 2620 movs r0, #0x26
0x10163926 0c49 ldr r1, [pc, #0x30]
0x10163928 6bf0d6f9 bl #0x101cecd8
~~~

### 0x10164d82
- r0: 0x28
- r0 task index if small: 40
- r0 inverse copy source: None
- r1: 0x10164dc5
- r1 inverse copy source: 0x10164dc4
- r2: None
- r3: None

~~~text
0x10164d02 1349 ldr r1, [pc, #0x4c]
0x10164d04 1348 ldr r0, [pc, #0x4c]
0x10164d06 69f0b7fc bl #0x101ce678
0x10164d0a 0e4b ldr r3, [pc, #0x38]
0x10164d0c 1a68 ldr r2, [r3]
0x10164d0e 059b ldr r3, [sp, #0x14]
0x10164d10 5a40 eors r2, r3
0x10164d12 4ff00003 mov.w r3, #0
0x10164d16 11d0 beq #0x10164d3c
0x10164d18 69f086ff bl #0x101cec28
0x10164d1c e8f7c0fd bl #0x1014d8a0
0x10164d20 0623 movs r3, #6
0x10164d22 48f25212 movw r2, #0x8152
0x10164d26 0093 str r3, [sp]
0x10164d28 0321 movs r1, #3
0x10164d2a 03ab add r3, sp, #0xc
0x10164d2c e8f7fef9 bl #0x1014d12c
0x10164d30 0028 cmp r0, #0
0x10164d32 ead0 beq #0x10164d0a
0x10164d34 0122 movs r2, #1
0x10164d36 0649 ldr r1, [pc, #0x18]
0x10164d38 0748 ldr r0, [pc, #0x1c]
0x10164d3a e4e7 b #0x10164d06
0x10164d3c 07b0 add sp, #0x1c
0x10164d3e 5df804fb ldr pc, [sp], #4
0x10164d42 00bf nop 
0x10164d44 0c1f subs r4, r1, #4
0x10164d46 0020 movs r0, #0
0x10164d48 40f50100 adc r0, r0, #0x810000
0x10164d4c fbc6 stm r6!, {r0, r1, r3, r4, r5, r6, r7}
0x10164d4e 02ff10f5 vqrshl.u8 d15, d0, d2
0x10164d52 0100 movs r1, r0
0x10164d54 29c7 stm r7!, {r0, r3, r5}
0x10164d56 02ff5ec7 vaba.u8 q6, q1, q7
0x10164d5a 02ff38b5 vqrshl.u8 d11, d24, d2
0x10164d5e 0546 mov r5, r0
0x10164d60 2820 movs r0, #0x28
0x10164d62 69f0e1fa bl #0x101ce328
0x10164d66 0246 mov r2, r0
0x10164d68 48b1 cbz r0, #0x10164d7e
0x10164d6a 0122 movs r2, #1
0x10164d6c 2b7f ldrb r3, [r5, #0x1c]
0x10164d6e 0f49 ldr r1, [pc, #0x3c]
0x10164d70 0f48 ldr r0, [pc, #0x3c]
0x10164d72 69f081fc bl #0x101ce678
0x10164d76 4ff0ff34 mov.w r4, #-1
0x10164d7a 2046 mov r0, r4
0x10164d7c 38bd pop {r3, r4, r5, pc}
0x10164d7e 2820 movs r0, #0x28
0x10164d80 0c49 ldr r1, [pc, #0x30]
0x10164d82 69f0a9ff bl #0x101cecd8
~~~

### 0x1016a54a
- r0: 0x27
- r0 task index if small: 39
- r0 inverse copy source: None
- r1: 0x101698e1
- r1 inverse copy source: 0x101698e0
- r2: None
- r3: None

~~~text
0x1016a51e 0100 movs r1, r0
0x1016a520 e214 asrs r2, r4, #0x13
0x1016a522 03ff37b5 vqrshl.u8 d11, d23, d3
0x1016a526 0546 mov r5, r0
0x1016a528 2720 movs r0, #0x27
0x1016a52a 63f0fdfe bl #0x101ce328
0x1016a52e 0246 mov r2, r0
0x1016a530 48b1 cbz r0, #0x1016a546
0x1016a532 0122 movs r2, #1
0x1016a534 1c49 ldr r1, [pc, #0x70]
0x1016a536 1d48 ldr r0, [pc, #0x74]
0x1016a538 64f09ef8 bl #0x101ce678
0x1016a53c 4ff0ff34 mov.w r4, #-1
0x1016a540 2046 mov r0, r4
0x1016a542 03b0 add sp, #0xc
0x1016a544 30bd pop {r4, r5, pc}
0x1016a546 2720 movs r0, #0x27
0x1016a548 1949 ldr r1, [pc, #0x64]
0x1016a54a 64f0c5fb bl #0x101cecd8
~~~

### 0x101712e6
- r0: 0xb
- r0 task index if small: 11
- r0 inverse copy source: None
- r1: 0x1017170d
- r1 inverse copy source: 0x1017170c
- r2: 0x0
- r3: None

~~~text
0x1017128e 0e10 asrs r6, r1, #0x20
0x10171290 ee6b ldr r6, [r5, #0x3c]
0x10171292 03ff30f4 vqshl.u8 d15, d16, d3
0x10171296 0100 movs r1, r0
0x10171298 4ff40073 mov.w r3, #0x200
0x1017129c 07b5 push {r0, r1, r2, lr}
0x1017129e 0022 movs r2, #0
0x101712a0 3349 ldr r1, [pc, #0xcc]
0x101712a2 3448 ldr r0, [pc, #0xd0]
0x101712a4 0093 str r3, [sp]
0x101712a6 4ff47073 mov.w r3, #0x3c0
0x101712aa 5df0e5f9 bl #0x101ce678
0x101712ae fcf78bfc bl #0x1016dbc8
0x101712b2 0246 mov r2, r0
0x101712b4 38b9 cbnz r0, #0x101712c6
0x101712b6 3049 ldr r1, [pc, #0xc0]
0x101712b8 3048 ldr r0, [pc, #0xc0]
0x101712ba 5df0ddf9 bl #0x101ce678
0x101712be 0020 movs r0, #0
0x101712c0 03b0 add sp, #0xc
0x101712c2 5df804fb ldr pc, [sp], #4
0x101712c6 2e48 ldr r0, [pc, #0xb8]
0x101712c8 2e49 ldr r1, [pc, #0xb8]
0x101712ca fcf73df8 bl #0x1016d348
0x101712ce 0b20 movs r0, #0xb
0x101712d0 5df02af8 bl #0x101ce328
0x101712d4 20b1 cbz r0, #0x101712e0
0x101712d6 0022 movs r2, #0
0x101712d8 2b49 ldr r1, [pc, #0xac]
0x101712da 2c48 ldr r0, [pc, #0xb0]
0x101712dc 5df0ccf9 bl #0x101ce678
0x101712e0 0022 movs r2, #0
0x101712e2 0b20 movs r0, #0xb
0x101712e4 2a49 ldr r1, [pc, #0xa8]
0x101712e6 5df0f7fc bl #0x101cecd8
~~~

### 0x101760f8
- r0: 0x8
- r0 task index if small: 8
- r0 inverse copy source: None
- r1: 0x10178761
- r1 inverse copy source: 0x10178760
- r2: 0x1
- r3: None

~~~text
0x10176078 04f090ff bl #0x1017af9c
0x1017607c 8948 ldr r0, [pc, #0x224]
0x1017607e 03f027fd bl #0x10179ad0
0x10176082 d7f737fd bl #0x1014daf4
0x10176086 0446 mov r4, r0
0x10176088 58f032fc bl #0x101ce8f0
0x1017608c 81b2 uxth r1, r0
0x1017608e 2046 mov r0, r4
0x10176090 d0f7bef9 bl #0x10146410
0x10176094 58f0f4f8 bl #0x101ce280
0x10176098 0446 mov r4, r0
0x1017609a 80b1 cbz r0, #0x101760be
0x1017609c 0122 movs r2, #1
0x1017609e 8249 ldr r1, [pc, #0x208]
0x101760a0 8248 ldr r0, [pc, #0x208]
0x101760a2 58f0e9fa bl #0x101ce678
0x101760a6 4ff0ff30 mov.w r0, #-1
0x101760aa 7d4b ldr r3, [pc, #0x1f4]
0x101760ac 1a68 ldr r2, [r3]
0x101760ae 0f9b ldr r3, [sp, #0x3c]
0x101760b0 5a40 eors r2, r3
0x101760b2 4ff00003 mov.w r3, #0
0x101760b6 00f0f080 beq.w #0x1017629a
0x101760ba 58f0b5fd bl #0x101cec28
0x101760be 0321 movs r1, #3
0x101760c0 0120 movs r0, #1
0x101760c2 58f039fc bl #0x101ce938
0x101760c6 0221 movs r1, #2
0x101760c8 2046 mov r0, r4
0x101760ca 58f035fc bl #0x101ce938
0x101760ce 0120 movs r0, #1
0x101760d0 58f0e2f8 bl #0x101ce298
0x101760d4 764b ldr r3, [pc, #0x1d8]
0x101760d6 1870 strb r0, [r3]
0x101760d8 2046 mov r0, r4
0x101760da 58f0ddf8 bl #0x101ce298
0x101760de 754b ldr r3, [pc, #0x1d4]
0x101760e0 1870 strb r0, [r3]
0x101760e2 0820 movs r0, #8
0x101760e4 58f020f9 bl #0x101ce328
0x101760e8 0246 mov r2, r0
0x101760ea 18b1 cbz r0, #0x101760f4
0x101760ec 0122 movs r2, #1
0x101760ee 6e49 ldr r1, [pc, #0x1b8]
0x101760f0 7148 ldr r0, [pc, #0x1c4]
0x101760f2 d6e7 b #0x101760a2
0x101760f4 0820 movs r0, #8
0x101760f6 7149 ldr r1, [pc, #0x1c4]
0x101760f8 58f0eefd bl #0x101cecd8
~~~

### 0x10179b3e
- r0: 0x7
- r0 task index if small: 7
- r0 inverse copy source: None
- r1: 0x10179975
- r1 inverse copy source: 0x10179974
- r2: None
- r3: None

~~~text
0x10179ac0 1c0c lsrs r4, r3, #0x10
0x10179ac2 2b00 movs r3, r5
0x10179ac4 0a04 lsls r2, r1, #0x10
0x10179ac6 7f04 lsls r7, r7, #0x11
0x10179ac8 0001 lsls r0, r0, #4
0x10179aca 86a0 adr r0, #0x218
0x10179acc f5c4 stm r4!, {r0, r2, r4, r5, r6, r7}
0x10179ace 03ff28b1 vrhadd.u8 d11, d3, d24
0x10179ad2 044a ldr r2, [pc, #0x10]
0x10179ad4 1368 ldr r3, [r2]
0x10179ad6 13b9 cbnz r3, #0x10179ade
0x10179ad8 1060 str r0, [r2]
0x10179ada 1846 mov r0, r3
0x10179adc 7047 bx lr
0x10179ade 0920 movs r0, #9
0x10179ae0 7047 bx lr
0x10179ae2 00bf nop 
0x10179ae4 180c lsrs r0, r3, #0x10
0x10179ae6 2b00 movs r3, r5
0x10179ae8 0c23 movs r3, #0xc
0x10179aea 07b5 push {r0, r1, r2, lr}
0x10179aec 0246 mov r2, r0
0x10179aee 1946 mov r1, r3
0x10179af0 0848 ldr r0, [pc, #0x20]
0x10179af2 54f0d9fd bl #0x101ce6a8
0x10179af6 48b1 cbz r0, #0x10179b0c
0x10179af8 4ff48473 mov.w r3, #0x108
0x10179afc 0122 movs r2, #1
0x10179afe 0093 str r3, [sp]
0x10179b00 0549 ldr r1, [pc, #0x14]
0x10179b02 0346 mov r3, r0
0x10179b04 0548 ldr r0, [pc, #0x14]
0x10179b06 54f0b7fd bl #0x101ce678
0x10179b0a 0120 movs r0, #1
0x10179b0c 03b0 add sp, #0xc
0x10179b0e 5df804fb ldr pc, [sp], #4
0x10179b12 00bf nop 
0x10179b14 1c0c lsrs r4, r3, #0x10
0x10179b16 2b00 movs r3, r5
0x10179b18 12f50100 adds.w r0, r2, #0x810000
0x10179b1c 19c5 stm r5!, {r0, r3, r4}
0x10179b1e 03ff0720 vhadd.u8 d2, d3, d7
0x10179b22 10b5 push {r4, lr}
0x10179b24 54f000fc bl #0x101ce328
0x10179b28 0246 mov r2, r0
0x10179b2a 30b1 cbz r0, #0x10179b3a
0x10179b2c 0122 movs r2, #1
0x10179b2e 0b49 ldr r1, [pc, #0x2c]
0x10179b30 0b48 ldr r0, [pc, #0x2c]
0x10179b32 54f0a1fd bl #0x101ce678
0x10179b36 0120 movs r0, #1
0x10179b38 10bd pop {r4, pc}
0x10179b3a 0720 movs r0, #7
0x10179b3c 0949 ldr r1, [pc, #0x24]
0x10179b3e 55f0cbf8 bl #0x101cecd8
~~~

### 0x1017d14a
- r0: 0x2c
- r0 task index if small: 44
- r0 inverse copy source: None
- r1: 0x1017cf45
- r1 inverse copy source: 0x1017cf44
- r2: None
- r3: None

~~~text
0x1017d124 fddb blt #0x1017d122
0x1017d126 03ff2c20 vhadd.u8 d2, d3, d28
0x1017d12a 10b5 push {r4, lr}
0x1017d12c 51f0fcf8 bl #0x101ce328
0x1017d130 0246 mov r2, r0
0x1017d132 40b1 cbz r0, #0x1017d146
0x1017d134 0122 movs r2, #1
0x1017d136 1749 ldr r1, [pc, #0x5c]
0x1017d138 1748 ldr r0, [pc, #0x5c]
0x1017d13a 51f09dfa bl #0x101ce678
0x1017d13e 4ff0ff34 mov.w r4, #-1
0x1017d142 2046 mov r0, r4
0x1017d144 10bd pop {r4, pc}
0x1017d146 2c20 movs r0, #0x2c
0x1017d148 1449 ldr r1, [pc, #0x50]
0x1017d14a 51f0c5fd bl #0x101cecd8
~~~

### 0x1017d29c
- r0: 0x2f
- r0 task index if small: 47
- r0 inverse copy source: None
- r1: 0x1017d1bd
- r1 inverse copy source: 0x1017d1bc
- r2: None
- r3: None

~~~text
0x1017d274 c1dd ble #0x1017d1fa
0x1017d276 03ff31f5 vqrshl.u8 d15, d17, d3
0x1017d27a 0100 movs r1, r0
0x1017d27c 2f20 movs r0, #0x2f
0x1017d27e 08b5 push {r3, lr}
0x1017d280 51f052f8 bl #0x101ce328
0x1017d284 0246 mov r2, r0
0x1017d286 38b1 cbz r0, #0x1017d298
0x1017d288 0122 movs r2, #1
0x1017d28a 0a49 ldr r1, [pc, #0x28]
0x1017d28c 0a48 ldr r0, [pc, #0x28]
0x1017d28e 51f0f3f9 bl #0x101ce678
0x1017d292 4ff0ff30 mov.w r0, #-1
0x1017d296 08bd pop {r3, pc}
0x1017d298 2f20 movs r0, #0x2f
0x1017d29a 0849 ldr r1, [pc, #0x20]
0x1017d29c 51f01cfd bl #0x101cecd8
~~~

### 0x10180a86
- r0: 0x2d
- r0 task index if small: 45
- r0 inverse copy source: None
- r1: 0x101808bd
- r1 inverse copy source: 0x101808bc
- r2: None
- r3: None

~~~text
0x10180a12 03ff00b5 vrshl.u8 d11, d0, d3
0x10180a16 0d4b ldr r3, [pc, #0x34]
0x10180a18 8db0 sub sp, #0x34
0x10180a1a 1b68 ldr r3, [r3]
0x10180a1c 0b93 str r3, [sp, #0x2c]
0x10180a1e 4ff00003 mov.w r3, #0
0x10180a22 cde90212 strd r1, r2, [sp, #8]
0x10180a26 8df80000 strb.w r0, [sp]
0x10180a2a 6946 mov r1, sp
0x10180a2c 2d20 movs r0, #0x2d
0x10180a2e 4df09bfe bl #0x101ce768
0x10180a32 064b ldr r3, [pc, #0x18]
0x10180a34 1a68 ldr r2, [r3]
0x10180a36 0b9b ldr r3, [sp, #0x2c]
0x10180a38 5a40 eors r2, r3
0x10180a3a 4ff00003 mov.w r3, #0
0x10180a3e 01d0 beq #0x10180a44
0x10180a40 4ef0f2f8 bl #0x101cec28
0x10180a44 0db0 add sp, #0x34
0x10180a46 5df804fb ldr pc, [sp], #4
0x10180a4a 00bf nop 
0x10180a4c 0c1f subs r4, r1, #4
0x10180a4e 0020 movs r0, #0
0x10180a50 42f21072 movw r2, #0x2710
0x10180a54 024b ldr r3, [pc, #8]
0x10180a56 9042 cmp r0, r2
0x10180a58 2cbf ite hs
0x10180a5a 1860 strhs r0, [r3]
0x10180a5c 1a60 strlo r2, [r3]
0x10180a5e 7047 bx lr
0x10180a60 dc19 adds r4, r3, r7
0x10180a62 2a00 movs r2, r5
0x10180a64 2d20 movs r0, #0x2d
0x10180a66 10b5 push {r4, lr}
0x10180a68 4df05efc bl #0x101ce328
0x10180a6c 0246 mov r2, r0
0x10180a6e 40b1 cbz r0, #0x10180a82
0x10180a70 0622 movs r2, #6
0x10180a72 0e49 ldr r1, [pc, #0x38]
0x10180a74 0e48 ldr r0, [pc, #0x38]
0x10180a76 4df0fffd bl #0x101ce678
0x10180a7a 4ff0ff34 mov.w r4, #-1
0x10180a7e 2046 mov r0, r4
0x10180a80 10bd pop {r4, pc}
0x10180a82 2d20 movs r0, #0x2d
0x10180a84 0b49 ldr r1, [pc, #0x2c]
0x10180a86 4ef027f9 bl #0x101cecd8
~~~

### 0x10180f8e
- r0: 0x2e
- r0 task index if small: 46
- r0 inverse copy source: None
- r1: 0x10180e91
- r1 inverse copy source: 0x10180e90
- r2: None
- r3: None

~~~text
0x10180f26 03ff11fa vpmin.u8 d15, d3, d1
0x10180f2a 0100 movs r1, r0
0x10180f2c 82fd03ff stc2 p15, c15, [r2, #0xc]
0x10180f30 00b5 push {lr}
0x10180f32 0d4b ldr r3, [pc, #0x34]
0x10180f34 8db0 sub sp, #0x34
0x10180f36 1b68 ldr r3, [r3]
0x10180f38 0b93 str r3, [sp, #0x2c]
0x10180f3a 4ff00003 mov.w r3, #0
0x10180f3e cde90212 strd r1, r2, [sp, #8]
0x10180f42 8df80000 strb.w r0, [sp]
0x10180f46 6946 mov r1, sp
0x10180f48 2e20 movs r0, #0x2e
0x10180f4a 4df00dfc bl #0x101ce768
0x10180f4e 064b ldr r3, [pc, #0x18]
0x10180f50 1a68 ldr r2, [r3]
0x10180f52 0b9b ldr r3, [sp, #0x2c]
0x10180f54 5a40 eors r2, r3
0x10180f56 4ff00003 mov.w r3, #0
0x10180f5a 01d0 beq #0x10180f60
0x10180f5c 4df064fe bl #0x101cec28
0x10180f60 0db0 add sp, #0x34
0x10180f62 5df804fb ldr pc, [sp], #4
0x10180f66 00bf nop 
0x10180f68 0c1f subs r4, r1, #4
0x10180f6a 0020 movs r0, #0
0x10180f6c 2e20 movs r0, #0x2e
0x10180f6e 10b5 push {r4, lr}
0x10180f70 4df0daf9 bl #0x101ce328
0x10180f74 0246 mov r2, r0
0x10180f76 40b1 cbz r0, #0x10180f8a
0x10180f78 0622 movs r2, #6
0x10180f7a 0e49 ldr r1, [pc, #0x38]
0x10180f7c 0e48 ldr r0, [pc, #0x38]
0x10180f7e 4df07bfb bl #0x101ce678
0x10180f82 4ff0ff34 mov.w r4, #-1
0x10180f86 2046 mov r0, r4
0x10180f88 10bd pop {r4, pc}
0x10180f8a 2e20 movs r0, #0x2e
0x10180f8c 0b49 ldr r1, [pc, #0x2c]
0x10180f8e 4df0a3fe bl #0x101cecd8
~~~

### 0x10187c68
- r0: 0xf
- r0 task index if small: 15
- r0 inverse copy source: None
- r1: 0x101885c5
- r1 inverse copy source: 0x101885c4
- r2: None
- r3: None

~~~text
0x10187be8 46f026fb bl #0x101ce238
0x10187bec 0130 adds r0, #1
0x10187bee 04d1 bne #0x10187bfa
0x10187bf0 3246 mov r2, r6
0x10187bf2 3949 ldr r1, [pc, #0xe4]
0x10187bf4 4248 ldr r0, [pc, #0x108]
0x10187bf6 46f03ffd bl #0x101ce678
0x10187bfa 2046 mov r0, r4
0x10187bfc 46f0acfe bl #0x101ce958
0x10187c00 0320 movs r0, #3
0x10187c02 46f04dfc bl #0x101ce4a0
0x10187c06 0446 mov r4, r0
0x10187c08 30b9 cbnz r0, #0x10187c18
0x10187c0a 0246 mov r2, r0
0x10187c0c 3249 ldr r1, [pc, #0xc8]
0x10187c0e 3d48 ldr r0, [pc, #0xf4]
0x10187c10 aee7 b #0x10187b70
0x10187c12 3149 ldr r1, [pc, #0xc4]
0x10187c14 3c48 ldr r0, [pc, #0xf0]
0x10187c16 eee7 b #0x10187bf6
0x10187c18 0323 movs r3, #3
0x10187c1a 0022 movs r2, #0
0x10187c1c 1946 mov r1, r3
0x10187c1e 46f0d3fc bl #0x101ce5c8
0x10187c22 0322 movs r2, #3
0x10187c24 2046 mov r0, r4
0x10187c26 2f4b ldr r3, [pc, #0xbc]
0x10187c28 05a9 add r1, sp, #0x14
0x10187c2a fff745ff bl #0x10187ab8
0x10187c2e 9df81420 ldrb.w r2, [sp, #0x14]
0x10187c32 9ab1 cbz r2, #0x10187c5c
0x10187c34 2146 mov r1, r4
0x10187c36 2846 mov r0, r5
0x10187c38 46f0fefa bl #0x101ce238
0x10187c3c 0130 adds r0, #1
0x10187c3e 04d1 bne #0x10187c4a
0x10187c40 0022 movs r2, #0
0x10187c42 2549 ldr r1, [pc, #0x94]
0x10187c44 3148 ldr r0, [pc, #0xc4]
0x10187c46 46f017fd bl #0x101ce678
0x10187c4a 2046 mov r0, r4
0x10187c4c 46f084fe bl #0x101ce958
0x10187c50 0022 movs r2, #0
0x10187c52 2f49 ldr r1, [pc, #0xbc]
0x10187c54 2f48 ldr r0, [pc, #0xbc]
0x10187c56 46f00ffd bl #0x101ce678
0x10187c5a 91e7 b #0x10187b80
0x10187c5c 1e49 ldr r1, [pc, #0x78]
0x10187c5e 2e48 ldr r0, [pc, #0xb8]
0x10187c60 f1e7 b #0x10187c46
0x10187c62 0390 str r0, [sp, #0xc]
0x10187c64 2d49 ldr r1, [pc, #0xb4]
0x10187c66 0f20 movs r0, #0xf
0x10187c68 47f036f8 bl #0x101cecd8
~~~

### 0x1018a9f8
- r0: 0x25
- r0 task index if small: 37
- r0 inverse copy source: None
- r1: 0x1018aba9
- r1 inverse copy source: 0x1018aba8
- r2: None
- r3: None

~~~text
0x1018a9a4 70b5 push {r4, r5, r6, lr}
0x1018a9a6 0024 movs r4, #0
0x1018a9a8 8cb0 sub sp, #0x30
0x1018a9aa 324b ldr r3, [pc, #0xc8]
0x1018a9ac 1422 movs r2, #0x14
0x1018a9ae 0021 movs r1, #0
0x1018a9b0 0546 mov r5, r0
0x1018a9b2 04a8 add r0, sp, #0x10
0x1018a9b4 1b68 ldr r3, [r3]
0x1018a9b6 0b93 str r3, [sp, #0x2c]
0x1018a9b8 4ff00003 mov.w r3, #0
0x1018a9bc 43f00cfe bl #0x101ce5d8
0x1018a9c0 2520 movs r0, #0x25
0x1018a9c2 0994 str r4, [sp, #0x24]
0x1018a9c4 0a94 str r4, [sp, #0x28]
0x1018a9c6 0394 str r4, [sp, #0xc]
0x1018a9c8 43f0aefc bl #0x101ce328
0x1018a9cc 0246 mov r2, r0
0x1018a9ce 80b1 cbz r0, #0x1018a9f2
0x1018a9d0 2246 mov r2, r4
0x1018a9d2 2b7f ldrb r3, [r5, #0x1c]
0x1018a9d4 2849 ldr r1, [pc, #0xa0]
0x1018a9d6 2948 ldr r0, [pc, #0xa4]
0x1018a9d8 43f04efe bl #0x101ce678
0x1018a9dc 4ff0ff34 mov.w r4, #-1
0x1018a9e0 244b ldr r3, [pc, #0x90]
0x1018a9e2 1a68 ldr r2, [r3]
0x1018a9e4 0b9b ldr r3, [sp, #0x2c]
0x1018a9e6 5a40 eors r2, r3
0x1018a9e8 4ff00003 mov.w r3, #0
0x1018a9ec 3fd0 beq #0x1018aa6e
0x1018a9ee 44f01bf9 bl #0x101cec28
0x1018a9f2 0190 str r0, [sp, #4]
0x1018a9f4 2249 ldr r1, [pc, #0x88]
0x1018a9f6 2520 movs r0, #0x25
0x1018a9f8 44f06ef9 bl #0x101cecd8
~~~

### 0x1018b842
- r0: 0x4
- r0 task index if small: 4
- r0 inverse copy source: None
- r1: 0x1018b5cd
- r1 inverse copy source: 0x1018b5cc
- r2: 0x0
- r3: None

~~~text
0x1018b820 227b ldrb r2, [r4, #0xc]
0x1018b822 04ff30b5 vqrshl.u8 d11, d16, d4
0x1018b826 424b ldr r3, [pc, #0x108]
0x1018b828 89b0 sub sp, #0x24
0x1018b82a 0022 movs r2, #0
0x1018b82c 4149 ldr r1, [pc, #0x104]
0x1018b82e 0520 movs r0, #5
0x1018b830 1b68 ldr r3, [r3]
0x1018b832 0793 str r3, [sp, #0x1c]
0x1018b834 4ff00003 mov.w r3, #0
0x1018b838 42f0a2fe bl #0x101ce580
0x1018b83c 0022 movs r2, #0
0x1018b83e 0420 movs r0, #4
0x1018b840 3d49 ldr r1, [pc, #0xf4]
0x1018b842 43f049fa bl #0x101cecd8
~~~

### 0x101a72b8
- r0: 0x18
- r0 task index if small: 24
- r0 inverse copy source: None
- r1: 0x101a7099
- r1 inverse copy source: 0x101a7098
- r2: None
- r3: None

~~~text
0x101a7284 70b5 push {r4, r5, r6, lr}
0x101a7286 1e4e ldr r6, [pc, #0x78]
0x101a7288 3378 ldrb r3, [r6]
0x101a728a 33b1 cbz r3, #0x101a729a
0x101a728c 1d48 ldr r0, [pc, #0x74]
0x101a728e 0522 movs r2, #5
0x101a7290 1d49 ldr r1, [pc, #0x74]
0x101a7292 27f0f1f9 bl #0x101ce678
0x101a7296 0020 movs r0, #0
0x101a7298 70bd pop {r4, r5, r6, pc}
0x101a729a 1820 movs r0, #0x18
0x101a729c 27f044f8 bl #0x101ce328
0x101a72a0 0246 mov r2, r0
0x101a72a2 38b1 cbz r0, #0x101a72b4
0x101a72a4 0522 movs r2, #5
0x101a72a6 1849 ldr r1, [pc, #0x60]
0x101a72a8 1848 ldr r0, [pc, #0x60]
0x101a72aa 27f0e5f9 bl #0x101ce678
0x101a72ae 6ff00100 mvn r0, #1
0x101a72b2 f1e7 b #0x101a7298
0x101a72b4 1820 movs r0, #0x18
0x101a72b6 1649 ldr r1, [pc, #0x58]
0x101a72b8 27f00efd bl #0x101cecd8
~~~

### 0x101afb8c
- r0: 0x15
- r0 task index if small: 21
- r0 inverse copy source: None
- r1: 0x101af985
- r1 inverse copy source: 0x101af984
- r2: None
- r3: None

~~~text
0x101afb58 70b5 push {r4, r5, r6, lr}
0x101afb5a 554d ldr r5, [pc, #0x154]
0x101afb5c 2b79 ldrb r3, [r5, #4]
0x101afb5e 33b1 cbz r3, #0x101afb6e
0x101afb60 0522 movs r2, #5
0x101afb62 5449 ldr r1, [pc, #0x150]
0x101afb64 5448 ldr r0, [pc, #0x150]
0x101afb66 1ef087fd bl #0x101ce678
0x101afb6a 0020 movs r0, #0
0x101afb6c 70bd pop {r4, r5, r6, pc}
0x101afb6e 1520 movs r0, #0x15
0x101afb70 1ef0dafb bl #0x101ce328
0x101afb74 0246 mov r2, r0
0x101afb76 38b1 cbz r0, #0x101afb88
0x101afb78 0522 movs r2, #5
0x101afb7a 5049 ldr r1, [pc, #0x140]
0x101afb7c 5048 ldr r0, [pc, #0x140]
0x101afb7e 1ef07bfd bl #0x101ce678
0x101afb82 6ff00100 mvn r0, #1
0x101afb86 f1e7 b #0x101afb6c
0x101afb88 1520 movs r0, #0x15
0x101afb8a 4e49 ldr r1, [pc, #0x138]
0x101afb8c 1ff0a4f8 bl #0x101cecd8
~~~

### 0x101afc24
- r0: 0x16
- r0 task index if small: 22
- r0 inverse copy source: None
- r1: 0x101af865
- r1 inverse copy source: 0x101af864
- r2: None
- r3: None

~~~text
0x101afba4 0120 movs r0, #1
0x101afba6 1ef04fff bl #0x101cea48
0x101afbaa 2860 str r0, [r5]
0x101afbac 50b9 cbnz r0, #0x101afbc4
0x101afbae 0522 movs r2, #5
0x101afbb0 4249 ldr r1, [pc, #0x108]
0x101afbb2 4648 ldr r0, [pc, #0x118]
0x101afbb4 1ef060fd bl #0x101ce678
0x101afbb8 1520 movs r0, #0x15
0x101afbba 1ff06df8 bl #0x101cec98
0x101afbbe 1520 movs r0, #0x15
0x101afbc0 1ef062fb bl #0x101ce288
0x101afbc4 0124 movs r4, #1
0x101afbc6 0522 movs r2, #5
0x101afbc8 3a49 ldr r1, [pc, #0xe8]
0x101afbca 4148 ldr r0, [pc, #0x104]
0x101afbcc 2c71 strb r4, [r5, #4]
0x101afbce 1ef053fd bl #0x101ce678
0x101afbd2 6b79 ldrb r3, [r5, #5]
0x101afbd4 93b1 cbz r3, #0x101afbfc
0x101afbd6 0522 movs r2, #5
0x101afbd8 3649 ldr r1, [pc, #0xd8]
0x101afbda 3e48 ldr r0, [pc, #0xf8]
0x101afbdc 1ef04cfd bl #0x101ce678
0x101afbe0 1720 movs r0, #0x17
0x101afbe2 1ef0a1fb bl #0x101ce328
0x101afbe6 0246 mov r2, r0
0x101afbe8 58b3 cbz r0, #0x101afc42
0x101afbea 0522 movs r2, #5
0x101afbec 3349 ldr r1, [pc, #0xcc]
0x101afbee 3a48 ldr r0, [pc, #0xe8]
0x101afbf0 1ef042fd bl #0x101ce678
0x101afbf4 0522 movs r2, #5
0x101afbf6 3149 ldr r1, [pc, #0xc4]
0x101afbf8 3848 ldr r0, [pc, #0xe0]
0x101afbfa 0ce0 b #0x101afc16
0x101afbfc 1620 movs r0, #0x16
0x101afbfe 1ef093fb bl #0x101ce328
0x101afc02 0246 mov r2, r0
0x101afc04 60b1 cbz r0, #0x101afc20
0x101afc06 0522 movs r2, #5
0x101afc08 2c49 ldr r1, [pc, #0xb0]
0x101afc0a 3548 ldr r0, [pc, #0xd4]
0x101afc0c 1ef034fd bl #0x101ce678
0x101afc10 0522 movs r2, #5
0x101afc12 2a49 ldr r1, [pc, #0xa8]
0x101afc14 3348 ldr r0, [pc, #0xcc]
0x101afc16 1ef02ffd bl #0x101ce678
0x101afc1a 4ff0ff30 mov.w r0, #-1
0x101afc1e a5e7 b #0x101afb6c
0x101afc20 1620 movs r0, #0x16
0x101afc22 3149 ldr r1, [pc, #0xc4]
0x101afc24 1ff058f8 bl #0x101cecd8
~~~

### 0x101afc46
- r0: 0x17
- r0 task index if small: 23
- r0 inverse copy source: None
- r1: 0x101af8c5
- r1 inverse copy source: 0x101af8c4
- r2: 0x5
- r3: None

~~~text
0x101afbc6 0522 movs r2, #5
0x101afbc8 3a49 ldr r1, [pc, #0xe8]
0x101afbca 4148 ldr r0, [pc, #0x104]
0x101afbcc 2c71 strb r4, [r5, #4]
0x101afbce 1ef053fd bl #0x101ce678
0x101afbd2 6b79 ldrb r3, [r5, #5]
0x101afbd4 93b1 cbz r3, #0x101afbfc
0x101afbd6 0522 movs r2, #5
0x101afbd8 3649 ldr r1, [pc, #0xd8]
0x101afbda 3e48 ldr r0, [pc, #0xf8]
0x101afbdc 1ef04cfd bl #0x101ce678
0x101afbe0 1720 movs r0, #0x17
0x101afbe2 1ef0a1fb bl #0x101ce328
0x101afbe6 0246 mov r2, r0
0x101afbe8 58b3 cbz r0, #0x101afc42
0x101afbea 0522 movs r2, #5
0x101afbec 3349 ldr r1, [pc, #0xcc]
0x101afbee 3a48 ldr r0, [pc, #0xe8]
0x101afbf0 1ef042fd bl #0x101ce678
0x101afbf4 0522 movs r2, #5
0x101afbf6 3149 ldr r1, [pc, #0xc4]
0x101afbf8 3848 ldr r0, [pc, #0xe0]
0x101afbfa 0ce0 b #0x101afc16
0x101afbfc 1620 movs r0, #0x16
0x101afbfe 1ef093fb bl #0x101ce328
0x101afc02 0246 mov r2, r0
0x101afc04 60b1 cbz r0, #0x101afc20
0x101afc06 0522 movs r2, #5
0x101afc08 2c49 ldr r1, [pc, #0xb0]
0x101afc0a 3548 ldr r0, [pc, #0xd4]
0x101afc0c 1ef034fd bl #0x101ce678
0x101afc10 0522 movs r2, #5
0x101afc12 2a49 ldr r1, [pc, #0xa8]
0x101afc14 3348 ldr r0, [pc, #0xcc]
0x101afc16 1ef02ffd bl #0x101ce678
0x101afc1a 4ff0ff30 mov.w r0, #-1
0x101afc1e a5e7 b #0x101afb6c
0x101afc20 1620 movs r0, #0x16
0x101afc22 3149 ldr r1, [pc, #0xc4]
0x101afc24 1ff058f8 bl #0x101cecd8
0x101afc28 30b1 cbz r0, #0x101afc38
0x101afc2a 1620 movs r0, #0x16
0x101afc2c 1ff034f8 bl #0x101cec98
0x101afc30 0522 movs r2, #5
0x101afc32 2249 ldr r1, [pc, #0x88]
0x101afc34 2d48 ldr r0, [pc, #0xb4]
0x101afc36 e9e7 b #0x101afc0c
0x101afc38 0522 movs r2, #5
0x101afc3a 2d49 ldr r1, [pc, #0xb4]
0x101afc3c 2d48 ldr r0, [pc, #0xb4]
0x101afc3e 6c71 strb r4, [r5, #5]
0x101afc40 cce7 b #0x101afbdc
0x101afc42 1720 movs r0, #0x17
0x101afc44 2c49 ldr r1, [pc, #0xb0]
0x101afc46 1ff047f8 bl #0x101cecd8
~~~

### 0x101afc88
- r0: 0x1d
- r0 task index if small: 29
- r0 inverse copy source: None
- r1: 0x101af925
- r1 inverse copy source: 0x101af924
- r2: 0x5
- r3: None

~~~text
0x101afc08 2c49 ldr r1, [pc, #0xb0]
0x101afc0a 3548 ldr r0, [pc, #0xd4]
0x101afc0c 1ef034fd bl #0x101ce678
0x101afc10 0522 movs r2, #5
0x101afc12 2a49 ldr r1, [pc, #0xa8]
0x101afc14 3348 ldr r0, [pc, #0xcc]
0x101afc16 1ef02ffd bl #0x101ce678
0x101afc1a 4ff0ff30 mov.w r0, #-1
0x101afc1e a5e7 b #0x101afb6c
0x101afc20 1620 movs r0, #0x16
0x101afc22 3149 ldr r1, [pc, #0xc4]
0x101afc24 1ff058f8 bl #0x101cecd8
0x101afc28 30b1 cbz r0, #0x101afc38
0x101afc2a 1620 movs r0, #0x16
0x101afc2c 1ff034f8 bl #0x101cec98
0x101afc30 0522 movs r2, #5
0x101afc32 2249 ldr r1, [pc, #0x88]
0x101afc34 2d48 ldr r0, [pc, #0xb4]
0x101afc36 e9e7 b #0x101afc0c
0x101afc38 0522 movs r2, #5
0x101afc3a 2d49 ldr r1, [pc, #0xb4]
0x101afc3c 2d48 ldr r0, [pc, #0xb4]
0x101afc3e 6c71 strb r4, [r5, #5]
0x101afc40 cce7 b #0x101afbdc
0x101afc42 1720 movs r0, #0x17
0x101afc44 2c49 ldr r1, [pc, #0xb0]
0x101afc46 1ff047f8 bl #0x101cecd8
0x101afc4a 30b1 cbz r0, #0x101afc5a
0x101afc4c 1720 movs r0, #0x17
0x101afc4e 1ff023f8 bl #0x101cec98
0x101afc52 0522 movs r2, #5
0x101afc54 1949 ldr r1, [pc, #0x64]
0x101afc56 2948 ldr r0, [pc, #0xa4]
0x101afc58 cae7 b #0x101afbf0
0x101afc5a 0126 movs r6, #1
0x101afc5c 0522 movs r2, #5
0x101afc5e 2449 ldr r1, [pc, #0x90]
0x101afc60 2748 ldr r0, [pc, #0x9c]
0x101afc62 ae71 strb r6, [r5, #6]
0x101afc64 1ef008fd bl #0x101ce678
0x101afc68 1d20 movs r0, #0x1d
0x101afc6a 1ef05dfb bl #0x101ce328
0x101afc6e 0246 mov r2, r0
0x101afc70 40b1 cbz r0, #0x101afc84
0x101afc72 0522 movs r2, #5
0x101afc74 1149 ldr r1, [pc, #0x44]
0x101afc76 2348 ldr r0, [pc, #0x8c]
0x101afc78 1ef0fefc bl #0x101ce678
0x101afc7c 0522 movs r2, #5
0x101afc7e 0f49 ldr r1, [pc, #0x3c]
0x101afc80 2148 ldr r0, [pc, #0x84]
0x101afc82 c8e7 b #0x101afc16
0x101afc84 1d20 movs r0, #0x1d
0x101afc86 2149 ldr r1, [pc, #0x84]
0x101afc88 1ff026f8 bl #0x101cecd8
~~~

### 0x101c20bc
- r0: 0x19
- r0 task index if small: 25
- r0 inverse copy source: None
- r1: 0x101c21f5
- r1 inverse copy source: 0x101c21f4
- r2: 0x0
- r3: None

~~~text
0x101c203c 08b5 push {r3, lr}
0x101c203e 0022 movs r2, #0
0x101c2040 0249 ldr r1, [pc, #8]
0x101c2042 0348 ldr r0, [pc, #0xc]
0x101c2044 0cf018fb bl #0x101ce678
0x101c2048 0020 movs r0, #0
0x101c204a 08bd pop {r3, pc}
0x101c204c 40f40100 orr r0, r0, #0x810000
0x101c2050 3104 lsls r1, r6, #0x10
0x101c2052 07ff08b5 vrshl.u8 d11, d8, d7
0x101c2056 0548 ldr r0, [pc, #0x14]
0x101c2058 0022 movs r2, #0
0x101c205a 0549 ldr r1, [pc, #0x14]
0x101c205c 0cf00cfb bl #0x101ce678
0x101c2060 bde80840 pop.w {r3, lr}
0x101c2064 0348 ldr r0, [pc, #0xc]
0x101c2066 0cf0cfbe b.w #0x101cee08
0x101c206a 00bf nop 
0x101c206c 5704 lsls r7, r2, #0x11
0x101c206e 07ff20f4 vshl.u8 d15, d16, d7
0x101c2072 0100 movs r1, r0
0x101c2074 984f ldr r7, [pc, #0x260]
0x101c2076 2a00 movs r2, r5
0x101c2078 13b5 push {r0, r1, r4, lr}
0x101c207a 0022 movs r2, #0
0x101c207c 2149 ldr r1, [pc, #0x84]
0x101c207e 2248 ldr r0, [pc, #0x88]
0x101c2080 0cf0fafa bl #0x101ce678
0x101c2084 0020 movs r0, #0
0x101c2086 0cf033fd bl #0x101ceaf0
0x101c208a 204b ldr r3, [pc, #0x80]
0x101c208c 0246 mov r2, r0
0x101c208e 1860 str r0, [r3]
0x101c2090 40b9 cbnz r0, #0x101c20a4
0x101c2092 1f49 ldr r1, [pc, #0x7c]
0x101c2094 1f48 ldr r0, [pc, #0x7c]
0x101c2096 0cf0effa bl #0x101ce678
0x101c209a 4ff0ff34 mov.w r4, #-1
0x101c209e 2046 mov r0, r4
0x101c20a0 02b0 add sp, #8
0x101c20a2 10bd pop {r4, pc}
0x101c20a4 1920 movs r0, #0x19
0x101c20a6 0cf03ff9 bl #0x101ce328
0x101c20aa 0246 mov r2, r0
0x101c20ac 18b1 cbz r0, #0x101c20b6
0x101c20ae 0022 movs r2, #0
0x101c20b0 1749 ldr r1, [pc, #0x5c]
0x101c20b2 1948 ldr r0, [pc, #0x64]
0x101c20b4 efe7 b #0x101c2096
0x101c20b6 0190 str r0, [sp, #4]
0x101c20b8 1849 ldr r1, [pc, #0x60]
0x101c20ba 1920 movs r0, #0x19
0x101c20bc 0cf00cfe bl #0x101cecd8
~~~

## task_descriptor_wrapper — 4 direct callsites

### 0x10094ab2
- r0: 0x80581
- r0 task index if small: None
- r0 inverse copy source: 0x10094a48
- r1: 0x0
- r1 inverse copy source: None
- r2: 0x20001000
- r3: None

~~~text
0x10094a44 101f subs r0, r2, #4
0x10094a46 0020 movs r0, #0
0x10094a48 10b5 push {r4, lr}
0x10094a4a 1149 ldr r1, [pc, #0x44]
0x10094a4c 1148 ldr r0, [pc, #0x44]
0x10094a4e 0ef08df8 bl #0x100a2b6c
0x10094a52 14f0b3f8 bl #0x100a8bbc
0x10094a56 0ff0f5fa bl #0x100a4044
0x10094a5a 0ff033fb bl #0x100a40c4
0x10094a5e 1df083f9 bl #0x100b1d68
0x10094a62 06f015fb bl #0x1009b090
0x10094a66 06f027fb bl #0x1009b0b8
0x10094a6a 0b48 ldr r0, [pc, #0x2c]
0x10094a6c 52f034fb bl #0x100e70d8
0x10094a70 0024 movs r4, #0
0x10094a72 41f28830 movw r0, #0x1388
0x10094a76 20f0d9fc bl #0x100b542c
0x10094a7a 19f07dfa bl #0x100adf78
0x10094a7e 022c cmp r4, #2
0x10094a80 02d9 bls #0x10094a88
0x10094a82 19f01bff bl #0x100ae8bc
0x10094a86 0024 movs r4, #0
0x10094a88 0134 adds r4, #1
0x10094a8a e4b2 uxtb r4, r4
0x10094a8c f1e7 b #0x10094a72
0x10094a8e 00bf nop 
0x10094a90 3000 movs r0, r6
0x10094a92 0040 ands r0, r0
0x10094a94 ca68 ldr r2, [r1, #0xc]
0x10094a96 00ff2a1f vpmax.f32 d1, d0, d26
0x10094a9a 0020 movs r0, #0
0x10094a9c 10b5 push {r4, lr}
0x10094a9e 104c ldr r4, [pc, #0x40]
0x10094aa0 e36a ldr r3, [r4, #0x2c]
0x10094aa2 03b1 cbz r3, #0x10094aa6
0x10094aa4 9847 blx r3
0x10094aa6 e36d ldr r3, [r4, #0x5c]
0x10094aa8 03b1 cbz r3, #0x10094aac
0x10094aaa 9847 blx r3
0x10094aac 0021 movs r1, #0
0x10094aae 0c4a ldr r2, [pc, #0x30]
0x10094ab0 606a ldr r0, [r4, #0x24]
0x10094ab2 20f067fb bl #0x100b5184
~~~

### 0x10094ac8
- r0: 0x8d3dd
- r0 task index if small: None
- r0 inverse copy source: 0x100a18a4
- r1: 0x0
- r1 inverse copy source: None
- r2: 0x20001030
- r3: None

~~~text
0x10094a48 10b5 push {r4, lr}
0x10094a4a 1149 ldr r1, [pc, #0x44]
0x10094a4c 1148 ldr r0, [pc, #0x44]
0x10094a4e 0ef08df8 bl #0x100a2b6c
0x10094a52 14f0b3f8 bl #0x100a8bbc
0x10094a56 0ff0f5fa bl #0x100a4044
0x10094a5a 0ff033fb bl #0x100a40c4
0x10094a5e 1df083f9 bl #0x100b1d68
0x10094a62 06f015fb bl #0x1009b090
0x10094a66 06f027fb bl #0x1009b0b8
0x10094a6a 0b48 ldr r0, [pc, #0x2c]
0x10094a6c 52f034fb bl #0x100e70d8
0x10094a70 0024 movs r4, #0
0x10094a72 41f28830 movw r0, #0x1388
0x10094a76 20f0d9fc bl #0x100b542c
0x10094a7a 19f07dfa bl #0x100adf78
0x10094a7e 022c cmp r4, #2
0x10094a80 02d9 bls #0x10094a88
0x10094a82 19f01bff bl #0x100ae8bc
0x10094a86 0024 movs r4, #0
0x10094a88 0134 adds r4, #1
0x10094a8a e4b2 uxtb r4, r4
0x10094a8c f1e7 b #0x10094a72
0x10094a8e 00bf nop 
0x10094a90 3000 movs r0, r6
0x10094a92 0040 ands r0, r0
0x10094a94 ca68 ldr r2, [r1, #0xc]
0x10094a96 00ff2a1f vpmax.f32 d1, d0, d26
0x10094a9a 0020 movs r0, #0
0x10094a9c 10b5 push {r4, lr}
0x10094a9e 104c ldr r4, [pc, #0x40]
0x10094aa0 e36a ldr r3, [r4, #0x2c]
0x10094aa2 03b1 cbz r3, #0x10094aa6
0x10094aa4 9847 blx r3
0x10094aa6 e36d ldr r3, [r4, #0x5c]
0x10094aa8 03b1 cbz r3, #0x10094aac
0x10094aaa 9847 blx r3
0x10094aac 0021 movs r1, #0
0x10094aae 0c4a ldr r2, [pc, #0x30]
0x10094ab0 606a ldr r0, [r4, #0x24]
0x10094ab2 20f067fb bl #0x100b5184
0x10094ab6 0146 mov r1, r0
0x10094ab8 a062 str r0, [r4, #0x28]
0x10094aba 10b9 cbnz r0, #0x10094ac2
0x10094abc 1920 movs r0, #0x19
0x10094abe 0cf039fd bl #0x100a1534
0x10094ac2 0021 movs r1, #0
0x10094ac4 074a ldr r2, [pc, #0x1c]
0x10094ac6 606d ldr r0, [r4, #0x54]
0x10094ac8 20f05cfb bl #0x100b5184
~~~

### 0x100a0294
- r0: None
- r0 task index if small: None
- r0 inverse copy source: None
- r1: None
- r1 inverse copy source: None
- r2: None
- r3: None

~~~text
0x100a0214 d8ef1c10 vshr.s16 d17, d12, #8
0x100a0218 58ef1c10 vqadd.s16 d17, d8, d12
0x100a021c 58ef1c10 vqadd.s16 d17, d8, d12
0x100a0220 00ef1c10 vqadd.s8 d1, d0, d12
0x100a0224 4ff0ff31 mov.w r1, #-1
0x100a0228 0020 movs r0, #0
0x100a022a 15f035bb b.w #0x100b5898
0x100a022e 0020 movs r0, #0
0x100a0230 15f058bb b.w #0x100b58e4
0x100a0234 2f28 cmp r0, #0x2f
0x100a0236 9dbf ittte ls
0x100a0238 024b ldrls r3, [pc, #8]
0x100a023a 03eb0010 addls.w r0, r3, r0, lsl #4
0x100a023e 8068 ldrls r0, [r0, #8]
0x100a0240 0020 movhi r0, #0
0x100a0242 7047 bx lr
0x100a0244 3811 asrs r0, r7, #4
0x100a0246 0020 movs r0, #0
0x100a0248 70b5 push {r4, r5, r6, lr}
0x100a024a 1e4b ldr r3, [pc, #0x78]
0x100a024c 8ab0 sub sp, #0x28
0x100a024e 2f28 cmp r0, #0x2f
0x100a0250 0446 mov r4, r0
0x100a0252 0d46 mov r5, r1
0x100a0254 1646 mov r6, r2
0x100a0256 1b68 ldr r3, [r3]
0x100a0258 0993 str r3, [sp, #0x24]
0x100a025a 4ff00003 mov.w r3, #0
0x100a025e 1ed8 bhi #0x100a029e
0x100a0260 2422 movs r2, #0x24
0x100a0262 0021 movs r1, #0
0x100a0264 6846 mov r0, sp
0x100a0266 1bf0b1fb bl #0x100bb9cc
0x100a026a 174b ldr r3, [pc, #0x5c]
0x100a026c 03ebc403 add.w r3, r3, r4, lsl #3
0x100a0270 5868 ldr r0, [r3, #4]
0x100a0272 d8b1 cbz r0, #0x100a02ac
0x100a0274 0c22 movs r2, #0xc
0x100a0276 6243 muls r2, r4, r2
0x100a0278 144b ldr r3, [pc, #0x50]
0x100a027a 1549 ldr r1, [pc, #0x54]
0x100a027c 03eb0414 add.w r4, r3, r4, lsl #4
0x100a0280 8a58 ldr r2, [r1, r2]
0x100a0282 6368 ldr r3, [r4, #4]
0x100a0284 0092 str r2, [sp]
0x100a0286 0590 str r0, [sp, #0x14]
0x100a0288 0693 str r3, [sp, #0x18]
0x100a028a 14f03fff bl #0x100b510c
0x100a028e 6a46 mov r2, sp
0x100a0290 3146 mov r1, r6
0x100a0292 2846 mov r0, r5
0x100a0294 14f076ff bl #0x100b5184
~~~

### 0x100dba68
- r0: 0xc7249
- r0 task index if small: None
- r0 inverse copy source: 0x100db710
- r1: 0x8
- r1 inverse copy source: None
- r2: None
- r3: 0x2b0c58

~~~text
0x100db9e8 1b68 ldr r3, [r3]
0x100db9ea 0993 str r3, [sp, #0x24]
0x100db9ec 4ff00003 mov.w r3, #0
0x100db9f0 dff7ecff bl #0x100bb9cc
0x100db9f4 244b ldr r3, [pc, #0x90]
0x100db9f6 0924 movs r4, #9
0x100db9f8 0093 str r3, [sp]
0x100db9fa 4ff4c063 mov.w r3, #0x600
0x100db9fe 0593 str r3, [sp, #0x14]
0x100dba00 224b ldr r3, [pc, #0x88]
0x100dba02 0694 str r4, [sp, #0x18]
0x100dba04 da68 ldr r2, [r3, #0xc]
0x100dba06 1968 ldr r1, [r3]
0x100dba08 501e subs r0, r2, #1
0x100dba0a 0842 tst r0, r1
0x100dba0c 0ad0 beq #0x100dba24
0x100dba0e 4ff0ff30 mov.w r0, #-1
0x100dba12 1c4b ldr r3, [pc, #0x70]
0x100dba14 1a68 ldr r2, [r3]
0x100dba16 099b ldr r3, [sp, #0x24]
0x100dba18 5a40 eors r2, r3
0x100dba1a 4ff00003 mov.w r3, #0
0x100dba1e 2fd0 beq #0x100dba80
0x100dba20 e3f762fe bl #0x100bf6e8
0x100dba24 198a ldrh r1, [r3, #0x10]
0x100dba26 5868 ldr r0, [r3, #4]
0x100dba28 5143 muls r1, r2, r1
0x100dba2a 8142 cmp r1, r0
0x100dba2c efd1 bne #0x100dba0e
0x100dba2e 598a ldrh r1, [r3, #0x12]
0x100dba30 8a42 cmp r2, r1
0x100dba32 ecd9 bls #0x100dba0e
0x100dba34 013c subs r4, #1
0x100dba36 03f11403 add.w r3, r3, #0x14
0x100dba3a e3d1 bne #0x100dba04
0x100dba3c bdf7cefd bl #0x100995dc
0x100dba40 2046 mov r0, r4
0x100dba42 d9f7e5fd bl #0x100b5610
0x100dba46 124b ldr r3, [pc, #0x48]
0x100dba48 1860 str r0, [r3]
0x100dba4a 0028 cmp r0, #0
0x100dba4c dfd0 beq #0x100dba0e
0x100dba4e 2346 mov r3, r4
0x100dba50 2246 mov r2, r4
0x100dba52 0121 movs r1, #1
0x100dba54 0f48 ldr r0, [pc, #0x3c]
0x100dba56 d9f703fd bl #0x100b5460
0x100dba5a 0f4b ldr r3, [pc, #0x3c]
0x100dba5c 1860 str r0, [r3]
0x100dba5e 0028 cmp r0, #0
0x100dba60 d5d0 beq #0x100dba0e
0x100dba62 2146 mov r1, r4
0x100dba64 6a46 mov r2, sp
0x100dba66 0d48 ldr r0, [pc, #0x34]
0x100dba68 d9f78cfb bl #0x100b5184
~~~

## cmsis_task_create_candidate — 2 direct callsites

### 0x100b5216
- r0: None
- r0 task index if small: None
- r0 inverse copy source: None
- r1: 0x20002d49
- r1 inverse copy source: None
- r2: None
- r3: None

~~~text
0x100b5196 1b68 ldr r3, [r3]
0x100b5198 1193 str r3, [sp, #0x44]
0x100b519a 4ff00003 mov.w r3, #0
0x100b519e 06f015fc bl #0x100bb9cc
0x100b51a2 1c22 movs r2, #0x1c
0x100b51a4 0021 movs r1, #0
0x100b51a6 01a8 add r0, sp, #4
0x100b51a8 06f010fc bl #0x100bb9cc
0x100b51ac 05f076ff bl #0x100bb09c
0x100b51b0 48b1 cbz r0, #0x100b51c6
0x100b51b2 0020 movs r0, #0
0x100b51b4 234b ldr r3, [pc, #0x8c]
0x100b51b6 1a68 ldr r2, [r3]
0x100b51b8 119b ldr r3, [sp, #0x44]
0x100b51ba 5a40 eors r2, r3
0x100b51bc 4ff00003 mov.w r3, #0
0x100b51c0 3dd0 beq #0x100b523e
0x100b51c2 0af091fa bl #0x100bf6e8
0x100b51c6 002d cmp r5, #0
0x100b51c8 f3d0 beq #0x100b51b2
0x100b51ca 14b9 cbnz r4, #0x100b51d2
0x100b51cc 1823 movs r3, #0x18
0x100b51ce 08ac add r4, sp, #0x20
0x100b51d0 0e93 str r3, [sp, #0x38]
0x100b51d2 238b ldrh r3, [r4, #0x18]
0x100b51d4 c3f12702 rsb.w r2, r3, #0x27
0x100b51d8 c3f12603 rsb.w r3, r3, #0x26
0x100b51dc 9bb2 uxth r3, r3
0x100b51de 1d2b cmp r3, #0x1d
0x100b51e0 92b2 uxth r2, r2
0x100b51e2 e6d8 bhi #0x100b51b2
0x100b51e4 2169 ldr r1, [r4, #0x10]
0x100b51e6 6369 ldr r3, [r4, #0x14]
0x100b51e8 0195 str r5, [sp, #4]
0x100b51ea 0396 str r6, [sp, #0xc]
0x100b51ec 11b3 cbz r1, #0x100b5234
0x100b51ee 1bb3 cbz r3, #0x100b5238
0x100b51f0 0491 str r1, [sp, #0x10]
0x100b51f2 1549 ldr r1, [pc, #0x54]
0x100b51f4 0593 str r3, [sp, #0x14]
0x100b51f6 2368 ldr r3, [r4]
0x100b51f8 6846 mov r0, sp
0x100b51fa 002b cmp r3, #0
0x100b51fc 08bf it eq
0x100b51fe 0b46 moveq r3, r1
0x100b5200 0693 str r3, [sp, #0x18]
0x100b5202 6368 ldr r3, [r4, #4]
0x100b5204 01a9 add r1, sp, #4
0x100b5206 012b cmp r3, #1
0x100b5208 08bf it eq
0x100b520a 4ff00043 moveq.w r3, #-0x80000000
0x100b520e adf80820 strh.w r2, [sp, #8]
0x100b5212 08bf it eq
0x100b5214 0793 streq r3, [sp, #0x1c]
0x100b5216 03f025fa bl #0x100b8664
~~~

### 0x100b7914
- r0: 0x2000f288
- r0 task index if small: None
- r0 inverse copy source: None
- r1: None
- r1 inverse copy source: None
- r2: None
- r3: 0x0

~~~text
0x100b7894 8346 mov fp, r0
0x100b7896 4ff47a72 mov.w r2, #0x3e8
0x100b789a 0023 movs r3, #0
0x100b789c 0190 str r0, [sp, #4]
0x100b789e aafb0101 umull r0, r1, sl, r1
0x100b78a2 05f017fc bl #0x100bd0d4
0x100b78a6 341b subs r4, r6, r4
0x100b78a8 69eb0808 sbc.w r8, sb, r8
0x100b78ac 0019 adds r0, r0, r4
0x100b78ae 2b46 mov r3, r5
0x100b78b0 48eb0101 adc.w r1, r8, r1
0x100b78b4 5a46 mov r2, fp
0x100b78b6 05f00dfc bl #0x100bd0d4
0x100b78ba 4543 muls r5, r0, r5
0x100b78bc a0fb0b40 umull r4, r0, r0, fp
0x100b78c0 01fb0b51 mla r1, r1, fp, r5
0x100b78c4 0144 add r1, r0
0x100b78c6 d7e90c03 ldrd r0, r3, [r7, #0x30]
0x100b78ca 2418 adds r4, r4, r0
0x100b78cc 41eb0308 adc.w r8, r1, r3
0x100b78d0 2046 mov r0, r4
0x100b78d2 4146 mov r1, r8
0x100b78d4 03b0 add sp, #0xc
0x100b78d6 bde8f08f pop.w {r4, r5, r6, r7, r8, sb, sl, fp, pc}
0x100b78da 00bf nop 
0x100b78dc 60f30020 bfi r0, r0, #0, #1
0x100b78e0 10b5 push {r4, lr}
0x100b78e2 184b ldr r3, [pc, #0x60]
0x100b78e4 88b0 sub sp, #0x20
0x100b78e6 1b68 ldr r3, [r3]
0x100b78e8 0793 str r3, [sp, #0x1c]
0x100b78ea 4ff00003 mov.w r3, #0
0x100b78ee 1c23 movs r3, #0x1c
0x100b78f0 0022 movs r2, #0
0x100b78f2 1946 mov r1, r3
0x100b78f4 6846 mov r0, sp
0x100b78f6 07f036f9 bl #0x100beb66
0x100b78fa 134b ldr r3, [pc, #0x4c]
0x100b78fc 134c ldr r4, [pc, #0x4c]
0x100b78fe 0093 str r3, [sp]
0x100b7900 4ff4a063 mov.w r3, #0x500
0x100b7904 0493 str r3, [sp, #0x10]
0x100b7906 124b ldr r3, [pc, #0x48]
0x100b7908 6946 mov r1, sp
0x100b790a 0593 str r3, [sp, #0x14]
0x100b790c 0023 movs r3, #0
0x100b790e 2046 mov r0, r4
0x100b7910 adf80430 strh.w r3, [sp, #4]
0x100b7914 00f0a6fe bl #0x100b8664
~~~

## Unresolved task indices


