# Route A: audio-render boundary after owner listening test

## Superseding hardware observation (2026-12-10)
CONFIRMED_RUNTIME (owner report; assistant did not operate hardware): music played
during the paired-device v0.3 test. The owner heard no difference before versus
after enabling HVS. Native pose stream remains supported by the earlier log
(887 frames, 29.6 Hz, 102.5° relative movement). Audio output did not demonstrate
audible spatial tracking in this configuration. This is a negative subjective
comparison, not proof that the renderer is absent; content, codec, effect mode,
wear state, quantitative acoustic response and exact hardware switching
conditions are not fully controlled. Android Spatializer was disabled at query.

## Public product boundary
Huawei's [official spatial audio support page](https://consumer.huawei.com/ca/support/content/en-us15902980/)
(consulted 2026-12-10, HD spatial audio / Unlimited spatial audio / FAQ Q1)
distinguishes HD spatial audio, which includes Pro 3 and depends on compatible
Huawei devices/software plus the L2HC ecosystem, from a later independent
earbud stereo-rendering mode that supports arbitrary source devices. Pro 3 is not
listed in the latter mode. The page says stereo content can be rendered in the HD
mode, so stereo music alone is not a sufficient explanation for this outcome.
It does not establish precisely which DSP stages run on each device, nor which
codec was active during this owner's trial. The compatibility wording varies
between the HD setup section (selected EMUI 13+ models) and FAQ (HarmonyOS 4+);
do not treat either as a proof of architecture.

## Static evidence from the existing GitHub layers
Input paths: firmware/components/component_05.bin, component_04.bin and
analysis/component04/hif-directory.json. All addresses in the table are
component payload offsets; see the generated JSON for HIF candidate mappings.
Independent registration references do not prove executable call chains.

| ID | Evidence | Payload offset | Interpretation |
|---|---|---|---|
| HVS-RENDER-001 | Component05 ANCHT CS, scene recognition and HAL module descriptors | 0x5B360, 0x5B384, 0x5BF70 | Strong ANC context from associated parameter, wind microphone and ANC control names; ANCHT acronym alone is not evidence of head-tracked spatial rendering. |
| HVS-RENDER-002 | Component05 Histen module descriptor | 0x5B874 | Distinct effect-control registry; relationship to real spatial tracking UNKNOWN. |
| HVS-RENDER-003 | Component04 Histen TWS and Mini module-name literals | 0x6FE28, 0x6FEEC | Candidate literal references in separate regions at 0x33264 and 0x353F8; no proof of processing invocation or quaternion input. |
| HVS-RENDER-004 | Component04 Histen Mini version, L2HC3.0 and compiler source-path markers | 0x67E90, 0x12C790, 0x133DA4, 0x133F4C | Histen and L2HC decoder evidence; no proof of a spatial metadata decoder, current negotiated codec or renderer location. |
| HVS-RENDER-005 | Component05 spatial status-format marker and Component04 audio/sink binaural sync names | 0x5FC1F; 0x6C540, 0x6C7D0 | Spatial field semantics unknown; interbud synchronization may be distinct from binaural rendering. |

This corrects the historical interpretation of ANCHT/AT^HT as a likely direct
spatial-render path. Its actual function must not be assumed from the name or
from an HVS ACK. The prior static HVS pose analysis and genuine observed pose
stream are unchanged. No new private commands, control probing, device access
or firmware modifications were performed.

## Hypotheses and discrimination

- A1: headset independently renders ordinary Bluetooth stereo when a supported
  spatial mode is active. The owner result is negative for HVS-only enabled
  state, and the official product distinction weakens this hypothesis for Pro 3.
  It is not yet conclusively excluded.
- A2: HD spatial audio is a distributed phone/headset pipeline that additionally
  needs source-side rendering or coordination. Official compatibility and
  real HVS pose uplink support the plausibility, but exact partition is UNKNOWN.
- A3: another supported normal configuration prerequisite was missing during
  the test (codec, wear, effect enable, mode, or content). Not proven; cannot
  be resolved from strings or pose log alone.

Next minimal evidence: record the currently negotiated Bluetooth audio codec
from normal phone settings during playback (do not force a selection), whether
the official app offers a Spatial Audio setting for Pro 3, and, if a compatible
Huawei phone becomes available, compare normal documented off/fixed/head-tracked
modes with both earbuds worn, phone fixed and same audio. No raw capture or
device identifier is needed for this step. If no compatible Huawei device is
available, the audio-render partition remains unresolved; do not present an
untested headset-native command as the final solution.

## Reproduce
Run from repository root:
```
python -m tools.inspect_hvs_render_boundary firmware/components/component_05.bin firmware/components/component_04.bin analysis/component04/hif-directory.json --out analysis/component04/hvs-render-boundary.json
python -m unittest discover -s tests -p test_hvs_render_boundary.py -v
PYTHONPATH=../toolchain-arm python tools/run_tests_with_timeout.py --per-module-timeout 45 --overall-timeout 300
```
Three new executable tests: real-layer descriptor/marker parsing, synthetic
candidate mapping/missing-name behavior, and repeated/missing marker behavior.
Full existing functional regression plus new tests: 32 modules / 102 cases,
zero failures, timeouts or skipped-by-timeout modules. These tests run on host,
not the headset; neither audible renderer nor codec negotiation is verified.
