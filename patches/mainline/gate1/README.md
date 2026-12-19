# Gate 1 follow-up patches (source-only, uncompiled)

Apply **only after** the 25-patch gta4xlve-pmos series at
`ac40ad2236515ed363f589ae9ffce851e01a2290`, using the matching version directory.
Base identities and the initial audit are in docs/build-records/mainline-port-audit.json.
These are local review patches, not upstream submissions or hardware-qualified fixes.

1. `0001-sm5714-diagnostic-read-only.patch`: correct charger regmap to 8-bit values;
   propagate every status-read error; remove all charge-control writes and inherited
   phone current/termination policy from the tablet node. This preserves telemetry
   but **does not stop any firmware-configured charging** and does not implement
   charging safety. No control sysfs setter or writable charge policy is added.
2. `0002-sm5714-fg-return-before-soc-calculation-on-error.patch`: return the SRAM
   read error before computing capacity/charge/energy from an uninitialized SOC.

The driver code retains its original GPL-2.0-only provenance. Local changes should
receive appropriate human authorship/sign-off review before upstream submission.
No claim of compilation or runtime correctness follows from a patch-application check.

Managed charging remains unavailable until byte access is confirmed on hardware,
source negotiation, thermal/voltage/current/termination/watchdog policy are implemented
and qualified, including failures and shutdown. This is the bounded diagnostic
alternative permitted by Gate 1, not a daily-use charging solution.
