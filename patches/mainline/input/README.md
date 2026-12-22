# Samsung HX83102E extended reports

Apply the matching7.3.3 patch after the25 pinned port patches, Gate1/Gate2 changes
and the thermistor correction. No unrelated kernel version is admitted.

Only the board-specific `samsung,gta4xlve-hx83102e` compatible selects the80-byte
Samsung report. Generic compatible/chip profiles keep56-byte report validation.
The first56 bytes retain coordinate/count offsets;24 Samsung finger metadata
bytes extend the integrity-check span. A whole128-byte SPI event stack is read
once, with a131-byte header/payload scratch buffer; diagnostic tail bytes are
consumed even when a report fails validation. Bad checksums and all-zero reports
are rejected rather than converted into false releases. No touch flash update,
checksum bypass, undocumented register writes or firmware replacement is added.

`tests/test_himax_report.py` compiles the production helper and checks legacy and
extended frames, every single-bit corruption, zero data, invalid sizes/null input
and tail exclusion. Set P613_HIMAX_SOURCE to the patched driver directory.
`native/mainline-touch-probe.c` is a bounded read-only evdev observer for actual
press/move/release tests, separate from a compositor. Passing helper tests does
not establish actual input, multi-touch, S Pen or suspend behavior.

Source/recovery evidence and current admission state are recorded in
`docs/mainline-input-graphics.md` and `docs/build-records/input-graphics/`.
