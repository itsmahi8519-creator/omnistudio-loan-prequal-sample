/**
 * OmniStudio Remote Action for a loan pre-qualification OmniScript.
 *
 * OmniScripts and Integration Procedures call Apex through a Remote Action element
 * that names a class and method. Implementing System.Callable keeps this class usable
 * from standard (on-platform) OmniStudio without a managed-package dependency.
 *
 * Supported methods (the "Remote Method" value in the OmniScript element):
 *   - prequalify   : affordability and eligibility check
 *   - estimatePayment : monthly payment for an amount, rate and term
 */
public with sharing class LoanPrequalRemoteAction implements Callable {
    public class RemoteActionException extends Exception {
    }

    public Object call(String action, Map<String, Object> args) {
        Map<String, Object> input = args == null ? new Map<String, Object>() : asMap(args.get('input'));
        Map<String, Object> output = args == null ? new Map<String, Object>() : asMap(args.get('output'));

        switch on action {
            when 'prequalify' {
                output.putAll(LoanPrequalService.prequalify(input));
            }
            when 'estimatePayment' {
                output.put(
                    'monthlyPayment',
                    LoanPrequalService.monthlyPayment(
                        toDecimal(input.get('amount')),
                        toDecimal(input.get('annualRatePercent')),
                        toInteger(input.get('termMonths'))
                    )
                );
            }
            when else {
                throw new RemoteActionException('Unsupported action: ' + action);
            }
        }
        return output;
    }

    private static Map<String, Object> asMap(Object value) {
        if (value instanceof Map<String, Object>) {
            return (Map<String, Object>) value;
        }
        return new Map<String, Object>();
    }

    public static Decimal toDecimal(Object value) {
        if (value == null || String.isBlank(String.valueOf(value))) {
            return null;
        }
        return Decimal.valueOf(String.valueOf(value));
    }

    public static Integer toInteger(Object value) {
        Decimal d = toDecimal(value);
        return d == null ? null : d.intValue();
    }
}
