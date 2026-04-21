/**
 * Created by ridouane on 14-07-17.
 * custom Controller  used for Visualforce page DqeSearchValidation.
 */

public with sharing class DqeSearchEntrepriseController {

    public static String zip {get;set;}
    public static String name {get;set;}
    public static String siret {get;set;}
    public static Boolean isBeginSearch {get;set;}
    public static String currentElement {get;set;}
    public static List<Account> resultSalesforce {get{
        return resultSalesforce;
    }set;}
    public static List<DqeCallout.DqeResponseCompany> resultDQE {get{
        return resultDQE;
    }set;}
    public String searchRef {get; set;}

    public DqeSearchEntrepriseController(){
        // resultSalesforce = DqeCallout.getSearchCompanyByNameInSalesforce(name,zip);
        //resultDQE = mockSearchByName();
    }
    /**
    *Remote action that search by name.
    *@return null.
     */

    @RemoteAction
    public static PageReference searchByName() {
        isBeginSearch = true;
        resultSalesforce = DqeCallout.getSearchCompanyByNameInSalesforce(name,zip);
        resultDQE = DqeCallout.getSearchCompanyByName(name,zip,'france');
        //resultDQE = mockSearchByName();
        siret = '';
        return null;
    }

    //just for testing without using call webservice DQE.
    /*
    private static List<DqeCallout.DqeResponseCompany> mockSearchByName(){
        List<DqeCallout.DqeResponseCompany> drcList = new List<DqeCallout.DqeResponseCompany>();
        DqeCallout.DqeResponseCompany obj1 = new DqeCallout.DqeResponseCompany();
        DqeCallout.DqeResponseCompany obj2 = new DqeCallout.DqeResponseCompany();

        obj1.SEARCH_REF = '786558';
        obj2.SEARCH_REF = '286897';
        obj1.CompanyCName ='carrefour market';
        obj2.CompanyCName ='carrefour express';
        obj1.CompanyName='groupe carrefour';
        obj2.CompanyName ='groupe carrefour 2';

        obj1.LegalStructureLabel = obj2.LegalStructureLabel ='SAS';
        obj1.IncorporationDate =obj2.IncorporationDate ='2014-01-05';
        obj1.MainCompanyFlag=obj2.MainCompanyFlag ='0';
        obj1.CompanyStatus=obj2.CompanyStatus ='0';
        obj1.CompanyAddress2=obj2.CompanyAddress2 ='rue d angleterre';
        obj1.CompanyAddress3=obj2.CompanyAddress3 ='';
        obj1.CompanyAddress1=obj2.CompanyAddress1 ='';
        obj1.Locality = obj2.Locality ='PARIS';
        obj1.Phone = obj2.Phone = '';
        obj1.DissolutionDate=obj2.DissolutionDate ='';
        obj1.StaffCount=obj2.StaffCount ='150';
        obj1.CompanySIC=obj2.CompanySIC ='848E';
        obj1.LegalStructureCode=obj2.LegalStructureCode ='';
        obj1.IntraNumber=obj2.IntraNumber ='';
        obj1.ZIP_Code=obj2.ZIP_Code ='78990';
        obj1.TurnOver=obj2.TurnOver ='0';
        obj1.CompanyNumber ='80163847301685';
        obj2.CompanyNumber ='50163895301635';
        obj2.isCheckable = false;
        drcList.add(obj1);
        drcList.add(obj2);
        return drcList;
    }
*/
    
    
    /*public PageReference GOGO() {
        System.debug('here '+resultDQE);
        return null;
    }*/
    /**
    *Remote action that search by number.
    *@return null.
     */
    @RemoteAction
    public static PageReference searchByNumber() {
        System.debug('searchbynumber');
        isBeginSearch = true;
        resultSalesforce = DqeCallout.getSearchCompanyBySiretInSalesforce(siret);
        resultDQE = DqeCallout.getSearchCompanyBySiret(siret ,'france');
        name='';
        zip='';
        return null;
    }

    /*@RemoteAction*/
    public PageReference importFromDQE() {
        DqeCallout.DqeResponseCompany dqe = searchDQE();
        if(dqe != null){
            //List<String> incorpDate = dqe.IncorporationDate != null && !String.isBlank(dqe.IncorporationDate) ? dqe.IncorporationDate.split('-') : null;
            //List<String> dissolDate = dqe.DissolutionDate != null && !String.isBlank(dqe.DissolutionDate) ? dqe.DissolutionDate.split('-') : null;

            Account acc = new Account(Name = dqe.CompanyName, SIRET__c = DqeCallout.getCompanyNumber(dqe.SEARCH_REF), Phone = dqe.Phone, BillingPostalCode = dqe.Zip_Code,
                                      BillingCity = dqe.Locality, BillingStreet = dqe.CompanyAddress2, 
                                      DQE_Active__c = dqe.CompanyStatus == '1' ? true : false, 
                                      DQE_HeadQuarter__c = dqe.MainCompanyFlag == '1' ? true : false, 
                                      DQE_Incorporation_Date__c = String.isNotBlank(dqe.IncorporationDate) ? Date.newInstance(Integer.valueOf(dqe.IncorporationDate.substring(0,4)), Integer.valueOf(dqe.IncorporationDate.substring(4,6)), Integer.valueOf(dqe.IncorporationDate.substring(6,8))) : null,
                                      DQE_Dissolution_date__c = String.isNotBlank(dqe.DissolutionDate) ? Date.newInstance(Integer.valueOf(dqe.DissolutionDate.substring(0,4)), Integer.valueOf(dqe.DissolutionDate.substring(4,6)), Integer.valueOf(dqe.DissolutionDate.substring(6,8))) : null,
                                      Signboard__c = dqe.CompanyCName, DQE_ID__c = dqe.SEARCH_REF, DQE_Legal_form__c = dqe.LegalStructureLabel,
                                      NumberOfEmployees = String.isNotBlank(dqe.StaffCount) &&(isNumber(dqe.StaffCount.split(' ')[0])) ? Integer.valueOf(dqe.StaffCount.split(' ')[0]) : null,
                                      NAF_Code2__c = dqe.CompanySIC, DQE_Legal_form_code__c = dqe.LegalStructureCode, VAT_Nr__c = dqe.IntraNumber,
                                      AnnualRevenue = (isNumber(dqe.Turnover)) ? Decimal.valueOf(dqe.Turnover) : null);

            insert acc;
            return new PageReference('/'+acc.Id);
        }else{

        ApexPages.addMessage(new ApexPages.message(ApexPages.severity.WARNING, Label.DQE_Search_Enterprise_No_Selection_Error_Msg));
        return null ;

        }
    }

    @RemoteAction
    public static PageReference forceCreation() {
        String URLStr = '/'+ Schema.getGlobalDescribe().get('Account').getDescribe().getKeyPrefix()+'/e?nooverride=1';
        URLStr += '&retURL=apex/DqeSearchEntreprise'+'&ent=Account';
        
        isBeginSearch = true;
        System.debug('forceCreation');
        Account acc = new Account();
        if( (name !='') || (zip !='') )  {
            URLStr += '&acc2='+name;
            URLStr += '&acc10='+zip;
        }else if (siret !='')  {
            URLStr += '&00Nb0000008WWiA='+siret;
        }

        PageReference pageRef = new pagereference(URLStr);   
        PageRef.setredirect(false);
        return pageRef;
    }

    @RemoteAction
    public static PageReference changeValueCheckbox() {
        currentElement = System.currentPagereference().getParameters().get('conid');
        System.debug('value checkbox=' +  currentElement );
        return null;
    }

    private DqeCallout.DqeResponseCompany searchDQE(){
        System.debug('#ABSI : ' + searchRef);
        resultDQE = DqeCallout.getSearchCompanyByName(name,zip,'france');
        //resultDQE = mockSearchByName();
        for(DqeCallout.DqeResponseCompany dqe : resultDQE){
            //not same format of date if it's a search by name or siret
            if(dqe.SEARCH_REF.equals(searchRef)){
                if (String.isNotBlank(dqe.IncorporationDate))
                    dqe.IncorporationDate = dqe.IncorporationDate.remove('-');
                 if (String.isNotBlank(dqe.DissolutionDate))
                    dqe.DissolutionDate = dqe.DissolutionDate.remove('-');
                return dqe;
            }
        }
        resultDQE = DqeCallout.getSearchCompanyBySiret(siret ,'france');

        for(DqeCallout.DqeResponseCompany dqe : resultDQE){
            if(dqe.SEARCH_REF.equals(searchRef)){
                if (String.isNotBlank(dqe.IncorporationDate))
                    dqe.IncorporationDate = dqe.IncorporationDate.remove('-');
                if (String.isNotBlank(dqe.DissolutionDate))
                    dqe.DissolutionDate = dqe.DissolutionDate.remove('-');
                return dqe;

            }
        }
        return null;
    }

    public void saveSearchRef(){
        System.debug('#ABSI searchRef : ' + searchRef);
    }

    public static Boolean isNumber(String s){
        if(String.isBlank(s))
            return false;
        return (s.remove('.').isNumeric());
    }

}