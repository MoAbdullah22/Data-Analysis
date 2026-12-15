# Data dictionary

The file is `hr-employee-attrition.xlsx` (and the same rows in `hr-employee-attrition.csv`).
1,470 rows, one per employee, 35 columns, no blank cells.

The distributions below are counted from the file itself.

## The outcome column

| Column | Type | Values | Notes |
|---|---|---|---|
| Attrition | text | No 1,233, Yes 237 | Whether the person left. 237 of 1,470 is 16.1%. This is the column everything else is compared against. |

## Who the person is

| Column | Type | Range or values | Notes |
|---|---|---|---|
| Age | number | 18 to 60 | 43 different ages. Grouped into Age Band for charts. |
| Gender | text | Female 588, Male 882 | |
| MaritalStatus | text | Divorced 327, Married 673, Single 470 | |
| DistanceFromHome | number | 1 to 29 | Distance from home to work. |
| Education | number | 1 to 5 | 1 Below College 170, 2 College 282, 3 Bachelor 572, 4 Master 398, 5 Doctor 48. |
| EducationField | text | Life Sciences 606, Medical 464, Marketing 159, Technical Degree 132, Other 82, Human Resources 27 | |
| EmployeeNumber | number | 1 to 2,068 | One per person, 1,470 unique values. The identifier. |

## The job

| Column | Type | Range or values | Notes |
|---|---|---|---|
| Department | text | Research & Development 961, Sales 446, Human Resources 63 | |
| JobRole | text | Sales Executive 326, Research Scientist 292, Laboratory Technician 259, Manufacturing Director 145, Healthcare Representative 131, Manager 102, Sales Representative 83, Research Director 80, Human Resources 52 | |
| JobLevel | number | 1 to 5 | Level 1 is 543 people, Level 2 is 534, Level 3 is 218, Level 4 is 106, Level 5 is 69. |
| BusinessTravel | text | Travel_Rarely 1,043, Travel_Frequently 277, Non-Travel 150 | Underscores removed in the model. |
| OverTime | text | Yes 416, No 1,054 | Whether the person works overtime. |
| TotalWorkingYears | number | 0 to 40 | All work experience, not only this company. |
| NumCompaniesWorked | number | 0 to 9 | How many companies the person worked at before. |
| TrainingTimesLastYear | number | 0 to 6 | |
| YearsAtCompany | number | 0 to 40 | Grouped into Tenure Band for charts. |
| YearsInCurrentRole | number | 0 to 18 | |
| YearsSinceLastPromotion | number | 0 to 15 | |
| YearsWithCurrManager | number | 0 to 17 | |

## Pay and reward

| Column | Type | Range or values | Notes |
|---|---|---|---|
| MonthlyIncome | number | 1,009 to 19,999 | Monthly pay. Grouped into Salary Range for charts. |
| DailyRate | number | 102 to 1,499 | Daily rate. |
| HourlyRate | number | 30 to 100 | Hourly rate. |
| MonthlyRate | number | 2,094 to 26,999 | Monthly rate. |
| PercentSalaryHike | number | 11 to 25 | Last salary increase, in percent. |
| StockOptionLevel | number | 0 to 3 | 0 is 631 people, 1 is 596, 2 is 158, 3 is 85. |
| PerformanceRating | number | 3 or 4 | 3 Excellent 1,244, 4 Outstanding 226. |

## How the person scores the job

All five are answered by the employee on a 1 to 4 scale.

| Column | Type | Values | Notes |
|---|---|---|---|
| EnvironmentSatisfaction | number | 1 to 4 | 1 Low, 2 Medium, 3 High, 4 Very High. |
| JobSatisfaction | number | 1 to 4 | 1 Low, 2 Medium, 3 High, 4 Very High. |
| RelationshipSatisfaction | number | 1 to 4 | 1 Low, 2 Medium, 3 High, 4 Very High. |
| WorkLifeBalance | number | 1 to 4 | 1 Bad, 2 Good, 3 Better, 4 Best. |
| JobInvolvement | number | 1 to 4 | 1 to 4, same direction as the others. |

## Columns that carry no information

These three hold the same value in all 1,470 rows, so they cannot separate anybody. They are dropped in the model.

| Column | Value in every row |
|---|---|
| EmployeeCount | 1 |
| Over18 | Y |
| StandardHours | 80 |

## What is not in the file

- No exit reason.
- No exit date.
- No hire date.
- No manager id.
- No salary currency, so the pay columns are read as numbers without a currency.

That is why the analysis talks about factors, not causes.
