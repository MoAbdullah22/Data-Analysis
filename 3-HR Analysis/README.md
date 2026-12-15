# IBM HR Attrition Analysis

A Power BI case study on 1,470 employees and the 237 people who left.

**The question:** who leaves, where do they leave from, and why?

## What this is

This repo holds one HR attrition project from start to finish: the raw file, the data model, the DAX measures, the outlier and trend work, the dashboard, and the written report.

The data is the IBM HR Employee Attrition dataset. One row per employee. 35 columns. 1,470 people, 237 of them left, which is 16.1%.

## The one thing to know first

The file has no exit reason, no exit date and no manager id.

So the file shows **who** left. It does not show **why**. Every number in this repo is a factor that shows up next to leaving. None of them is a cause.

That has a second consequence. The same person can be new, young, on low pay and on overtime at the same time. So two rates can never be added together. Adding them counts the same people twice.

## Headline numbers

| Group | People | Left | Rate |
|---|---|---|---|
| Whole company | 1,470 | 237 | 16.1% |
| Works overtime | 416 | 127 | 30.5% |
| Does not work overtime | 1,054 | 110 | 10.4% |
| Paid 5,000 or less | 749 | 163 | 21.8% |
| Job level 1 | 543 | 143 | 26.3% |
| Less than 1 year at the company | 215 | 75 | 34.9% |
| Sales department | 446 | 92 | 20.6% |
| Research and Development | 961 | 133 | 13.8% |
| Human Resources | 63 | 12 | 19.0% |
| Paid 15,000 or more | 133 | 5 | 3.8% |

Every rate is the rate inside that group, not inside the company.

## Three places keep showing up

- **Sales.** The department rate is 20.6%. The Sales Representative job is 39.8% (33 of 83).
- **Laboratory Technician.** 62 of 259 people left, 23.9%. The most leavers in any one job.
- **Level 1.** 143 of the 237 leavers sit at this job level.

## What is in this repo

```
.
├── data/                             the raw file, as received, plus a CSV copy
├── 01-star-schema/                   the model, and every cleaning step with its reason
├── 02-dax-measures/                  all measures, in VAR form, with a plain explanation
├── 03-outliers-and-trends/           IQR outliers, group outliers, trends
├── 04-dashboard/                     five dashboard pages as images
├── 05-report-and-recommendations/    the full report and the recommendations
└── docs/planning-notes/              notebook pages from the planning stage (Arabic)
```

| Folder | What is in it |
|---|---|
| `data/` | `hr-employee-attrition.xlsx` is the file as received. `hr-employee-attrition.csv` is the same 1,470 rows as text, so GitHub can show it. `data-dictionary.md` explains every column. |
| `01-star-schema/` | The star schema: one fact table at employee grain, four dimensions around it. Also the data cleaning document, step by step. |
| `02-dax-measures/` | Every measure in the model, written with VAR and RETURN, grouped by report page. Plus a short explanation of each measure. |
| `03-outliers-and-trends/` | Outliers by the standard IQR rule, groups far from the 16.1% average, and the trends by age, tenure, pay and overtime. |
| `04-dashboard/` | Five pages: Executive Overview, Employee Profile, Job, Reward, Satisfaction. |
| `05-report-and-recommendations/` | The written report, 14 pages. And the recommendations, in four sections, each with actions and a KPI. |

## The model

| Table | Rows | What one row is |
|---|---|---|
| Fact_Employee | 1,470 | One employee |
| Dim_Employee_Profile | 145 | One unique profile |
| Dim_Job | 84 | One unique job combination |
| Dim_Satisfaction | 514 | One unique satisfaction combination |
| Dim_Reward | 8 | One unique reward combination |

Every relationship is many to one, and filters run one way. Nothing connects a dimension to another dimension.

## Cleaning, in short

1. Dropped three columns that hold the same value in every row: EmployeeCount, Over18, StandardHours.
2. Dropped the RowNumber helper columns that Power Query adds.
3. Replaced underscores in BusinessTravel values with spaces.
4. Showed a label next to every numeric code (Education, PerformanceRating, the satisfaction scores, StockOptionLevel).
5. Added an order column beside every label, so charts sort correctly.
6. Built three bands from continuous numbers: Age Band, Tenure Band, Salary Range.
7. Deduplicated to build the dimensions.
8. Added one integer key per table and joined on it.

There were no blank cells, so nothing had to be filled in or dropped. All 1,470 rows survive into the model.

## Tools

- Excel, for the first look at the file.
- Power BI, for Power Query, the star schema, the DAX measures and the five dashboard pages.
- Word, for the report and the recommendations.

## How to read this repo

1. Start with `01-star-schema/data-cleaning-and-transformation.pdf` to see what the file looked like and what changed.
2. Then `02-dax-measures/dax-measures.pdf` for the measures.
3. Then `03-outliers-and-trends/outliers-and-trends.pdf` for the analysis.
4. Then `05-report-and-recommendations/attrition-report.pdf` for the whole story in one place.
5. The dashboard images in `04-dashboard/` are the end result.

## Limits

- No exit reason in the file, so no cause can be named.
- The file is a snapshot. There are no hire dates and no exit dates, so the trends are across groups, not over time.
- Small groups are fragile. 20 of 21 is 95%, and one person staying would make it 91%.
- Most of the satisfaction and involvement scores are self-reported and sit in a narrow range.

## Author

Mohamed Abdullah, December 2026.
