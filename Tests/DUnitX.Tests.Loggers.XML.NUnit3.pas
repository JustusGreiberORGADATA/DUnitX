unit DUnitX.Tests.Loggers.XML.NUnit3;

interface

{$I DUnitX.inc}

uses
{$IFDEF USE_NS}
  System.Classes,
  System.SysUtils,
  System.TimeSpan,
  System.Generics.Collections,
  Xml.XMLIntf,
{$ELSE}
  Classes,
  SysUtils,
  TimeSpan,
  Generics.Collections,
  XMLIntf,
{$ENDIF}
  DUnitX.Generics,
  DUnitX.TestFramework,
  DUnitX.Loggers.XML.NUnit3;

type
  TSampleFixture = class
  end;

  TTestInfoStub = class(TInterfacedObject, ITestInfo)
  private
    FName : string;
    FFullName : string;
    FMethodName : string;
    FFixture : ITestFixtureInfo;
    FCategories : TList<string>;
    FStartTime : TDateTime;
    FEndTime : TDateTime;
    FDuration : TTimeSpan;
  protected
    function GetName : string;
    function GetFullName : string;
    function GetMethodName : string;
    function GetCategories : TList<string>;
    function GetActive : Boolean;
    function GetTestFixture : ITestFixtureInfo;
    function GetTestStartTime : TDateTime;
    function GetTestEndTime : TDateTime;
    function GetTestDuration : TTimeSpan;
    function GetEnabled : Boolean;
    procedure SetEnabled(const AValue : Boolean);
  public
    constructor Create(const AFixture : ITestFixtureInfo; const AName, AMethodName : string; const AStartTime, AEndTime : TDateTime);
    destructor Destroy; override;
    procedure AddCategory(const ACategory : string);
  end;

  TFixtureInfoStub = class(TInterfacedObject, ITestFixtureInfo)
  private
    FName : string;
    FNamespace : string;
    FFullName : string;
    FTestClass : TClass;
    FCategories : TList<string>;
    FTests : IList<ITestInfo>;
  protected
    function GetName : string;
    function GetNameSpace : string;
    function GetFullName : string;
    function GetUnitName : string;
    function GetCategories : TList<string>;
    function GetDescription : string;
    function GetTests : IList<ITestInfo>;
    function GetTestClass : TClass;
    function GetSetupMethodName : string;
    function GetSetupFixtureMethodName : string;
    function GetTearDownMethodName : string;
    function GetTearDownFixtureMethodName : string;
    function GetTestInOwnThread : Boolean;
    function GetHasChildren : Boolean;
    function GetTestCount : Cardinal;
    function GetActiveTestCount : Cardinal;
  public
    constructor Create(const AName, ANamespace, AFullName : string; const ATestClass : TClass);
    destructor Destroy; override;
  end;

  TTestResultStub = class(TInterfacedObject, ITestResult)
  private
    FTest : ITestInfo;
    FResultType : TTestResultType;
    FMessage : string;
    FStackTrace : string;
  protected
    function GetTest : ITestInfo;
    function GetResult : Boolean;
    function GetResultType : TTestResultType;
    function GetMessage : string;
    function GetLogMessages : TLogMessageArray;
    function GetStackTrace : string;
    function GetStartTime : TDateTime;
    function GetFinishTime : TDateTime;
    function GetDuration : TTimeSpan;
  public
    constructor Create(const ATest : ITestInfo; const AResultType : TTestResultType; const AMessage, AStackTrace : string);
  end;

  TFixtureResultStub = class(TInterfacedObject, IFixtureResult)
  private
    FFixture : ITestFixtureInfo;
    FTestResults : IList<ITestResult>;
    FChildren : IList<IFixtureResult>;
    FStartTime : TDateTime;
    FFinishTime : TDateTime;
    FDuration : TTimeSpan;
    function Count(const AResultType : TTestResultType) : Integer;
  protected
    function GetErrorCount : Integer;
    function GetFailureCount : Integer;
    function GetIgnoredCount : Integer;
    function GetPassCount : Integer;
    function GetHasFailures : Boolean;
    function GetTestResultCount : Integer;
    function GetChildCount : Integer;
    function GetFixture : ITestFixtureInfo;
    function GetTestResults : IList<ITestResult>;
    function GetChildren : IList<IFixtureResult>;
    function GetFailures : IList<ITestResult>;
    function GetErrors : IList<ITestError>;
    function GetPasses : IList<ITestResult>;
    function GetName : string;
    function GetNamespace : string;
    function GetStartTime : TDateTime;
    function GetFinishTime : TDateTime;
    function GetDuration : TTimeSpan;
    procedure Reduce;
  public
    constructor Create(const AFixture : ITestFixtureInfo; const AStartTime, AFinishTime : TDateTime);
    procedure AddTest(const ATestResult : ITestResult);
    procedure AddChild(const AFixtureResult : IFixtureResult);
  end;

  TRunResultsStub = class(TInterfacedObject, IRunResults)
  private
    FFixtureResults : IList<IFixtureResult>;
    FAllTestResults : IList<ITestResult>;
    FStartTime : TDateTime;
    FFinishTime : TDateTime;
    FDuration : TTimeSpan;
    function Count(const AResultType : TTestResultType) : Integer;
  protected
    function GetFixtureCount : Integer;
    function GetTestCount : Integer;
    function GetAllPassed : Boolean;
    function GetFailureCount : Integer;
    function GetErrorCount : Integer;
    function GetMemoryLeakCount : Integer;
    function GetPassCount : Integer;
    function GetIgnoredCount : Integer;
    function GetSuccessRate : Integer;
    function GetFixtureResults : IEnumerable<IFixtureResult>;
    function GetAllTestResults : IEnumerable<ITestResult>;
    function GetStartTime : TDateTime;
    function GetFinishTime : TDateTime;
    function GetDuration : TTimeSpan;
  public
    constructor Create(const AStartTime, AFinishTime : TDateTime);
    procedure AddFixture(const AFixtureResult : IFixtureResult);
    procedure AddTest(const ATestResult : ITestResult);
    function ToString : string; override;
  end;

  TFixedUtcNUnit3Logger = class(TDUnitXXMLNUnit3Logger)
  protected
    function LocalToUtc(const AValue : TDateTime) : TDateTime; override;
  end;

{$M+}
  [TestFixture]
  TDUnitX_LoggerXMLNUnit3Tests = class
  private
{$IFDEF MSWINDOWS}
    FComInitialized : Boolean;
{$ENDIF}
    function BuildResults(const ACategory : string = 'Integration & API') : IRunResults;
    function GenerateNUnit3(const AResults : IRunResults) : string;
    function FindChild(const AParent : IXMLNode; const ANodeName : string) : IXMLNode;
    function FindTestCase(const AParent : IXMLNode; const AName : string) : IXMLNode;
    function NodeText(const ANode : IXMLNode) : string;
    procedure AssertCounts(const ANode : IXMLNode; const ATestCaseCount, ATotal, APassed, AFailed, AInconclusive, ASkipped : Integer);
    procedure AssertUniqueIds(const ANode : IXMLNode; const AIds : TStrings);
  public
    [Setup]
    procedure Setup;
    [TearDown]
    procedure TearDown;
    [Test]
    procedure Emits_NUnit3_Structure_Results_Metadata_And_Counts;
    [Test]
    procedure Existing_NUnit2_Logger_Remains_NUnit2;
  end;
{$M-}

implementation

uses
  DUnitX.Loggers.XML.NUnit,
{$IFDEF MSWINDOWS}
  {$IFDEF USE_NS}Winapi.ActiveX,{$ELSE}ActiveX,{$ENDIF}
{$ENDIF}
{$IFDEF USE_NS}
  System.DateUtils,
  System.Variants,
  Xml.Win.msxmldom,
  Xml.XMLDoc;
{$ELSE}
  DateUtils,
  Variants,
  msxmldom,
  XMLDoc;
{$ENDIF}

{ TTestInfoStub }

constructor TTestInfoStub.Create(const AFixture : ITestFixtureInfo; const AName, AMethodName : string; const AStartTime, AEndTime : TDateTime);
begin
  inherited Create;
  FFixture := AFixture;
  FName := AName;
  FMethodName := AMethodName;
  FFullName := AFixture.FullName + '.' + AName;
  FCategories := TList<string>.Create;
  FStartTime := AStartTime;
  FEndTime := AEndTime;
  FDuration := TTimeSpan.Subtract(AEndTime, AStartTime);
end;

destructor TTestInfoStub.Destroy;
begin
  FCategories.Free;
  inherited;
end;

procedure TTestInfoStub.AddCategory(const ACategory : string);
begin
  FCategories.Add(ACategory);
end;

function TTestInfoStub.GetActive : Boolean;
begin
  Result := True;
end;

function TTestInfoStub.GetCategories : TList<string>;
begin
  Result := FCategories;
end;

function TTestInfoStub.GetEnabled : Boolean;
begin
  Result := True;
end;

function TTestInfoStub.GetFullName : string;
begin
  Result := FFullName;
end;

function TTestInfoStub.GetMethodName : string;
begin
  Result := FMethodName;
end;

function TTestInfoStub.GetName : string;
begin
  Result := FName;
end;

function TTestInfoStub.GetTestDuration : TTimeSpan;
begin
  Result := FDuration;
end;

function TTestInfoStub.GetTestEndTime : TDateTime;
begin
  Result := FEndTime;
end;

function TTestInfoStub.GetTestFixture : ITestFixtureInfo;
begin
  Result := FFixture;
end;

function TTestInfoStub.GetTestStartTime : TDateTime;
begin
  Result := FStartTime;
end;

procedure TTestInfoStub.SetEnabled(const AValue : Boolean);
begin
end;

{ TFixtureInfoStub }

constructor TFixtureInfoStub.Create(const AName, ANamespace, AFullName : string; const ATestClass : TClass);
begin
  inherited Create;
  FName := AName;
  FNamespace := ANamespace;
  FFullName := AFullName;
  FTestClass := ATestClass;
  FCategories := TList<string>.Create;
  FTests := TTestInfoList.Create;
end;

destructor TFixtureInfoStub.Destroy;
begin
  FTests := nil;
  FCategories.Free;
  inherited;
end;

function TFixtureInfoStub.GetActiveTestCount : Cardinal;
begin
  Result := FTests.Count;
end;

function TFixtureInfoStub.GetCategories : TList<string>;
begin
  Result := FCategories;
end;

function TFixtureInfoStub.GetDescription : string;
begin
  Result := '';
end;

function TFixtureInfoStub.GetFullName : string;
begin
  Result := FFullName;
end;

function TFixtureInfoStub.GetHasChildren : Boolean;
begin
  Result := False;
end;

function TFixtureInfoStub.GetName : string;
begin
  Result := FName;
end;

function TFixtureInfoStub.GetNameSpace : string;
begin
  Result := FNamespace;
end;

function TFixtureInfoStub.GetSetupFixtureMethodName : string;
begin
  Result := '';
end;

function TFixtureInfoStub.GetSetupMethodName : string;
begin
  Result := '';
end;

function TFixtureInfoStub.GetTearDownFixtureMethodName : string;
begin
  Result := '';
end;

function TFixtureInfoStub.GetTearDownMethodName : string;
begin
  Result := '';
end;

function TFixtureInfoStub.GetTestClass : TClass;
begin
  Result := FTestClass;
end;

function TFixtureInfoStub.GetTestCount : Cardinal;
begin
  Result := FTests.Count;
end;

function TFixtureInfoStub.GetTestInOwnThread : Boolean;
begin
  Result := False;
end;

function TFixtureInfoStub.GetTests : IList<ITestInfo>;
begin
  Result := FTests;
end;

function TFixtureInfoStub.GetUnitName : string;
begin
  Result := FNamespace;
end;

{ TTestResultStub }

constructor TTestResultStub.Create(const ATest : ITestInfo; const AResultType : TTestResultType; const AMessage, AStackTrace : string);
begin
  inherited Create;
  FTest := ATest;
  FResultType := AResultType;
  FMessage := AMessage;
  FStackTrace := AStackTrace;
end;

function TTestResultStub.GetDuration : TTimeSpan;
begin
  Result := FTest.GetTestDuration;
end;

function TTestResultStub.GetFinishTime : TDateTime;
begin
  Result := FTest.GetTestEndTime;
end;

function TTestResultStub.GetLogMessages : TLogMessageArray;
begin
  SetLength(Result, 0);
end;

function TTestResultStub.GetMessage : string;
begin
  Result := FMessage;
end;

function TTestResultStub.GetResult : Boolean;
begin
  Result := FResultType = TTestResultType.Pass;
end;

function TTestResultStub.GetResultType : TTestResultType;
begin
  Result := FResultType;
end;

function TTestResultStub.GetStackTrace : string;
begin
  Result := FStackTrace;
end;

function TTestResultStub.GetStartTime : TDateTime;
begin
  Result := FTest.GetTestStartTime;
end;

function TTestResultStub.GetTest : ITestInfo;
begin
  Result := FTest;
end;

{ TFixtureResultStub }

constructor TFixtureResultStub.Create(const AFixture : ITestFixtureInfo; const AStartTime, AFinishTime : TDateTime);
begin
  inherited Create;
  FFixture := AFixture;
  FTestResults := TDUnitXList<ITestResult>.Create;
  FChildren := TDUnitXList<IFixtureResult>.Create;
  FStartTime := AStartTime;
  FFinishTime := AFinishTime;
  FDuration := TTimeSpan.Subtract(AFinishTime, AStartTime);
end;

procedure TFixtureResultStub.AddChild(const AFixtureResult : IFixtureResult);
begin
  FChildren.Add(AFixtureResult);
end;

procedure TFixtureResultStub.AddTest(const ATestResult : ITestResult);
begin
  FTestResults.Add(ATestResult);
end;

function TFixtureResultStub.Count(const AResultType : TTestResultType) : Integer;
var
  testResult : ITestResult;
begin
  Result := 0;
  for testResult in FTestResults do
    if testResult.ResultType = AResultType then
      Inc(Result);
end;

function TFixtureResultStub.GetChildCount : Integer;
begin
  Result := FChildren.Count;
end;

function TFixtureResultStub.GetChildren : IList<IFixtureResult>;
begin
  Result := FChildren;
end;

function TFixtureResultStub.GetDuration : TTimeSpan;
begin
  Result := FDuration;
end;

function TFixtureResultStub.GetErrorCount : Integer;
begin
  Result := Count(TTestResultType.Error);
end;

function TFixtureResultStub.GetErrors : IList<ITestError>;
begin
  Result := TDUnitXList<ITestError>.Create;
end;

function TFixtureResultStub.GetFailureCount : Integer;
begin
  Result := Count(TTestResultType.Failure);
end;

function TFixtureResultStub.GetFailures : IList<ITestResult>;
var
  testResult : ITestResult;
begin
  Result := TDUnitXList<ITestResult>.Create;
  for testResult in FTestResults do
    if testResult.ResultType = TTestResultType.Failure then
      Result.Add(testResult);
end;

function TFixtureResultStub.GetFinishTime : TDateTime;
begin
  Result := FFinishTime;
end;

function TFixtureResultStub.GetFixture : ITestFixtureInfo;
begin
  Result := FFixture;
end;

function TFixtureResultStub.GetHasFailures : Boolean;
begin
  Result := (GetFailureCount + GetErrorCount + Count(TTestResultType.MemoryLeak)) > 0;
end;

function TFixtureResultStub.GetIgnoredCount : Integer;
begin
  Result := Count(TTestResultType.Ignored);
end;

function TFixtureResultStub.GetName : string;
begin
  Result := FFixture.Name;
end;

function TFixtureResultStub.GetNamespace : string;
begin
  Result := FFixture.NameSpace;
end;

function TFixtureResultStub.GetPassCount : Integer;
begin
  Result := Count(TTestResultType.Pass);
end;

function TFixtureResultStub.GetPasses : IList<ITestResult>;
var
  testResult : ITestResult;
begin
  Result := TDUnitXList<ITestResult>.Create;
  for testResult in FTestResults do
    if testResult.ResultType = TTestResultType.Pass then
      Result.Add(testResult);
end;

function TFixtureResultStub.GetStartTime : TDateTime;
begin
  Result := FStartTime;
end;

function TFixtureResultStub.GetTestResultCount : Integer;
begin
  Result := FTestResults.Count;
end;

function TFixtureResultStub.GetTestResults : IList<ITestResult>;
begin
  Result := FTestResults;
end;

procedure TFixtureResultStub.Reduce;
begin
end;

{ TRunResultsStub }

constructor TRunResultsStub.Create(const AStartTime, AFinishTime : TDateTime);
begin
  inherited Create;
  FFixtureResults := TDUnitXList<IFixtureResult>.Create;
  FAllTestResults := TDUnitXList<ITestResult>.Create;
  FStartTime := AStartTime;
  FFinishTime := AFinishTime;
  FDuration := TTimeSpan.Subtract(AFinishTime, AStartTime);
end;

procedure TRunResultsStub.AddFixture(const AFixtureResult : IFixtureResult);
begin
  FFixtureResults.Add(AFixtureResult);
end;

procedure TRunResultsStub.AddTest(const ATestResult : ITestResult);
begin
  FAllTestResults.Add(ATestResult);
end;

function TRunResultsStub.Count(const AResultType : TTestResultType) : Integer;
var
  testResult : ITestResult;
begin
  Result := 0;
  for testResult in FAllTestResults do
    if testResult.ResultType = AResultType then
      Inc(Result);
end;

function TRunResultsStub.GetAllPassed : Boolean;
begin
  Result := (GetFailureCount + GetErrorCount + GetMemoryLeakCount) = 0;
end;

function TRunResultsStub.GetAllTestResults : IEnumerable<ITestResult>;
begin
  Result := FAllTestResults;
end;

function TRunResultsStub.GetDuration : TTimeSpan;
begin
  Result := FDuration;
end;

function TRunResultsStub.GetErrorCount : Integer;
begin
  Result := Count(TTestResultType.Error);
end;

function TRunResultsStub.GetFailureCount : Integer;
begin
  Result := Count(TTestResultType.Failure);
end;

function TRunResultsStub.GetFinishTime : TDateTime;
begin
  Result := FFinishTime;
end;

function TRunResultsStub.GetFixtureCount : Integer;
begin
  Result := FFixtureResults.Count;
end;

function TRunResultsStub.GetFixtureResults : IEnumerable<IFixtureResult>;
begin
  Result := FFixtureResults;
end;

function TRunResultsStub.GetIgnoredCount : Integer;
begin
  Result := Count(TTestResultType.Ignored);
end;

function TRunResultsStub.GetMemoryLeakCount : Integer;
begin
  Result := Count(TTestResultType.MemoryLeak);
end;

function TRunResultsStub.GetPassCount : Integer;
begin
  Result := Count(TTestResultType.Pass);
end;

function TRunResultsStub.GetStartTime : TDateTime;
begin
  Result := FStartTime;
end;

function TRunResultsStub.GetSuccessRate : Integer;
begin
  if GetTestCount = 0 then
    Result := 100
  else
    Result := (GetPassCount * 100) div GetTestCount;
end;

function TRunResultsStub.GetTestCount : Integer;
begin
  Result := FAllTestResults.Count;
end;

function TRunResultsStub.ToString : string;
begin
  Result := 'Test run results';
end;

{ TFixedUtcNUnit3Logger }

function TFixedUtcNUnit3Logger.LocalToUtc(const AValue : TDateTime) : TDateTime;
begin
  Result := AValue;
end;

{ TDUnitX_LoggerXMLNUnit3Tests }

procedure TDUnitX_LoggerXMLNUnit3Tests.Setup;
begin
{$IFDEF MSWINDOWS}
  FComInitialized := Succeeded(CoInitialize(nil));
{$ENDIF}
end;

procedure TDUnitX_LoggerXMLNUnit3Tests.TearDown;
begin
{$IFDEF MSWINDOWS}
  if FComInitialized then
    CoUninitialize;
{$ENDIF}
end;

procedure TDUnitX_LoggerXMLNUnit3Tests.AssertCounts(const ANode : IXMLNode; const ATestCaseCount, ATotal, APassed, AFailed, AInconclusive, ASkipped : Integer);
begin
  Assert.AreEqual(IntToStr(ATestCaseCount), VarToStr(ANode.Attributes['testcasecount']));
  Assert.AreEqual(IntToStr(ATotal), VarToStr(ANode.Attributes['total']));
  Assert.AreEqual(IntToStr(APassed), VarToStr(ANode.Attributes['passed']));
  Assert.AreEqual(IntToStr(AFailed), VarToStr(ANode.Attributes['failed']));
  Assert.AreEqual(IntToStr(AInconclusive), VarToStr(ANode.Attributes['inconclusive']));
  Assert.AreEqual(IntToStr(ASkipped), VarToStr(ANode.Attributes['skipped']));
end;

procedure TDUnitX_LoggerXMLNUnit3Tests.AssertUniqueIds(const ANode : IXMLNode; const AIds : TStrings);
var
  index : Integer;
  id : string;
begin
  if ANode.HasAttribute('id') then
  begin
    id := VarToStr(ANode.Attributes['id']);
    Assert.IsNotEmpty(id);
    Assert.AreEqual(-1, AIds.IndexOf(id), 'Duplicate NUnit id: ' + id);
    AIds.Add(id);
  end;
  for index := 0 to ANode.ChildNodes.Count - 1 do
    AssertUniqueIds(ANode.ChildNodes[index], AIds);
end;

function TDUnitX_LoggerXMLNUnit3Tests.BuildResults(const ACategory : string) : IRunResults;
var
  runResults : TRunResultsStub;
  namespaceInfo : ITestFixtureInfo;
  fixtureInfo : ITestFixtureInfo;
  namespaceResult : TFixtureResultStub;
  fixtureResult : TFixtureResultStub;
  testInfo : ITestInfo;
  testResult : ITestResult;
  startTime : TDateTime;
  finishTime : TDateTime;

  procedure AddTest(const AName : string; const AResultType : TTestResultType; const AMessage, AStackTrace, ACategory : string; const AOffset : Integer);
  begin
    testInfo := TTestInfoStub.Create(fixtureInfo, AName, AName, IncSecond(startTime, AOffset), IncSecond(startTime, AOffset + 1));
    if ACategory <> '' then
      (testInfo as TTestInfoStub).AddCategory(ACategory);
    testResult := TTestResultStub.Create(testInfo, AResultType, AMessage, AStackTrace);
    fixtureResult.AddTest(testResult);
    runResults.AddTest(testResult);
  end;

begin
  startTime := EncodeDateTime(2024, 1, 2, 3, 4, 5, 6);
  finishTime := IncSecond(startTime, 6);
  runResults := TRunResultsStub.Create(startTime, finishTime);
  namespaceInfo := TFixtureInfoStub.Create('Sample.Namespace', 'Sample.Namespace', 'Sample.Namespace', TObject);
  fixtureInfo := TFixtureInfoStub.Create('TSampleFixture', 'Sample.Namespace', 'Sample.Namespace.TSampleFixture', TSampleFixture);
  namespaceResult := TFixtureResultStub.Create(namespaceInfo, startTime, finishTime);
  fixtureResult := TFixtureResultStub.Create(fixtureInfo, startTime, IncSecond(startTime, 5));
  namespaceResult.AddChild(fixtureResult);
  runResults.AddFixture(namespaceResult);

  AddTest('Passes', TTestResultType.Pass, '', '', ACategory, 0);
  AddTest('Fails', TTestResultType.Failure, 'failure <message> ]]> tail', 'line & trace ]]> tail', '', 1);
  AddTest('Errors', TTestResultType.Error, 'error message', 'error stack', '', 2);
  AddTest('Ignored', TTestResultType.Ignored, 'skip <reason> ]]> tail', '', '', 3);
  AddTest('Leaks', TTestResultType.MemoryLeak, 'memory leaked', 'leak stack', '', 4);
  AddTest('Warns', TTestResultType.Warning, 'warning message', '', '', 5);
  Result := runResults;
end;

procedure TDUnitX_LoggerXMLNUnit3Tests.Emits_NUnit3_Structure_Results_Metadata_And_Counts;
var
  document : IXMLDocument;
  root : IXMLNode;
  assemblySuite : IXMLNode;
  namespaceSuite : IXMLNode;
  fixtureSuite : IXMLNode;
  testCase : IXMLNode;
  propertiesNode : IXMLNode;
  propertyNode : IXMLNode;
  ids : TStringList;
begin
  document := LoadXMLData(GenerateNUnit3(BuildResults));
  root := document.DocumentElement;
  Assert.AreEqual('test-run', root.NodeName);
  AssertCounts(root, 6, 6, 2, 3, 0, 1);
  Assert.AreEqual('1', VarToStr(root.Attributes['warnings']));
  Assert.AreEqual('2024-01-02T03:04:05.006Z', VarToStr(root.Attributes['start-time']));
  Assert.AreEqual('2024-01-02T03:04:11.006Z', VarToStr(root.Attributes['end-time']));
  Assert.AreEqual('6.000', VarToStr(root.Attributes['duration']));

  assemblySuite := FindChild(root, 'test-suite');
  namespaceSuite := FindChild(assemblySuite, 'test-suite');
  fixtureSuite := FindChild(namespaceSuite, 'test-suite');
  Assert.AreEqual('Assembly', VarToStr(assemblySuite.Attributes['type']));
  Assert.AreEqual('TestSuite', VarToStr(namespaceSuite.Attributes['type']));
  Assert.IsFalse(namespaceSuite.HasAttribute('classname'));
  Assert.AreEqual('TestFixture', VarToStr(fixtureSuite.Attributes['type']));
  Assert.AreEqual('Sample.Namespace.TSampleFixture', VarToStr(fixtureSuite.Attributes['fullname']));
  Assert.AreEqual('Sample.Namespace.TSampleFixture', VarToStr(fixtureSuite.Attributes['classname']));
  AssertCounts(namespaceSuite, 6, 6, 2, 3, 0, 1);
  AssertCounts(fixtureSuite, 6, 6, 2, 3, 0, 1);
  Assert.IsNull(root.ChildNodes.FindNode('results'));
  Assert.IsNull(namespaceSuite.ChildNodes.FindNode('results'));

  testCase := FindTestCase(fixtureSuite, 'Passes');
  Assert.AreEqual('Passed', VarToStr(testCase.Attributes['result']));
  Assert.AreEqual('Sample.Namespace.TSampleFixture.Passes', VarToStr(testCase.Attributes['fullname']));
  Assert.AreEqual('Sample.Namespace.TSampleFixture', VarToStr(testCase.Attributes['classname']));
  Assert.AreEqual('Passes', VarToStr(testCase.Attributes['methodname']));
  propertiesNode := FindChild(testCase, 'properties');
  propertyNode := FindChild(propertiesNode, 'property');
  Assert.AreEqual('_CATEGORY', VarToStr(propertyNode.Attributes['name']));
  Assert.AreEqual('Integration & API', VarToStr(propertyNode.Attributes['value']));
  Assert.IsNull(testCase.ChildNodes.FindNode('categories'));

  testCase := FindTestCase(fixtureSuite, 'Fails');
  Assert.AreEqual('Failed', VarToStr(testCase.Attributes['result']));
  Assert.IsFalse(testCase.HasAttribute('label'));
  Assert.AreEqual('failure <message> ]]> tail', NodeText(FindChild(FindChild(testCase, 'failure'), 'message')));
  Assert.AreEqual('line & trace ]]> tail', NodeText(FindChild(FindChild(testCase, 'failure'), 'stack-trace')));

  testCase := FindTestCase(fixtureSuite, 'Errors');
  Assert.AreEqual('Failed', VarToStr(testCase.Attributes['result']));
  Assert.AreEqual('Error', VarToStr(testCase.Attributes['label']));

  testCase := FindTestCase(fixtureSuite, 'Ignored');
  Assert.AreEqual('Skipped', VarToStr(testCase.Attributes['result']));
  Assert.AreEqual('Ignored', VarToStr(testCase.Attributes['label']));
  Assert.AreEqual('Ignored', VarToStr(testCase.Attributes['runstate']));
  Assert.AreEqual('skip <reason> ]]> tail', NodeText(FindChild(FindChild(testCase, 'reason'), 'message')));

  testCase := FindTestCase(fixtureSuite, 'Leaks');
  Assert.AreEqual('Failed', VarToStr(testCase.Attributes['result']));
  Assert.AreEqual('MemoryLeak', VarToStr(testCase.Attributes['label']));
  testCase := FindTestCase(fixtureSuite, 'Warns');
  Assert.AreEqual('Passed', VarToStr(testCase.Attributes['result']));
  Assert.AreEqual('Warning', VarToStr(testCase.Attributes['label']));

  ids := TStringList.Create;
  try
    AssertUniqueIds(root, ids);
    Assert.AreEqual(10, ids.Count);
  finally
    ids.Free;
  end;
end;

procedure TDUnitX_LoggerXMLNUnit3Tests.Existing_NUnit2_Logger_Remains_NUnit2;
var
  stream : TStringStream;
  logger : ITestLogger;
  document : IXMLDocument;
  root : IXMLNode;
  assemblySuite : IXMLNode;
begin
  stream := TStringStream.Create('', TEncoding.UTF8);
  logger := TDUnitXXMLNUnitLogger.Create(stream, True);
  logger.OnTestingEnds(BuildResults('Integration'));
  document := LoadXMLData(stream.DataString);
  root := document.DocumentElement;
  Assert.AreEqual('test-results', root.NodeName);
  assemblySuite := FindChild(root, 'test-suite');
  Assert.AreEqual('Failure', VarToStr(assemblySuite.Attributes['result']));
  Assert.IsNotNull(assemblySuite.ChildNodes.FindNode('results'));
end;

function TDUnitX_LoggerXMLNUnit3Tests.FindChild(const AParent : IXMLNode; const ANodeName : string) : IXMLNode;
begin
  Result := AParent.ChildNodes.FindNode(ANodeName);
  Assert.IsNotNull(Result, 'Expected child node: ' + ANodeName);
end;

function TDUnitX_LoggerXMLNUnit3Tests.FindTestCase(const AParent : IXMLNode; const AName : string) : IXMLNode;
var
  index : Integer;
  child : IXMLNode;
begin
  Result := nil;
  for index := 0 to AParent.ChildNodes.Count - 1 do
  begin
    child := AParent.ChildNodes[index];
    if (child.NodeName = 'test-case') and (VarToStr(child.Attributes['name']) = AName) then
      Exit(child);
  end;
  Assert.Fail('Expected test case: ' + AName);
end;

function TDUnitX_LoggerXMLNUnit3Tests.NodeText(const ANode : IXMLNode) : string;
var
  index : Integer;
begin
  Result := '';
  for index := 0 to ANode.ChildNodes.Count - 1 do
    Result := Result + VarToStr(ANode.ChildNodes[index].NodeValue);
end;

function TDUnitX_LoggerXMLNUnit3Tests.GenerateNUnit3(const AResults : IRunResults) : string;
var
  stream : TStringStream;
  logger : ITestLogger;
begin
  stream := TStringStream.Create('', TEncoding.UTF8);
  logger := TFixedUtcNUnit3Logger.Create(stream, True);
  logger.OnTestingEnds(AResults);
  Result := stream.DataString;
end;

initialization
  TDUnitX.RegisterTestFixture(TDUnitX_LoggerXMLNUnit3Tests);

end.
