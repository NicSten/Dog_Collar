# Dog Collar

Bluetooth vibration/tone training collar controlled from a Garmin Instinct 3 Tactical Solar.
Seeed XIAO nRF52840 + 400 mAh LiPo + ERM motor + piezo in a sealed PETG case. Stenlund Industries.

![Enclosure assembly](docs/img/collar_assembly.png)

| Folder | Contents |
|---|---|
| `firmware/` | Collar firmware (PlatformIO, Arduino Bluefruit) — phase 1, not written yet |
| `watch-app/` | Connect IQ app (Monkey C) — phase 2 |
| `mechanical/` | Parametric OpenSCAD enclosure and build script |
| `docs/` | Status, GATT profile, pinout, BOM |
| `tools/` | Generators for docs |

Status and phases: [docs/PROJECT_STATUS.md](docs/PROJECT_STATUS.md)

## Build the enclosure

```
bash mechanical/tools/build.sh      # needs openscad; writes mechanical/out/*.stl
```

Print base and lid in PETG, boot in TPU 95A. CI also exports the STLs as a downloadable artifact on every push.

## Regenerate the BOM

```
python3 tools/make_bom.py           # docs/bom.csv -> docs/BOM.md
```
