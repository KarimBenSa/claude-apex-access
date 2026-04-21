/**	
	Class to help with common sObject Query and describe functions.
	Created: month day, 2012
*/

public class AdPoint_sObjectHelper {

//####################################################################
//# Authorised for use by Lineup Systems.
//#
    
    public boolean includeUserRelationships {get; set;}

    private Map<String, string> objectFieldTypes;
    private Map<String, Schema.SobjectField> objectFieldInfo; 
    private string sObjectName;
    private Map<String, Schema.ChildRelationship> objectChildRelationShip;
    private Schema.SObjectType sobjType;

    /**
    	Disable the constructor without a object name.
    */
    @TestVisible private AdPoint_sObjectHelper ()
    {}
    
    /**
		This method get opportunity fields and ones off related objects.
    	@see        		AdPoint_sObjectHelper.cls
    	@param 	objectName	String from object Name
    	@return     		
    */
    public AdPoint_sObjectHelper (string objectName){
        sObjectName = objectName;
        objectFieldTypes = new Map<String, string>();
        objectFieldInfo  = new Map<String, Schema.SobjectField>();
        this.includeUserRelationships = true;  
        Map<String, Schema.SObjectType> gd = Schema.getGlobalDescribe();        
        this.sobjType = gd.get(objectName);
        buildFieldTypes(gd, sObjectName, '', '', 1);
        buildChildRelationShips();
    }

    /**
        get new instabce of sobject populated by id
    */
    public sObject getNewSobjectInstance(Id recId) {
        return this.sobjType.newSObject(recId);
    }
    public sObject getNewSobjectInstance() {
        return this.sobjType.newSObject();
    }

    /*
        return boolean value about field editability
     */
    public Boolean isUpdateable(String field) {
        if (field != null) {
            return this.objectFieldInfo.get(field.toLowerCase()).getDescribe().isUpdateable();
        }
        return false;
    }

    /**
        get first lookup field name related to object name.
        If is not exist then return null.
    */
    public String getReferencedFieldName(String objectName) {
        objectName = objectName.toLowerCase();
        for (String field : this.objectFieldInfo.keySet()) {
            if (!field.contains('.')) {
                for(Schema.sObjectType tmp : this.objectFieldInfo.get(field).getDescribe().getReferenceTo()) {
                    if (tmp.getDescribe().getName().toLowerCase() == objectName)
                        return field;
                }                
            }
        }
        return null;
    }

    /**
        get first lookup field name related to object name.
        If is not exist then return null.
    */
    public String getFieldSoapType(String fieldName) {        
        if (fieldName != null) {
            fieldName = fieldName.toLowerCase();
            if (this.objectFieldInfo.containsKey(fieldName)) {
                return String.valueOf(this.objectFieldInfo.get(fieldName).getDescribe().getSOAPType());
            }              
        }
        return null;
    }
	
	/**
		Get Opportunity fields and ones off related objects.
    */
    public sObject[] getSelectStarFrom(string whereClause, integer maxRecords, boolean includeRelationships){
        string query = 'Select ' +  this.getFieldListAsCSV(includeRelationships)  + ' From ' + sObjectName;
        if ( whereClause != '' ) query += ' WHERE ' +  whereClause.replace('where','');  
        if ( maxRecords > 0 ) query += ' LIMIT ' +  maxRecords;
        system.debug(logginglevel.error,query);
        
        sobject[] results = database.query(query);
        
        return results;
    }
	
	/**
		Get field list as CSV.
    */
    public string getFieldListAsCSV(boolean includeRelationships){       
        set<string> fieldNames = getAllFieldsAndTypesMap().keyset();    
        set<string> finalFieldNames = new set<string>();
        if (includeRelationships)
            finalFieldNames.addall(fieldNames);
        else{
            for (string s : fieldNames)
                if(!s.contains('.')) finalFieldNames.add(s);
        }
        
        return convertSetToCSV(finalFieldNames);    
    }
 	
 	/**
		Public final filed map.
    */
    public map<string,string> getFieldListAsMap(boolean includeRelationships){       
        set<string> fieldNames = getAllFieldsAndTypesMap().keyset();    
        set<string> finalFieldNames = new set<string>();
        map<string,string> finalFieldMap = new map<string,string>();
        
        if (includeRelationships)
            finalFieldNames.addall(fieldNames);
        else{
            for (string s : fieldNames)
                if(!s.contains('.')) finalFieldNames.add(s);
        }
        
        for (string s: finalFieldNames){   
            if (!finalFieldMap.containsKey(s)) finalFieldMap.put(s,s); 
        }
        return finalFieldMap;   
    }

	/**
		Provide a static method to get a list of all available fields.
    	@see        						AdPoint_sObjectHelper.cls
    	@param		objectName				String Name of Object
    	@param		includeRelationships	Boolean if object includes Relationship
    	@return    							hlp.getFieldListAsCSV(includeRelationships)
    */
    public static string getObjectFieldListAsCSV(string objectName, boolean includeRelationships){
        AdPoint_sObjectHelper hlp = new AdPoint_sObjectHelper(objectName);
         
        return hlp.getFieldListAsCSV(includeRelationships);
    }

    public static sObject[] getSelectStarFrom(string objectName, string whereClause, integer maxRecords, boolean includeRelationships){
        AdPoint_sObjectHelper  hlp = new AdPoint_sObjectHelper(objectName);
        return hlp.getSelectStarFrom(whereClause, maxRecords, includeRelationships);
    }

	/**
		Provide a static method to get a list of all available fields.
    	@see        						AdPoint_sObjectHelper.cls
    	@param		fieldName				String Name of Field
    	@return    							Get the field Type
    */
    public string getFieldType(string fieldName){
        string fieldNameKey = fieldName.toLowerCase();              
        return  objectFieldTypes.get(fieldNameKey);
    }
    
    /**
		Get an entire map of fields and their type, keyed on fieldName.
    */
    public map<string,string> getAllFieldsAndTypesMap(){
        return objectFieldTypes; 
    }

    /**
        Get an plural name of child relation ships for ect. subselect query or null.
    */
    public String getPluralNameOfChildRelationShip(String objecName) {
        if (objecName != null && objectChildRelationShip.containsKey(objecName.toLowerCase())) {
            return objectChildRelationShip.get(objecName.toLowerCase()).getRelationshipName();
        }
        return null;  
    }
    
    /**
		Get the list of fields for a specified object.
    */
    private void buildFieldTypes(Map<String, Schema.SObjectType> globalDescribe, string objectName, string relationshipName, string keyPrefix, integer depth){   
        if (depth > 2) return;  
    
        Schema.SObjectType ctype = globalDescribe.get(objectName);
        Map<String, Schema.SobjectField> fieldInfoMap = ctype.getDescribe().fields.getMap();
        
        for(Schema.Sobjectfield F : fieldInfoMap.values()){                       
            Schema.Describefieldresult dF = F.getDescribe();
            string fieldNameKey = dF.getName().toLowerCase();
            
            
            if (relationshipName != '') fieldNameKey = relationshipName.toLowerCase() + '.' + fieldNameKey;
            
            if (dF.getType().name().equalsIgnoreCase('Reference') && !dF.isNamePointing()){   
                
                
                String rName = dF.getRelationshipName();
                if (rName != null){
                    if (relationshipName != '') rName = relationshipName.toLowerCase() + '.' + rName;
            
                    List<Schema.Sobjecttype> refList = dF.getReferenceTo();             
                    string childObjectName  = refList.get(0).getDescribe().getName();
                    if (childObjectName != 'User' || this.includeUserRelationships) {
                        buildFieldTypes(globalDescribe, childObjectName, rName ,keyPrefix + rName + '.', depth +1);
                    }
                }                                               
            }   
            //else{
                objectFieldInfo.put(fieldNameKey, F);                   
                objectFieldTypes.put(fieldNameKey,string.valueOf( dF.getType()));
                
            //} 
        }
                                                        
    }

    /**
        Get the map of Child relation ship infos by relating object name for a specified object.
    */
    private void buildChildRelationShips(){
        objectChildRelationShip = new Map<String, Schema.ChildRelationship>();
        for (Schema.ChildRelationship child : this.sobjType.getDescribe().getChildRelationships()) {
            objectChildRelationShip.put(child.getChildSObject().getDescribe().getName().toLowerCase(), child);
        }                                                
    }
    
    /**
		Convert Set to CSV.
    */
    private static String convertSetToCSV(set<String> vSet){
        
        Integer i = 0;
        string listString = '';
        if (vSet.size() > 0) {
            for (String lSet : vSet) {              
                listString += (i == 0) ? lSet :  ',\n' + lSet;
                i++;
            }
        }
        return listString ;
    }
	
	/**
		Just an instance accessor to the static method - nicer when consuming the class in calling code.
    	@see        						AdPoint_sObjectHelper.cls
    	@param		obj						sObject	
    	@param		fieldName				String of field Name
    	@return    							getsObjectFieldValue(obj,fieldName)
    */
    
    public object getFieldValue(sObject obj, string fieldName){
        return getsObjectFieldValue(obj,fieldName);
    }
	
	/**
		Get a field value for an sObject field - INCLUDING Related object.
    */
    
    public static object getsObjectFieldValue(sObject obj, string fieldName){
        list<string> items = fieldName.split('\\.');
        
        string actualFieldName = items.get(items.Size()-1);
            
        //#
        //# we can only go to three levels deep including the root, 
        //# so no need for loop complexity                  
        //#
        object retVal= (items.Size() == 1) ? obj.get(actualFieldName) :
                        (items.Size() == 2) ? obj.getSObject(items.get(0)).get(actualFieldName) :
                        (items.Size() == 3) ? obj.getSObject(items.get(0)).getSObject(items.get(1)).get(actualFieldName) :
                        null;
        return retval;
    }
}