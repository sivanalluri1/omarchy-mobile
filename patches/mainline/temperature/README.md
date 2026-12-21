# Battery thermistor correction (7.3.3)

Apply after the pinned port's 25 patches, both Gate 1 fixes, and the Gate 2 DT/schema
follow-up. Do not combine with an unreviewed/LTS series. Linux base remains
`d50d994bffa3c7c6db2d8bc4c5f0c55e3f46b0cd`.

The actual SM-P613 uses PM6150 ADC5 AMUX_THM3_100K_PU (0x4f), ratiometric,
200 us settling, and its own 23-pair raw-code/temperature table. The exact table is
captured in docs/build-records/temperature/recovery-sensor-comparison.json. Ten
concurrent recovery readings match the table and differ from the SM5714 SRAM
sensor by about 14.5 C. No offset adjustment or guessed thermistor curve is used.

- Add raw conversion support on ADC5's 0x4f thermistor channel, preserving its
  existing processed interface. ADC7 behavior is unchanged.
- Wire only the tablet's DT node to its calibrated ADC channel/table; include a
  binding with mutual input/table requirements.
- Use that channel for power_supply battery `temp` (tenths C). Missing channels,
  conversion errors, malformed tables and out-of-range codes do not return cached,
  zero or clamped safe temperatures. Boards without the optional input report
  ENODATA for battery temperature.
- Retain the original, mathematically equivalent Samsung SRAM conversion through
  a separate read-only hwmon sensor labelled "not battery thermistor". No change
  to charger programming or charging-control admission.
- Add IIO/HWMON build dependencies. The target's normalized config and exported
  module symbol/version file remain byte-identical to the prior build.

`tests/test_sm5714_temperature.py` compiles the production C helper, checks all
calibration knots and live recovery samples, validates the full 16-bit ADC domain,
checks error behavior and exhaustively compares every gauge register word with
Samsung's original conversion. `tests/check_sm5714_temperature_dtb.py` exercises
four invalid binding fixtures. Full DT schema/identity/range checks must pass.

This corrects measurement provenance. It does not establish qualified charging,
battery thermal cutoffs, watchdog behavior or a tested Omamobile desktop.
