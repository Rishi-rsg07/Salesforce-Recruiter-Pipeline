public class StalePositionScheduler implements Schedulable {
    public void execute(SchedulableContext sc) {
        Database.executeBatch(new StalePositionBatch(30), 200);
    }
}