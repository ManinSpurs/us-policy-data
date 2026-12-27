# GSS spending questions on crime and drug policy

The General Social Survey uses two sets of wording for these questions. This script identifies the form each person received and puts their answers in two columns, `crime` and `drug`. Each row represents one person in one survey year.

[Stata script](clean_gss.do) · [English and Korean guide](gss-spending-guide.docx?raw=1) · [Data page](https://maninspurs.github.io/data.html#gss-spending)

질문 표현이 다른 두 양식의 응답을 같은 열에 정리합니다. 같은 번호가 다른 해에도 나오므로 `year`와 `id`를 함께 사용합니다.

<details>
<summary>한국어로 살펴보는 핵심 변수</summary>

처음 코드를 보실 때는 3단계부터 읽어 보세요. `crime`을 만드는 두 줄에서 양식 번호에 따라 어느 문항의 응답을 가져오는지 확인할 수 있습니다. 두 질문에 모두 답한 사람은 `both == 1`로 구분합니다.

</details>

## Source and citation

[NORC at the University of Chicago](https://gss.norc.org/get-the-data/stata.html) distributes the cumulative cross-section. Use **1972–2024, Release 3a (July 2026)**. The source covers more years than the final extract.

Davern, Michael, Rene Bautista, Jeremy Freese, Pamela Herd, and Stephen L. Morgan. 2026. *General Social Survey 1972–2024*. Release 3a. Chicago, IL. NORC at the University of Chicago. [NORC citation guidance and terms](https://gss.norc.org/terms-and-conditions.html).

## Run in Stata 18 or later

Save the [original Stata ZIP](https://gss.norc.org/content/dam/gss/get-the-data/documents/stata/GSS_stata.zip) as `01_raw/GSS_stata.zip`. Leave it zipped.

Run these commands from the folder containing `clean_gss.do`. The script replaces its files in `03_data`. The second line shows the variables in the main file.

```stata
do clean_gss.do
describe using "03_data/combined.dta"
```

| Step | Rows remaining |
| --- | ---: |
| Check that each year and ID pair appears once | 75,699 |
| Keep forms X and Y on ballots A, B and C from 1988 onward | 52,306 |
| Exclude 2002, 2010, 2012, 2016 and 2018 | 40,308 |

[NORC Methodological Report 134](https://gss.norc.org/content/dam/gss/get-documentation/pdf/reports/methodological-reports/MR134%20-%20Ballot%20and%20Form.pdf) documents assignment problems in some households. This extract drops those five survey years in full. That exclusion is a choice in this script.

## Reading the file

Open `03_data/combined.dta`. The 58 variables include the original items and survey design fields. Use `year` and `id` together as the key.

| Item | Form X | Form Y |
| --- | --- | --- |
| Crime | `natcrime` · halting the rising crime rate | `natcrimy` · law enforcement |
| Drugs | `natdrug` · drug addiction | `natdrugy` · drug rehabilitation |

The codes are 1 for too little, 2 for about right, and 3 for too much. The script keeps the survey’s missing codes in `crime` and `drug`. Use `both == 1` when you need two valid responses. A zero in `split` alone can include a missing answer.

[Questionnaire and codebook](https://gss.norc.org/content/dam/gss/get-documentation/pdf/codebook/GSS%202024%20Codebook%20R3a.pdf) · [Wording history](https://gss.norc.org/content/dam/gss/get-documentation/pdf/reports/methodological-reports/MR107.pdf)

<details>
<summary>Check the original download (SHA-256)</summary>

This hash identifies the source file used to verify the script on December 27, 2026.

```text
d4fd4e5057d53d6023e55d5114685430321c3ab00ef2bc11099c2358efc65dfe  GSS_stata.zip
```

</details>

[Taeseon Eo](https://maninspurs.github.io/) maintains this script and guide. [All five datasets](../)
