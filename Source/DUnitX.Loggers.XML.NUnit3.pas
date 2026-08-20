unit DUnitX.Loggers.XML.NUnit3;

interface

{$I DUnitX.inc}

uses
{$IFDEF USE_NS}
  System.Classes,
  System.SysUtils,
  System.TimeSpan,
  System.Generics.Collections,
{$ELSE}
  Classes,
  SysUtils,
  TimeSpan,
  Generics.Collections,
{$ENDIF}
  DUnitX.TestFramework,
  DUnitX.Loggers.Null;

type
  TNUnit3Counts = record
    TestCaseCount : Integer;
    Total : Integer;
    Passed : Integer;
    Failed : Integer;
    Inconclusive : Integer;
    Skipped : Integer;
    Warnings : Integer;
  end;

  TDUnitXXMLNUnit3Logger = class(TDUnitXNullLogger)
  private
    FOutputStream : TStream;
    FOwnsStream : Boolean;
    FIndent : Integer;
    FNextId : Integer;
    FFormatSettings : TFormatSettings;
    procedure Indent;
    procedure Outdent;
    procedure WriteXMLLine(const AValue : string);
    procedure WriteProperties(const ACategories : TList<string>);
    procedure WriteFailure(const ATestResult : ITestResult);
    procedure WriteReason(const ATestResult : ITestResult);
    procedure WriteFixtureResult(const AFixtureResult : IFixtureResult);
    procedure WriteTestResult(const ATestResult : ITestResult);
    function AllocateId : string;
    function FormatInvariant(const AFormat : string; const AArgs : array of const) : string;
    function FormatDuration(const ADuration : TTimeSpan) : string;
    function FormatTimestamp(const AValue : TDateTime) : string;
    function CountsForFixture(const AFixtureResult : IFixtureResult) : TNUnit3Counts;
    function CountsForRun(const ARunResults : IRunResults) : TNUnit3Counts;
  protected
    procedure OnTestingEnds(const RunResults : IRunResults); override;
    function LocalToUtc(const AValue : TDateTime) : TDateTime; virtual;
  public
    constructor Create(const AOutputStream : TStream; const AOwnsStream : Boolean = False);
    destructor Destroy; override;
  end;

  TDUnitXXMLNUnit3FileLogger = class(TDUnitXXMLNUnit3Logger)
  public
    constructor Create(const AFilename : string = '');
  end;

implementation

uses
  DUnitX.Utils.XML,
{$IFDEF MSWINDOWS}
  {$IFDEF USE_NS}Winapi.Windows;{$ELSE}Windows;{$ENDIF}
{$ELSE}
{$IFDEF USE_NS}
  System.DateUtils;
{$ELSE}
  DateUtils;
{$ENDIF}
{$ENDIF}

procedure AddCounts(var ADestination : TNUnit3Counts; const ASource : TNUnit3Counts);
begin
  Inc(ADestination.TestCaseCount, ASource.TestCaseCount);
  Inc(ADestination.Total, ASource.Total);
  Inc(ADestination.Passed, ASource.Passed);
  Inc(ADestination.Failed, ASource.Failed);
  Inc(ADestination.Inconclusive, ASource.Inconclusive);
  Inc(ADestination.Skipped, ASource.Skipped);
  Inc(ADestination.Warnings, ASource.Warnings);
end;

function CountsForTest(const ATestResult : ITestResult) : TNUnit3Counts;
begin
  FillChar(Result, SizeOf(Result), 0);
  Result.TestCaseCount := 1;
  Result.Total := 1;
  case ATestResult.ResultType of
    TTestResultType.Pass : Result.Passed := 1;
    TTestResultType.Failure,
    TTestResultType.Error,
    TTestResultType.MemoryLeak : Result.Failed := 1;
    TTestResultType.Ignored : Result.Skipped := 1;
    TTestResultType.Warning :
      begin
        Result.Passed := 1;
        Result.Warnings := 1;
      end;
  end;
end;

function ResultForCounts(const ACounts : TNUnit3Counts) : string;
begin
  if ACounts.Failed > 0 then
    Result := 'Failed'
  else if (ACounts.Skipped > 0) and (ACounts.Passed = 0) then
    Result := 'Skipped'
  else
    Result := 'Passed';
end;

function CData(const AValue : string) : string;
begin
  Result := '<![CDATA[' + StringReplace(AValue, ']]>', ']]]]><![CDATA[>', [rfReplaceAll]) + ']]>';
end;

{ TDUnitXXMLNUnit3Logger }

constructor TDUnitXXMLNUnit3Logger.Create(const AOutputStream : TStream; const AOwnsStream : Boolean);
var
  preamble : TBytes;
begin
  inherited Create;
{$IFDEF DELPHI_XE_UP}
  FFormatSettings := TFormatSettings.Create;
{$ENDIF}
  FFormatSettings.ThousandSeparator := ',';
  FFormatSettings.DecimalSeparator := '.';
  FOutputStream := AOutputStream;
  FOwnsStream := AOwnsStream;
  preamble := TEncoding.UTF8.GetPreamble;
  FOutputStream.WriteBuffer(preamble[0], Length(preamble));
end;

destructor TDUnitXXMLNUnit3Logger.Destroy;
begin
  if FOwnsStream then
    FOutputStream.Free;
  inherited;
end;

function TDUnitXXMLNUnit3Logger.AllocateId : string;
begin
  Result := IntToStr(FNextId);
  Inc(FNextId);
end;

function TDUnitXXMLNUnit3Logger.CountsForFixture(const AFixtureResult : IFixtureResult) : TNUnit3Counts;
var
  child : IFixtureResult;
  testResult : ITestResult;
begin
  FillChar(Result, SizeOf(Result), 0);
  for testResult in AFixtureResult.TestResults do
    AddCounts(Result, CountsForTest(testResult));
  for child in AFixtureResult.Children do
    AddCounts(Result, CountsForFixture(child));
end;

function TDUnitXXMLNUnit3Logger.CountsForRun(const ARunResults : IRunResults) : TNUnit3Counts;
var
  fixtureResult : IFixtureResult;
begin
  FillChar(Result, SizeOf(Result), 0);
  for fixtureResult in ARunResults.FixtureResults do
    AddCounts(Result, CountsForFixture(fixtureResult));
end;

function TDUnitXXMLNUnit3Logger.FormatDuration(const ADuration : TTimeSpan) : string;
begin
  Result := FormatInvariant('%.3f', [ADuration.TotalSeconds]);
end;

function TDUnitXXMLNUnit3Logger.FormatInvariant(const AFormat : string; const AArgs : array of const) : string;
begin
  Result := {$IFDEF USE_NS}System.{$ENDIF}SysUtils.Format(AFormat, AArgs, FFormatSettings);
end;

function TDUnitXXMLNUnit3Logger.FormatTimestamp(const AValue : TDateTime) : string;
begin
  Result := FormatDateTime('yyyy-mm-dd"T"hh:nn:ss.zzz"Z"', LocalToUtc(AValue));
end;

procedure TDUnitXXMLNUnit3Logger.Indent;
begin
  Inc(FIndent, 2);
end;

function TDUnitXXMLNUnit3Logger.LocalToUtc(const AValue : TDateTime) : TDateTime;
{$IFDEF MSWINDOWS}
var
  localSystemTime : TSystemTime;
  utcSystemTime : TSystemTime;
{$ENDIF}
begin
{$IFDEF MSWINDOWS}
  DateTimeToSystemTime(AValue, localSystemTime);
  if TzSpecificLocalTimeToSystemTime(nil, localSystemTime, utcSystemTime) then
    Result := SystemTimeToDateTime(utcSystemTime)
  else
    Result := AValue;
{$ELSE}
  Result := TTimeZone.Local.ToUniversalTime(AValue);
{$ENDIF}
end;

procedure TDUnitXXMLNUnit3Logger.OnTestingEnds(const RunResults : IRunResults);
var
  counts : TNUnit3Counts;
  fixtureResult : IFixtureResult;
  assemblyName : string;
  assemblyId : string;
begin
  FIndent := 0;
  FNextId := 0;
  counts := CountsForRun(RunResults);
  assemblyName := ExtractFileName(ParamStr(0));

  WriteXMLLine('<?xml version="1.0" encoding="UTF-8" standalone="yes" ?>');
  WriteXMLLine(FormatInvariant('<test-run id="%s" name="%s" testcasecount="%d" result="%s" total="%d" passed="%d" failed="%d" inconclusive="%d" skipped="%d" warnings="%d" start-time="%s" end-time="%s" duration="%s">',
    [AllocateId, EscapeForXML(ParamStr(0)), counts.TestCaseCount, ResultForCounts(counts), counts.Total, counts.Passed, counts.Failed,
     counts.Inconclusive, counts.Skipped, counts.Warnings, FormatTimestamp(RunResults.StartTime), FormatTimestamp(RunResults.FinishTime),
     FormatDuration(RunResults.Duration)]));
  Indent;
  assemblyId := AllocateId;
  WriteXMLLine(FormatInvariant('<test-suite type="Assembly" id="%s" name="%s" fullname="%s" testcasecount="%d" result="%s" total="%d" passed="%d" failed="%d" inconclusive="%d" skipped="%d" warnings="%d" start-time="%s" end-time="%s" duration="%s">',
    [assemblyId, EscapeForXML(assemblyName), EscapeForXML(ParamStr(0)), counts.TestCaseCount, ResultForCounts(counts), counts.Total,
     counts.Passed, counts.Failed, counts.Inconclusive, counts.Skipped, counts.Warnings, FormatTimestamp(RunResults.StartTime),
     FormatTimestamp(RunResults.FinishTime), FormatDuration(RunResults.Duration)]));
  Indent;
  for fixtureResult in RunResults.FixtureResults do
    WriteFixtureResult(fixtureResult);
  Outdent;
  WriteXMLLine('</test-suite>');
  Outdent;
  WriteXMLLine('</test-run>');
end;

procedure TDUnitXXMLNUnit3Logger.Outdent;
begin
  Dec(FIndent, 2);
end;

procedure TDUnitXXMLNUnit3Logger.WriteFailure(const ATestResult : ITestResult);
begin
  Indent;
  WriteXMLLine('<failure>');
  Indent;
  WriteXMLLine('<message>' + CData(ATestResult.Message) + '</message>');
  WriteXMLLine('<stack-trace>' + CData(ATestResult.StackTrace) + '</stack-trace>');
  Outdent;
  WriteXMLLine('</failure>');
  Outdent;
end;

procedure TDUnitXXMLNUnit3Logger.WriteFixtureResult(const AFixtureResult : IFixtureResult);
var
  counts : TNUnit3Counts;
  child : IFixtureResult;
  testResult : ITestResult;
  suiteType : string;
  classNameAttribute : string;
begin
  counts := CountsForFixture(AFixtureResult);
  if AFixtureResult.Fixture.TestClass.ClassNameIs('TObject') then
  begin
    suiteType := 'TestSuite';
    classNameAttribute := '';
  end
  else
  begin
    suiteType := 'TestFixture';
    classNameAttribute := FormatInvariant(' classname="%s"', [EscapeForXML(AFixtureResult.Fixture.FullName)]);
  end;

  WriteXMLLine(FormatInvariant('<test-suite type="%s" id="%s" name="%s" fullname="%s"%s testcasecount="%d" result="%s" total="%d" passed="%d" failed="%d" inconclusive="%d" skipped="%d" warnings="%d" start-time="%s" end-time="%s" duration="%s">',
    [suiteType, AllocateId, EscapeForXML(AFixtureResult.Fixture.Name), EscapeForXML(AFixtureResult.Fixture.FullName), classNameAttribute,
     counts.TestCaseCount, ResultForCounts(counts), counts.Total, counts.Passed, counts.Failed, counts.Inconclusive, counts.Skipped,
     counts.Warnings, FormatTimestamp(AFixtureResult.StartTime), FormatTimestamp(AFixtureResult.FinishTime), FormatDuration(AFixtureResult.Duration)]));
  WriteProperties(AFixtureResult.Fixture.Categories);
  Indent;
  for testResult in AFixtureResult.TestResults do
    WriteTestResult(testResult);
  for child in AFixtureResult.Children do
    WriteFixtureResult(child);
  Outdent;
  WriteXMLLine('</test-suite>');
end;

procedure TDUnitXXMLNUnit3Logger.WriteProperties(const ACategories : TList<string>);
var
  category : string;
begin
  if ACategories.Count = 0 then
    Exit;
  Indent;
  WriteXMLLine('<properties>');
  Indent;
  for category in ACategories do
    WriteXMLLine(FormatInvariant('<property name="_CATEGORY" value="%s" />', [EscapeForXML(category)]));
  Outdent;
  WriteXMLLine('</properties>');
  Outdent;
end;

procedure TDUnitXXMLNUnit3Logger.WriteReason(const ATestResult : ITestResult);
begin
  Indent;
  WriteXMLLine('<reason>');
  Indent;
  WriteXMLLine('<message>' + CData(ATestResult.Message) + '</message>');
  Outdent;
  WriteXMLLine('</reason>');
  Outdent;
end;

procedure TDUnitXXMLNUnit3Logger.WriteTestResult(const ATestResult : ITestResult);
var
  resultValue : string;
  labelAttribute : string;
  runState : string;
begin
  labelAttribute := '';
  runState := 'Runnable';
  case ATestResult.ResultType of
    TTestResultType.Pass : resultValue := 'Passed';
    TTestResultType.Failure : resultValue := 'Failed';
    TTestResultType.Error :
      begin
        resultValue := 'Failed';
        labelAttribute := ' label="Error"';
      end;
    TTestResultType.Ignored :
      begin
        resultValue := 'Skipped';
        labelAttribute := ' label="Ignored"';
        runState := 'Ignored';
      end;
    TTestResultType.MemoryLeak :
      begin
        resultValue := 'Failed';
        labelAttribute := ' label="MemoryLeak"';
      end;
    TTestResultType.Warning :
      begin
        resultValue := 'Passed';
        labelAttribute := ' label="Warning"';
      end;
  else
    resultValue := 'Inconclusive';
  end;

  WriteXMLLine(FormatInvariant('<test-case id="%s" name="%s" fullname="%s" classname="%s" methodname="%s" runstate="%s" result="%s"%s start-time="%s" end-time="%s" duration="%s">',
    [AllocateId, EscapeForXML(ATestResult.Test.Name), EscapeForXML(ATestResult.Test.FullName),
     EscapeForXML(ATestResult.Test.Fixture.FullName), EscapeForXML(ATestResult.Test.MethodName), runState, resultValue, labelAttribute,
     FormatTimestamp(ATestResult.StartTime), FormatTimestamp(ATestResult.FinishTime), FormatDuration(ATestResult.Duration)]));
  WriteProperties(ATestResult.Test.Categories);
  case ATestResult.ResultType of
    TTestResultType.Failure,
    TTestResultType.Error,
    TTestResultType.MemoryLeak : WriteFailure(ATestResult);
    TTestResultType.Ignored : WriteReason(ATestResult);
  end;
  WriteXMLLine('</test-case>');
end;

procedure TDUnitXXMLNUnit3Logger.WriteXMLLine(const AValue : string);
var
  bytes : TBytes;
  value : string;
begin
  value := StringOfChar(' ', FIndent) + AValue + #13#10;
  bytes := TEncoding.UTF8.GetBytes(value);
  FOutputStream.Write(bytes[0], Length(bytes));
end;

{ TDUnitXXMLNUnit3FileLogger }

constructor TDUnitXXMLNUnit3FileLogger.Create(const AFilename : string);
var
  xmlFilename : string;
  xmlDirectory : string;
  fileStream : TFileStream;
const
  DEFAULT_NUNIT_FILE_NAME = 'dunitx-results.xml';
begin
  xmlFilename := AFilename;
  if xmlFilename = '' then
    xmlFilename := ExtractFilePath(ParamStr(0)) + DEFAULT_NUNIT_FILE_NAME;
  xmlDirectory := ExtractFilePath(xmlFilename);
  ForceDirectories(xmlDirectory);
  fileStream := TFileStream.Create(xmlFilename, fmCreate);
  inherited Create(fileStream, True);
end;

end.
