public with sharing class PostHogService {

    private static final String BASE_URL = 'https://app.posthog.com/api';

    public static Map<String, Object> queryPostHog(String projectId, String hogQuery) {
        PostHog_Config__mdt config = PostHog_Config__mdt.getInstance('Default');
        if (config == null || String.isBlank(config.API_Key__c)) {
            throw new PostHogException('PostHog API key not configured in PostHog_Config__mdt.Default');
        }

        Http http = new Http();
        HttpRequest request = new HttpRequest();

        request.setEndpoint(BASE_URL + '/projects/' + projectId + '/query/');
        request.setMethod('POST');
        request.setHeader('Content-Type', 'application/json');
        request.setHeader('Authorization', 'Bearer ' + config.API_Key__c);
        request.setTimeout(120000);

        Map<String, Object> body = new Map<String, Object>{
            'query' => new Map<String, Object>{
                'kind'  => 'HogQLQuery',
                'query' => hogQuery
            }
        };
        request.setBody(JSON.serialize(body));

        HttpResponse response = http.send(request);

        if (response.getStatusCode() != 200) {
            throw new PostHogException(
                'PostHog API error ' + response.getStatusCode() +
                ': ' + response.getBody().abbreviate(500)
            );
        }

        return (Map<String, Object>) JSON.deserializeUntyped(response.getBody());
    }

    public class PostHogException extends Exception {}
}