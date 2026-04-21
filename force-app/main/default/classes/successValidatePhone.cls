global class successValidatePhone implements HttpCalloutMock{
   global HTTPResponse respond(HTTPRequest request) {
    // Create a fake response
        HttpResponse response = new HttpResponse();
        response.setStatusCode(201);
        response.setHeader('Content-Type', 'application/json');
        response.setBody('{"1": {"TelOrigine": "0475666666", "Tel": "04 75 66 66 66", "IdError": 2}}');
        return response; 
    }
}