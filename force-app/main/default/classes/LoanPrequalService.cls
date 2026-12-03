/**
 * Pre-qualification rules used by the OmniScript Remote Action.
 * Thresholds are illustrative only and are not a lending policy.
 * Input keys match the OmniScript element names (see docs/omniscript-design.md).
 */
public with sharing class LoanPrequalService {
    public static final Decimal MAX_DEBT_TO_INCOME = 0.43;
    public static final Integer MIN_CREDIT_SCORE = 620;
    public static final Decimal DEFAULT_RATE_PERCENT = 8.5;

    public static Map<String, Object> prequalify(Map<String, Object> input) {
        Decimal annualIncome = LoanPrequalRemoteAction.toDecimal(input.get('AnnualIncome'));
        Decimal monthlyDebt = LoanPrequalRemoteAction.toDecimal(input.get('MonthlyDebt'));
        Decimal amount = LoanPrequalRemoteAction.toDecimal(input.get('RequestedAmount'));
        Integer termMonths = LoanPrequalRemoteAction.toInteger(input.get('TermMonths'));
        Integer creditScore = LoanPrequalRemoteAction.toInteger(input.get('CreditScore'));

        List<String> reasons = new List<String>();
        if (annualIncome == null || annualIncome <= 0) {
            reasons.add('Annual income is required.');
        }
        if (amount == null || amount <= 0) {
            reasons.add('Requested amount must be greater than zero.');
        }
        if (termMonths == null || termMonths <= 0) {
            reasons.add('Term in months is required.');
        }
        if (!reasons.isEmpty()) {
            return result('Incomplete', null, null, reasons);
        }

        Decimal payment = monthlyPayment(amount, DEFAULT_RATE_PERCENT, termMonths);
        Decimal monthlyIncome = annualIncome / 12;
        Decimal dti = ((monthlyDebt == null ? 0 : monthlyDebt) + payment) / monthlyIncome;

        if (creditScore != null && creditScore < MIN_CREDIT_SCORE) {
            reasons.add('Credit score below ' + MIN_CREDIT_SCORE + '.');
        }
        if (dti > MAX_DEBT_TO_INCOME) {
            reasons.add(
                'Debt-to-income would be ' +
                    (dti * 100).setScale(1) +
                    '%, above ' +
                    (MAX_DEBT_TO_INCOME * 100).setScale(0) +
                    '%.'
            );
        }
        String decision = reasons.isEmpty() ? 'Prequalified' : 'Refer';
        return result(decision, payment, (dti * 100).setScale(1), reasons);
    }

    public static Decimal monthlyPayment(Decimal amount, Decimal annualRatePercent, Integer termMonths) {
        if (amount == null || termMonths == null || termMonths <= 0) {
            return null;
        }
        if (annualRatePercent == null || annualRatePercent == 0) {
            return (amount / termMonths).setScale(2, RoundingMode.HALF_UP);
        }
        Double r = (annualRatePercent / 100 / 12).doubleValue();
        Double factor = Math.pow(1 + r, (Double) termMonths);
        Double payment = amount.doubleValue() * r * factor / (factor - 1);
        return Decimal.valueOf(payment).setScale(2, RoundingMode.HALF_UP);
    }

    private static Map<String, Object> result(
        String decision,
        Decimal payment,
        Decimal dtiPercent,
        List<String> reasons
    ) {
        return new Map<String, Object>{
            'Decision' => decision,
            'EstimatedMonthlyPayment' => payment,
            'DebtToIncomePercent' => dtiPercent,
            'Reasons' => reasons
        };
    }
}
