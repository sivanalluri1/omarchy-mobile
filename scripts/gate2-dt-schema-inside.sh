#!/bin/bash
# Offline Linux container only: local source/build volume, no tablet/device tools.
set -euo pipefail
cd /work/src
patch=/project/patches/mainline/gate2/7.3.3/0001-align-dt-names-and-describe-driver-supported-properties.patch
# Accept only the exact before/after source state; never force a failed patch.
if git apply --reverse --check --whitespace=error-all "$patch" 2>/dev/null; then
    : # Exact reviewed patch is already applied.
else
    git apply --check --whitespace=error-all "$patch"
    git apply --whitespace=error-all "$patch"
fi
out=/work/dt-schema-review
mkdir -p "$out"
make O=/work/out ARCH=arm64 W=1 DTC_FLAGS=-@ -j2 qcom/sm7125-samsung-gta4xlve.dtb
bindings=(Documentation/devicetree/bindings/{arm/qcom,net/bluetooth/qcom\,wcn3990-bt,pinctrl/qcom\,sc7280-lpass-lpi-pinctrl,remoteproc/qcom\,sm6350-pas,sound/ti\,tas2562}.yaml)
dt-doc-validate "${bindings[@]}" >"$out/meta.log" 2>&1
[ ! -s "$out/meta.log" ]
dt-mk-schema -j Documentation/devicetree/bindings >"$out/processed-schema.json" 2>"$out/schema-build.log"
[ ! -s "$out/schema-build.log" ]
cp /work/out/arch/arm64/boot/dts/qcom/sm7125-samsung-gta4xlve.dtb "$out/board.dtb"
fdtoverlay -i "$out/board.dtb" -o "$out/merged.dtb" /work/dt-out/gta4xlve-overlay-explicit.dtbo
dt-validate -s "$out/processed-schema.json" "$out/merged.dtb" >"$out/validation.log" 2>&1
# dt-validate can emit diagnostics while exiting zero.
[ ! -s "$out/validation.log" ]
python3 /project/scripts/validate-mainline-dtb.py "$out/board.dtb" "$out/merged.dtb" --schema-log "$out/validation.log" >"$out/validation.json"
python3 /project/tests/gate2_dt_schema_regressions.py "$out/merged.dtb" "$out/processed-schema.json" "$out/negative-fixtures" >"$out/regressions.json"
