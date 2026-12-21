# Gate 2 DT/schema follow-up (7.3.3 only)

Apply after the pinned candidate's 25 patches and both Gate 1 follow-ups, to Linux
commit d50d994bffa3c7c6db2d8bc4c5f0c55e3f46b0cd. The 6.18.62 alternative has not
been updated, compiled or validated with this patch. No C driver changes.

This is a local binding/source correction, not accepted upstream hardware support.

- `arm/qcom.yaml`: register the already-used samsung,gta4xlve + qcom,sm7125 tuple;
  leave boot-selection IDs/model strings unchanged.
- TAS2562: describe the uint32 ti,vmon-slot-no that tas2562_parse_dt() already reads;
  do not remove the voltage/current sense slot values to silence validation.
- WCN399x: describe one optional SW_CTRL GPIO sampled using GPIOD_IN in hci_qca.c;
  preserve pin, polarity, UART setup and all-zero private-address placeholder.
- LPASS: permit only the existing SC7280 string or exact SC7180 + SC7280 fallback
  tuple. The SC7280 fallback driver was already selected; no newly inferred driver.
- CDSP: describe the exact SC7180 + SM6350 fallback tuple and let its existing
  five-interrupt and CX/MX conditions apply through `contains`. Keep the six-IRQ
  MPSS case intact. qcom_q6v5_pas.c matches the SM6350 fallback, whose CDSP resource
  uses CX/MX; no fictitious shutdown IRQ or new driver match is added. The tuple's
  real hardware suitability remains unqualified, with firmware absent.
- Rename state children to -pins, SoundWire nodes to soundwire@/codec@, regulator
  containers to regulators-0/1 and volume node to key-vol-up; preserve phandle labels.
- UART sleep: put the pre-existing function=gpio on each per-pin configuration,
  replacing the separate group mux entry. Preserve pulls and GPIO38–41 assignments.
- SD card detect: explicitly request function=gpio for GPIO69 in both states, as
  required by the binding. Existing cd-gpios refers to GPIO69, and the same SoC's
  sc7180-trogdor.dtsi uses these exact GPIO-mux settings. This makes the intended
  mux explicit; hardware ordering/behavior is still untested. Dedicated SDC pins
  retain configuration-only entries without a function property.
- Touch interrupt only: replace deprecated input-enable with output-disable.
  pinctrl-msm.c maps both to oe_bit=0 (documented historical behavior). PMIC
  volume-button input-enable is retained; the PMIC driver is a different controller.
- Drop vibrator's orphan pinctrl-names, which referenced no pinctrl-0; do not invent
  an unverified GPIO57 group or change its enable GPIO.

Run `scripts/gate2-dt-schema-inside.sh` in the documented offline builder. It fails
on nonempty metadata/schema diagnostics even if dt-validate exits zero, then runs
identity/range checks and nine deliberately invalid DTB fixtures. These must be
rejected; schema permissiveness is not a substitute for testing hardware.
