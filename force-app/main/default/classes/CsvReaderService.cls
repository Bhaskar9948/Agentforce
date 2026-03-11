public with sharing class CsvReaderService {

    public static List<AccountCSVWrapper> readCSV(){

        List<AccountCSVWrapper> records = new List<AccountCSVWrapper>();

        StaticResource sr = [
            SELECT Body
            FROM StaticResource
            WHERE Name = 'AccountsCSV'
            LIMIT 1
        ];

        String csvData = sr.Body.toString();

        Integer start = 0;
        Integer endIndex;
        Boolean isHeader = true;

        while(start < csvData.length()){

            endIndex = csvData.indexOf('\n', start);

            if(endIndex == -1){
                endIndex = csvData.length();
            }

            String line = csvData.substring(start, endIndex).trim();

            start = endIndex + 1;

            if(isHeader){
                isHeader = false;
                continue;
            }

            if(String.isBlank(line)) continue;

            List<String> cols = parseLine(line);

            if(cols.size() < 12) continue;

            AccountCSVWrapper acc = new AccountCSVWrapper();

            acc.AccountNumber = clean(cols[0]);
            acc.AccountName   = clean(cols[1]);
            acc.Type          = clean(cols[2]);
            acc.Industry      = clean(cols[3]);
            acc.Rating        = clean(cols[4]);
            acc.AnnualRevenue = toDecimal(cols[5]);
            acc.Employees     = toInteger(cols[6]);
            acc.Phone         = clean(cols[7]);
            acc.Website       = clean(cols[8]);
            acc.BillingCity   = clean(cols[9]);
            acc.BillingState  = clean(cols[10]);
            acc.BillingCountry= clean(cols[11]);

            records.add(acc);
        }

        return records;
    }

    // Safe CSV parser without regex
    private static List<String> parseLine(String line){

        List<String> cols = new List<String>();
        String current = '';
        Boolean inQuotes = false;

        for(Integer i = 0; i < line.length(); i++){

            String ch = line.substring(i,i+1);

            if(ch == '"'){
                inQuotes = !inQuotes;
            }
            else if(ch == ',' && !inQuotes){
                cols.add(current);
                current = '';
            }
            else{
                current += ch;
            }
        }

        cols.add(current);

        return cols;
    }

    private static String clean(String value){

        if(value == null) return null;

        value = value.replace('"','');
        value = value.replace('\r','');
        value = value.replace('\n','');

        return value.trim();
    }

    private static Decimal toDecimal(String val){

        if(String.isBlank(val)) return null;

        val = clean(val).replace(',','');

        return Decimal.valueOf(val);
    }

    private static Integer toInteger(String val){

        if(String.isBlank(val)) return null;

        val = clean(val).replace(',','');

        return Integer.valueOf(val);
    }
}