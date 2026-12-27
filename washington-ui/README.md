# Unemployment insurance and work search in Tacoma

The Washington Alternative Work Search experiment linked unemployment insurance claims filed in 1986 and 1987 to administrative wage and hours records. This script makes one file for claimants and a second for following earnings and hours over time.

[Stata script](clean_waws.do) · [English and Korean guide](waws-guide.docx?raw=1) · [Data page](https://maninspurs.github.io/data.html#washington-ui)

첫 파일에는 신청인 7,059명을 모두 남깁니다. 두 번째 파일에는 비교 기간에 신청한 4,218명만 남기고 한 사람의 기록을 10개 연도로 나눕니다.

<details>
<summary>한국어로 살펴보는 핵심 변수</summary>

`bys` 값이 8640이면 1986년 40주차입니다. `reshape long`을 실행하면 한 사람의 10년치 소득과 시간이 가로로 놓인 자료가 연도별 10행으로 바뀝니다. 한 행을 구분할 때는 `pid`와 `relative_year`를 함께 씁니다.

</details>

## Source and citation

U.S. Department of Labor. 2015. [*Effects of Relaxing the Job Search Requirement on Job Match Quality Public Use Data*](https://www.dol.gov/agencies/oasp/evaluation/data-repo/jobsearch-jobmatch-data). January 2015 release. The public file, `pud.dta`, covers 1986–1997.

Marta Lachowska, Merve Meral, and Stephen A. Woodbury describe the experiment in [*The Effects of Eliminating the Work Search Requirement on Job Match Quality and Other Long-Term Employment Outcomes*](https://www.dol.gov/sites/dolgov/files/OASP/legacy/files/2013-2014_DOL_Scholars_Paper_Series_Lachowska_Chapter.pdf). See the data appendix, pp. 57–60.

[File description](https://www.dol.gov/sites/dolgov/files/OASP/evaluation/pdf/Effects-of-Relaxing-the-Job-Search-Requirement-on-Job-Match-Quality-Public-Use-Data_508.pdf) · [Codebook ZIP](https://www.dol.gov/sites/dolgov/files/OASP/legacy/files/doc-puf-lachowska.zip)

## Run in Stata 18 or later

Save the [original Stata ZIP](https://www.dol.gov/sites/dolgov/files/OASP/legacy/files/puf-lachowska.zip) as `01_raw/puf-lachowska.zip`. Leave it zipped.

Run these commands from the folder containing `clean_waws.do`. The script replaces its files in `03_data`. The second line shows the variables in the main file.

```stata
do clean_waws.do
describe using "03_data/waws_claims.dta"
```

| File in `03_data` | Rows | Key |
| --- | ---: | --- |
| `waws_claims.dta` | 7,059 | `pid` |
| `waws_years.dta` | 42,180 | `pid` and `relative_year` |

## What changes

The claimant file preserves the 163 source fields. The label on `bys` says YYQ. The appendix documents year and **week**, so the script reads 8640 as week 40 of 1986. It adds `claim_year`, `claim_week`, and `study_window`.

The annual file uses week 40 of 1986 through week 18 of 1987. Earlier claims have incomplete wage history, and the assignment rule changed after that window. The script reshapes earnings, hours and the positive-earnings indicator for 4,218 people. Each person has a benefit year (0) and nine later years (1–9).

A zero in covered earnings cannot tell you whether someone worked outside the reporting system.

<details>
<summary>Check the original download (SHA-256)</summary>

This hash identifies the source file used to verify the script on December 27, 2026.

```text
abf18140610b2d9f3fa709d61b28d0ac29ce9da2d78cbd950b9d3f0a0a0c4dc2  puf-lachowska.zip
```

</details>

[Taeseon Eo](https://maninspurs.github.io/) maintains this script and guide. [All five datasets](../)
