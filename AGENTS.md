# Project collaboration

Read HANDOFF.md first, then the latest PROGRESS.md/PLAN.md entries. Current owner
instruction pauses tablet work and switches focus to local model setup. Do not
invoke adb, heimdall, tablet SSH or flashing while hardware work is paused.

Keep source, tests and public evidence in Git; commit/push successful milestones
as the owner requested. Private images, keys, firmware/calibration/identity data
and large build outputs stay outside Git on the designated SSD workspace.

Maintain separation between the shelved 4.14 prototype and current7.3.3 hardware
claims. A source/build/schema/VM pass is not a hardware pass. Preserve existing
boot trust/rollback policy; use established tools and stop on security rejection.

For multi-model work, assign a bounded task and use separate worktrees for
concurrent editing. Verify generated code/tests; do not mark hardware checks done
from a model's statement. Do not run expensive model inference and kernel linking
without checking the16 GiB memory budget. Do not prune unrelated Docker resources.
