# LiteAIRotationPredict descriptor

## Location

- Name string: \`LiteAIRotationPredict\`, component-05 payload offset \`0x621B1\`.
- Descriptor/table candidate: payload offset \`0x93D48\`.
- Name pointer observed in the descriptor: runtime address \`0x100F21B1\`.
- Component-05 disassembly base: \`0x10090000\`.

## Raw descriptor observations

The descriptor begins with the name pointer, followed by fields including:

\`\`\`text
0x00020000
0x00000100
0x00000000
0x00001E64
0x00000000
\`\`\`

The following callback-like offsets are present:

\`\`\`text
0x0CA619
0x0CA5F9
0x0CA661
0x0CA5D5
0x0CA5E1
0x0CA5DD
0x0CA645
\`\`\`

With component base \`0x10090000\`, these point into a small routine cluster around runtime addresses \`0x1015A5D4\`–\`0x1015A668\`.

## Callback behavior observed

Several routines call a shared getter at runtime address \`0x10146EAC\` and access fields in the returned object:

- one callback reads a byte at object offset \`0x10B\` and writes a small result record;
- another reads bytes at offsets \`0xB5\`, \`0xB6\`, and \`0xB7\`;
- nearby callbacks appear to provide paired read/write or dispatch operations.

This is consistent with a module descriptor exposing state/configuration fields. The exact semantic names of these fields have not yet been established.

## Interpretation limits

- The string name strongly associates this descriptor with a rotation-prediction module.
- It does **not** by itself prove that the module is a neural network.
- The repeated \`0xCB11F19C\` records previously suspected to be model weights are SBC audio frames, so they must not be attributed to this module.
- The descriptor's numeric fields and callback contracts still need to be mapped before assigning exact property meanings.

## Next step

Trace the shared object returned by \`0x10146EAC\`, identify its allocation/initialization path, and map the fields at offsets \`0xB5\`–\`0xB7\` and \`0x10B\` to their producers and consumers.
