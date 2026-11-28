program IPAll;

{$APPTYPE CONSOLE}

uses
  Winapi.Windows, System.SysUtils, System.Classes,
  Vcl.Forms,
  IPAllCore in 'IPAllCore.pas',
  Unit1 in 'Unit1.pas' {Form1};

{$R *.res}

function GetConsoleProcessList(lpdwProcessList: PDWORD;
  dwProcessCount: DWORD): DWORD; stdcall; external 'kernel32.dll';
function GetConsoleWindow: HWND; stdcall; external 'kernel32.dll';

{ A console program that owns its console exclusively was started on its own
  (double click, shortcut, "start ipall"): show the GUI. If other processes
  (cmd.exe, powershell.exe, ...) share the console, we were invoked from a
  shell and act as a command line tool. }
function StdOutputIsRedirected: Boolean;
var
  H: THandle;
  T: DWORD;
begin
  H := GetStdHandle(STD_OUTPUT_HANDLE);
  if (H = 0) or (H = INVALID_HANDLE_VALUE) then
    Exit(False);
  T := GetFileType(H);
  Result := (T = FILE_TYPE_DISK) or (T = FILE_TYPE_PIPE);
end;

function LaunchedFromShell: Boolean;
var
  Pids: array[0..7] of DWORD;
  Count: DWORD;
begin
  Count := GetConsoleProcessList(@Pids[0], Length(Pids));
  if Count = 0 then
    Result := StdOutputIsRedirected
  else
    Result := (Count > 1) or StdOutputIsRedirected;
end;

procedure EnterGuiMode;
var
  Wnd: HWND;
  Pids: array[0..7] of DWORD;
begin
  { Drop the console this process got from Explorer so no black window stays
    behind the GUI. A console shared with a shell belongs to the user - only
    detach this process and never hide the shell window. }
  if GetConsoleProcessList(@Pids[0], Length(Pids)) <= 1 then
  begin
    Wnd := GetConsoleWindow;
    if Wnd <> 0 then
      ShowWindow(Wnd, SW_HIDE);
  end;
  FreeConsole;
end;

var
  I: Integer;
  Arg: string;
  WantGui, WantHelp, Verbose: Boolean;
  Infos: TLocalIpInfos;
begin
  WantGui := False;
  WantHelp := False;
  Verbose := False;

  for I := 1 to ParamCount do
  begin
    Arg := LowerCase(ParamStr(I));
    if (Arg = 'gui') or (Arg = '-g') or (Arg = '/g') or (Arg = '--gui') then
      WantGui := True
    else if (Arg = '-h') or (Arg = '/h') or (Arg = '/?') or (Arg = '--help') then
      WantHelp := True
    else if (Arg = '-v') or (Arg = '--verbose') then
      Verbose := True
    else
    begin
      WriteLn('Unknown option: ', ParamStr(I));
      WriteLn;
      PrintUsage;
      ExitCode := 2;
      Exit;
    end;
  end;

  if WantHelp then
  begin
    PrintUsage;
    ExitCode := 0;
    Exit;
  end;

  if WantGui or not LaunchedFromShell then
  begin
    EnterGuiMode;
    Application.Initialize;
    Application.MainFormOnTaskbar := True;
    Application.Title := 'IPAll';
    Application.CreateForm(TForm1, Form1);
    Application.Run;
  end
  else
  begin
    Infos := GetLocalIpInfos;
    if Length(Infos) = 0 then
    begin
      ExitCode := 1;
      Exit;
    end;
    Write(FormatIpList(Infos, Verbose));
    ExitCode := 0;
  end;
end.
