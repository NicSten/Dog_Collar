#!/usr/bin/env python3
"""Generate docs/BOM.md from docs/bom.csv. Edit the CSV, not the Markdown."""
import csv
import pathlib
import urllib.parse

root = pathlib.Path(__file__).resolve().parent.parent
rows = list(csv.DictReader(open(root / "docs" / "bom.csv", newline="")))

lines = [
    "# Bill of materials",
    "",
    "Generated from `docs/bom.csv` by `tools/make_bom.py`. Do not edit by hand.",
    "Prices are estimates. Links are Amazon searches, since listings change often.",
    "",
    "| Part | Qty | Notes | ~$ each | Buy |",
    "|---|---|---|---|---|",
]
total = 0.0
for r in rows:
    qty = int(r["qty"])
    each = float(r["est_usd_each"])
    total += qty * each
    url = "https://www.amazon.com/s?k=" + urllib.parse.quote_plus(r["amazon_search"])
    lines.append(f"| {r['part']} | {qty} | {r['notes']} | {each:g} | [Amazon]({url}) |")
lines += ["", f"**Estimated parts total: about ${total:.0f}** (filament and shop stock not counted).", ""]

(root / "docs" / "BOM.md").write_text("\n".join(lines))
print(f"wrote docs/BOM.md ({len(rows)} lines, ~${total:.0f})")
