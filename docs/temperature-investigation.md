# SM-P613 temperature source investigation

> **Dated record.** This describes an earlier stage of the mainline port. For the
> current state see [HANDOFF.md](../HANDOFF.md).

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

## Hardware correction validated

The reviewed BOOT-only candidate uploaded successfully through normal Heimdall
(exit0) after a read-only PIT query matched the saved table. The fixed kernel
booted7.3.3-gta4xlve with pinned-key USB SSH, active diagnostic/udev/recovery/guard
services, all82 nonvolatile block nodes read-only and no internal filesystems
mounted. All five native critical hashes matched the expected candidate/baseline.

Twenty samples report TBAT30.2C and gauge40.2–40.4C. Every TBAT value exactly
matches signed integer interpolation of its own raw ADC code through the board's
23-pair lookup table. The gauge is explicitly labelled
`SM5714 SRAM sensor (not battery thermistor)` and uses milli-Celsius; TBAT uses
deci-Celsius. Recovery before the boot reported29.9C; afterward30.1C, with its
separate gauge43.1–43.2C. These are ambient observations, not deliberate heating
or an independent thermometer calibration.

The tablet returned to Lineage Recovery with root ADB. Post-test readback confirms
the corrected BOOT digest and unchanged DTBO/recovery/vbmeta/vbmeta_system. The
collection stderr contained a systemctl missing-bus warning during return, so
recovery entry is established by the independent ADB/hash verification rather
than the collection marker or exit status alone. A later forced-reboot SSH attempt
did not connect and is not counted as an executed recovery operation.

Public evidence: [hardware validation](build-records/temperature/hardware-validation.json).
Reproduce offline checks using `scripts/validate-p613-temperature-log.py` with the
private log and original recovery inventory. Four altered-evidence fixtures
(temperature, hash, RO guard, completion marker) were rejected. Raw logs and images
remain private on SSD. Cloud supervised the hardware checks; local Qwen reviewed
only the public collector script, with its suggestions independently assessed.

Measurement provenance is resolved for this boot. Managed charging, thermal
cutoffs, repeated cold boots and peripheral/desktop qualification remain open.
The native log also contains49 Himax wrong-event-checksum messages; touch firmware
and input are not yet qualified on this kernel. Earlier vendor-kernel successes
do not establish current mainline support. No desktop integration was performed.
