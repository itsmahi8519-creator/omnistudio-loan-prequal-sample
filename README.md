# OmniStudio Loan Pre-Qualification Sample

Apex Remote Actions and a documented OmniScript / Integration Procedure design for a loan pre-qualification journey, the kind of guided process banks build with OmniStudio.

> **Representative portfolio project.** Written independently with synthetic inputs. It is not code from any employer or client, and the thresholds are illustrative, not a lending policy.

## What it shows

| Area | Where |
| --- | --- |
| Apex Remote Action callable from OmniScripts and Integration Procedures (`System.Callable`, no managed-package dependency) | `LoanPrequalRemoteAction` |
| Business rules separated from the OmniStudio layer: DTI, credit threshold, amortised payment | `LoanPrequalService` |
| Defensive input handling: OmniScript values arrive as strings or numbers | `toDecimal`, `toInteger` |
| Apex tests for approve, refer, incomplete, payment maths and unknown actions (7 methods) | `LoanPrequalRemoteActionTest` |
| OmniScript steps, Remote Action config, Integration Procedure, Data Mappers and FlexCard design | [docs/omniscript-design.md](docs/omniscript-design.md) |

## How the pieces fit

```mermaid
flowchart LR
    OS[OmniScript LoanPrequal] -->|Remote Action: estimatePayment| RA[LoanPrequalRemoteAction]
    OS -->|IP Action| IP[Integration Procedure LoanPrequal_Evaluate]
    IP -->|Remote Action: prequalify| RA
    RA --> S[LoanPrequalService]
    IP -->|if Prequalified| DM[Data Mapper Load: create Lead]
    IP --> OS
```

## Setup

```bash
sf org create scratch --definition-file config/project-scratch-def.json --alias omni --set-default
sf project deploy start
sf apex run test --class-names LoanPrequalRemoteActionTest --result-format human --wait 10
```

Then build the OmniScript and Integration Procedure in an org with OmniStudio enabled, following `docs/omniscript-design.md`.

## Example call (as an Integration Procedure sends it)

```json
{ "AnnualIncome": 120000, "MonthlyDebt": 500, "RequestedAmount": 20000, "TermMonths": 60, "CreditScore": 720 }
```

returns

```json
{ "Decision": "Prequalified", "EstimatedMonthlyPayment": 410.33, "DebtToIncomePercent": 9.1, "Reasons": [] }
```

## Limitations

- OmniStudio components are documented, not exported as DataPacks, to avoid committing org-specific metadata.
- Thresholds are constants; production use would move them to Custom Metadata and add audit logging.

## License

MIT. Author: Mahender Chowdary · [LinkedIn](https://www.linkedin.com/in/mahender-chowdary01/) · [Other projects](https://github.com/itsmahi8519-creator)
