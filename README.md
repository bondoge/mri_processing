# MRI Processing

This repository contains MATLAB/SPM files for first-level fMRI processing of an ATT task dataset. The main workflow prepares SPM-compatible event files by adding speed-based parametric modulators to the original event `.mat` files.

## Repository structure

```text
D2_CAM_PARS/D2_CAM_PARS/
├── Events/                # Original event .mat files
├── Events_pmod/           # Event files with added parametric modulators
├── Move_pars/             # Subject motion-parameter text files
└── Important parameters.txt

firstlevel_pmod2_subjects/
└── 051/                   # Example first-level SPM output

scripts/
└── add_pmod_to_events.m   # MATLAB script for adding pmod regressors
```

## Main script

`scripts/add_pmod_to_events.m` loops through event `.mat` files, checks that they contain the required SPM fields (`names`, `onsets`, `durations`, and `pars`), and creates a `pmod` structure for each condition. The values in `pars` are used as speed modulators, with a second-order polynomial expansion:

```matlab
pmod(c).name = {sprintf('%s_speed', names{c})};
pmod(c).param = {pars{c}};
pmod(c).poly = {2};
```

The modified event files are saved into `Events_pmod/` and can be used during first-level model specification in SPM.

## Requirements

- MATLAB
- SPM/SPM12
- Event `.mat` files containing `names`, `onsets`, `durations`, and `pars`

## Usage

1. Open `scripts/add_pmod_to_events.m`.
2. Replace the hard-coded local paths with paths on your machine:

```matlab
inDir = 'path/to/D2_CAM_PARS/D2_CAM_PARS/Events';
outDir = 'path/to/D2_CAM_PARS/D2_CAM_PARS/Events_pmod';
```

3. Run the script from MATLAB:

```matlab
run scripts/add_pmod_to_events.m
```

4. Use the generated `.mat` files from `Events_pmod/` when setting up the first-level SPM model.

## Acquisition / preprocessing notes

Recorded parameters:

- TR: 1.57 s
- Original number of slices: 48
- Reference slice for slice-timing correction: 2

## Notes

The repository includes example first-level output for subject `051`. The script is currently written for local Windows paths, so paths should be updated before running it on another machine.
