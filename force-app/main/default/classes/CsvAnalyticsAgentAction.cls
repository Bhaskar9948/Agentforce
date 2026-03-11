/*public with sharing class CsvAnalyticsAgentAction {

    @InvocableMethod(label='Run CSV Analytics')
    public static List<String> run(List<String> inputs){

        Map<String, Decimal> result =
            CsvAnalyticsEngine.aggregate(inputs[0]);

        return new List<String>{
            JSON.serialize(result)
        };
    }
}*/



public with sharing class CsvAnalyticsAgentAction {

    @InvocableMethod(label='Run CSV Analytics')
    public static List<String> run(List<String> inputs){

        String input = inputs[0];

        // SEARCH ACCOUNT
        if(input.startsWith('SEARCH')){

            List<String> parts = input.split('\\|');

            String field = parts[1];
            String value = parts[2];

            List<AccountCSVWrapper> accounts =
                CsvAnalyticsEngine.search(field,value);

            return new List<String>{
                JSON.serialize(accounts)
            };
        }

        // FULL FORM QUERY
        if(input.startsWith('FULLFORM')){

            List<String> parts = input.split('\\|');

            String value = parts[1];

            String result =
                CsvAnalyticsEngine.getFullForm(value);

            return new List<String>{ result };
        }

        // ANALYTICS
        Map<String, Decimal> result =
            CsvAnalyticsEngine.aggregate(input);

        return new List<String>{
            JSON.serialize(result)
        };
    }
}