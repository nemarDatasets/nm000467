import argparse
import collections
import hashlib
import sys
from pathlib import Path

import mne
import numpy as np
import pandas as pd
import scipy.io
import scipy.signal



def sha256(path: Path) -> str:
    h = hashlib.sha256()
    with open(path, "rb") as f:
        for chunk in iter(lambda: f.read(1 << 24), b""):
            h.update(chunk)
    return h.hexdigest()


def channel_entries(vhdr: Path) -> list[list[str]]:
    entries, section = [], None
    for line in vhdr.read_text(encoding="utf-8").splitlines():
        if line.startswith("["):
            section = line.strip()
        elif section == "[Channel Infos]" and line.startswith("Ch") and "=" in line:
            entries.append(line.split("=", 1)[1].split(","))
    return entries


def stimulation_peaks(raw: mne.io.BaseRaw, events: pd.DataFrame) -> np.ndarray:
    # seeg_processing.m steps 1.1, 1.2.a, 1.3, 1.4 (rejection mask not applied), as |peak|
    fs = raw.info["sfreq"]
    names = raw.ch_names
    dc = names.index("DC01")
    n_ch = min(dc, next(i for i, n in enumerate(names) if "EKG" in n))
    x = raw.get_data(units="uV")
    t = np.arange(x.shape[1]) / fs
    b, a = scipy.signal.butter(6, 10, "highpass", fs=fs)
    out = np.full((len(events), n_ch), np.nan)
    for j, ev in enumerate(events.itertuples()):
        idx = np.flatnonzero((t >= ev.onset) & (t <= ev.onset + ev.duration - 1))
        seg = x[:, idx[0] - 2 : idx[-1] + 3]
        y = seg[dc]
        locs, _ = scipy.signal.find_peaks(np.where(y >= 1e4, y, -np.inf), distance=int(fs))
        pp = scipy.signal.filtfilt(b, a, seg[:n_ch], axis=1, padlen=3 * (len(b) - 1))
        win = np.stack([pp[:, locs + k] for k in (-1, 0, 1)])  # shape: (3, n_ch, n_peaks)
        per_peak = [np.bincount(col, minlength=3).argmax() for col in np.abs(win).argmax(0).T]
        shift = np.bincount(per_peak, minlength=3).argmax() - 1
        out[j] = np.abs(pp[:, locs + shift].mean(1))
    return out


def main() -> None:
    parser = argparse.ArgumentParser()
    parser.add_argument("root", type=Path, help="nm000467 dataset root")
    parser.add_argument("release", type=Path, help="External release directory containing MANIFEST.txt")
    parser.add_argument("subject", help="BIDS label without prefix")
    parser.add_argument("measurement", type=Path, help="Source measurement MAT file")
    args = parser.parse_args()
    root, release = args.root, args.release
    sub, mat_path = args.subject, args.measurement
    suffix = mat_path.stem.removeprefix("measured_")
    lines = (release / "MANIFEST.txt").read_text().splitlines()
    manifest = {path: digest for digest, path in (line.split(maxsplit=1) for line in lines if line.strip())}
    print("| file | SEEG rows | ECG rows | TRIG rows | header entries with a unit field | MNE unit "
          "| .eeg and measured_*.mat sha256 = release MANIFEST | blocks | peaks compared "
          "| Pearson r | slope ours / authors' |")
    print("|---|---|---|---|---|---|---|---|---|---|---|")
    stem = root / f"sub-{sub}/ieeg/sub-{sub}_task-csep"
    types = collections.Counter(pd.read_csv(f"{stem}_channels.tsv", sep="\t")["type"])
    entries = channel_entries(Path(f"{stem}_ieeg.vhdr"))
    n_unit = sum(len(e) >= 4 and e[3].strip() != "" for e in entries)
    raw = mne.io.read_raw_brainvision(f"{stem}_ieeg.vhdr", preload=True, verbose="error")
    mne_units = ", ".join(sorted(set(raw._orig_units.values())))
    events = pd.read_csv(f"{stem}_events.tsv", sep="\t")
    ours = stimulation_peaks(raw, events)
    in_manifest = (
        sha256(Path(f"{stem}_ieeg.eeg")) == manifest[f"data/sub-{sub}/ieeg/sub-{sub}_task-csep_ieeg.eeg"]
        and sha256(mat_path) == manifest[f"output_matlab/measured_{suffix}.mat"]
    )
    mat = scipy.io.loadmat(mat_path, squeeze_me=True, struct_as_record=False)
    authors = np.abs(mat[f"measured_{suffix}"].peaks_mon.astype(float))
    assert ours.shape == authors.shape, (sub, ours.shape, authors.shape)
    ok = np.isfinite(ours) & np.isfinite(authors)
    o, a = ours[ok], authors[ok]
    print(f"| sub-{sub}_task-csep | {types['SEEG']} | {types['ECG']} | {types['TRIG']} | {n_unit} of {len(entries)} "
          f"| {mne_units} | {'yes' if in_manifest else 'NO'} | {len(events)} | {ok.sum()} of {ours.size} "
          f"| {np.corrcoef(o, a)[0, 1]:.4f} | {(o @ a) / (a @ a):.4f} |")
    print(f"\nPython {sys.version.split()[0]}, MNE {mne.__version__}, "
          f"numpy {np.__version__}, scipy {scipy.__version__}, pandas {pd.__version__}")


if __name__ == "__main__":
    main()
