trigger UpdateOpptPortfolio on Opportunity (before insert) {
    User user = [select Portfolio__c from User where Id = :Userinfo.getUserId()];
    Opportunity[] newOpps = Trigger.new;
    for(Opportunity opp: newOpps){
        if(opp.Portfolio__c == null || opp.Portfolio__c == ''){
        	opp.Portfolio__c = user.Portfolio__c;
        }
    }
}