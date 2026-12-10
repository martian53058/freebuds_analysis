# Route A: actual LDAC playback and independent research scope

## Owner-confirmed observations
- Current negotiated Bluetooth audio codec reported by owner: LDAC.
- Huawei AI Life on target non-Huawei Android exposes none of Spatial Audio, Fixed Spatial Audio or Head-tracked Spatial Audio.
- Prior paired-device HVS trial had real quaternion telemetry while music played, but no audible off/on difference. The current codec report is owner-provided, not independently logged at the timestamps of the earlier trial.

## Scope decision
Owner explicitly excludes Huawei AI Life as an analysis or implementation route.
Do not investigate its internals, request further screenshots of it, or make
it a prerequisite. Concentrate on existing firmware/audio signal-path evidence
and ordinary supported Android interfaces. Original target remains actual
head-tracked spatial audio on FreeBuds Pro 3, not visualization or unrelated
earbud functions.

## New static codec evidence
From already-uploaded Component05 and Component04 using strings -a -t x.
All positions below are component payload offsets.
- Component05: ldac_dec 0x64C49, A2DP:LDAC 0x65867,
  A2DP:LDAC_96K 0x65871. Separate L2HC labels at 0x64C40 and 0x65831.
- Component04: LDAC compiler records near 0xF85CE through 0xF882C
  and ldac_library 0xF9021. L2HC3.0 at 0x12C790.
These establish distinct codec-related string evidence, not proof of
running decode paths, native HVS compatibility, or placement of spatial
processing. No new device control, command probing or firmware alteration.

## Implication
The confirmed current codec is LDAC; the prior negative audible HVS result
remains. Do not assume that changing the codec alone enables spatial sound.
The official documentation identifies HD spatial audio as part of a compatible
Huawei ecosystem, not proof of an LDAC-specific prohibition. Reject the
unsupported inference that a received quaternion automatically changes audio.
Determine whether a codec-independent, supported spatial audio path exists
using read-only evidence. A compatible Huawei reference device would be
informative but is not a prerequisite for recording current findings.
