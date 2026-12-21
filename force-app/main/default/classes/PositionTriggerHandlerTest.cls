@isTest
private class PositionTriggerHandlerTest {
    
    @isTest
    static void testCloseDateAutoPopulated() {
        // Create a Position
        Position__c pos = new Position__c(
            Name = 'Test Position',
            Status__c = 'Open'
        );
       
        insert pos;

        pos.Status__c = 'Closed - Filled';   // ← Change this to one of your actual Closed values
        update pos;

        Position__c updatedPos = [
            SELECT Close_Date__c, Status__c 
            FROM Position__c 
            WHERE Id = :pos.Id
        ];
        
        System.assertEquals(Date.today(), updatedPos.Close_Date__c, 
            'Close Date should be automatically set to today');
    }
    
    @isTest
    static void testCloseDateNotOverwritten() {
        Position__c pos = new Position__c(
            Name = 'Test Position 2',
            Status__c = 'Open',
            Close_Date__c = Date.today().addDays(-10)
        );
        insert pos;
        
        pos.Status__c = 'Closed - Filled';
        update pos;
        
        Position__c updatedPos = [
            SELECT Close_Date__c 
            FROM Position__c 
            WHERE Id = :pos.Id
        ];
        
        System.assertEquals(Date.today().addDays(-10), updatedPos.Close_Date__c, 
            'Existing Close Date should not be overwritten');
    }
}