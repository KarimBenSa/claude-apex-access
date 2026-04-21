/**
 * Created by ridouane on 29/03/2018.
 */

global class Batch_Delete_Adpoints implements Database.Batchable<sObject>, Database.Stateful{
    global String query;

    global Batch_Delete_Adpoints(String query){
        this.query = query;
    }

    global Database.QueryLocator start(Database.BatchableContext BC){
        return Database.getQueryLocator(query);
    }

    global void execute( Database.BatchableContext BC,List<sObject> scope){

        delete scope;

    }

    global void finish(Database.BatchableContext BC){
    }




}