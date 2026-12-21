public with sharing class PinCodeLookupService {

    public class LookupResult {
        @AuraEnabled public Boolean found = false;
        @AuraEnabled public String pinCode;
        @AuraEnabled public String placeName;
        @AuraEnabled public String apiState;
        @AuraEnabled public String savedState;
        @AuraEnabled public Boolean stateMatches = false;
        @AuraEnabled public String message;
    }

    @AuraEnabled
    public static LookupResult verifyCandidate(Id candidateId) {
        Candidate__c c = [SELECT Id, Pinl_Code__c, State__c, Country__c
                          FROM Candidate__c WHERE Id = :candidateId LIMIT 1];

        LookupResult result = new LookupResult();
        result.pinCode = c.Pinl_Code__c;
        result.savedState = c.State__c;

        // The API call below is India-specific, so check the inputs first
        if (String.isNotBlank(c.Country__c) && !c.Country__c.equalsIgnoreCase('India')) {
            result.message = 'Pin code check supports India only.';
            return result;
        }
        if (String.isBlank(c.Pinl_Code__c) || !Pattern.matches('[0-9]{6}', c.Pinl_Code__c.trim())) {
            result.message = 'Pin code must be exactly 6 digits.';
            return result;
        }

        try {
            HttpRequest req = new HttpRequest();
            req.setEndpoint('https://api.zippopotam.us/IN/'
                + EncodingUtil.urlEncode(c.Pinl_Code__c.trim(), 'UTF-8'));
            req.setMethod('GET');
            req.setTimeout(10000);
            HttpResponse res = new Http().send(req);

            if (res.getStatusCode() == 404) {
                result.message = 'No place found for this pin code.';
                return result;
            }
            if (res.getStatusCode() != 200) {
                result.message = 'Postal service returned status ' + res.getStatusCode() + '.';
                return result;
            }
            Map<String, Object> body = (Map<String, Object>) JSON.deserializeUntyped(res.getBody());
            List<Object> places = (List<Object>) body.get('places');
            if (places == null || places.isEmpty()) {
                result.message = 'No place found for this pin code.';
                return result;
            }
            Map<String, Object> first = (Map<String, Object>) places[0];
            result.found = true;
            result.placeName = (String) first.get('place name');
            result.apiState = (String) first.get('state');
            result.stateMatches = String.isNotBlank(c.State__c)
                && c.State__c.trim().equalsIgnoreCase(result.apiState);
            result.message = result.stateMatches
                ? 'The pin code matches the saved state.'
                : 'The pin code belongs to a different state than the one saved.';
        } catch (CalloutException e) {
            result.message = 'Could not reach the postal service. Try again later.';
        }
        return result;
    }
}