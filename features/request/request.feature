Feature: Formatting requests for sending to the ID Broker API

  Scenario: Checking site status without validating the id broker ip address
    Given I am using a baseUri of "https://api.example.com/"
    And I have indicated not to validate the id broker ip
    When I call getSiteStatus
    Then the method should be "GET"
    And the url should be "https://api.example.com/site/status"

  Scenario: Checking site status with trusted id-broker
    Given I am using a trusted baseUri
    And I have indicated that I want the id broker ip to be validated
    When I call getSiteStatus
    Then the method should be "GET"
    And the url should be "https://trusted_host.org/site/status"

  Scenario: Checking client with untrusted id-broker
    Given I am using an untrusted baseUri
    When I create the idBrokerClient
    Then an UntrustedIp exception will be thrown

  Scenario: Checking client with a single trusted ip block value
    Given I have not indicated whether the id broker ip should be validated
    And I am using a single value for a trusted ip block
    When I create the idBrokerClient
    Then an InvalidArgument exception will be thrown

  Scenario: Checking client with the assert_valid_broker_ip not given and the trusted_ip_ranges value missing
    Given I am using a baseUri of "https://api.example.com/"
    And I have not indicated whether the id broker ip should be validated
    When I create the idBrokerClient
    Then an InvalidArgument exception will be thrown

  Scenario: Authentication
    Given I am using a baseUri of "https://api.example.com/"
    And I have provided an rpOrigin of "https://login.example.com"
    And I have indicated not to validate the id broker ip
    And I provide a "username" of "john_smith"
    And I provide a "password" of "correcthorsebatterystaple"
    When I call authenticate
    Then the method should be "POST"
    And the url should be "https://api.example.com/authentication?rpOrigin=https%3A%2F%2Flogin.example.com"
    And an authorization header should be present
    And the body should equal the following:
        """
        {
          "username": "john_smith",
          "password": "correcthorsebatterystaple"
        }
        """

  Scenario: Authentication for new user
    Given I am using a baseUri of "https://api.example.com/"
    And I have indicated not to validate the id broker ip
    And I provide an "invite" of "xyz789"
    When I call authenticateNewUser
    Then the method should be "POST"
    And the url should be "https://api.example.com/authentication"
    And an authorization header should be present
    And the body should equal the following:
        """
        {
          "invite": "xyz789"
        }
        """

  Scenario: Creating a user
    Given I am using a baseUri of "https://api.example.com/"
    And I have indicated not to validate the id broker ip
    And I provide an "employee_id" of "12345"
    And I provide a "first_name" of "John"
    And I provide a "last_name" of "Smith"
    And I provide a "username" of "john_smith"
    And I provide an "email" of "john_smith@example.com"
    And I provide a "locked" of "no"
    And I provide an "active" of "yes"
    And I provide a "manager_email" of "manager@example.com"
    And I provide a "require_mfa" of "no"
    When I call createUser
    Then the method should be "POST"
    And the url should be "https://api.example.com/user"
    And an authorization header should be present
    And the body should equal the following:
        """
        {
          "employee_id": "12345",
          "first_name": "John",
          "last_name": "Smith",
          "username": "john_smith",
          "email": "john_smith@example.com",
          "locked": "no",
          "active": "yes",
          "manager_email": "manager@example.com",
          "require_mfa": "no"
        }
        """

  Scenario: Updating a user
    Given I am using a baseUri of "https://api.example.com/"
    And I have indicated not to validate the id broker ip
    And I provide an "employee_id" of "12345"
    And I provide a "display_name" of "Johnny"
    And I provide a "locked" of "yes"
    And I provide an "active" of "yes"
    And I provide a "manager_email" of "manager@example.com"
    And I provide a "require_mfa" of "yes"
    When I call updateUser
    Then the method should be "PUT"
    And the url should be "https://api.example.com/user/12345"
    And an authorization header should be present
    And the body should equal the following:
        """
        {
          "display_name": "Johnny",
          "locked": "yes",
          "active": "yes",
          "manager_email": "manager@example.com",
          "require_mfa": "yes"
        }
        """

  Scenario: Updating a user and sending null values
    Given I am using a baseUri of "https://api.example.com/"
    And I have indicated not to validate the id broker ip
    And I provide an "employee_id" of "12345"
    And I provide a "display_name" of "Johnny"
    And I provide a "locked" of "yes"
    And I provide an "active" of "yes"
    And I provide a "manager_email" of null
    And I provide a "require_mfa" of "yes"
    When I call updateUser
    Then the method should be "PUT"
    And the url should be "https://api.example.com/user/12345"
    And an authorization header should be present
    And the body should equal the following:
        """
        {
          "display_name": "Johnny",
          "locked": "yes",
          "active": "yes",
          "manager_email": null,
          "require_mfa": "yes"
        }
        """

  Scenario: Updating a user and sending the removed hide property
    Given I am using a baseUri of "https://api.example.com/"
    And I have indicated not to validate the id broker ip
    And I provide an "employee_id" of "12345"
    And I provide a "display_name" of "Johnny"
    And I provide a "hide" of "yes"
    When I call updateUser
    Then the method should be "PUT"
    And the url should be "https://api.example.com/user/12345"
    And the body should equal the following:
        """
        {
          "display_name": "Johnny"
        }
        """

  Scenario: Updating a users last_login_utc
    Given I am using a baseUri of "https://api.example.com/"
    And I have indicated not to validate the id broker ip
    And I provide an "employee_id" of "12345"
    When I call updateUserLastLogin
    Then the method should be "PUT"
    And the url should be "https://api.example.com/user/12345/update-last-login"
    And an authorization header should be present

  Scenario: Deactivating a user
    Given I am using a baseUri of "https://api.example.com/"
    And I have indicated not to validate the id broker ip
    And I provide an "employee_id" of "123"
    When I call deactivateUser
    Then the method should be "PUT"
    And the url should be "https://api.example.com/user/123"
    And an authorization header should be present
    And the body should be '{"active":"no"}'

  Scenario: Getting a user
    Given I am using a baseUri of "https://api.example.com/"
    And I have indicated not to validate the id broker ip
    And I provide an "employee_id" of "123"
    When I call getUser
    Then the method should be "GET"
    And the url should be 'https://api.example.com/user/123'
    And an authorization header should be present

  Scenario: Listing users
    Given I am using a baseUri of "https://api.example.com/"
    And I have indicated not to validate the id broker ip
    When I call listUsers
    Then the method should be "GET"
    And the url should be 'https://api.example.com/user'

  Scenario: Listing users, but limiting returned fields
    Given I am using a baseUri of "https://api.example.com/"
    And I have indicated not to validate the id broker ip
    When I call listUsers and ask for these fields:
      | fieldName   |
      | employee_id |
      | active      |
    Then the method should be "GET"
    And the url should be 'https://api.example.com/user?fields=employee_id%2Cactive'

  Scenario: Searching users
    Given I am using a baseUri of "https://api.example.com/"
    And I have indicated not to validate the id broker ip
    When I call searchUsers to search for "john_smith"
    Then the method should be "GET"
    And the url should be 'https://api.example.com/user?search=john_smith'

  Scenario: Searching users and masking personal info in results
    Given I am using a baseUri of "https://api.example.com/"
    And I have indicated not to validate the id broker ip
    When I call searchUsersMasked to search for "john_smith"
    Then the method should be "GET"
    And the url should be 'https://api.example.com/user?search=john_smith&mask=yes'

  Scenario: Setting a password
    Given I am using a baseUri of "https://api.example.com/"
    And I have indicated not to validate the id broker ip
    And I provide an "employee_id" of "123"
    And I provide a "password" of "correcthorsebatterystaple"
    When I call setPassword
    Then the method should be "PUT"
    And the url should be 'https://api.example.com/user/123/password'
    And an authorization header should be present
    And the body should equal the following:
        """
        {
          "password": "correcthorsebatterystaple"
        }
        """

  Scenario: Setting a temporary password
    Given I am using a baseUri of "https://api.example.com/"
    And I have indicated not to validate the id broker ip
    And I provide an "employee_id" of "123"
    And I provide a "password" of "correcthorsebatterystaple"
    And I provide a "temporary" of "true"
    When I call setPassword
    Then the method should be "PUT"
    And the url should be 'https://api.example.com/user/123/password'
    And an authorization header should be present
    And the body should equal the following:
        """
        {
          "password": "correcthorsebatterystaple",
          "temporary": true
        }
        """

  Scenario: Validating a password
    Given I am using a baseUri of "https://api.example.com/"
    And I have indicated not to validate the id broker ip
    And I provide an "employee_id" of "123"
    And I provide a "password" of "correcthorsebatterystaple"
    When I call assessPassword
    Then the method should be "PUT"
    And the url should be 'https://api.example.com/user/123/password/assess'
    And an authorization header should be present
    And the body should equal the following:
        """
        {
          "password": "correcthorsebatterystaple"
        }
        """

  Scenario: Creating a recovery method
    Given I am using a baseUri of "https://api.example.com/"
    And I have indicated not to validate the id broker ip
    And I provide an "employee_id" of "12345"
    And I provide a "value" of "john_smith@example.com"
    When I call createMethod
    Then the method should be "POST"
    And the url should be "https://api.example.com/method"
    And an authorization header should be present
    And the body should equal the following:
        """
        {
          "employee_id": "12345",
          "value": "john_smith@example.com"
        }
        """

  Scenario: Deleting a recovery method
    Given I am using a baseUri of "https://api.example.com/"
    And I have indicated not to validate the id broker ip
    And I provide an "employee_id" of "123"
    And I provide a "uid" of "13579"
    When I call deleteMethod
    Then the method should be "DELETE"
    And the url should be 'https://api.example.com/method/13579'
    And an authorization header should be present
    And the body should equal the following:
        """
        {
          "employee_id": "123"
        }
        """

  Scenario: Getting a recovery method
    Given I am using a baseUri of "https://api.example.com/"
    And I have indicated not to validate the id broker ip
    And I provide an "employee_id" of "123"
    And I provide a "uid" of "13579"
    When I call getMethod
    Then the method should be "GET"
    And the url should be 'https://api.example.com/method/13579'
    And an authorization header should be present
    And the body should equal the following:
        """
        {
          "employee_id": "123"
        }
        """

  Scenario: Listing recovery methods
    Given I am using a baseUri of "https://api.example.com/"
    And I have indicated not to validate the id broker ip
    And I provide an "employee_id" of "123"
    When I call listMethod
    Then the method should be "GET"
    And the url should be 'https://api.example.com/user/123/method'
    And an authorization header should be present

  Scenario: Verifying a recovery method
    Given I am using a baseUri of "https://api.example.com/"
    And I have indicated not to validate the id broker ip
    And I provide an "employee_id" of "123"
    And I provide a "uid" of "13579"
    And I provide a "code" of "24680"
    When I call verifyMethod
    Then the method should be "PUT"
    And the url should be 'https://api.example.com/method/13579/verify'
    And an authorization header should be present
    And the body should equal the following:
        """
        {
          "employee_id": "123",
          "code": "24680"
        }
        """

  Scenario: Resending a recovery method
    Given I am using a baseUri of "https://api.example.com/"
    And I have indicated not to validate the id broker ip
    And I provide an "employee_id" of "123"
    And I provide a "uid" of "13579"
    When I call resendMethod
    Then the method should be "PUT"
    And the url should be 'https://api.example.com/method/13579/resend'
    And an authorization header should be present
    And the body should equal the following:
        """
        {
          "employee_id": "123"
        }
        """

  Scenario: Creating an mfa option
    Given I am using a baseUri of "https://api.example.com/"
    And I have indicated not to validate the id broker ip
    And I have provided an rpOrigin of "https://login.example.com"
    And I provide an "employee_id" of "12345"
    And I provide a "type" of "webauthn"
    And I provide a "label" of "Blue security key"
    When I call mfaCreate
    Then the method should be "POST"
    And the url should be "https://api.example.com/mfa?rpOrigin=https%3A%2F%2Flogin.example.com"
    And an authorization header should be present
    And the body should equal the following:
        """
        {
          "employee_id": "12345",
          "type": "webauthn",
          "label": "Blue security key",
          "recovery_email": ""
        }
        """

  Scenario: Creating an mfa recovery option
    Given I am using a baseUri of "https://api.example.com/"
    And I have indicated not to validate the id broker ip
    And I have provided an rpOrigin of "https://login.example.com"
    And I provide an "employee_id" of "12345"
    And I provide a "type" of "recovery"
    And I provide a "label" of "Blue security key"
    And I provide a "recovery_email" of "recovery@example.com"
    When I call mfaCreate
    Then the method should be "POST"
    And the url should be "https://api.example.com/mfa?rpOrigin=https%3A%2F%2Flogin.example.com"
    And an authorization header should be present
    And the body should equal the following:
        """
        {
          "employee_id": "12345",
          "type": "recovery",
          "label": "Blue security key",
          "recovery_email": "recovery@example.com"
        }
        """

  Scenario: Deleting an mfa option
    Given I am using a baseUri of "https://api.example.com/"
    And I have indicated not to validate the id broker ip
    And I provide an "employee_id" of "123"
    And I provide an "id" of "789"
    When I call mfaDelete
    Then the method should be "DELETE"
    And the url should be 'https://api.example.com/mfa/789'
    And an authorization header should be present
    And the body should equal the following:
        """
        {
          "employee_id": "123"
        }
        """

  Scenario: Deleting an mfa webauthn option
    Given I am using a baseUri of "https://api.example.com/"
    And I have indicated not to validate the id broker ip
    And I provide an "employee_id" of "123"
    And I provide an "id" of "456"
    And I provide an "webauthn_id" of "789"
    When I call mfaDeleteWebauthn
    Then the method should be "DELETE"
    And the url should be 'https://api.example.com/mfa/456/webauthn/789'
    And an authorization header should be present
    And the body should equal the following:
        """
        {
          "employee_id": "123"
        }
        """

  Scenario: Listing mfa options
    Given I am using a baseUri of "https://api.example.com/"
    And I have provided an rpOrigin of "https://login.example.com"
    And I have indicated not to validate the id broker ip
    And I provide an "employee_id" of "123"
    When I call mfaList
    Then the method should be "GET"
    And the url should be "https://api.example.com/user/123/mfa?rpOrigin=https%3A%2F%2Flogin.example.com"
    And an authorization header should be present

  Scenario: Update an mfa option
    Given I am using a baseUri of "https://api.example.com/"
    And I have indicated not to validate the id broker ip
    And I provide an "id" of "789"
    And I provide an "employee_id" of "123"
    And I provide an "label" of "Authy1"
    When I call mfaUpdate
    Then the method should be "PUT"
    And the url should be 'https://api.example.com/mfa/789'
    And an authorization header should be present
    And the body should equal the following:
        """
        {
          "employee_id": "123",
          "label": "Authy1"
        }
        """

  Scenario: Update an mfa webauthn option
    Given I am using a baseUri of "https://api.example.com/"
    And I have indicated not to validate the id broker ip
    And I provide an "id" of "456"
    And I provide an "employee_id" of "123"
    And I provide an "label" of "Purple security key"
    And I provide an "webauthn_id" of "789"
    When I call mfaUpdateWebauthn
    Then the method should be "PUT"
    And the url should be 'https://api.example.com/mfa/456/webauthn/789'
    And an authorization header should be present
    And the body should equal the following:
        """
        {
          "employee_id": "123",
          "label": "Purple security key"
        }
        """

  Scenario: Verifying an mfa option
    Given I am using a baseUri of "https://api.example.com/"
    And I have provided an rpOrigin of "https://login.example.com"
    And I have indicated not to validate the id broker ip
    And I provide an "id" of "789"
    And I provide an "employee_id" of "123"
    And I provide a "value" of "01234987"
    When I call mfaVerify
    Then the method should be "POST"
    And the url should be 'https://api.example.com/mfa/789/verify?rpOrigin=https%3A%2F%2Flogin.example.com'
    And an authorization header should be present
    And the body should equal the following:
        """
        {
          "employee_id": "123",
          "value": "01234987"
        }
        """


  Scenario: Verifying an mfa registration
    Given I am using a baseUri of "https://api.example.com/"
    And I have provided an rpOrigin of "https://login.example.com"
    And I have indicated not to validate the id broker ip
    And I provide an "id" of "789"
    And I provide an "employee_id" of "123"
    And I provide a "value" of "01234987"
    And I provide a "label" of "Yubikey"
    When I call mfaVerifyRegistration
    Then the method should be "POST"
    And the url should be 'https://api.example.com/mfa/789/verify/registration?rpOrigin=https%3A%2F%2Flogin.example.com'
    And an authorization header should be present
    And the body should equal the following:
        """
        {
          "employee_id": "123",
          "value": "01234987",
          "label": "Yubikey"
        }
        """

  Scenario: Ensuring the correct User-Agent is used
    Given I am using a baseUri of "https://api.example.com/"
    And I have indicated not to validate the id broker ip
    When I call getSiteStatus
    Then the user agent should start with "IdpIdBrokerPhpClient/"
    And the user agent should end with the current version of this library

  Scenario: Creating a email
    Given I am using a baseUri of "https://api.example.com/"
    And I have indicated not to validate the id broker ip
    And I provide a "to_address" of "test@domain.com"
    And I provide a "to_name" of "Test Name"
    And I provide a "cc_address" of "other@domain.com"
    And I provide a "subject" of "Test Subject"
    And I provide a "text_body" of "this is text"
    And I provide a "html_body" of "<b>this is html</b>"
# Normally `send_after` and `delay_seconds` would not be allowed together
    And I provide a "send_after" of "1556819056"
    And I provide a "delay_seconds" of "3600"
    When I call email
    Then the method should be "POST"
    And the url should be "https://api.example.com/email"
    And an authorization header should be present
    And the body should equal the following:
        """
        {
          "to_address": "test@domain.com",
          "to_name": "Test Name",
          "cc_address": "other@domain.com",
          "subject": "Test Subject",
          "text_body": "this is text",
          "html_body": "<b>this is html</b>",
          "send_after": "1556819056",
          "delay_seconds": "3600"
        }
        """

  Scenario: Creating a password reset
    Given I am using a baseUri of "https://api.example.com/"
    And I have indicated not to validate the id broker ip
    And I provide a "username" of "john_smith"
    And I provide a "include_manager" of "yes"
    When I call createReset
    Then the method should be "POST"
    And the url should be "https://api.example.com/reset"
    And an authorization header should be present
    And the body should equal the following:
        """
        {
          "username": "john_smith",
          "include_manager": "yes"
        }
        """

  Scenario: Verifying a password reset
    Given I am using a baseUri of "https://api.example.com/"
    And I have indicated not to validate the id broker ip
    And I provide a "uuid" of "00000000-0000-0000-0000-000000000000"
    When I call verifyReset
    Then the method should be "PUT"
    And the url should be "https://api.example.com/reset/00000000-0000-0000-0000-000000000000/verify"
    And an authorization header should be present

  Scenario Outline: Validation failure when a required field is missing
    Given I am using a baseUri of "https://api.example.com/"
    And I have indicated not to validate the id broker ip
    And I provide all the fields required to create a user except "<missingField>"
    When I try to call createUser
    Then a ValidationException about "<missingField>" should have been thrown
    And no request should have been sent

    Examples:
      | missingField |
      | employee_id  |
      | first_name   |
      | last_name    |
      | username     |

  Scenario: Validation can be disabled
    Given I am using a baseUri of "https://api.example.com/"
    And I have indicated not to validate the id broker ip
    And I have disabled request validation
    And I provide all the fields required to create a user except "username"
    When I try to call createUser
    Then no exception should have been thrown
    And one request should have been sent

  Scenario: Connection failure is not a validation failure
    Given I am using a baseUri of "https://api.example.com/"
    And I have indicated not to validate the id broker ip
    And the ID Broker cannot be reached
    And I provide all the fields required to create a user
    When I try to call createUser
    Then a CommandException that is not a ValidationException should have been thrown
