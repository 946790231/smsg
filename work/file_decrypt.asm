==== file_decrypt 0x4a7984
004a7984: push     {r4, fp, lr}
004a7988: add      fp, sp, #8
004a798c: sub      sp, sp, #0x34
004a7990: str      r0, [fp, #-0x38]
004a7994: str      r1, [fp, #-0x3c]
004a7998: ldr      r3, [fp, #-0x38]
004a799c: cmp      r3, #0
004a79a0: beq      #0x4a79b0
004a79a4: ldr      r3, [fp, #-0x3c]
004a79a8: cmp      r3, #0
004a79ac: bne      #0x4a79b8
004a79b0: mov      r3, #0
004a79b4: b        #0x4a7d7c
004a79b8: ldr      r3, [fp, #-0x3c]
004a79bc: str      r3, [fp, #-0x20]
004a79c0: ldr      r3, [fp, #-0x38]
004a79c4: ldrb     r3, [r3]
004a79c8: str      r3, [fp, #-0x1c]
004a79cc: ldr      r3, [fp, #-0x20]
004a79d0: add      r3, r3, #1
004a79d4: mov      r0, r3
004a79d8: bl       #0x145108
004a79dc: mov      r3, r0
004a79e0: str      r3, [fp, #-0x18]
004a79e4: mov      r3, #1
004a79e8: str      r3, [fp, #-0x30]
004a79ec: b        #0x4a7a20
004a79f0: ldr      r3, [fp, #-0x30]
004a79f4: sub      r3, r3, #1
004a79f8: ldr      r2, [fp, #-0x18]
004a79fc: add      r3, r2, r3
004a7a00: ldr      r2, [fp, #-0x30]
004a7a04: ldr      r1, [fp, #-0x38]
004a7a08: add      r2, r1, r2
004a7a0c: ldrb     r2, [r2]
004a7a10: strb     r2, [r3]
004a7a14: ldr      r3, [fp, #-0x30]
004a7a18: add      r3, r3, #1
004a7a1c: str      r3, [fp, #-0x30]
004a7a20: ldr      r2, [fp, #-0x30]
004a7a24: ldr      r3, [fp, #-0x20]
004a7a28: cmp      r2, r3
004a7a2c: movge    r3, #0
004a7a30: movlt    r3, #1
004a7a34: and      r3, r3, #0xff
004a7a38: cmp      r3, #0
004a7a3c: bne      #0x4a79f0
004a7a40: ldr      r3, [fp, #-0x20]
004a7a44: sub      r3, r3, #1
004a7a48: ldr      r2, [fp, #-0x18]
004a7a4c: add      r3, r2, r3
004a7a50: mov      r2, #0
004a7a54: strb     r2, [r3]
004a7a58: mov      r3, #7
004a7a5c: str      r3, [fp, #-0x2c]
004a7a60: b        #0x4a7cd8
004a7a64: ldr      r3, [fp, #-0x2c]
004a7a68: sub      r3, r3, #7
004a7a6c: ldr      r2, [fp, #-0x18]
004a7a70: add      r3, r2, r3
004a7a74: ldrb     r3, [r3]
004a7a78: mov      r2, r3
004a7a7c: ldr      r3, [fp, #-0x2c]
004a7a80: sub      r3, r3, #6
004a7a84: ldr      r1, [fp, #-0x18]
004a7a88: add      r3, r1, r3
004a7a8c: ldrb     r3, [r3]
004a7a90: lsl      r3, r3, #8
004a7a94: orr      r2, r2, r3
004a7a98: ldr      r3, [fp, #-0x2c]
004a7a9c: sub      r3, r3, #5
004a7aa0: ldr      r1, [fp, #-0x18]
004a7aa4: add      r3, r1, r3
004a7aa8: ldrb     r3, [r3]
004a7aac: lsl      r3, r3, #0x10
004a7ab0: orr      r2, r2, r3
004a7ab4: ldr      r3, [fp, #-0x2c]
004a7ab8: sub      r3, r3, #4
004a7abc: ldr      r1, [fp, #-0x18]
004a7ac0: add      r3, r1, r3
004a7ac4: ldrb     r3, [r3]
004a7ac8: lsl      r3, r3, #0x18
004a7acc: orr      r3, r2, r3
004a7ad0: str      r3, [fp, #-0x14]
004a7ad4: ldr      r3, [fp, #-0x2c]
004a7ad8: sub      r3, r3, #3
004a7adc: ldr      r2, [fp, #-0x18]
004a7ae0: add      r3, r2, r3
004a7ae4: ldrb     r3, [r3]
004a7ae8: mov      r2, r3
004a7aec: ldr      r3, [fp, #-0x2c]
004a7af0: sub      r3, r3, #2
004a7af4: ldr      r1, [fp, #-0x18]
004a7af8: add      r3, r1, r3
004a7afc: ldrb     r3, [r3]
004a7b00: lsl      r3, r3, #8
004a7b04: orr      r2, r2, r3
004a7b08: ldr      r3, [fp, #-0x2c]
004a7b0c: sub      r3, r3, #1
004a7b10: ldr      r1, [fp, #-0x18]
004a7b14: add      r3, r1, r3
004a7b18: ldrb     r3, [r3]
004a7b1c: lsl      r3, r3, #0x10
004a7b20: orr      r2, r2, r3
004a7b24: ldr      r3, [fp, #-0x2c]
004a7b28: ldr      r1, [fp, #-0x18]
004a7b2c: add      r3, r1, r3
004a7b30: ldrb     r3, [r3]
004a7b34: lsl      r3, r3, #0x18
004a7b38: orr      r3, r2, r3
004a7b3c: str      r3, [fp, #-0x10]
004a7b40: sub      r3, fp, #0x14
004a7b44: mov      r0, r3
004a7b48: ldr      r3, [pc, #0x238]
004a7b4c: add      r3, pc, r3
004a7b50: mov      r1, r3
004a7b54: bl       #0x4a7ef4
004a7b58: ldr      r3, [fp, #-0x2c]
004a7b5c: sub      r3, r3, #7
004a7b60: ldr      r2, [fp, #-0x18]
004a7b64: add      r3, r2, r3
004a7b68: ldr      r2, [fp, #-0x14]
004a7b6c: and      r2, r2, #0xff
004a7b70: strb     r2, [r3]
004a7b74: ldr      r3, [fp, #-0x2c]
004a7b78: sub      r3, r3, #6
004a7b7c: ldr      r2, [fp, #-0x18]
004a7b80: add      r3, r2, r3
004a7b84: ldr      r2, [fp, #-0x14]
004a7b88: and      r2, r2, #0xff00
004a7b8c: lsr      r2, r2, #8
004a7b90: and      r2, r2, #0xff
004a7b94: strb     r2, [r3]
004a7b98: ldr      r3, [fp, #-0x2c]
004a7b9c: sub      r3, r3, #5
004a7ba0: ldr      r2, [fp, #-0x18]
004a7ba4: add      r3, r2, r3
004a7ba8: ldr      r2, [fp, #-0x14]
004a7bac: and      r2, r2, #0xff0000
004a7bb0: lsr      r2, r2, #0x10
004a7bb4: and      r2, r2, #0xff
004a7bb8: strb     r2, [r3]
004a7bbc: ldr      r3, [fp, #-0x2c]
004a7bc0: sub      r3, r3, #4
004a7bc4: ldr      r2, [fp, #-0x18]
004a7bc8: add      r3, r2, r3
004a7bcc: ldr      r2, [fp, #-0x14]
004a7bd0: lsr      r2, r2, #0x18
004a7bd4: and      r2, r2, #0xff
004a7bd8: strb     r2, [r3]
004a7bdc: ldr      r3, [fp, #-0x2c]
004a7be0: sub      r3, r3, #3
004a7be4: ldr      r2, [fp, #-0x18]
004a7be8: add      r3, r2, r3
004a7bec: ldr      r2, [fp, #-0x10]
004a7bf0: and      r2, r2, #0xff
004a7bf4: strb     r2, [r3]
004a7bf8: ldr      r3, [fp, #-0x2c]
004a7bfc: sub      r3, r3, #2
004a7c00: ldr      r2, [fp, #-0x18]
004a7c04: add      r3, r2, r3
004a7c08: ldr      r2, [fp, #-0x10]
004a7c0c: and      r2, r2, #0xff00
004a7c10: lsr      r2, r2, #8
004a7c14: and      r2, r2, #0xff
004a7c18: strb     r2, [r3]
004a7c1c: ldr      r3, [fp, #-0x2c]
004a7c20: sub      r3, r3, #1
004a7c24: ldr      r2, [fp, #-0x18]
004a7c28: add      r3, r2, r3
004a7c2c: ldr      r2, [fp, #-0x10]
004a7c30: and      r2, r2, #0xff0000
004a7c34: lsr      r2, r2, #0x10
004a7c38: and      r2, r2, #0xff
004a7c3c: strb     r2, [r3]
004a7c40: ldr      r3, [fp, #-0x2c]
004a7c44: ldr      r2, [fp, #-0x18]
004a7c48: add      r3, r2, r3
004a7c4c: ldr      r2, [fp, #-0x10]
004a7c50: lsr      r2, r2, #0x18
004a7c54: and      r2, r2, #0xff
004a7c58: strb     r2, [r3]
004a7c5c: mov      r3, #0
004a7c60: str      r3, [fp, #-0x28]
004a7c64: b        #0x4a7cb0
004a7c68: ldr      r2, [fp, #-0x2c]
004a7c6c: ldr      r3, [fp, #-0x28]
004a7c70: rsb      r3, r3, r2
004a7c74: ldr      r2, [fp, #-0x18]
004a7c78: add      r4, r2, r3
004a7c7c: ldr      r2, [fp, #-0x2c]
004a7c80: ldr      r3, [fp, #-0x28]
004a7c84: rsb      r3, r3, r2
004a7c88: ldr      r2, [fp, #-0x18]
004a7c8c: add      r3, r2, r3
004a7c90: ldrb     r3, [r3]
004a7c94: mov      r0, r3
004a7c98: bl       #0x4a7568
004a7c9c: mov      r3, r0
004a7ca0: strb     r3, [r4]
004a7ca4: ldr      r3, [fp, #-0x28]
004a7ca8: add      r3, r3, #1
004a7cac: str      r3, [fp, #-0x28]
004a7cb0: ldr      r3, [fp, #-0x28]
004a7cb4: cmp      r3, #7
004a7cb8: movgt    r3, #0
004a7cbc: movle    r3, #1
004a7cc0: and      r3, r3, #0xff
004a7cc4: cmp      r3, #0
004a7cc8: bne      #0x4a7c68
004a7ccc: ldr      r3, [fp, #-0x2c]
004a7cd0: add      r3, r3, #8
004a7cd4: str      r3, [fp, #-0x2c]
004a7cd8: ldr      r3, [fp, #-0x20]
004a7cdc: sub      r2, r3, #1
004a7ce0: ldr      r3, [fp, #-0x2c]
004a7ce4: cmp      r2, r3
004a7ce8: movle    r3, #0
004a7cec: movgt    r3, #1
004a7cf0: and      r3, r3, #0xff
004a7cf4: cmp      r3, #0
004a7cf8: bne      #0x4a7a64
004a7cfc: ldr      r3, [fp, #-0x1c]
004a7d00: cmp      r3, #0
004a7d04: ble      #0x4a7d64
004a7d08: ldr      r3, [fp, #-0x1c]
004a7d0c: sub      r2, r3, #8
004a7d10: ldr      r3, [fp, #-0x20]
004a7d14: add      r3, r2, r3
004a7d18: sub      r3, r3, #1
004a7d1c: str      r3, [fp, #-0x24]
004a7d20: b        #0x4a7d44
004a7d24: ldr      r3, [fp, #-0x24]
004a7d28: ldr      r2, [fp, #-0x18]
004a7d2c: add      r3, r2, r3
004a7d30: mov      r2, #0
004a7d34: strb     r2, [r3]
004a7d38: ldr      r3, [fp, #-0x24]
004a7d3c: add      r3, r3, #1
004a7d40: str      r3, [fp, #-0x24]
004a7d44: ldr      r2, [fp, #-0x24]
004a7d48: ldr      r3, [fp, #-0x20]
004a7d4c: cmp      r2, r3
004a7d50: movge    r3, #0
004a7d54: movlt    r3, #1
004a7d58: and      r3, r3, #0xff
004a7d5c: cmp      r3, #0
004a7d60: bne      #0x4a7d24
004a7d64: ldr      r3, [fp, #-0x20]
004a7d68: ldr      r2, [fp, #-0x18]
004a7d6c: add      r3, r2, r3
004a7d70: mov      r2, #0
004a7d74: strb     r2, [r3]
004a7d78: ldr      r3, [fp, #-0x18]
004a7d7c: mov      r0, r3
004a7d80: sub      sp, fp, #8
004a7d84: pop      {r4, fp, pc}
004a7d88: andseq   sp, r8, r4, asr #6
==== file_encrypt 0x4a75d8
004a75d8: push     {r4, fp, lr}
004a75dc: add      fp, sp, #8
004a75e0: sub      sp, sp, #0x34
004a75e4: str      r0, [fp, #-0x30]
004a75e8: str      r1, [fp, #-0x34]
004a75ec: str      r2, [fp, #-0x38]
004a75f0: ldr      r0, [fp, #-0x30]
004a75f4: bl       #0x1450b4
004a75f8: mov      r3, r0
004a75fc: str      r3, [fp, #-0x1c]
004a7600: ldr      r2, [fp, #-0x1c]
004a7604: asr      r3, r2, #0x1f
004a7608: lsr      r3, r3, #0x1d
004a760c: add      r2, r2, r3
004a7610: and      r2, r2, #7
004a7614: rsb      r3, r3, r2
004a7618: str      r3, [fp, #-0x18]
004a761c: ldr      r3, [fp, #-0x18]
004a7620: and      r2, r3, #0xff
004a7624: ldr      r3, [fp, #-0x34]
004a7628: strb     r2, [r3]
004a762c: mov      r3, #1
004a7630: str      r3, [fp, #-0x2c]
004a7634: b        #0x4a7668
004a7638: ldr      r3, [fp, #-0x2c]
004a763c: ldr      r2, [fp, #-0x34]
004a7640: add      r3, r2, r3
004a7644: ldr      r2, [fp, #-0x2c]
004a7648: sub      r2, r2, #1
004a764c: ldr      r1, [fp, #-0x30]
004a7650: add      r2, r1, r2
004a7654: ldrb     r2, [r2]
004a7658: strb     r2, [r3]
004a765c: ldr      r3, [fp, #-0x2c]
004a7660: add      r3, r3, #1
004a7664: str      r3, [fp, #-0x2c]
004a7668: ldr      r2, [fp, #-0x2c]
004a766c: ldr      r3, [fp, #-0x1c]
004a7670: cmp      r2, r3
004a7674: movgt    r3, #0
004a7678: movle    r3, #1
004a767c: and      r3, r3, #0xff
004a7680: cmp      r3, #0
004a7684: bne      #0x4a7638
004a7688: ldr      r3, [fp, #-0x1c]
004a768c: add      r3, r3, #1
004a7690: str      r3, [fp, #-0x28]
004a7694: b        #0x4a76b8
004a7698: ldr      r3, [fp, #-0x28]
004a769c: ldr      r2, [fp, #-0x34]
004a76a0: add      r3, r2, r3
004a76a4: mov      r2, #0
004a76a8: strb     r2, [r3]
004a76ac: ldr      r3, [fp, #-0x28]
004a76b0: add      r3, r3, #1
004a76b4: str      r3, [fp, #-0x28]
004a76b8: ldr      r2, [fp, #-0x28]
004a76bc: ldr      r3, [fp, #-0x38]
004a76c0: cmp      r2, r3
004a76c4: movge    r3, #0
004a76c8: movlt    r3, #1
004a76cc: and      r3, r3, #0xff
004a76d0: cmp      r3, #0
004a76d4: bne      #0x4a7698
004a76d8: mov      r3, #8
004a76dc: str      r3, [fp, #-0x24]
004a76e0: b        #0x4a7958
004a76e4: mov      r3, #0
004a76e8: str      r3, [fp, #-0x20]
004a76ec: b        #0x4a7738
004a76f0: ldr      r2, [fp, #-0x24]
004a76f4: ldr      r3, [fp, #-0x20]
004a76f8: rsb      r3, r3, r2
004a76fc: ldr      r2, [fp, #-0x34]
004a7700: add      r4, r2, r3
004a7704: ldr      r2, [fp, #-0x24]
004a7708: ldr      r3, [fp, #-0x20]
004a770c: rsb      r3, r3, r2
004a7710: ldr      r2, [fp, #-0x34]
004a7714: add      r3, r2, r3
004a7718: ldrb     r3, [r3]
004a771c: mov      r0, r3
004a7720: bl       #0x4a7568
004a7724: mov      r3, r0
004a7728: strb     r3, [r4]
004a772c: ldr      r3, [fp, #-0x20]
004a7730: add      r3, r3, #1
004a7734: str      r3, [fp, #-0x20]
004a7738: ldr      r3, [fp, #-0x20]
004a773c: cmp      r3, #7
004a7740: movgt    r3, #0
004a7744: movle    r3, #1
004a7748: and      r3, r3, #0xff
004a774c: cmp      r3, #0
004a7750: bne      #0x4a76f0
004a7754: ldr      r3, [fp, #-0x24]
004a7758: sub      r3, r3, #7
004a775c: ldr      r2, [fp, #-0x34]
004a7760: add      r3, r2, r3
004a7764: ldrb     r3, [r3]
004a7768: mov      r2, r3
004a776c: ldr      r3, [fp, #-0x24]
004a7770: sub      r3, r3, #6
004a7774: ldr      r1, [fp, #-0x34]
004a7778: add      r3, r1, r3
004a777c: ldrb     r3, [r3]
004a7780: lsl      r3, r3, #8
004a7784: orr      r2, r2, r3
004a7788: ldr      r3, [fp, #-0x24]
004a778c: sub      r3, r3, #5
004a7790: ldr      r1, [fp, #-0x34]
004a7794: add      r3, r1, r3
004a7798: ldrb     r3, [r3]
004a779c: lsl      r3, r3, #0x10
004a77a0: orr      r2, r2, r3
004a77a4: ldr      r3, [fp, #-0x24]
004a77a8: sub      r3, r3, #4
004a77ac: ldr      r1, [fp, #-0x34]
004a77b0: add      r3, r1, r3
004a77b4: ldrb     r3, [r3]
004a77b8: lsl      r3, r3, #0x18
004a77bc: orr      r3, r2, r3
004a77c0: str      r3, [fp, #-0x14]
004a77c4: ldr      r3, [fp, #-0x24]
004a77c8: sub      r3, r3, #3
004a77cc: ldr      r2, [fp, #-0x34]
004a77d0: add      r3, r2, r3
004a77d4: ldrb     r3, [r3]
004a77d8: mov      r2, r3
004a77dc: ldr      r3, [fp, #-0x24]
004a77e0: sub      r3, r3, #2
004a77e4: ldr      r1, [fp, #-0x34]
004a77e8: add      r3, r1, r3
004a77ec: ldrb     r3, [r3]
004a77f0: lsl      r3, r3, #8
004a77f4: orr      r2, r2, r3
004a77f8: ldr      r3, [fp, #-0x24]
004a77fc: sub      r3, r3, #1
004a7800: ldr      r1, [fp, #-0x34]
004a7804: add      r3, r1, r3
004a7808: ldrb     r3, [r3]
004a780c: lsl      r3, r3, #0x10
004a7810: orr      r2, r2, r3
004a7814: ldr      r3, [fp, #-0x24]
004a7818: ldr      r1, [fp, #-0x34]
004a781c: add      r3, r1, r3
004a7820: ldrb     r3, [r3]
004a7824: lsl      r3, r3, #0x18
004a7828: orr      r3, r2, r3
004a782c: str      r3, [fp, #-0x10]
004a7830: sub      r3, fp, #0x14
004a7834: mov      r0, r3
004a7838: ldr      r3, [pc, #0x140]
004a783c: add      r3, pc, r3
004a7840: mov      r1, r3
004a7844: bl       #0x4a7d8c
004a7848: ldr      r3, [fp, #-0x24]
004a784c: sub      r3, r3, #7
004a7850: ldr      r2, [fp, #-0x34]
004a7854: add      r3, r2, r3
004a7858: ldr      r2, [fp, #-0x14]
004a785c: and      r2, r2, #0xff
004a7860: strb     r2, [r3]
004a7864: ldr      r3, [fp, #-0x24]
004a7868: sub      r3, r3, #6
004a786c: ldr      r2, [fp, #-0x34]
004a7870: add      r3, r2, r3
004a7874: ldr      r2, [fp, #-0x14]
004a7878: and      r2, r2, #0xff00
004a787c: lsr      r2, r2, #8
004a7880: and      r2, r2, #0xff
004a7884: strb     r2, [r3]
004a7888: ldr      r3, [fp, #-0x24]
004a788c: sub      r3, r3, #5
004a7890: ldr      r2, [fp, #-0x34]
004a7894: add      r3, r2, r3
004a7898: ldr      r2, [fp, #-0x14]
004a789c: and      r2, r2, #0xff0000
004a78a0: lsr      r2, r2, #0x10
004a78a4: and      r2, r2, #0xff
004a78a8: strb     r2, [r3]
004a78ac: ldr      r3, [fp, #-0x24]
004a78b0: sub      r3, r3, #4
004a78b4: ldr      r2, [fp, #-0x34]
004a78b8: add      r3, r2, r3
004a78bc: ldr      r2, [fp, #-0x14]
004a78c0: lsr      r2, r2, #0x18
004a78c4: and      r2, r2, #0xff
004a78c8: strb     r2, [r3]
004a78cc: ldr      r3, [fp, #-0x24]
004a78d0: sub      r3, r3, #3
004a78d4: ldr      r2, [fp, #-0x34]
004a78d8: add      r3, r2, r3
004a78dc: ldr      r2, [fp, #-0x10]
004a78e0: and      r2, r2, #0xff
004a78e4: strb     r2, [r3]
004a78e8: ldr      r3, [fp, #-0x24]
004a78ec: sub      r3, r3, #2
004a78f0: ldr      r2, [fp, #-0x34]
004a78f4: add      r3, r2, r3
004a78f8: ldr      r2, [fp, #-0x10]
004a78fc: and      r2, r2, #0xff00
004a7900: lsr      r2, r2, #8
004a7904: and      r2, r2, #0xff
004a7908: strb     r2, [r3]
004a790c: ldr      r3, [fp, #-0x24]
004a7910: sub      r3, r3, #1
004a7914: ldr      r2, [fp, #-0x34]
004a7918: add      r3, r2, r3
004a791c: ldr      r2, [fp, #-0x10]
004a7920: and      r2, r2, #0xff0000
004a7924: lsr      r2, r2, #0x10
004a7928: and      r2, r2, #0xff
004a792c: strb     r2, [r3]
004a7930: ldr      r3, [fp, #-0x24]
004a7934: ldr      r2, [fp, #-0x34]
004a7938: add      r3, r2, r3
004a793c: ldr      r2, [fp, #-0x10]
004a7940: lsr      r2, r2, #0x18
004a7944: and      r2, r2, #0xff
004a7948: strb     r2, [r3]
004a794c: ldr      r3, [fp, #-0x24]
004a7950: add      r3, r3, #8
004a7954: str      r3, [fp, #-0x24]
004a7958: ldr      r2, [fp, #-0x24]
004a795c: ldr      r3, [fp, #-0x38]
004a7960: cmp      r2, r3
004a7964: movge    r3, #0
004a7968: movlt    r3, #1
004a796c: and      r3, r3, #0xff
004a7970: cmp      r3, #0
004a7974: bne      #0x4a76e4
004a7978: sub      sp, fp, #8
004a797c: pop      {r4, fp, pc}
004a7980: andseq   sp, r8, r4, asr r6
==== readEncryptTxt 0x4a8d50
004a8d50: push     {fp, lr}
004a8d54: add      fp, sp, #4
004a8d58: sub      sp, sp, #0x20
004a8d5c: str      r0, [fp, #-0x20]
004a8d60: mov      r3, #0
004a8d64: str      r3, [fp, #-0x18]
004a8d68: bl       #0x24db98
004a8d6c: mov      r3, r0
004a8d70: ldr      r2, [r3]
004a8d74: add      r2, r2, #0x10
004a8d78: ldr      ip, [r2]
004a8d7c: sub      lr, fp, #0x18
004a8d80: mov      r0, r3
004a8d84: ldr      r1, [fp, #-0x20]
004a8d88: ldr      r3, [pc, #0xfc]
004a8d8c: add      r3, pc, r3
004a8d90: mov      r2, r3
004a8d94: mov      r3, lr
004a8d98: blx      ip
004a8d9c: mov      r3, r0
004a8da0: str      r3, [fp, #-0x10]
004a8da4: ldr      r3, [fp, #-0x18]
004a8da8: ldr      r0, [fp, #-0x10]
004a8dac: mov      r1, r3
004a8db0: bl       #0x4a7984
004a8db4: mov      r3, r0
004a8db8: str      r3, [fp, #-0xc]
004a8dbc: sub      r3, fp, #0x1c
004a8dc0: mov      r0, r3
004a8dc4: bl       #0x539f28
004a8dc8: sub      r2, fp, #0x14
004a8dcc: sub      r3, fp, #0x1c
004a8dd0: mov      r0, r2
004a8dd4: ldr      r1, [fp, #-0xc]
004a8dd8: mov      r2, r3
004a8ddc: bl       #0x539f38
004a8de0: sub      r3, fp, #0x14
004a8de4: mov      r0, r3
004a8de8: bl       #0x1e7fb4
004a8dec: mov      r3, r0
004a8df0: str      r3, [fp, #-8]
004a8df4: sub      r3, fp, #0x14
004a8df8: mov      r0, r3
004a8dfc: bl       #0x539f88
004a8e00: sub      r3, fp, #0x1c
004a8e04: mov      r0, r3
004a8e08: bl       #0x539f48
004a8e0c: ldr      r3, [fp, #-0x10]
004a8e10: cmp      r3, #0
004a8e14: beq      #0x4a8e34
004a8e18: ldr      r3, [fp, #-0x10]
004a8e1c: cmp      r3, #0
004a8e20: beq      #0x4a8e2c
004a8e24: ldr      r0, [fp, #-0x10]
004a8e28: bl       #0x53a078
004a8e2c: mov      r3, #0
004a8e30: str      r3, [fp, #-0x10]
004a8e34: ldr      r3, [fp, #-0xc]
004a8e38: cmp      r3, #0
004a8e3c: beq      #0x4a8e5c
004a8e40: ldr      r3, [fp, #-0xc]
004a8e44: cmp      r3, #0
004a8e48: beq      #0x4a8e54
004a8e4c: ldr      r0, [fp, #-0xc]
004a8e50: bl       #0x53a078
004a8e54: mov      r3, #0
004a8e58: str      r3, [fp, #-0xc]
004a8e5c: ldr      r3, [fp, #-8]
004a8e60: mov      r0, r3
004a8e64: sub      sp, fp, #4
004a8e68: pop      {fp, pc}
004a8e6c: sub      r3, fp, #0x14
004a8e70: mov      r0, r3
004a8e74: bl       #0x539f88
004a8e78: b        #0x4a8e7c
004a8e7c: sub      r3, fp, #0x1c
004a8e80: mov      r0, r3
004a8e84: bl       #0x539f48
004a8e88: bl       #0x539ef8
004a8e8c: andseq   ip, r8, r4, lsl #4
