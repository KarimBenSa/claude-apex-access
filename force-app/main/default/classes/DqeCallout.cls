/**
 * Created by ridouane on 11-07-17.
 *
 * Class that manage calling webservice DQE to validate phone or email or company.
 * Also give result of company exisiting in salesforce base on siret or name and zip code.
 *  @see documentation in path network "X:\Documenten\R\Rossel groupe\2017 - AdPoint onboarding other teams\4_Rossel FR\Integration DQE Software"
 */

public with sharing class DqeCallout {
    private final static String base_url = 'https://prod3.dqe-software.com';
    private final static String license = 'EQD19ZZL8HTPST61Y81V';
    public static Boolean isTrigger = false;

    public class DqeResponsePhone {
        public Integer IdError {get;set;}
        public String Tel{get;set;}
        public String TelOrigine{get;set;}
        public DqeResponsePhone(){
        }
    }
    public class DqeResponseMail {
        public Integer Redressement{get;set;}
        public String eMailOrigine{get;set;}
        public String IdError{get;set;}
        public String eMail{get;set;}
        public DqeResponseMail(){}

    }
    public class DqeResponseCompany{
        public DqeResponseCompany(){
            isCheckable = true;
        }
        public String SEARCH_REF{get;set;}
        public String CompanyCName{get;set;}
        public String LegalStructureLabel{get;set;}
        public String IncorporationDate{get;set;}
        public String MainCompanyFlag{get;set;}
        public String CompanyStatus{get;set;}
        public String CompanyName{get;set;}
        public String CompanyAddress2{get;set;}
        public String CompanyAddress3{get;set;}
        public String CompanyAddress1{get;set;}
        public String Locality{get;set;}
        public String Phone{get;set;}
        public String DissolutionDate{get;set;}
        public String StaffCount{get;set;}
        public String CompanySIC{get;set;}
        public String LegalStructureCode{get;set;}
        public String IntraNumber{get;set;}
        public String ZIP_Code{get;set;}
        public String TurnOver{get;set;}
        public String CompanyNumber {get;set;}
        public Boolean isCheckable {get;set;}
    }
    /**
    *Call webservice DQE to validate phone.
    *@param tel phone number.
    *@param codePays country code  in 3 letters.
    *@return response in format json.
     */
    public static String getResponseValidatePhone(String tel, String codePays){
        Http h = new Http();
        String params = '?Pays=' + codePays + '&Tel=' + tel + '&Licence=' + license ;
        String url = base_url  + '/TEL/' + params;
        System.debug('url=' + url);
        HttpRequest  req = new HttpRequest();
        HttpResponse res = new HttpResponse();
        req.setEndpoint(url);
        req.setMethod('GET');
        try{
            res = h.send(req);
        }catch (Exception ex){
            System.debug('ERROR callout getResponseValidatePhone :' + ex.getMessage());
        }
        return res.getBody();
    }


    /**
    *Call webservice DQE to validate phone.
    *@param tel phone number.
    *@param country country code  in 3 letters.
    *@return  response dqe phone.
     */


    public static DqeCallout.DqeResponsePhone getStatusValidatePhone(String tel, String country) {
        tel = tel.replaceAll( '\\s+', '');//remove space
        String code = getCodeCountry(country);
        String resJSON;
        resJSON = getResponseValidatePhone(tel,code);
        Map<String,Object> results;
        DqeCallout.DqeResponsePhone drp = new DqeResponsePhone();
        if (resJSON != '') {
            results = (Map<String,Object>) JSON.deserializeUntyped(resJSON);
            if ( results.containsKey('1') ){
                Map<String,Object> mapRes= (Map<String,Object>) results.get('1');
                drp.IdError = (Integer) mapRes.get('IdError');
                drp.Tel = (String) mapRes.get('Tel');
                drp.TelOrigine = (String) mapRes.get('TelOrigine');
            }
        }

        return drp;
    }

    /**
       *Get code coutry in 3 letters base  on name of the coutry
       *@param country name of country.
       *@return code country.
     */
@TestVisible    private static String getCodeCountry(String country){
        country = country.toLowerCase();
        String code;
        if (country == 'spain' )
            code = 'ESP';
        else if (country == 'france' )
            code = 'FRA';
        else if (country == 'israel' )
            code = 'ISR';
        else if (country == 'poland' )
            code = 'POL';
        else if (country == 'turkey' )
            code = 'TUR';
        else if (country == 'belgium' )
            code = 'BEL';
        else if (country == 'denmark' )
            code = 'DNK';
        else if (country == 'finland' )
            code = 'FIN';
        else if (country == 'germany' )
            code = 'DEU';
        else if (country == 'thailand' )
            code = 'THA';
        else if (country == 'luxembourg' )
            code = 'LUX';
        else if (country == 'netherlands' )
            code = 'NLD';
        else if (country == 'united kingdom' )
            code = 'GBR';
        else
                code='BEL';
        return code;
    }
    /**
    *Call webservice DQE to validate mail.
    *@param mail mail to validate.
    *@return response in format json.
     */
 private static String getResponseValidateEmail(String mail){
        Http h = new Http();
        String params = '?Email=' + mail  + '&Licence=' + license;
        String url = base_url  + '/DQEEMAILLOOKUP/' + params;
        System.debug('url=' + url);
        HttpRequest  req = new HttpRequest();
        HttpResponse res = new HttpResponse();
        req.setEndpoint(url);
        req.setMethod('GET');
        try{
            res = h.send(req);
        }catch (Exception ex) {
            System.debug('ERROR callout getResponseValidateEmail :' + ex.getMessage());
        }
        System.debug('#ABSI 345: ' + res.getBody());
        return res.getBody();
    }

    public static Boolean validateEmail(String email) {
        Boolean res = true;
        String emailRegex = '^[a-zA-Z0-9._|\\\\%#~`=?&/$^*!}{+-]+@[a-zA-Z0-9.-]+\\.[a-zA-Z]{2,4}$';
        Pattern MyPattern = Pattern.compile(emailRegex);
        Matcher MyMatcher = MyPattern.matcher(email);

        if (!MyMatcher.matches())
            res = false;
        return res;
    }

    /**
     *Call webservice DQE to validate mail.
     *@param mail  mail to validate.
     *@return dqe response mail.
     */
    public static DqeCallout.DqeResponseMail getStatusValidateEmail(String mail) {
        mail = mail.replaceAll( '\\s+', '');//remove space
        if(!validateEmail(mail))
            throw new EmailException('Email not valid');
        String resJSON = getResponseValidateEmail(mail);
        Map<String,Object> results;
        DqeCallout.DqeResponseMail drm = new DqeResponseMail();

        if (resJSON != '') {
            results = (Map<String,Object>) JSON.deserializeUntyped(resJSON);
            if ( results.containsKey('1') ){
                Map<String,Object> mapRes= (Map<String,Object>) results.get('1');
                drm.Redressement = (Integer) mapRes.get('Redressement');
                drm.eMailOrigine = (String) mapRes.get('eMailOrigine');
                drm.IdError = (String) String.valueOf(mapRes.get('IdError')) ;
                drm.eMail = (String) mapRes.get('eMail');
            }
        }
        return drm;
    }
    /**
     *Call webservice DQE to search company by name.
     *@param name name of company.
     *@param zip zip code or department.
     *@param codeCountry code country in 3 letters.
     *@return  response json.
     */

    public static String getResponseSearchCompanyByName(String name, String zip,String codeCountry) {
        Http h = new Http();
        String suffix =  ( zip.replaceAll( '\\s+', '').length() > 2 ) ? '_RT' : ''; // for more result if postal code specified
        String params = '?ZIP_Code=' + zip + '&CompanyName=' + name + '&Dictionary=Y&Country=' + codeCountry  + suffix  +'&Licence=' + license ;
        String url = base_url  + '/RECSIRET/' + params;
        System.debug('url=' + url );
        HttpRequest  req = new HttpRequest();
        HttpResponse res = new HttpResponse();
        req.setEndpoint(url);
        req.setMethod('GET');
        try{
            res = h.send(req);
        }catch (Exception ex){
            System.debug('ERROR callout getResponseSearchCompanyByName :' + ex.getMessage());
        }
        return res.getBody();
    }
    /**
     *Call webservice DQE to search company by name.
     *@param name name of company.
     *@param zip zip code or department.
     *@param country country name.
     *@return  list of  DqeCallout.DqeResponseCompanys
     */

    public static List<DqeCallout.DqeResponseCompany> getSearchCompanyByName(String name, String zip,String country){
        name = name.replaceAll( '\\s+', '+'); //remove space by +
        zip = zip.replaceAll( '\\s+', ''); //remove space
        country = country.replaceAll( '\\s+', ''); //remove space

        String codeCountry = getCodeCountry(country);
        String resJSON = getResponseSearchCompanyByName(name,zip,codeCountry);
        Map<String,Object> results;
        List<DqeCallout.DqeResponseCompany> drcList = new List<DqeCallout.DqeResponseCompany>();
        List<String> lstSearchRef = new List<String>();
        if (resJSON != '') {
            results = (Map<String,Object>) JSON.deserializeUntyped(resJSON);
            if ( results.containsKey('DATA1') ){ // it means at least 1 result.
                for (String key : results.keySet() ){
                    lstSearchRef.add((String)(((Map<String,Object>) results.get(key)).get('SEARCH_REF')));
                }
                List<String> lstExistingSearchRef = getListSearchRef(lstSearchRef);
                for (String key : results.keySet() ){
                    Map<String,Object> mapRes = (Map<String,Object>) results.get(key);
                    DqeCallout.DqeResponseCompany drc = new DqeResponseCompany();
                    drc.SEARCH_REF =(String) mapRes.get('SEARCH_REF');
                    drc.CompanyCName=(String) mapRes.get('CompanyCName');
                    drc.LegalStructureLabel=(String) mapRes.get('LegalStructureLabel');
                    drc.IncorporationDate=(String) mapRes.get('IncorporationDate');
                    drc.MainCompanyFlag=(String) mapRes.get('MainCompanyFlag');
                    drc.CompanyStatus=(String) mapRes.get('CompanyStatus');
                    drc.CompanyName=(String) mapRes.get('CompanyName');
                    drc.CompanyAddress2=(String) mapRes.get('CompanyAddress2');
                    drc.CompanyAddress3=(String) mapRes.get('CompanyAddress3');
                    drc.CompanyAddress1=(String) mapRes.get('CompanyAddress1');
                    drc.Locality=(String) mapRes.get('Locality');
                    drc.Phone = (String) mapRes.get('Phone');
                    drc.DissolutionDate= (String) mapRes.get('DissolutionDate');
                    drc.StaffCount=(String) mapRes.get('StaffCount');
                    drc.CompanySIC=(String) mapRes.get('CompanySIC');
                    drc.LegalStructureCode=(String) mapRes.get('LegalStructureCode');
                    drc.IntraNumber=(String) mapRes.get('IntraNumber');
                    drc.ZIP_Code=(String) mapRes.get('ZIP_Code');
                    drc.TurnOver=(String) mapRes.get('TurnOver');
                    drc.CompanyNumber = (String) mapRes.get('CompanyNumber');
                    drc.isCheckable = !isExistingCompany(lstExistingSearchRef,drc.SEARCH_REF);
                    drcList.Add(drc);
                }
            }
        }

        return drcList;
    }



    private static boolean isExistingCompany(String searchRef){
        List<Account> lstAcc =  [SELECT ID,NAME,DQE_ID__c FROM ACCOUNT WHERE (DQE_ID__c = :searchRef)];
        return ( lstAcc!=null ) && ( lstAcc.size()> 0 );
    }

    private static boolean isExistingCompany(List<String> lstSearchRef,String searchRef){
        return ( lstSearchRef!=null ) && (lstSearchRef.contains(searchRef));
    }

    // get list of company that contains a searchRef given in parameter correction MOHAMED AMINE NADIM: LIMIT :upperBound]
    private static List<String> getListSearchRef(List<String> listSearchRef){
         // We neeed to add a threshold for the number of transactions/queries
        Integer remainingRows = Limits.getLimitQueryRows() - Limits.getQueryRows();
        Integer upperBound = Math.min(remainingRows, 10000);
        List<Account> lstAcc =  [SELECT ID,NAME,DQE_ID__c FROM ACCOUNT WHERE (DQE_ID__c IN :listSearchRef) LIMIT :upperBound];
        List<String>  lstSearchRef = new List<String>();
        for(Account acc : lstAcc){
            if(String.isNotBlank(acc.DQE_ID__c)){
                lstSearchRef.add(acc.DQE_ID__c);
            }
        }
        return lstSearchRef;
    }





    /**
     *Call webservice DQE to search company by siret number.
     *@param siret siret.
     *@param codeCountry code country in 3 letters.
     *@return  response json.
     */

    private static String getResponseSearchCompanyBySiret(String siret,String codeCountry) {
        Http h = new Http();
        String params = '?CompanyNumber=' + siret + '&Dictionary=Y&Country=' + codeCountry  +  '&Licence=' + license ;
        String url = base_url  + '/RECSIRET/' + params;
        System.debug('url=' + url );
        HttpRequest req = new HttpRequest();
        HttpResponse res = new HttpResponse();
        req.setEndpoint(url);
        req.setMethod('GET');
        try{
            res = h.send(req);
        }catch (Exception ex){
            System.debug('ERROR callout getResponseSearchCompanyBySiret :' + ex.getMessage());
        }

        return res.getBody();

    }

    /**
     *Call webservice DQE to search company by siret number.
     *@param siret siret.
     *@param country name country.
     *@return  list of DqeCallout.DqeResponseCompany.
     */

    public static List<DqeCallout.DqeResponseCompany> getSearchCompanyBySiret(String siret,String country){
        siret = siret.replaceAll( '\\s+', ''); //remove space
        country = country.replaceAll( '\\s+', ''); //remove space
        String codeCountry = getCodeCountry(country);
        String resJSON = getResponseSearchCompanyBySiret(siret,codeCountry);
        Map<String,Object> results;
        List<DqeCallout.DqeResponseCompany> drcList = new List<DqeCallout.DqeResponseCompany>();
        List<String> lstSearchRef = new List<String>();
        if (resJSON != '') {
            results = (Map<String,Object>) JSON.deserializeUntyped(resJSON);
            if ( results.containsKey('DATA1')) { // it means at least 1 result.
                for (String key : results.keySet() ){
                    lstSearchRef.add((String)(((Map<String,Object>) results.get(key)).get('SEARCH_REF')));
                }
                List<String> lstExistingSearchRef = getListSearchRef(lstSearchRef);

                for (String key : results.keySet() ) {
                    DqeCallout.DqeResponseCompany drc = new DqeResponseCompany();
                    Map<String,Object> mapRes = (Map<String,Object>) results.get(key);
                    drc.SEARCH_REF = (String) mapRes.get('SEARCH_REF');
                    drc.CompanyCName = (String) mapRes.get('CompanyCName');
                    drc.LegalStructureLabel = (String) mapRes.get('LegalStructureLabel');
                    drc.IncorporationDate = (String) mapRes.get('IncorporationDate');
                    drc.MainCompanyFlag = (String) mapRes.get('MainCompanyFlag');
                    drc.CompanyStatus = (String) mapRes.get('CompanyStatus');
                    drc.CompanyName = (String) mapRes.get('CompanyName');
                    drc.CompanyAddress2 = (String) mapRes.get('CompanyAddress2');
                    drc.CompanyAddress3 = (String) mapRes.get('CompanyAddress3');
                    drc.CompanyAddress1 = (String) mapRes.get('CompanyAddress1');
                    drc.Locality = (String) mapRes.get('Locality');
                    drc.Phone = (String) mapRes.get('Phone');
                    drc.DissolutionDate = (String) mapRes.get('DissolutionDate');
                    drc.StaffCount = (String) mapRes.get('StaffCount');
                    drc.CompanySIC = (String) mapRes.get('CompanySIC');
                    drc.LegalStructureCode = (String) mapRes.get('LegalStructureCode');
                    drc.IntraNumber = (String) mapRes.get('IntraNumber');
                    drc.ZIP_Code = (String) mapRes.get('ZIP_Code');
                    drc.TurnOver = (String) mapRes.get('TurnOver');
                    drc.CompanyNumber = (String) mapRes.get('CompanyNumber');
                    drc.isCheckable = !isExistingCompany(lstExistingSearchRef,drc.SEARCH_REF);

                    drcList.Add(drc);
                }
            }
        }
        return drcList;
    }

/**
     *Call webservice DQE to search company by siret number.
     *@param name name of company.
     *@param zip zip code.
     *@return  list of List<Account>.
*/

    public static List<Account> getSearchCompanyByNameInSalesforce (String name, String zip){
        System.debug('name=' + name + ' zip=' + zip ) ;
        String newSearchText = '%' + name + '%';
        List<Account> lstAcc =  [SELECT ID,NAME,BillingPostalCode,SIRET__c,BillingCity FROM ACCOUNT WHERE (BillingPostalCode LIKE :zip )  AND (NAME LIKE :newSearchText  OR Signboard__c LIKE :newSearchText )];
        System.debug('lstAccount=' + lstAcc );
        return lstAcc;
    }
/**
     *Call webservice DQE to search company by siret number.
     *@param name siret number.
     *@return  list of List<Account>.
*/

    public static List<Account> getSearchCompanyBySiretInSalesforce (String siret){
        String newSearchText = '%' + siret + '%';
        List<Account> lstAcc =  [SELECT ID,NAME,BillingPostalCode,SIRET__c,BillingCity FROM ACCOUNT WHERE SIRET__c LIKE :newSearchText  ORDER BY NAME LIMIT 100];
        return lstAcc;
    }

    public static String getMessageErrorEmail(String code ){
        String message;
        if(code == '91'){
            message = 'Erreur de syntaxe';
        }else if(code == '92'){
            message = 'Domaine inconnu';
        }else if(code == '93'){
            message = 'Domaine en blacklist';
        }else if(code == '94'){
            message = 'Domaine inconnu';
        }else if(code == '95'){
            message = 'Adresse e-mail temporaire jetable';
        }else if(code == '99'){
            message = 'Service non disponible';
        }else if(code == '02'){
            message = 'Adresse e-mail non trouvée pour ce domaine';
        }
        return message;
    }

    public static String getCompanyNumber(String searchRef) {
        Http h = new Http();
        String params = '?SEARCH_REF=' + searchRef + '&Dictionary=Y&Country=FRA&Licence=' + license ;
        String url = base_url  + '/SIRETINFO/' + params;
        String companyNumber='';
        Map<String,Object> results;
        System.debug('url=' + url );
        HttpRequest req = new HttpRequest();
        HttpResponse res = new HttpResponse();
        req.setEndpoint(url);
        req.setMethod('GET');
        try{
            res = h.send(req);
        }catch (Exception ex){
            System.debug('ERROR callout getResponseSearchCompanyBySiret :' + ex.getMessage());
        }
        String resJSON  = res.getBody();
        if (resJSON != '') {
            results = (Map<String,Object>) JSON.deserializeUntyped(resJSON);
            if ( results.containsKey('DATA1')) { // it means at least 1 result.
                Map<String,Object> mapRes = (Map<String,Object>) results.get('DATA1');
                companyNumber = (String) mapRes.get('CompanyNumber');
            }
        }
        return companyNumber;
    }

}