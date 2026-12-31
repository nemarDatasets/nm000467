[![DOI](https://img.shields.io/badge/DOI-10.82901%2Fnemar.nm000467-blue)](https://doi.org/10.82901/nemar.nm000467)

# How to assess the accuracy of volume conduction models? A validation study with stereotactic EEG data

This raw BIDS iEEG conversion contains all three continuous stereotactic EEG recordings from three patients with epilepsy during bipolar cortical stimulation. The authors used the stimulation artifacts to test how closely finite element models reproduced measured voltages.

## Source

Maria Carla Piastra, Robert Oostenveld, Simon Homölle, Biao Han, Qi Chen and Thom Oostendorp (2024). *How to assess the accuracy of volume conduction models? A validation study with stereotactic EEG data*. Radboud University, version 1. https://doi.org/10.34973/j0jh-9j28

Collection page — https://data.ru.nl/collections/di/dcmn/DSC_4020000.14_413

Study — Piastra et al. (2024), *Frontiers in Human Neuroscience* 18, 1279183. https://doi.org/10.3389/fnhum.2024.1279183

The authors request the acknowledgement “Data were provided (in part) by the Radboud University, Nijmegen, The Netherlands”.

## Recordings and stimulation

The task label `csep` means cortical stimulation evoked potentials. Each `stimulation_block` row in the events tables gives onset and duration in seconds and names the stimulated contact pair in `labelstart` and `labelstop`. The 84 rows describe blocks, not individual pulses. The BrainVision marker files have no pulse markers.

| Recording | Sampling rate (Hz) | Duration (s) | SEEG channels | Total channels | Electrode rows | Blocks |
|---|---:|---:|---:|---:|---:|---:|
| sub-s1 | 1000 | 1035 | 145 | 147 | 146 | 20 |
| sub-s2 | 2000 | 1779 | 123 | 125 | 110 | 38 |
| sub-s3 | 1000 | 1175 | 181 | 183 | 175 | 26 |

Each file includes one ECG and one trigger channel. The three recordings total 3,989 seconds (1.1081 hours). The paper describes Nihon Kohden monitoring, a white-matter reference, a 0.1–300 Hz acquisition band and 1,000 Hz sampling. The second BrainVision header specifies a 500 µs interval (2,000 Hz), consistent with its sample count and the published duration. The sidecars follow the files. The high-pass filtering at 10 Hz, epoching and bipolar re-referencing described for analysis were not applied during conversion.

The paper counts implanted contacts. The table counts recorded signals and available coordinate rows separately. The authors registered the contact positions to MRI and CT in native space (millimetres). Electrode names use the channel suffix `-ref` where a matching channel exists. Two position rows lack a recorded SEEG channel across the cohort. The source position tables lack matches for 14 SEEG channels in the second recording and six in the third.

## Scope and conversion

The version 1 manifest lists 287 files. Its BIDS folder has 40 files, including 24 iEEG files, four dataset-level files and 12 anatomical files. This conversion retains the three BrainVision signal files and adapts their headers, marker links, channel counts, stimulation tables, coordinates and dataset metadata. It excludes all six non-defaced T1w and CT volumes and their six sidecars. The other 247 manifest entries include documentation, analysis software, figures, meshes, masks and model outputs. The current tree excludes that source bundle. It includes conversion code and a light QC report in `derivatives/neuralreport/report.html`.

The signal checksums match the release manifest. The headers omit explicit units. The SEEG and ECG channels use the BrainVision default µV. The historical comparison in `code/receipts/2026-10-22_units-uv.md` corroborates the scale for SEEG. Trigger units are unspecified.

## Historical files and redistribution review

Earlier commits retain 273 distinct paths (263 distinct Git blobs, including annex pointers) under the former source directory. These include source metadata, scripts, simulation outputs and anatomical models. None of those paths is in the current tree. The following inventory covers the eight historical documents and figures, including earlier variants.

- `readme.pdf` and `readme.docx` describe the collection and analysis. Both link two sets of participant pseudonyms. The text names the author and gives no patient names. Neither document contains embedded patient photographs.
- `abs_error_large.eps` and `rel_error.eps` plot model errors with coded labels. Three `*_dist_hist.eps` files plot error by distance. Earlier histogram titles include a creator’s local path. Later copies mask the home directory.
- `schema_comparison.eps` illustrates the analysis with traces, anatomical views and a model rendering. Visual inspection of all six figures showed no patient names. The anatomical illustrations and the separate historical meshes and segmentations warrant privacy review before public distribution.

The original documents and figures match the version 1 manifest hashes. Radboud’s collection record and top-level LICENSE.txt specify CC0-1.0, reproduced in LICENSE. The embedded BIDS metadata separately lists CC-BY-SA-4.0. This conversion follows the collection-level dedication and cites both the source and modifications. The source terms do not establish privacy clearance for linked pseudonyms or anatomical material. The present revision omits the label correspondence from its documentation and code. Earlier commits remain reachable.

## Ethics

The study’s Methods state the following.

> The MRI, CT, and sEEG were all approved by the Ethics Committee of the School of Psychology, South China Normal University (SCNU-PSY-2020-1-050), and the Ethics Committee of Guangdong Sanjiu Brain Hospital. All the participants gave their written informed consent prior to the experiments in accordance with the Declaration of Helsinki.

## License and history notes

- **License:** Distributed under `CC0-1.0` (matching the Donders collection license, overriding any embedded legacy BIDS metadata license field from the original source).
- **Anatomical files:** Earlier git-history anatomical files are excluded from current `HEAD`.
