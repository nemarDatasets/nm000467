#!/usr/bin/env python3
"""nm000467 text fix, external review by J. Gadonneix (Oct 2026). Deterministic, idempotent; run from the dataset root.
electrodes.tsv names lacked the `-ref` suffix of the channel names (release BrainVision/channels.tsv: `C1-ref`; release
electrodes.tsv: `C1`), so readers could not attach positions to channels. Each electrode row whose name + "-ref" is a SEEG
channel name of that subject takes that channel name (coordinates unchanged). Rows without such a channel keep their name.
The release's own electrodes.tsv stays unchanged in sourcedata/. README sentence and CHANGES bullet updated.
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

rp = f"{ROOT}/README"; s = open(rp, encoding="utf-8").read(); s0 = s
old = "The names in electrodes.tsv match the channel names without the `-ref` suffix."
new = ("The names in electrodes.tsv are the channel names\n  (the release electrodes.tsv omits the `-ref` suffix; it was added here, Oct 2026, so that positions attach to channels; the\n"
       "  release file is unchanged in sourcedata/). Electrode rows without a recorded channel keep the release name (sub-s1 `M9`,\n"
       "  sub-s2 `V1`); SEEG channels without a position row: sub-s2 14, sub-s3 6 (not in the release electrodes.tsv).")
if old in s:
    s = s.replace(old, new)
if s != s0:
    open(rp, "w", encoding="utf-8").write(s); changed.append("README")

cp = f"{ROOT}/CHANGES"; c = open(cp, encoding="utf-8").read()
if "external review by J. Gadonneix" not in c:
    L = c.split("\n"); i = 1
    while i < len(L) and L[i].startswith("  "):
        i += 1
    L.insert(i, "  - (Oct 2026, external review by J. Gadonneix) electrodes.tsv: names carry the `-ref` suffix of the channel names (release file unchanged in sourcedata/), so positions attach to channels; README updated; converter code/o5c_D_convert_intl3.py aligned.")
    open(cp, "w", encoding="utf-8").write("\n".join(L)); changed.append("CHANGES")
print("CHANGED", len(changed), changed)
