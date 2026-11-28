unit IPAllCore;

interface

uses
  Winapi.Windows, System.SysUtils, System.Classes, Winapi.IpHlpApi, Winapi.IpTypes;

type
  TLocalIpInfo = record
    Adapter: string;
    Address: string;
  end;

  TLocalIpInfos = TArray<TLocalIpInfo>;

{ Enumerates every IPv4 address of every network adapter, followed by the
  loopback address. Duplicate addresses are returned only once. }
function GetLocalIpInfos: TLocalIpInfos;

{ One item per line. With AWithAdapter the adapter description is prepended. }
function FormatIpList(const Infos: TLocalIpInfos; AWithAdapter: Boolean): string;

function LocalComputerName: string;

procedure PrintUsage;

implementation

const
  AdapterColumnWidth = 46;

function LocalComputerName: string;
var
  Buf: array[0..MAX_COMPUTERNAME_LENGTH] of Char;
  Size: DWORD;
begin
  Size := Length(Buf);
  if GetComputerName(Buf, Size) then
    Result := Buf
  else
    Result := '';
end;

function GetLocalIpInfos: TLocalIpInfos;
var
  BufLen: ULONG;
  Ret: DWORD;
  Buf: PIP_ADAPTER_INFO;
  Adapter: PIP_ADAPTER_INFO;
  Addr: PIP_ADDR_STRING;
  Seen: TStringList;
  Ip, Desc: string;

  procedure Add(const AAdapter, AIp: string);
  begin
    if (AIp = '') or (AIp = '0.0.0.0') then
      Exit;
    if Seen.IndexOf(AIp) >= 0 then
      Exit;
    Seen.Add(AIp);
    SetLength(Result, Length(Result) + 1);
    Result[High(Result)].Adapter := AAdapter;
    Result[High(Result)].Address := AIp;
  end;

begin
  SetLength(Result, 0);
  Seen := TStringList.Create;
  try
    Seen.CaseSensitive := False;
    BufLen := 0;
    GetAdaptersInfo(nil, BufLen);
    if BufLen > 0 then
    begin
      Buf := PIP_ADAPTER_INFO(AllocMem(BufLen));
      try
        Ret := GetAdaptersInfo(Buf, BufLen);
        if Ret = ERROR_SUCCESS then
        begin
          Adapter := Buf;
          while Adapter <> nil do
          begin
            Desc := string(AnsiString(PAnsiChar(@Adapter.Description)));
            Addr := @Adapter.IpAddressList;
            while Addr <> nil do
            begin
              Ip := string(AnsiString(PAnsiChar(@Addr.IpAddress)));
              Add(Desc, Ip);
              Addr := Addr.Next;
            end;
            Adapter := Adapter.Next;
          end;
        end;
      finally
        FreeMem(Buf);
      end;
    end;
    Add('Loopback', '127.0.0.1');
  finally
    Seen.Free;
  end;
end;

function FormatIpList(const Infos: TLocalIpInfos; AWithAdapter: Boolean): string;
var
  I: Integer;
  L: TStringList;
begin
  L := TStringList.Create;
  try
    for I := 0 to High(Infos) do
    begin
      if AWithAdapter then
        L.Add(Infos[I].Adapter.PadRight(AdapterColumnWidth) + '  ' + Infos[I].Address)
      else
        L.Add(Infos[I].Address);
    end;
    Result := L.Text;
  finally
    L.Free;
  end;
end;

procedure PrintUsage;
begin
  WriteLn('IPAll - list every local IPv4 address');
  WriteLn;
  WriteLn('Usage:');
  WriteLn('  ipall            print all local IPv4 addresses');
  WriteLn('  ipall -v         print addresses together with adapter names');
  WriteLn('  ipall gui        open the GUI window');
  WriteLn('  ipall -h         show this help');
end;

end.
