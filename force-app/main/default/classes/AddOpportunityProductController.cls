public class  AddOpportunityProductController {
    private Id OpportunityId;
    public Opportunity opp  {get; set;}
    
    public String selectedMediaType  {get; set;}

    public Boolean productsSelected {get; set;}
    public Boolean mediaTypeSelected {get; set;}
    
    public String userLanguage {get; set;}
    
    private List<SelectProduct> selectProducts;
    private List<SelectProduct> selectedProducts;
    
    private Map<String, Id> pricebookEntryMap;
    
    public AddOpportunityProductController(ApexPages.StandardController controller) {
        userLanguage = UserInfo.getLanguage();
        
        productsSelected = false;
        mediaTypeSelected = false;
        
        OpportunityId = Id.valueOf(ApexPages.currentPage().getParameters().get('addTo'));
        opp = [SELECT Id, Name FROM Opportunity WHERE Id=:OpportunityId];
        
        // Pricebook2 activePricebook = [SELECT Id FROM Pricebook2 WHERE IsActive=True];
        
        pricebookEntryMap = new  Map<String, Id>();
        List<PricebookEntry> pricebookEntries = [SELECT Id, Product2Id FROM PricebookEntry WHERE IsActive=true];
        for(PricebookEntry pe:pricebookEntries) {
            pricebookEntryMap.put(String.valueOf(pe.Product2Id),pe.Id);
        }
    }

    public List<SelectProduct> getProducts() {
        Id userId = UserInfo.getUserId();

        // List<AggregateResult> opportunityLineItems = [SELECT Product2Id, Product2.Name , Product2.Media_Type__c,COUNT(ID) FROM OpportunityLineItem WHERE OpportunityId IN (SELECT Id From Opportunity  Where OwnerId=:userId) GROUP BY Product2Id, Product2.Name, Product2.Media_Type__c  ORDER BY COUNT(ID) DESC LIMIT 20];
        List<AggregateResult> opportunityLineItems = [SELECT Product2Id, Product2.Name , Product2.Media_Type__c,COUNT(ID) FROM OpportunityLineItem WHERE OpportunityId IN (SELECT Id From Opportunity  Where OwnerId=:userId) GROUP BY Product2Id, Product2.Name, Product2.Media_Type__c  ORDER BY COUNT(ID) DESC LIMIT 20];        
                
        selectProducts = new List<SelectProduct>();
        for(AggregateResult a:opportunityLineItems) {
            if(pricebookEntryMap.containsKey(String.valueOf(a.get('Product2Id')))) {
            	selectProducts.add(new SelectProduct(OpportunityId, pricebookEntryMap.get(String.valueOf(a.get('Product2Id'))), String.valueOf(a.get('Product2Id')), String.valueOf(a.get('Name')), String.valueOf(a.get('Media_Type__c'))));
            }
        }
                
        return selectProducts;
    }  
    
    public List<SelectProduct> getproductsMediaType() {
        List<Product2 > prods = [SELECT Id, Name , Media_Type__c FROM Product2 WHERE Media_Type__c=:selectedMediaType ORDER BY Name ASC];        
                
        selectProducts = new List<SelectProduct>();
        for(Product2 p:prods) {
            if(pricebookEntryMap.containsKey(String.valueOf(p.Id))) {
                selectProducts.add(new SelectProduct(OpportunityId, pricebookEntryMap.get(String.valueOf(p.Id)), String.valueOf(p.Id), p.Name, p.Media_Type__c));
            }
        }
                
        return selectProducts;
    }      
    
    public List<String> getMediaTypes() {
        List<AggregateResult> mediaTypes = [SELECT Media_Type__c FROM Product2 GROUP BY Media_Type__c ORDER BY Media_Type__c];
        
        List<String> mTypes= new List<String>();
        for(AggregateResult a:mediaTypes) {
            mTypes.add(String.valueOf(a.get('Media_Type__c')));
        }
        
        return mTypes;
    }
    
    public List<SelectProduct> getSelectedProducts() {
        selectedProducts = new List<SelectProduct>();
        for(SelectProduct sp:selectProducts) {
            if(sp.selected) {
                selectedProducts.add(sp);
            }
        }
               
        return selectedProducts;
    }   
    
    public PageReference  processLinkClick(){
        mediaTypeSelected = true;
    
        return null;
    }   
    
    public class SelectProduct {
        public String product2Id {get; set;}
        public String name {get; set;}
        public String mediaType {get; set;}
        
        public Integer quantity {get; set;}
        
        public OpportunityLineItem oppLineItem {get; set;}
        
        public boolean selected {get; set;}
        
        public SelectProduct (Id OpportunityId, Id PricebookEntryId, String product2Id, String name, String mediaType) {
            this.product2Id = product2Id;
            this.name = name;
            this.mediaType = mediaType;                        
            
            this.selected = false;
            
            this.quantity = 1;
            
            this.oppLineItem = new OpportunityLineItem(OpportunityId=OpportunityId, PricebookEntryId=PricebookEntryId, UnitPrice=0);
         }        
    }    
    
    public PageReference selectProducts() {
        productsSelected = true;
 
        return ApexPages.currentPage();
    }
    
    public PageReference cancel(){ 
        PageReference pageRef;
        Map<string,string> URLParameters = ApexPages.currentPage().getParameters();
        if(URLParameters.containsKey('retURL')){
            pageRef = new PageReference(URLParameters.get('retURL'));
        }   
        
        return pageRef;         
    } 
    
    public PageReference save(){ 
        List<OpportunityLineItem> oppLiItList = new List<OpportunityLineItem>();
        for(SelectProduct sp:selectedProducts) {
            sp.oppLineItem.Quantity = sp.quantity;
            oppLiItList.add(sp.oppLineItem);
        }
        insert oppLiItList;       
    
        PageReference pageRef;
        Map<string,string> URLParameters = ApexPages.currentPage().getParameters();
        if(URLParameters.containsKey('retURL')){
            pageRef = new PageReference(URLParameters.get('retURL'));
        }   
        
        return pageRef;         
    }       
}