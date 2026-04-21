global class statusEmailMock implements HttpCalloutMock {
   global HTTPResponse respond(HTTPRequest request) {
    // Create a fake response
        HttpResponse response = new HttpResponse();
        response.setStatusCode(201);
        response.setHeader('Content-Type', 'application/json');
        response.setBody('{"1": {"Redressement": 0, "eMailOrigine": "test@test.be", "IdError": "92", "eMail": "test@test.be"}}');
        return response; 
    }
}