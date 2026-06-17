# Jenner compatibility tests

This directory was added by a pull request from the
[Jenner](https://jenneranalytics.com) project. Each `tNNN_*` subdirectory
is a small, self-contained SAS bundle built from code in this repository.
The goal is to let you confirm that Jenner — an API that runs SAS code —
produces the same results as your own SAS installation on logic that looks
like yours.

## What's in here

```
jenner-check/
├── README.md            # this file
├── run_jenner.sh        # mac/linux runner (curl-based)
├── run_jenner.bat       # windows runner (single-bundle)
├── run_jenner.sas       # SAS-side runner
├── t001_denom_demographic_mapping/
│   ├── script.sas       # the SAS under test (derived from your code)
│   ├── autoexec.sas     # options + the small mock input it reads
│   ├── expected.json    # the stable fields a passing run pins
│   ├── expected/        # captured log, listing, and artifact URLs
│   └── meta.json        # which file in your repo it came from
├── t002_encounter_status_mapping/
│   └── …
└── t003_build_harvest/
    └── …
```

## How to run it

From inside `jenner-check/` (needs `bash` + `curl`, both standard on
macOS 12+ and Linux):

```bash
cd jenner-check
./run_jenner.sh --all          # run every bundle, print a pass/fail summary
./run_jenner.sh t001_denom_demographic_mapping   # run just one
```

Each bundle's `autoexec.sas` and `script.sas` are concatenated and sent to
the Jenner API; the runner prints `status`, `exit_code`, and the first log
lines for a quick sanity check. You can also paste any `script.sas` into
the hosted workspace at [jenneranalytics.com](https://jenneranalytics.com)
and run it there.

## What each bundle covers

- **t001_denom_demographic_mapping** — the `%make_mapping_denom` code-mapping
  from `etl_denom.sas` (RACE_CMS → HISPANIC / RACE and SEX recodes), with the
  same `RACE_CMS*HISPANIC`, `RACE_CMS*RACE` and `SEX` crosstabs the program
  prints via `%stats`.
- **t002_encounter_status_mapping** — the `%make_mapping_stus_ipsnfmp` mapping
  from `varlists.sas`, called as `etl_ip.sas` calls it
  (`SRC_ADMS`, `PTNTSTUS`, `STUS_CD`), mapping the inpatient admitting-source
  and discharge codes onto the CDM Encounter vocabularies.
- **t003_build_harvest** — `build_harvest.sas`, the PROC SQL that constructs
  the 58-column PCORnet CDM HARVEST metadata table from the datamart
  configuration.

The CMS source files those programs read aren't in the repository, so each
bundle ships a few mock rows shaped like the columns the logic consumes; the
mapping and table-build logic itself is unchanged.

## Don't want future PRs from us?

Reply to this PR with `no-more-prs` (case-insensitive) anywhere in a
comment, or open an issue titled `jenner-check: opt out`, and we'll stop.
