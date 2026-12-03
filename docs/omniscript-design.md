# OmniScript and Integration Procedure design

This is the build sheet for the OmniStudio components that sit on top of the Apex in this repo. OmniScripts, Integration Procedures and Data Mappers are org metadata created in the OmniStudio designers, so they are described here step by step rather than exported, which keeps the repository free of org-specific DataPacks.

## OmniScript: `LoanPrequal / English`

| Step | Elements | Notes |
| --- | --- | --- |
| 1. Applicant | Text `FirstName`, Text `LastName`, Email `Email` | Prefilled by a Data Mapper Extract when launched from a Contact |
| 2. Income and debts | Currency `AnnualIncome`, Currency `MonthlyDebt`, Number `CreditScore` (optional) | Validation: `AnnualIncome > 0` |
| 3. Loan request | Currency `RequestedAmount`, Select `TermMonths` (36 / 48 / 60 / 72) | Formula `EstimatedPayment` shown live via the `estimatePayment` action |
| 4. Result | Integration Procedure Action `LoanPrequal_Evaluate`, then Text Block showing `%Decision%`, `%EstimatedMonthlyPayment%`, `%Reasons%` | Conditional view: "Refer" shows a "Request a call back" button |

Remote Action element (used in step 3):

- Remote Class: `LoanPrequalRemoteAction`
- Remote Method: `estimatePayment`
- Extra Payload: `amount = %RequestedAmount%`, `annualRatePercent = 8.5`, `termMonths = %TermMonths%`

## Integration Procedure: `LoanPrequal_Evaluate`

1. **Remote Action** `Prequalify` → class `LoanPrequalRemoteAction`, method `prequalify`, sends `AnnualIncome`, `MonthlyDebt`, `RequestedAmount`, `TermMonths`, `CreditScore`.
2. **Conditional block** `IfPrequalified` (`Prequalify:Decision == 'Prequalified'`) → **Data Mapper Load** `LoanPrequal_CreateLead` creates a Lead with the request details.
3. **Response Action** returns `Decision`, `EstimatedMonthlyPayment`, `DebtToIncomePercent`, `Reasons`.

Settings: enable caching off; failure response returns `Decision = 'Error'` with a generic message so the OmniScript never shows a raw exception.

## Data Mappers

| Name | Type | Source → target |
| --- | --- | --- |
| `LoanPrequal_GetContact` | Extract | Contact (Id = `%ContextId%`) → `FirstName`, `LastName`, `Email` |
| `LoanPrequal_CreateLead` | Load | `FirstName`, `LastName`, `Email`, `RequestedAmount` → Lead (`LeadSource = 'Prequal OmniScript'`) |

## FlexCard: `LoanPrequalSummary`

On the Lead record page: shows decision, payment and DTI from the Lead fields, with an action that relaunches the OmniScript.
