public with sharing class CsvAnalyticsEngine {

    public static Map<String, Decimal> aggregate(String input){

        List<String> parts = input.split('\\|');

        String groupBy     = parts.size() > 0 ? parts[0] : null;
        String metric      = parts.size() > 1 ? parts[1] : 'COUNT';
        String filterField = parts.size() > 2 ? parts[2] : null;
        String filterValue = parts.size() > 3 ? parts[3] : null;

        List<AccountCSVWrapper> records = CsvReaderService.readCSV();

        Map<String, Decimal> result = new Map<String, Decimal>();

        // TOTAL COUNT SUPPORT
        if((groupBy == 'TOTAL' || String.isBlank(groupBy)) && metric == 'COUNT'){

            Decimal total = 0;

            for(AccountCSVWrapper acc : records){

                if(applyFilter(acc,filterField,filterValue)){
                    total++;
                }
            }

            result.put('Total Records', total);
            return result;
        }

        for(AccountCSVWrapper acc : records){

            if(!applyFilter(acc,filterField,filterValue)){
                continue;
            }

            String key = (String)acc.getFieldValue(groupBy);

            if(String.isBlank(key)){
                key = 'Unknown';
            }

            key = normalize(key);

            Decimal value;

            if(metric == 'COUNT'){
                value = 1;
            }
            else{

                Object metricValue = acc.getFieldValue(metric);

                if(metricValue == null) continue;

                if(metricValue instanceof Decimal){
                    value = (Decimal)metricValue;
                }
                else if(metricValue instanceof Integer){
                    value = Decimal.valueOf((Integer)metricValue);
                }
                else{
                    continue;
                }
            }

            if(!result.containsKey(key)){
                result.put(key,0);
            }

            result.put(key,result.get(key)+value);
        }

        return result;
    }

    // SEARCH ACCOUNT
    public static List<AccountCSVWrapper> search(String field,String value){

    List<AccountCSVWrapper> records = CsvReaderService.readCSV();

    List<AccountCSVWrapper> result = new List<AccountCSVWrapper>();

    for(AccountCSVWrapper acc : records){

        Object fieldValue = acc.getFieldValue(field);

        if(fieldValue == null) continue;

        String recordValue = String.valueOf(fieldValue);

        if(recordValue.trim().equalsIgnoreCase(value.trim())){
            result.add(acc);
        }
    }

    return result;
}

    // FILTER LOGIC
    private static Boolean applyFilter(
        AccountCSVWrapper acc,
        String filterField,
        String filterValue){

        if(filterField == null || filterValue == null){
            return true;
        }

        String recordValue =
            (String)acc.getFieldValue(filterField);

        if(recordValue == null){
            return false;
        }

        return normalize(expandCountry(recordValue))
            == normalize(expandCountry(filterValue));
    }

    // NORMALIZE
    private static String normalize(String val){

        if(val == null) return null;

        val = val.replace('"','');
        val = val.replace('\r','');
        val = val.replace('\n','');

        return val.trim().toLowerCase();
    }

    // COUNTRY / STATE FULL FORM
    public static String getFullForm(String val){

        if(val == null) return null;

        val = normalize(val);

        Map<String,String> countries = new Map<String,String>{

            'usa' => 'United States',
            'us'  => 'United States',
            'uk'  => 'United Kingdom',
            'uae' => 'United Arab Emirates',

            'in'  => 'India',
            'au'  => 'Australia',
            'ca'  => 'Canada',
            'de'  => 'Germany',

            'ka'  => 'Karnataka',
            'mh'  => 'Maharashtra',
            'tn'  => 'Tamil Nadu',
            'ap'  => 'Andhra Pradesh'
        };

        if(countries.containsKey(val)){
            return countries.get(val);
        }

        return 'Full form not found';
    }

    private static String expandCountry(String val){

        String full = getFullForm(val);

        if(full == 'Full form not found'){
            return val;
        }

        return full;
    }
}