"""o5c lane D: src-intl-3 (Radboud DSC_4020000.14_413, Piastra et al. 2024) -> BIDS-iEEG for NEMAR.
The release already holds a BIDS tree (files/data). We copy the BrainVision .eeg byte-identical (sha256 checked against the
release MANIFEST.txt), rewrite only the DataFile/MarkerFile lines of the .vhdr/.vmrk (they point at pre-rename names
subjN_ieeg.*), fix the channel counts in *_ieeg.json, add events.json / participants.json / README, and withhold the T1w and CT
volumes (not defaced; not distributed). The rest of the release (scripts, meshes, model outputs) goes to sourcedata/.
Usage: python o5c_D_convert_intl3.py <files root> <bids out>"""
import csv, glob, hashlib, json, os, re, shutil, sys
import numpy as np
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from b3w10_common import wtsv, wjson, sha256_file

SRC, OUT = sys.argv[1], sys.argv[2]
DATA = os.path.join(SRC, "data")
REPORT = {"subjects": {}, "sourcedata_files": 0, "withheld": []}
man = {}
for line in open(os.path.join(SRC, "MANIFEST.txt")):
    p = line.split()
    if len(p) == 2:
        man[p[1]] = p[0]


def fix_bv_text(txt, eegname, vmrkname):
    txt = re.sub(r"^DataFile=.*$", f"DataFile={eegname}", txt, flags=re.M)
    txt = re.sub(r"^MarkerFile=.*$", f"MarkerFile={vmrkname}", txt, flags=re.M)
    return txt


os.makedirs(OUT, exist_ok=True)
for sd in sorted(glob.glob(os.path.join(DATA, "sub-*"))):
    sub = os.path.basename(sd)
    od = os.path.join(OUT, sub, "ieeg"); os.makedirs(od, exist_ok=True)
    stem = f"{sub}_task-csep"
    rep = {}
    # data: byte-identical copy + manifest sha256
    eeg_src = os.path.join(sd, "ieeg", f"{stem}_ieeg.eeg"); eeg_dst = os.path.join(od, f"{stem}_ieeg.eeg")
    shutil.copyfile(eeg_src, eeg_dst)
    h = sha256_file(eeg_dst); rel = f"data/{sub}/ieeg/{stem}_ieeg.eeg"
    rep["eeg_sha256"] = h; rep["manifest_match"] = (man.get(rel) == h)
    assert rep["manifest_match"], f"sha256 mismatch for {rel}"
    # headers: only DataFile/MarkerFile lines change
    vh = open(os.path.join(sd, "ieeg", f"{stem}_ieeg.vhdr"), encoding="utf-8", errors="replace").read()
    vm = open(os.path.join(sd, "ieeg", f"{stem}_ieeg.vmrk"), encoding="utf-8", errors="replace").read()
    vh2 = fix_bv_text(vh, f"{stem}_ieeg.eeg", f"{stem}_ieeg.vmrk"); vm2 = fix_bv_text(vm, f"{stem}_ieeg.eeg", f"{stem}_ieeg.vmrk")
    if "Codepage=" not in vh2:
        vh2 = vh2.replace("[Common Infos]\n", "[Common Infos]\nCodepage=UTF-8\n", 1)
    open(os.path.join(od, f"{stem}_ieeg.vhdr"), "w", encoding="utf-8").write(vh2)
    open(os.path.join(od, f"{stem}_ieeg.vmrk"), "w", encoding="utf-8").write(vm2)
    rep["vhdr_lines_changed"] = sum(1 for a, b in zip(vh.splitlines(), vh2.splitlines()) if a != b)
    # channels.tsv: units 'unknown' -> n/a (BIDS vocabulary); everything else as released
    rows = list(csv.DictReader(open(os.path.join(sd, "ieeg", f"{sub}_channels.tsv")), delimiter="\t"))
    cols = list(rows[0].keys())
    for r in rows:
        if r["units"].strip().lower() in ("unknown", ""):
            r["units"] = "n/a"
        if r["status"] in ("", "n/a"):
            r["status"] = "good"
    wtsv(os.path.join(od, f"{stem}_channels.tsv"), cols, [[r[c] for c in cols] for r in rows])
    types = {}
    for r in rows:
        types[r["type"]] = types.get(r["type"], 0) + 1
    rep["channel_types"] = types; rep["n_channels"] = len(rows)
    # ieeg.json: counts fixed from channels.tsv, EpochLength (misused as duration) dropped
    sc = json.load(open(os.path.join(sd, "ieeg", f"{stem}_ieeg.json")))
    sc.pop("EpochLength", None)
    sc["SEEGChannelCount"] = types.get("SEEG", 0); sc["ECGChannelCount"] = types.get("ECG", 0)
    sc["TriggerChannelCount"] = types.get("TRIG", 0); sc["MiscChannelCount"] = types.get("MISC", 0)
    sc["ECOGChannelCount"] = types.get("ECOG", 0); sc["EEGChannelCount"] = types.get("EEG", 0)
    sc["EMGChannelCount"] = types.get("EMG", 0); sc["EOGChannelCount"] = types.get("EOG", 0)
    nch = len(rows); n = os.path.getsize(eeg_dst) // 4 // nch
    sc["RecordingDuration"] = n / sc["SamplingFrequency"]; sc["RecordingType"] = "continuous"
    sc["ElectricalStimulation"] = True
    sc["ElectricalStimulationParameters"] = ("Cortical stimulation on bipolar electrode pairs (stimulated pair = labelstart/labelstop in events.tsv, one pair "
                                             "per ~42 s block); current, pulse shape and frequency are not stated in the release (see the article).")
    sc["Manufacturer"] = sc.get("Manufacturer", "n/a")
    sc["HardwareFilters"] = sc.get("HardwareFilters", "n/a")
    sc["InstitutionName"] = "South China Normal University (data collection per EthicsApprovals in the release)"
    wjson(os.path.join(od, f"{stem}_ieeg.json"), sc)
    rep["n_samples"] = int(n); rep["sfreq"] = sc["SamplingFrequency"]; rep["duration_s"] = n / sc["SamplingFrequency"]
    # electrodes + coordsystem as released (space Other, mm, manually coregistered with the subject's T1/CT, which are not distributed)
    el = list(csv.DictReader(open(os.path.join(sd, "ieeg", f"{sub}_electrodes.tsv")), delimiter="\t"))
    ecols = list(el[0].keys())
    # jfb1030 (Oct 2026, external review by J. Gadonneix): electrode names take the channel name (release: `C1` vs channel `C1-ref`)
    seeg_names = {r["name"] for r in rows if r["type"] == "SEEG"}
    for r in el:
        if r["name"] not in seeg_names and r["name"] + "-ref" in seeg_names:
            r["name"] = r["name"] + "-ref"
    wtsv(os.path.join(od, f"{sub}_space-Other_electrodes.tsv"), ecols, [[r[c] for c in ecols] for r in el])
    cs = json.load(open(os.path.join(sd, "ieeg", f"{sub}_coordsystem.json")))
    cs["iEEGCoordinateSystemDescription"] = (cs.get("iEEGCoordinateSystemDescription", "") +
        ". Native (subject) space: contact positions were manually coregistered with the subject's T1w MRI and CT by the authors. "
        "The T1w and CT volumes of the release are not distributed here (not defaced); the coordinates are kept as released.")
    cs["iEEGCoordinateProcessingDescription"] = "Manual coregistration with T1 and CT (release coordsystem.json)"
    wjson(os.path.join(od, f"{sub}_space-Other_coordsystem.json"), cs)
    rep["n_electrodes"] = len(el)
    # events
    ev = list(csv.DictReader(open(os.path.join(sd, "ieeg", f"{sub}_events.tsv")), delimiter="\t"))
    wtsv(os.path.join(od, f"{stem}_events.tsv"), ["onset", "duration", "trial_type", "labelstart", "labelstop"],
         [[r["onset"], r["duration"], "stimulation_block", r["labelstart"], r["labelstop"]] for r in ev])
    rep["n_events"] = len(ev)
    REPORT["subjects"][sub] = rep
    for a in sorted(glob.glob(os.path.join(sd, "anat", "*"))):
        REPORT["withheld"].append(os.path.relpath(a, SRC))

wjson(os.path.join(OUT, "task-csep_events.json"), {
    "onset": {"Description": "Start of a stimulation block (s from recording start), as released"},
    "duration": {"Description": "Block duration (s), as released"},
    "trial_type": {"Description": "Event category", "Levels": {"stimulation_block": "Block of cortical stimulation on one bipolar electrode pair"}},
    "labelstart": {"Description": "First contact of the stimulated bipolar pair (electrode name)"},
    "labelstop": {"Description": "Second contact of the stimulated bipolar pair (electrode name)"},
})
# participants (release: participant_id, species) + json
pt = list(csv.DictReader(open(os.path.join(DATA, "participants.tsv")), delimiter="\t"))
wtsv(os.path.join(OUT, "participants.tsv"), ["participant_id", "species", "age", "sex", "group"],
     [[r["participant_id"], r.get("species", "homo sapiens"), "n/a", "n/a", "epilepsy"] for r in pt])
wjson(os.path.join(OUT, "participants.json"), {
    "species": {"Description": "Species (release participants.tsv)"},
    "age": {"Description": "Not given in the release", "Units": "year"},
    "sex": {"Description": "Not given in the release"},
    "group": {"Description": "Three epilepsy patients undergoing sEEG monitoring with electrical stimulation mapping (release abstract)"},
})
# sourcedata: the release without data/ (converted above) and without anat (withheld); original ieeg text files kept
SD = os.path.join(OUT, "sourcedata", "radboud_DSC_4020000.14_413")
n = 0
for dp, dn, fn in os.walk(SRC):
    rel = os.path.relpath(dp, SRC)
    if rel == "data" or rel.startswith("data" + os.sep):
        if "/anat" in "/" + rel or rel.endswith("anat"):
            continue
        for f in fn:
            if f.endswith((".eeg", ".nii")):
                continue  # .eeg identical to the BIDS copy; .nii withheld
            dst = os.path.join(SD, rel, f); os.makedirs(os.path.dirname(dst), exist_ok=True)
            shutil.copyfile(os.path.join(dp, f), dst); n += 1
        continue
    for f in fn:
        dst = os.path.join(SD, rel, f); os.makedirs(os.path.dirname(dst), exist_ok=True)
        shutil.copyfile(os.path.join(dp, f), dst); n += 1
REPORT["sourcedata_files"] = n
# manifest check of everything copied to sourcedata
bad = 0
for rel, h in man.items():
    p = os.path.join(SD, rel)
    if os.path.exists(p) and sha256_file(p) != h:
        bad += 1
REPORT["sourcedata_sha_mismatch"] = bad
assert bad == 0
os.makedirs(os.path.join(OUT, "code"), exist_ok=True)
wjson(os.path.join(OUT, "code", "conversion_report.json"), REPORT)
shutil.copyfile(os.path.abspath(__file__), os.path.join(OUT, "code", os.path.basename(__file__)))
print(json.dumps(REPORT, indent=1)[:3000])
print("CONVERT_DONE")
