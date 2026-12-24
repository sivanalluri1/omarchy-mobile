#!/usr/bin/env python3
"""Build a private /lib/firmware tree with the Wi-Fi files in the right places.

Starts from the existing private Gate 4 stage. Every Wi-Fi input is pinned by
SHA256. Without --board the tree is still built, but reported incomplete:
Wi-Fi must not be started with another device's calibration.
"""
import argparse
import hashlib
from pathlib import Path
import shutil
import sys

WCN = Path("ath10k/WCN3990/hw1.0")
OWN = Path("qcom/sm7125/gta4xlve")
WLANMDSP = "05b4f319cc24ede02b0c6b37762e921cac57a25692faad145976252cb27eb261"
# linux-firmware 599764611a8ac213c6aa6dad17c941c2f46b53cb
FIRMWARE5 = "fef6539e0127579536bc977be57a90d018b83f2931fedc3a8870fbe38d6c4127"
# Samsung vendor wlan/qca_cld/bdwlan.bin (docs/build-records/radio-firmware.json)
BOARD = "a3b0033ac112be147d9d61fdfcf7401a45ba4120bdb770dd9fb97c45bd72516d"


def verify(path, digest):
    actual = hashlib.sha256(path.read_bytes()).hexdigest()
    if actual != digest:
        raise SystemExit(f"{path.name}: SHA256 {actual}, expected {digest}")


def stage(base, firmware5, out, board=None):
    if out.exists():
        raise SystemExit(f"refusing to overwrite {out}")
    # Older stages put wlanmdsp.mbn beside the ath10k files, where tqftpserv
    # never looks. Accept either place, always write the right one.
    source = next((p for p in (base / OWN / "wlanmdsp.mbn",
                               base / WCN / "wlanmdsp.mbn") if p.is_file()), None)
    if source is None:
        raise SystemExit("no wlanmdsp.mbn in the base stage")
    verify(source, WLANMDSP)
    verify(firmware5, FIRMWARE5)
    if board:
        verify(board, BOARD)
    shutil.copytree(base, out, ignore=shutil.ignore_patterns(
        "wlanmdsp.mbn", "board*.bin*", "firmware-*.bin*", ".DS_Store", "._*"))
    (out / WCN).mkdir(parents=True, exist_ok=True)
    (out / OWN).mkdir(parents=True, exist_ok=True)
    shutil.copyfile(source, out / OWN / "wlanmdsp.mbn")
    shutil.copyfile(firmware5, out / WCN / "firmware-5.bin")
    if board:
        shutil.copyfile(board, out / WCN / "board.bin")
    return bool(board)


def main():
    p = argparse.ArgumentParser(description=__doc__)
    p.add_argument("--base", type=Path, required=True)
    p.add_argument("--firmware5", type=Path, required=True)
    p.add_argument("--board", type=Path)
    p.add_argument("--out", type=Path, required=True)
    a = p.parse_args()
    if stage(a.base, a.firmware5, a.out, a.board):
        print("complete: Wi-Fi firmware tree staged")
        return 0
    print("INCOMPLETE: board.bin missing; do not start Wi-Fi with this tree")
    return 3


if __name__ == "__main__":
    sys.exit(main())
