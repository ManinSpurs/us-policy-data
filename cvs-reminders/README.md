# CVS text reminders and vaccination records

In November 2022, researchers randomly assigned adults in 65 U.S. metropolitan areas to text reminders or a holdout group. The study tracks vaccinations recorded by CVS Pharmacy. The public file contains 3,662,548 participants.

[Stata script](clean_reminders.do) · [English and Korean guide](reminders-guide.docx?raw=1) · [Data page](https://maninspurs.github.io/data.html#cvs-reminders)

실험 집단과 시작일, 접종 기록을 한 사람당 한 행으로 정리합니다. 30일과 90일 기록이 서로 맞지 않는 105건은 값을 고치지 않고 별도로 표시합니다.

<details>
<summary>한국어로 살펴보는 핵심 변수</summary>

`arm`은 배정 집단, `day`는 지정한 시작일입니다. `arm` 값이 0이면 실험 문자 미발송 집단입니다. 집단별 인원만 확인하려면 `03_data/assignment_counts.dta`를 여세요.

</details>

## Source and citation

Behavior Change for Good. [*UPDATE- COVID-19 Boosters 2022: Megastudy*](https://osf.io/t45d9/). Open Science Framework. `OSF Files.zip`, version 1, uploaded April 10, 2024.

The associated paper is Milkman, Katherine L., et al. 2024. *Megastudy shows that reminders boost vaccination but adding free rides does not*. Nature 631, 179–188. [doi:10.1038/s41586-024-07591-x](https://doi.org/10.1038/s41586-024-07591-x). The [University of Chicago record](https://knowledge.uchicago.edu/records/p7p81-zwy36) includes the article and supplement.

Use the OSF link for the data and the DOI for the article.

## Run in Stata 18 or later

Download [OSF Files.zip (308 MB)](https://osf.io/download/hn3xs/) from the [study project](https://osf.io/t45d9/). The project also lists a smaller forecasting archive. Use the 308 MB file. Extract it into `01_raw/read` so that the study file is at `01_raw/read/Data/Clean/megastudy_clean.dta`. Allow about 2 GB for extraction.

Run these commands from the folder containing `clean_reminders.do`. The script replaces its files in `03_data`. The second line shows the variables in the main file.

```stata
do clean_reminders.do
describe using "03_data/reminders.dta"
```

## What the script keeps

The research team released a de-identified Stata file. The script checks that the study IDs are unique, drops them, then combines the assignment indicators into two variables. The resulting file, `03_data/reminders.dta`, has seven fields.

| Field | Meaning |
| --- | --- |
| `source_row` | Row in the OSF file |
| `arm` | Holdout (0) or one of eight reminder types (1–8) |
| `day` | Assigned start on November 3, 5 or 8 |
| `booster30`, `booster90` | CVS bivalent COVID-19 booster record within 30 or 90 days |
| `flu30` | CVS flu vaccination record within 30 days |
| `window_flag` | A booster appears at 30 days and is absent at 90 days |

The 30-day and 90-day data came from separate extracts. The code retains both source values in the 105 records that differ in this direction.

The second file, `03_data/assignment_counts.dta`, counts people by group and start date. Two messages were absent on the first date, leaving 25 observed combinations. Assignment does not reveal who read a message. The data do not cover vaccinations at other providers.

<details>
<summary>Check the original download (SHA-256)</summary>

This hash identifies the source file used to verify the script on December 27, 2026.

```text
027e8a2be3ca9d9318a7c43b76ed9308018c14bdfeff2f8d8974e19c42d185e9  OSF Files.zip
```

</details>

[Taeseon Eo](https://maninspurs.github.io/) maintains this script and guide. [All five datasets](../)
