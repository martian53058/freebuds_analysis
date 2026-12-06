# Component-05 task-create callsite map

Source SHA-256: 7ef3570687d44f8e756c4f79888a9cdc250a44b4482fb0d934d501c9739005b9
Direct indexed wrapper: 0x100A0248

## 0 — app_task
- Callsite: 0x10094984
- Entry Thumb pointer: 0x803bd
- Component-05 source: 0x10094884
- Stack: 768 bytes

~~~text
0x10094884 7fb5       push     {r0, r1, r2, r3, r4, r5, r6, lr}
0x10094886 1c4b       ldr      r3, [pc, #0x70]
0x10094888 0025       movs     r5, #0
0x1009488a 1b68       ldr      r3, [r3]
0x1009488c 0593       str      r3, [sp, #0x14]
~~~

## 1 — forward_task
- Callsite: 0x10097a8e
- Entry Thumb pointer: 0x83331
- Component-05 source: 0x100977f8
- Stack: 1024 bytes

~~~text
0x100977f8 2de9f047   push.w   {r4, r5, r6, r7, r8, sb, sl, lr}
0x100977fc 7c4b       ldr      r3, [pc, #0x1f0]
0x100977fe 8eb0       sub      sp, #0x38
0x10097800 1b68       ldr      r3, [r3]
0x10097802 0d93       str      r3, [sp, #0x34]
~~~

## 2 — commu_task
- Callsite: 0x100956fa
- Entry Thumb pointer: 0x80f5d
- Component-05 source: 0x10095424
- Stack: 1536 bytes

~~~text
0x10095424 2de9f04f   push.w   {r4, r5, r6, r7, r8, sb, sl, fp, lr}
0x10095428 904b       ldr      r3, [pc, #0x240]
0x1009542a 99b0       sub      sp, #0x64
0x1009542c 0220       movs     r0, #2
0x1009542e 1b68       ldr      r3, [r3]
~~~

## 3 — device_misc_task
- Callsite: 0x1009774e
- Entry Thumb pointer: 0x82d65
- Component-05 source: 0x1009722c
- Stack: 2048 bytes

~~~text
0x1009722c 2de9f041   push.w   {r4, r5, r6, r7, r8, lr}
0x10097230 764b       ldr      r3, [pc, #0x1d8]
0x10097232 88b0       sub      sp, #0x20
0x10097234 1b68       ldr      r3, [r3]
0x10097236 0793       str      r3, [sp, #0x1c]
~~~

## 5 — power_task
- Callsite: 0x100d3f36
- Entry Thumb pointer: 0xbfd79
- Component-05 source: 0x100d4240
- Stack: 2048 bytes

~~~text
0x100d4240 10b5       push     {r4, lr}
0x100d4242 824b       ldr      r3, [pc, #0x208]
0x100d4244 96b0       sub      sp, #0x58
0x100d4246 1b68       ldr      r3, [r3]
0x100d4248 1593       str      r3, [sp, #0x54]
~~~

## 9 — manufacture_task
- Callsite: 0x1009f75a
- Entry Thumb pointer: 0x8b105
- Component-05 source: 0x1009f5cc
- Stack: 4096 bytes

~~~text
0x1009f5cc 70b5       push     {r4, r5, r6, lr}
0x1009f5ce 234b       ldr      r3, [pc, #0x8c]
0x1009f5d0 8cb0       sub      sp, #0x30
0x1009f5d2 1b68       ldr      r3, [r3]
0x1009f5d4 0b93       str      r3, [sp, #0x2c]
~~~

## 10 — mass_data
- Callsite: 0x100dca5a
- Entry Thumb pointer: 0xc8505
- Component-05 source: 0x100dc9cc
- Stack: 1280 bytes

~~~text
0x100dc9cc 10b5       push     {r4, lr}
0x100dc9ce 194b       ldr      r3, [pc, #0x64]
0x100dc9d0 194c       ldr      r4, [pc, #0x64]
0x100dc9d2 88b0       sub      sp, #0x20
0x100dc9d4 1b68       ldr      r3, [r3]
~~~

## 13 — wear_task
- Callsite: 0x100c627e
- Entry Thumb pointer: 0xb2189
- Component-05 source: 0x100c6650
- Stack: 1600 bytes

~~~text
0x100c6650 2de9f04f   push.w   {r4, r5, r6, r7, r8, sb, sl, fp, lr}
0x100c6654 a94b       ldr      r3, [pc, #0x2a4]
0x100c6656 adb0       sub      sp, #0xb4
0x100c6658 1b68       ldr      r3, [r3]
0x100c665a 2b93       str      r3, [sp, #0xac]
~~~

## 16 — press_task
- Callsite: 0x100ccd82
- Entry Thumb pointer: 0xb7d81
- Component-05 source: 0x100cc248
- Stack: 2048 bytes

~~~text
0x100cc248 2de9f04f   push.w   {r4, r5, r6, r7, r8, sb, sl, fp, lr}
0x100cc24c a44b       ldr      r3, [pc, #0x290]
0x100cc24e c5b0       sub      sp, #0x114
0x100cc250 1b68       ldr      r3, [r3]
0x100cc252 4393       str      r3, [sp, #0x10c]
~~~

## 19 — hall_task
- Callsite: 0x100d3902
- Entry Thumb pointer: 0xbf2a5
- Component-05 source: 0x100d376c
- Stack: 0 bytes

~~~text
0x100d376c 00b5       push     {lr}
0x100d376e 0d4b       ldr      r3, [pc, #0x34]
0x100d3770 8db0       sub      sp, #0x34
0x100d3772 0022       movs     r2, #0
0x100d3774 0c49       ldr      r1, [pc, #0x30]
~~~

## 28 — sys_task
- Callsite: 0x1009fd0c
- Entry Thumb pointer: 0x8b939
- Component-05 source: 0x1009fe00
- Stack: 4096 bytes

~~~text
0x1009fe00 2de9f043   push.w   {r4, r5, r6, r7, r8, sb, lr}
0x1009fe04 ba4b       ldr      r3, [pc, #0x2e8]
0x1009fe06 a3b0       sub      sp, #0x8c
0x1009fe08 1b68       ldr      r3, [r3]
0x1009fe0a 2193       str      r3, [sp, #0x84]
~~~

## 34 — daemon_thread_task
- Callsite: 0x10095b08
- Entry Thumb pointer: 0x8142d
- Component-05 source: 0x100958f4
- Stack: 1024 bytes

~~~text
0x100958f4 2de9f047   push.w   {r4, r5, r6, r7, r8, sb, sl, lr}
0x100958f8 0022       movs     r2, #0
0x100958fa 1349       ldr      r1, [pc, #0x4c]
0x100958fc 1348       ldr      r0, [pc, #0x4c]
0x100958fe 03f0f9fd   bl       #0x100994f4
~~~

## Unresolved task indices

15, 37, 44, 47
