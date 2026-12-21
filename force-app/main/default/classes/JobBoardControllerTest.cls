@isTest
private class JobBoardControllerTest {
    @isTest
    static void listsOpenPositions() {
        RecruiterTestData.createPosition();

        JobBoardController ctrl = new JobBoardController();

        System.assertEquals(1, ctrl.positions.size());
    }

    @isTest
    static void searchFiltersByName() {
        RecruiterTestData.createPosition();

        JobBoardController ctrl = new JobBoardController();
        ctrl.searchTerm = 'ZZZ-no-match';
        ctrl.search();
        System.assertEquals(0, ctrl.positions.size());

        ctrl.searchTerm = 'Apex';
        ctrl.search();
        System.assertEquals(1, ctrl.positions.size());
    }
}