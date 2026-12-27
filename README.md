# U.S. public policy data for Stata

Five Stata scripts prepare public data on spending preferences, unemployment insurance, camping reservations, policing, and vaccination. Each folder includes its own instructions, a link to the original release, and a Word guide in English and Korean.

[Taeseon Eo](https://maninspurs.github.io/) · [Data page](https://maninspurs.github.io/data.html)

| Dataset | Unit of observation | Output | Stata |
| --- | --- | ---: | --- |
| [GSS spending questions](gss-spending/) | Respondent in one of 16 survey years | 40,308 respondents | 18+ |
| [Unemployment insurance in Tacoma](washington-ui/) | Claimant or claimant-year | 7,059 claimants and 42,180 annual records | 18+ |
| [Overnight camping reservations](ridb-camping/) | Reservation or facility-month | 16,430,345 orders and 93,878 monthly records | 19+ |
| [Police decisions](police-survey/) | Survey respondent | 2,147 respondents | 18+ |
| [Pharmacy reminders](cvs-reminders/) | Study participant | 3,662,548 participants | 18+ |

## Run one script

1. Choose a folder in the table. Its README links to the original data and the exact release used here.
2. Open the `.do` file and choose **Download raw file**. Save it in a new folder. Inside that folder, create `01_raw` for the data. Follow the README’s instructions on which files to extract.
3. In Stata, run `pwd` to see your working directory. Use `cd` to move to the folder with the script. Then run the `do` command in its README. No add-ons are needed.

For the Tacoma example, start with these two files.

```text
washington-ui/
├── clean_waws.do
└── 01_raw/
    └── puf-lachowska.zip
```

The example starts one level above `washington-ui`. If `pwd` already shows `washington-ui` as your current folder, skip the first line.

```stata
cd "washington-ui"
do clean_waws.do
describe using "03_data/waws_claims.dta"
```

The scripts keep the original files intact and replace their own outputs in `03_data`. If a checksum fails, check the release in the folder README. A newer file may have different names or codes.

All five scripts were tested in Stata/MP 19.5 on macOS. The table lists the version each script requests.

## Credit and reuse

Cite the original data using the reference in the relevant folder. For the scripts and guides, use [the code citation](CITATION.cff) and link to the commit you ran. The data providers set the terms for their files. This repository contains scripts and guides only.

## 한국어 안내

표에서 자료를 선택하면 출처, 필요한 원본 파일, 실행 순서와 결과 파일을 확인할 수 있습니다. 각 폴더의 Word 안내서에는 한국어 설명이 있습니다. 원자료는 배포처에서 직접 받으세요.

Stata에서 `pwd`로 현재 폴더를 확인하세요. 위 예시에서 `cd "washington-ui"`는 바로 아래에 있는 `washington-ui` 폴더로 이동하는 명령입니다. 이미 그 폴더에 있다면 `do clean_waws.do`부터 실행하세요.

논문에 사용할 때는 각 폴더에 적힌 원자료의 저자와 기관을 인용하고, 정제 코드를 사용했다면 코드 출처도 따로 밝혀 주세요.
