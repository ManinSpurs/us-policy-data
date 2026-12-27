# Overnight camping reservations on Recreation.gov

This script builds annual order files and monthly counts for facilities listed on Recreation.gov. A single order can cover several nights or people. These records describe bookings. They do not establish who arrived or who tried to book.

[Stata script](clean_camping.do) · [English and Korean guide](camping-guide.docx?raw=1) · [Data page](https://maninspurs.github.io/data.html#ridb-camping)

예약 한 건이 여러 사람이나 여러 날에 해당할 수 있습니다. 예약 건수를 실제 방문자 수로 해석하면 안 됩니다. 이 자료만 Stata 19 이상이 필요합니다.

<details>
<summary>한국어로 살펴보는 핵심 변수</summary>

월별 건수만 필요하면 실행 후 `03_data/camping_months.dta`부터 여세요. `arrival_month`는 입실 예정 월입니다. 목록에 없는 달을 예약 0건으로 바꾸면 휴장했거나 자료가 없는 달과 구분할 수 없습니다.

</details>

## Source and citation

Data from [Recreation.gov](https://www.recreation.gov/). *RIDB/Recreation.gov Historical Reservation Data*, fiscal years 2022–2025. The [download page](https://ridb.recreation.gov/download) lists the May 2026 update.

The [U.S. federal catalog](https://catalog.data.gov/dataset/recreation-information-database-ridb) identifies the U.S. Forest Service as publisher of the Recreation Information Database. Recreation.gov distributes the historical files. See the [RIDB access agreement](https://ridb.recreation.gov/access-agreement-ridb) and [Recreation.gov credit guidance](https://www.recreation.gov/use-our-data).

## Run in Stata 19 or later

Download the four ZIPs into `01_raw` and leave them zipped. The archives total about 1.9 GB. Allow additional disk space for an expanded year, working files and the outputs.

| File | Scheduled start dates | Orders retained |
| --- | --- | ---: |
| [reservations2022.zip](https://ridb.recreation.gov/downloads/reservations2022.zip) | Oct 2021 to Sep 2022 | 4,192,750 |
| [reservations2023.zip](https://ridb.recreation.gov/downloads/reservations2023.zip) | Oct 2022 to Sep 2023 | 4,092,788 |
| [reservations2024.zip](https://ridb.recreation.gov/downloads/reservations2024.zip) | Oct 2023 to Sep 2024 | 4,105,254 |
| [reservations2025.zip](https://ridb.recreation.gov/downloads/reservations2025.zip) | Oct 2024 to Sep 2025 | 4,039,553 |

Run these commands from the folder containing `clean_camping.do`. The script replaces its files in `03_data`. The second line shows the variables in the monthly file.

```stata
do clean_camping.do
describe using "03_data/camping_months.dta"
```

## What the script checks

The script reads up to a million rows at a time. It keeps overnight camping orders with valid dates and identifiers. It checks both reservation IDs and order numbers across all four files before counting any orders. Of 16,439,747 records passing the date and ID checks, 9,402 share an identifier. All rows in each repeated set go into the review file.

| File in `03_data` | What it contains |
| --- | --- |
| `orders2022.dta` to `orders2025.dta` | 16,430,345 retained orders in total |
| `camping_months.dta` | 93,878 fiscal year, agency, facility and scheduled start month combinations |
| `repeated_rows.dta` | All 9,402 rows with repeated identifiers, from FY 2025 |
| `line_review22.dta` to `line_review25.dta` | Import positions and reasons for reviewing irregular records |

Stata may warn about unmatched quotation marks in the source CSVs. Inspect the review files before changing how Stata reads those fields. The position `lineno` is based on the import block. Blank lines can shift its position relative to a text editor.

The order date is in UTC. The script flags 190,286 orders dated after the scheduled start and retains them. A month missing from the output gives no evidence that a facility was open or had zero bookings.

<details>
<summary>Check the original downloads (SHA-256)</summary>

These hashes identify the source files used to verify the script on December 27, 2026.

```text
8f3d1d791ea83aca761ddf53ed561e92b718585baa507d280b7117913700e01d  reservations2022.zip
01af31bf897beb3c0a8c9f3875525b4cc53d7d35034908f24d6de2312cd83a65  reservations2023.zip
e21356ee8af1d06ff89ed8c475ddf23442cb0dfa007db2900bdca19dc1f7720f  reservations2024.zip
1c0d4656509b67b05ce4d00683392fc20734e9cfcf24dad7d993b8ba2de2113b  reservations2025.zip
```

</details>

[Taeseon Eo](https://maninspurs.github.io/) maintains this script and guide. [All five datasets](../)
