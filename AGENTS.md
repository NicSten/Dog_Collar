# Dog Collar: instructions for coding agents

- Read `docs/PROJECT_STATUS.md` first. Phases are numbered there and must be visible in code
  (firmware: `FEATURE_*` flags in `firmware/include/phases.h`, one PlatformIO env per phase).
- Phase 4 (field test) is locked until Nic unlocks it.
- One branch per thread. Pull requests to main are merged as soon as checks pass (Nic's standing rule).
- Guides, BOMs and drawings live under `docs/`. Generate outputs from scripts and edit the scripts:
  `docs/bom.csv` → `python3 tools/make_bom.py`; enclosure → `bash mechanical/tools/build.sh`.
  Do not commit `mechanical/out/`.
- `docs/GATT_PROFILE.md` is the contract between firmware and watch app. `docs/PINOUT.md` is the
  pin source of truth. Change code and docs together.
- Say what hasn't been tested on real hardware. Give prices as estimates.
- Updates to Nic: brief. Lead with what's done, then anything that needs him. Attach renders and files.
