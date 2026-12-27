# How people evaluate police decisions

In Study 2, U.S. adults read about a confrontation on a baseball field and rated a police officer’s response. Each person evaluated one version of the encounter. The responses describe the observer’s judgment.

[Stata script](clean_survey.do) · [English and Korean guide](police-survey-guide.docx?raw=1) · [Data page](https://maninspurs.github.io/data.html#police-survey)

같은 응답자가 경찰의 조치 자체와 그 조치가 사건 당사자에게 공정했는지를 차례로 평가했습니다. 두 문항 중 하나에 답하지 않은 응답자도 남깁니다.

<details>
<summary>한국어로 살펴보는 핵심 변수</summary>

`action`은 경찰 조치 자체를, `storms`는 결과가 Storms에게 공정했는지를 묻습니다. 1점은 불공정, 5점은 공정입니다. 두 응답이 모두 있으면 `paired`가 1입니다.

</details>

## Source and citation

Yale’s suggested citation uses **2025, V1**. The study page currently lists **version 1.1**, released in January 2026. The script checks the original Stata file in that release.

Vaughn, Paige, and Gregory Huber. 2025. *Seeing the State in Action: Public Preferences About and Judgments of Common Police–Civilian Interactions*. Yale Dataverse, V1. [doi:10.60600/YU/OCEBTW](https://doi.org/10.60600/YU/OCEBTW).

Yale’s Institution for Social and Policy Studies distributes the replication files under the dataset’s custom terms. See the [ISPS record](https://isps.yale.edu/resource/seeing-the-state-in-action-public-preferences-about-and-judgments-of-common-police) and the questionnaire in Table 3 of [Vaughn and Huber (2025), *Criminology* 63, 330–381](https://doi.org/10.1111/1745-9125.12403). The article DOI and dataset DOI identify different records.

## Run in Stata 18 or later

Open [Yale Dataverse](https://doi.org/10.60600/YU/OCEBTW) and select the **original Stata format** of the Study 2 data. Save it at `01_raw/Study2data_publicdatafile_cleaned.dta`. Select the `.dta` download even if the file list displays the `.tab` name.

Run these commands from the folder containing `clean_survey.do`. The script replaces its files in `03_data`. The second line shows the variables in the main file.

```stata
do clean_survey.do
describe using "03_data/police_survey.dta"
```

The output is `03_data/police_survey.dta`. The authors coded the answers and removed identifying details before release. The script selects 13 fields, shortens the names and adds three fields. It keeps all 2,147 respondents.

| Field | How to read it |
| --- | --- |
| `source_row` | Position in this file only |
| `scene` | One of 16 combinations of the officer’s race, the exchange and the presence of a bat |
| `arrest` | 1 for arrest and transport, 0 for a ticket and removal |
| `before` | Fairness to Parsons before the officer’s decision was revealed |
| `action`, `storms` | Fairness of the action, then fairness of the outcome to Storms |
| `paired` | 1 when both of the last two ratings are available |

The ratings run from 1 (unfair) to 5 (fair). There are 2,146 complete pairs. One missing rating for Storms stays missing.

<details>
<summary>Check the original download (SHA-256)</summary>

This hash identifies the source file used to verify the script on December 27, 2026.

```text
3587d294e8e4dcc6062d3176b464dafacc9ceaa3fed67564777a0303b47fc798  Study2data_publicdatafile_cleaned.dta
```

</details>

[Taeseon Eo](https://maninspurs.github.io/) maintains this script and guide. [All five datasets](../)
