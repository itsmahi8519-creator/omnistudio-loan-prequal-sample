@IsTest
private class LoanPrequalRemoteActionTest {
    private static Map<String, Object> callAction(String action, Map<String, Object> input) {
        Map<String, Object> output = new Map<String, Object>();
        new LoanPrequalRemoteAction()
            .call(
                action,
                new Map<String, Object>{ 'input' => input, 'output' => output, 'options' => new Map<String, Object>() }
            );
        return output;
    }

    @IsTest
    static void prequalifiesAffordableApplicant() {
        Map<String, Object> out = callAction(
            'prequalify',
            new Map<String, Object>{
                'AnnualIncome' => 120000,
                'MonthlyDebt' => 500,
                'RequestedAmount' => 20000,
                'TermMonths' => 60,
                'CreditScore' => 720
            }
        );
        Assert.areEqual('Prequalified', out.get('Decision'));
        Assert.isNotNull(out.get('EstimatedMonthlyPayment'));
    }

    @IsTest
    static void refersHighDebtToIncome() {
        Map<String, Object> out = callAction(
            'prequalify',
            new Map<String, Object>{
                'AnnualIncome' => '36000',
                'MonthlyDebt' => '1200',
                'RequestedAmount' => '30000',
                'TermMonths' => '36',
                'CreditScore' => '700'
            }
        );
        Assert.areEqual('Refer', out.get('Decision'));
        Assert.areEqual(1, ((List<String>) out.get('Reasons')).size());
    }

    @IsTest
    static void refersLowCreditScore() {
        Map<String, Object> out = callAction(
            'prequalify',
            new Map<String, Object>{
                'AnnualIncome' => 150000,
                'RequestedAmount' => 10000,
                'TermMonths' => 48,
                'CreditScore' => 580
            }
        );
        Assert.areEqual('Refer', out.get('Decision'));
    }

    @IsTest
    static void reportsMissingInputs() {
        Map<String, Object> out = callAction('prequalify', new Map<String, Object>());
        Assert.areEqual('Incomplete', out.get('Decision'));
        Assert.areEqual(3, ((List<String>) out.get('Reasons')).size());
    }

    @IsTest
    static void estimatesPayment() {
        Map<String, Object> out = callAction(
            'estimatePayment',
            new Map<String, Object>{ 'amount' => 10000, 'annualRatePercent' => 6, 'termMonths' => 12 }
        );
        Assert.areEqual(860.66, out.get('monthlyPayment'));
    }

    @IsTest
    static void zeroRateSplitsEvenly() {
        Assert.areEqual(100.00, LoanPrequalService.monthlyPayment(1200, 0, 12));
    }

    @IsTest
    static void rejectsUnknownAction() {
        try {
            new LoanPrequalRemoteAction().call('nope', new Map<String, Object>());
            Assert.fail('Expected exception');
        } catch (LoanPrequalRemoteAction.RemoteActionException e) {
            Assert.isTrue(e.getMessage().contains('nope'));
        }
    }
}
