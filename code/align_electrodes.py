#!/usr/bin/env python3
"""Electrode name correction, external review by J. Gadonneix (Oct 2026). Deterministic, idempotent; run from the dataset root.
electrodes.tsv names lacked the `-ref` suffix of the channel names (release BrainVision/channels.tsv: `C1-ref`; release
electrodes.tsv: `C1`), so readers could not attach positions to channels. Each electrode row whose name + "-ref" is a SEEG
channel name of that subject takes that channel name (coordinates unchanged). Rows without such a channel keep their name.
The source electrode tables are separate from this conversion.
(The units change of Julien Gadonneix's PR #1 is not touched here.)"""
import csv, glob, io, os

ROOT = os.getcwd(); changed = []


def rtsv(p):
    with open(p, newline="", encoding="utf-8") as f:
        r = list(csv.reader(f, delimiter="\t"))
    return r[0], r[1:]


summary = []
for el in sorted(glob.glob(f"{ROOT}/sub-*/ieeg/*_space-Other_electrodes.tsv")):
    sd = os.path.dirname(el)
    seeg = set()
    for ct in glob.glob(f"{sd}/*_channels.tsv"):
        h, rows = rtsv(ct)
        seeg.update(r[0] for r in rows if r[h.index("type")] == "SEEG")
    h, rows = rtsv(el)
    n = 0; kept = []
    for r in rows:
        if r[0] in seeg:
            continue
        if r[0] + "-ref" in seeg:
            r[0] = r[0] + "-ref"; n += 1
        else:
            kept.append(r[0])
    assert len({r[0] for r in rows}) == len(rows)
    buf = io.StringIO(); w = csv.writer(buf, delimiter="\t", lineterminator="\n"); w.writerow(h); w.writerows(rows)
    if buf.getvalue() != open(el, encoding="utf-8").read():
        open(el, "w", encoding="utf-8").write(buf.getvalue()); changed.append(os.path.relpath(el, ROOT))
    nch = sum(1 for r in rows if r[0] in seeg)
    summary.append((os.path.basename(el).split("_")[0], len(rows), nch, kept, sorted(seeg - {r[0] for r in rows})))
    print(f"{os.path.relpath(el, ROOT)}: renamed {n}; rows {len(rows)}; rows = channel {nch}; rows without channel {kept}; "
          f"SEEG channels without electrode row {len(seeg - {r[0] for r in rows})}")
