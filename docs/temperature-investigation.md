# SM-P613 temperature source investigation

Confirmed root cause: the earlier comparison used **different sensors**, not a
constant temperature offset. In the same running Lineage Recovery, ten paired
samples report battery 28.9 C and SM5714 gauge 43.4–43.5 C. Every battery result
matches interpolation of its raw ADC code through the actual board's thermistor
table. Evidence: [paired readings](build-records/temperature/recovery-sensor-comparison.json).

Pinned Samsung source `21b136df15332dfc3569223a3b5784f778ae8b40`:

- `sm5714_fuelgauge.c`: reads SRAM 0x07, applies the same sign/magnitude conversion
  as mainline and stores it as `temp_fg`. The battery-service temperature written
  into `info.temperature` is a different value.
- `sec_battery.c` / `sec_adc.c`: thermal_source=2 selects ADC, reads `adc-temp` raw,
  and interpolates the board temperature table.
- Actual recovery DTB: ADC provider is PM6150 ADC5, channel 0x4f
  (AMUX_THM3_100K_PU), ratiometric, 200 us settling; 23 calibration pairs describe
  battery temperature, independent of the gauge SRAM reading.

The existing mainline gauge exports SRAM 0x07 as a battery power_supply `temp`,
whose ABI promises TBAT. That labels the gauge sensor as the battery thermistor.
Do not subtract a measured offset, change the proven conversion, or infer an
actual battery overheating event from the earlier comparison alone.

Implementation/validation in progress: use the real ADC channel/table for TBAT,
retain the gauge SRAM sensor separately with an explicit hwmon label, and return
errors on missing/invalid measurements. Charging control remains unchanged and
unqualified. Desktop integration is paused. Ambient comparisons will validate
sensor selection; no intentional battery heating/cooling test is included.
