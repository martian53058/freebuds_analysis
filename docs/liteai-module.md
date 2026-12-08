# LiteAIRotationPredict descriptor — corrected 2026-12-09

Name source address 0x100F21B1, descriptor 0x10123D48 (payload offset 0x93D48). Registry word at 0x101CF074 points to this descriptor, loaded into global 0x002B42B4 by task37 creator. Startup copy mapping: source 0x10094650, runtime 0x80188, length 0x52AB8. Do not add image base to copied pointers.

| Offset | Thumb pointer | Source instruction address |
|---|---|---|
| +0x18 | 0xca619 | 0x100deae0 |
| +0x1c | 0xca5f9 | 0x100deac0 |
| +0x20 | 0xca661 | 0x100deb28 |
| +0x24 | 0xca5d5 | 0x100dea9c |
| +0x28 | 0xca5e1 | 0x100deaa8 |
| +0x2c | 0xca5dd | 0x100deaa4 |
| +0x30 | 0xca645 | 0x100deb0c |

The old callback attribution to 0x1015Axxx and getter/serialization claims are withdrawn. +0x20 is the input callback; +0x24 is a gate; +0x28 invokes the predictor and postprocess. The remaining callback semantics and physical output are not fully established. A module name does not prove an AI/NN implementation. See [complete raw evidence](../research/2026-12-09-rotation-task-liteai-and-uart-dispatch.md).
