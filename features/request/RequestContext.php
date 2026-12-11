<?php

namespace Sil\Idp\IdBroker\Client\features\request;

use Behat\Behat\Context\Context;
use Behat\Gherkin\Node\PyStringNode;
use Behat\Gherkin\Node\TableNode;
use Behat\Step\Given;
use Behat\Step\Then;
use Behat\Step\When;
use GuzzleHttp\Command\Exception\CommandException;
use GuzzleHttp\Exception\ConnectException;
use GuzzleHttp\Handler\MockHandler;
use GuzzleHttp\HandlerStack;
use GuzzleHttp\Middleware;
use GuzzleHttp\Psr7\Request;
use GuzzleHttp\Psr7\Response;
use Sil\Idp\IdBroker\Client\IdBrokerClient;
use Sil\Idp\IdBroker\Client\ValidationException;
use Webmozart\Assert\Assert;

/**
 * Defines application features from the specific context.
 */
class RequestContext implements Context
{
    private $baseUri;
    private $rpOrigin;
    private $requestData = [];
    private $requestHistory = [];
    private $config = [];
    private $exceptionThrown = null;
    private $brokerIsUnreachable = false;
    public $trustedHost = 'https://trusted_host.org/';
    public $untrustedHost = 'https://untrusted_host.org/';

    public $trustedIpRanges = ['10.0.1.1/32', '10.1.1.1/32'];

    /**
     * Initializes context.
     *
     * Every scenario gets its own context instance.
     * You can also pass arbitrary arguments to the
     * context constructor through behat.yml.
     */
    public function __construct()
    {
    }

    protected function assertSame($expected, $actual)
    {
        Assert::same($actual, $expected, sprintf(
            "Expected %s,\n"
            . "     not %s.",
            var_export($expected, true),
            var_export($actual, true)
        ));
    }

    protected function getHttpClientHandlerForTests()
    {
        $mockHandler = new MockHandler([
            $this->brokerIsUnreachable
                ? new ConnectException('Connection refused', new Request('POST', 'user'))
                : new Response(),
        ]);
        $handlerStack = HandlerStack::create($mockHandler);

        // Add a history middleware to the handler stack.
        $historyMiddleware = Middleware::history($this->requestHistory);
        $handlerStack->push($historyMiddleware);

        return $handlerStack;
    }

    /**
     * @return IdBrokerClient
     */
    protected function getIdBrokerClient()
    {
        $startConfig = [
            'http_client_options' => [
                'handler' => $this->getHttpClientHandlerForTests(),
            ],
        ];

        $finalConfig = array_merge($startConfig, $this->config);

        return new IdBrokerClient(
            $this->baseUri,
            'DummyAccessToken',
            $finalConfig
        );
    }

    /**
     * @return Request
     */
    protected function getRequestFromHistory()
    {
        return $this->requestHistory[0]['request'];
    }

    /**
     * @Given I am using a baseUri of :baseUri
     */
    public function iAmUsingABaseuriOf($baseUri)
    {
        $this->baseUri = $baseUri;
    }

    /**
     * @Then the url should be :expectedUri
     */
    public function theUrlShouldBe($expectedUri)
    {
        $request = $this->getRequestFromHistory();
        $actualUri = (string)$request->getUri();
        $this->assertSame($expectedUri, $actualUri);
    }

    /**
     * @Then the body should be :expectedBodyText
     */
    public function theBodyShouldBe($expectedBodyText)
    {
        $request = $this->getRequestFromHistory();
        $actualBodyText = (string)$request->getBody();
        $this->assertSame($expectedBodyText, $actualBodyText);
    }

    /**
     * @Then the body should contain json
     */
    public function theBodyShouldContainJson()
    {
        $request = $this->getRequestFromHistory();
        $bodyText = (string)$request->getBody();
        json_decode($bodyText);
        Assert::same(JSON_ERROR_NONE, json_last_error(), sprintf(
            'Expected valid JSON but got: %s',
            $bodyText
        ));
    }

    /**
     * @Then the method should be :expectedMethod
     */
    public function theMethodShouldBe($expectedMethod)
    {
        $request = $this->getRequestFromHistory();
        $actualMethod = $request->getMethod();
        $this->assertSame($expectedMethod, $actualMethod);
    }

    /**
     * @Then the body should not contain a :fieldName field
     */
    public function theBodyShouldNotContainAField($fieldName)
    {
        $request = $this->getRequestFromHistory();
        $bodyText = (string)$request->getBody();
        Assert::notContains($bodyText, $fieldName);
    }

    /**
     * @Given I provide a(n) :fieldName of :fieldValue
     */
    public function iProvideAOf($fieldName, $fieldValue)
    {
        $this->requestData[$fieldName] = ($fieldValue === 'null') ? null : $fieldValue;
    }

    /**
     * @Given I am using a trusted baseUri
     */
    public function iAmUsingATrustedBaseuri()
    {
        $this->baseUri = $this->trustedHost;
        $this->config['trusted_ip_ranges'] = $this->trustedIpRanges;
    }

    /**
     * @Given I am using an untrusted baseUri
     */
    public function iAmUsingAnUnTrustedBaseuri()
    {
        $this->baseUri = $this->untrustedHost;
        $this->config['trusted_ip_ranges'] = $this->trustedIpRanges;
    }

    /**
     * @Given I am using a single value for a trusted ip block
     */
    public function iAmUsingASingleValueForATrustedIpBlock()
    {
        $this->baseUri = $this->trustedHost;
        $this->config['trusted_ip_ranges'] = $this->trustedIpRanges[0];
    }

    /**
     * @Given I have indicated not to validate the id broker ip
     */
    public function iHaveIndicatedNotToValidateTheIdBrokerIp()
    {
        $this->config[IdBrokerClient::ASSERT_VALID_BROKER_IP_CONFIG] = false;
    }

    /**
     * @Given I have indicated that I want the id broker ip to be validated
     */
    public function iHaveIndicatedThatIWantTheIdBrokerIpToBeValidated()
    {
        $this->config[IdBrokerClient::ASSERT_VALID_BROKER_IP_CONFIG] = true;
    }

    /**
     * @Given I have not indicated whether the id broker ip should be validated
     */
    public function iHaveNotIndicatedWhetherTheIdBrokerIpShouldBeValidated()
    {
        unset($this->config[IdBrokerClient::ASSERT_VALID_BROKER_IP_CONFIG]);
    }

    /**
     * @Then an authorization header should be present
     */
    public function anAuthorizationHeaderShouldBePresent()
    {
        $request = $this->getRequestFromHistory();
        $headerLine = $request->getHeaderLine('Authorization');
        Assert::contains($headerLine, 'Bearer ');
    }

    /**
     * @Then the body should equal the following:
     */
    public function theBodyShouldEqualTheFollowing(PyStringNode $expectedBodyText)
    {
        $request = $this->getRequestFromHistory();
        $expectedJson = (string)$expectedBodyText;
        $actualJson = (string)$request->getBody();
        json_decode($expectedJson);
        Assert::same(JSON_ERROR_NONE, json_last_error(), sprintf(
            'Expected body text is not valid JSON: %s',
            $expectedJson
        ));
        json_decode($actualJson);
        Assert::same(JSON_ERROR_NONE, json_last_error(), sprintf(
            'Actual request body is not valid JSON: %s',
            $actualJson
        ));
        Assert::eq(
            json_decode($expectedJson, true),
            json_decode($actualJson, true)
        );
    }

    /**
     * @When I call getSiteStatus
     */
    public function iCallGetsitestatus()
    {
        $this->getIdBrokerClient()->getSiteStatus();
    }

    /**
     * @When I create the idBrokerClient
     */
    public function iCreateTheIdbrokerclient()
    {
        $this->exceptionThrown = null;
        try {
            $this->getIdBrokerClient();
        } catch (\Exception $e) {
            $this->exceptionThrown = $e;
        }

    }

    /**
     * @Then an UntrustedIp exception will be thrown
     */
    public function anUntrustedipExceptionWillBeThrown()
    {
        $e = $this->exceptionThrown;
        $expectedCode = 1494531300;

        if ($e === null) {
            $msg = 'Expected an exception with code ' . $expectedCode .
                ' but did not get one at all.';
            Assert::true(false, $msg);
        }

        $this->assertSame((int)$expectedCode, $e->getCode());
    }

    /**
     * @Then an InvalidArgument exception will be thrown
     */
    public function anInvalidargumentExceptionWillBeThrown()
    {
        $e = $this->exceptionThrown;
        $expectedException = 'InvalidArgumentException';

        if ($e === null) {
            $msg = 'Expected an exception with code ' . $expectedException .
                ' but did not get one at all.';
            Assert::true(false, $msg);
        }

        $this->assertSame($expectedException, get_class($e));
    }

    /**
     * @When I call authenticate
     */
    public function iCallAuthenticate()
    {
        $this->getIdBrokerClient()->authenticate(
            $this->requestData['username'],
            $this->requestData['password'],
            $this->rpOrigin
        );
    }

    /**
     * @When I call authenticateNewUser
     */
    public function iCallAuthenticateNewUser()
    {
        $this->getIdBrokerClient()->authenticateNewUser(
            $this->requestData['invite']
        );
    }

    /**
     * @When I call createUser
     */
    public function iCallCreateuser()
    {
        $this->getIdBrokerClient()->createUser($this->requestData);
    }

    /**
     * @When I call deactivateUser
     */
    public function iCallDeactivateuser()
    {
        $this->getIdBrokerClient()->deactivateUser(
            $this->requestData['employee_id']
        );
    }

    /**
     * @When I call getUser
     */
    public function iCallGetuser()
    {
        $this->getIdBrokerClient()->getUser(
            $this->requestData['employee_id']
        );
    }

    /**
     * @When I call listUsers
     */
    public function iCallListusers()
    {
        $this->getIdBrokerClient()->listUsers();
    }

    /**
     * @When I call setPassword
     */
    public function iCallSetpassword()
    {
        $this->getIdBrokerClient()->setPassword(
            $this->requestData['employee_id'],
            $this->requestData['password'],
            ($this->requestData['temporary'] ?? 'false') === 'true'
        );
    }

    /**
     * @When I call assessPassword
     */
    public function iCallAssessPassword()
    {
        $this->getIdBrokerClient()->assessPassword(
            $this->requestData['employee_id'],
            $this->requestData['password']
        );
    }

    /**
     * @When I call updateUser
     */
    public function iCallUpdateuser()
    {
        $this->getIdBrokerClient()->updateUser($this->requestData);
    }

    /**
     * @When I call updateUserLastLogin
     */
    public function iCallUpdateuserlastlogin()
    {
        $this->getIdBrokerClient()->updateUserLastLogin($this->requestData['employee_id']);
    }

    /**
     * @When I call listUsers and ask for these fields:
     */
    public function iCallListusersAndAskForTheseFields(TableNode $table)
    {
        $fields = [];
        foreach ($table as $row) {
            $fields[] = $row['fieldName'];
        }
        $this->getIdBrokerClient()->listUsers($fields);
    }

    /**
     * @When I call searchUsers to search for :searchText
     */
    public function iCallSearchusersToSearchFor($searchText): void
    {
        $this->getIdBrokerClient()->searchUsers($searchText);
    }

    /**
     * @When I call searchUsersMasked to search for :searchText
     */
    public function iCallSearchusersmaskedToSearchFor($searchText): void
    {
        $this->getIdBrokerClient()->searchUsersMasked($searchText);
    }

    /**
     * @When I call createMethod
     */
    public function iCallCreateMethod()
    {
        $this->getIdBrokerClient()->createMethod(
            $this->requestData['employee_id'],
            $this->requestData['value']
        );
    }

    /**
     * @When I call deleteMethod
     */
    public function iCallDeleteMethod()
    {
        $this->getIdBrokerClient()->deleteMethod(
            $this->requestData['uid'],
            $this->requestData['employee_id']
        );
    }

    /**
     * @When I call getMethod
     */
    public function iCallGetMethod()
    {
        $this->getIdBrokerClient()->getMethod(
            $this->requestData['uid'],
            $this->requestData['employee_id']
        );
    }

    /**
     * @When I call listMethod
     */
    public function iCallListMethod()
    {
        $this->getIdBrokerClient()->listMethod(
            $this->requestData['employee_id']
        );
    }

    /**
     * @When I call verifyMethod
     */
    public function iCallVerifyMethod()
    {
        $this->getIdBrokerClient()->verifyMethod(
            $this->requestData['uid'],
            $this->requestData['employee_id'],
            $this->requestData['code']
        );
    }

    /**
     * @When I call resendMethod
     */
    public function iCallResendMethod()
    {
        $this->getIdBrokerClient()->resendMethod(
            $this->requestData['uid'],
            $this->requestData['employee_id']
        );
    }

    /**
     * @Given I have provided an rpOrigin of :rpOrigin
     */
    public function iHaveProvidedAnRporiginOf($rpOrigin)
    {
        $this->rpOrigin = $rpOrigin;
    }

    /**
     * @When I call mfaCreate
     */
    public function iCallMfaCreate()
    {
        $this->getIdBrokerClient()->mfaCreate(
            $this->requestData['employee_id'],
            $this->requestData['type'],
            $this->requestData['label'],
            $this->rpOrigin,
            $this->requestData['recovery_email'] ?? '',
        );
    }

    /**
     * @When I call mfaDelete
     */
    public function iCallMfaDelete()
    {
        $this->getIdBrokerClient()->mfaDelete(
            $this->requestData['id'],
            $this->requestData['employee_id']
        );
    }

    /**
     * @When I call mfaDeleteWebauthn
     */
    public function iCallMfaDeleteWebauthn()
    {
        $this->getIdBrokerClient()->mfaDeleteWebauthn(
            $this->requestData['id'],
            $this->requestData['employee_id'],
            $this->requestData['webauthn_id'],
        );
    }

    /**
     * @When I call mfaList
     */
    public function iCallMfaList()
    {
        $this->getIdBrokerClient()->mfaList(
            $this->requestData['employee_id'],
            $this->rpOrigin
        );
    }

    /**
     * @When I call mfaUpdate
     */
    public function iCallMfaUpdate()
    {
        $this->getIdBrokerClient()->mfaUpdate(
            $this->requestData['id'],
            $this->requestData['employee_id'],
            $this->requestData['label']
        );
    }

    /**
     * @When I call mfaUpdateWebauthn
     */
    public function iCallMfaUpdateWebauthn()
    {
        $this->getIdBrokerClient()->mfaUpdateWebauthn(
            $this->requestData['id'],
            $this->requestData['employee_id'],
            $this->requestData['label'],
            $this->requestData['webauthn_id'],
        );
    }

    /**
     * @When I call mfaVerify
     */
    public function iCallMfaVerify()
    {
        $this->getIdBrokerClient()->mfaVerify(
            $this->requestData['id'],
            $this->requestData['employee_id'],
            $this->requestData['value'],
            $this->rpOrigin
        );
    }

    /**
     * @When I call mfaVerifyRegistration
     */
    public function iCallMfaVerifyRegistration()
    {
        $this->getIdBrokerClient()->mfaVerify(
            $this->requestData['id'],
            $this->requestData['employee_id'],
            $this->requestData['value'],
            $this->rpOrigin,
            'registration',
            $this->requestData['label'],
        );
    }

    #[Then('the user agent should start with :expectedPrefix')]
    public function theUserAgentShouldStartWith($expectedPrefix): void
    {
        $request = $this->getRequestFromHistory();
        $actualUserAgents = $request->getHeader('User-Agent');
        $actualUserAgent = array_pop($actualUserAgents);
        Assert::startsWith($actualUserAgent, $expectedPrefix);
    }

    #[Then('the user agent should end with the current version of this library')]
    public function theUserAgentShouldEndWithTheCurrentVersionOfThisLibrary(): void
    {
        $request = $this->getRequestFromHistory();
        $actualUserAgents = $request->getHeader('User-Agent');
        $actualUserAgent = array_pop($actualUserAgents);
        Assert::endsWith($actualUserAgent, IdBrokerClient::VERSION_MAJOR);
    }

    #[When('I call email')]
    public function iCallEmail()
    {
        $this->getIdBrokerClient()->email($this->requestData);
    }

    #[When('I call createReset')]
    public function iCallCreateReset()
    {
        if (empty($this->requestData['include_manager'])) {
            $this->getIdBrokerClient()->createReset(
                $this->requestData['username'],
            );
        } else {
            $this->getIdBrokerClient()->createReset(
                $this->requestData['username'],
                $this->requestData['include_manager'],
            );
        }
    }

    #[When('I call verifyReset')]
    public function iCallVerifyReset()
    {
        $this->getIdBrokerClient()->verifyReset(
            $this->requestData['uuid']
        );
    }

    #[Given('the ID Broker cannot be reached')]
    public function theIdBrokerCannotBeReached()
    {
        $this->brokerIsUnreachable = true;
    }

    #[When('I try to call createUser')]
    public function iTryToCallCreateUser()
    {
        $this->exceptionThrown = null;
        try {
            $this->getIdBrokerClient()->createUser($this->requestData);
        } catch (\Exception $e) {
            $this->exceptionThrown = $e;
        }
    }

    #[Given('I provide all the fields required to create a user')]
    public function iProvideAllTheFieldsRequiredToCreateAUser()
    {
        $this->requestData = array_merge($this->requestData, [
            'employee_id' => '12345',
            'first_name' => 'John',
            'last_name' => 'Smith',
            'username' => 'john_smith',
        ]);
    }

    #[Given('I provide all the fields required to create a user except :fieldName')]
    public function iProvideAllTheFieldsRequiredToCreateAUserExcept($fieldName)
    {
        $this->iProvideAllTheFieldsRequiredToCreateAUser();
        Assert::keyExists($this->requestData, $fieldName, 'Not a required field: ' . $fieldName);
        unset($this->requestData[$fieldName]);
    }

    #[Then('a ValidationException about :fieldName should have been thrown')]
    public function aValidationExceptionAboutShouldHaveBeenThrown($fieldName)
    {
        Assert::isInstanceOf($this->exceptionThrown, ValidationException::class);
        Assert::startsWith($this->exceptionThrown->getMessage(), 'Validation errors:');
        Assert::contains($this->exceptionThrown->getMessage(), '[' . $fieldName . ']');
    }

    #[Then('a CommandException that is not a ValidationException should have been thrown')]
    public function aNonValidationCommandExceptionShouldHaveBeenThrown()
    {
        Assert::isInstanceOf($this->exceptionThrown, CommandException::class);
        Assert::notInstanceOf($this->exceptionThrown, ValidationException::class);
    }

    #[Given('I have disabled request validation')]
    public function iHaveDisabledRequestValidation()
    {
        $this->config['validate'] = false;
    }

    #[Then('no exception should have been thrown')]
    public function noExceptionShouldHaveBeenThrown()
    {
        Assert::null($this->exceptionThrown);
    }

    #[Then('one request should have been sent')]
    public function oneRequestShouldHaveBeenSent()
    {
        Assert::count($this->requestHistory, 1);
    }

    #[Then('no request should have been sent')]
    public function noRequestShouldHaveBeenSent()
    {
        Assert::isEmpty($this->requestHistory);
    }
}
