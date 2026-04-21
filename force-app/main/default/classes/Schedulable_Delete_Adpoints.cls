/**
* Created by ridouane on 29/03/2018.
*/

global class Schedulable_Delete_Adpoints implements Schedulable {
    global void execute(SchedulableContext ctx) {
        String query1 = 'SELECT id, CreatedDate FROM AdPoint_Stage_Batch__c WHERE CreatedDate < LAST_N_MONTHS:3 LIMIT 1000';
        String query2 = 'SELECT id,CreatedDate FROM AdPoint_Stage_Ad__c WHERE CreatedDate < LAST_N_MONTHS:3 LIMIT 10000';
        String query3 = 'SELECT id,CreatedDate FROM AdPoint_Error__c  WHERE CreatedDate < LAST_N_MONTHS:1 AND Object_Type__c     = \'OpportunityLineItems\'   LIMIT 10000';
        String query4= 'SELECT id, CreatedDate  FROM AdPoint_Error__c  WHERE CreatedDate < LAST_N_MONTHS:3 AND Object_Type__c  = \'Opportunity\'  LIMIT 10000';

        System.debug('batchJobId1 ');
        Batch_Delete_Adpoints batch1 = new Batch_Delete_Adpoints(query1);
        Id batchJobId1 = Database.executeBatch(batch1, 200);
        System.debug('batchJobId1=' + batchJobId1 );

        Batch_Delete_Adpoints batch2 = new Batch_Delete_Adpoints(query2);
        Id batchJobId2 = Database.executeBatch(batch2, 200);
        System.debug('batchJobId2=' + batchJobId2 );

        Batch_Delete_Adpoints batch3 = new Batch_Delete_Adpoints(query3);
        Id batchJobId3 = Database.executeBatch(batch3, 200);
        System.debug('batchJobId3=' + batchJobId3 );

        Batch_Delete_Adpoints batch4 = new Batch_Delete_Adpoints(query4);
        Id batchJobId4 = Database.executeBatch(batch4, 200);
        System.debug('batchJobId4=' + batchJobId4 );

    }

}