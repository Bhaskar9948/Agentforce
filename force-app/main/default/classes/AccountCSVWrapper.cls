public class AccountCSVWrapper {

    public String AccountNumber;
    public String AccountName;
    public String Type;
    public String Industry;
    public String Rating;
    public Decimal AnnualRevenue;
    public Integer Employees;
    public String Phone;
    public String Website;
    public String BillingCity;
    public String BillingState;
    public String BillingCountry;

    public Object getFieldValue(String fieldName){

        switch on fieldName {

    when 'AccountNumber' { return clean(AccountNumber); }
    when 'AccountName' { return clean(AccountName); }
    when 'BillingCity' { return clean(BillingCity); }
    when 'BillingState' { return clean(BillingState); }
    when 'BillingCountry' { return clean(BillingCountry); }
    when 'Industry' { return clean(Industry); }
    when 'Type' { return clean(Type); }
    when 'Rating' { return clean(Rating); }
    when 'AnnualRevenue' { return AnnualRevenue; }
    when 'Employees' { return Employees; }
    when 'Website' { return Website; }
    when 'Phone' { return Phone; }

    when else { return null; }
}
    }

    private String clean(String value){

        if(value == null) return null;

        value = value.replace('"','');
        value = value.replace('\r','');
        value = value.replace('\n','');

        return value.trim().toLowerCase();
    }
}