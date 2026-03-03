{$APPTYPE CONSOLE}

uses

  Windows;

const

  title = 'Disk Imagery v1.02 - Copyright (c) SSG 2001 - http://ssg.sourtimes.org'#13#10;

  usage = 'Usage: di [options] [drive] output_file'#13#10+
          #13#10+
          'Options:'#13#10+
          #13#10+
          '  -w  Allow writes to disk during getting image. May cause the image'#13#10+
          '      to be inconsistent. Might be needed to get hard disk images.'#13#10+
          '  -n  No progress (show no progress indicator) (a bit faster)'#13#10+
          '  -d  Do not try to determine disk size (enables -n)'#13#10+
          '      (required for Win32 devices)'#13#10+
          '  -o  Turn off overlapped I/O. (Might be required for Win9x)'#13#10+
          '  -p  Prompt on read errors for retry options'#13#10+
          '  -i  Ignore read errors (disables -p and -d)'#13#10+
          '  -h or -? Show this help screen'#13#10+
          #13#10+
          'If drive is not specified, A: is assumed'#13#10+
          #13#10+
          'You can specify Win32 device names like PhysicalDrive0, Tape0'#13#10+
          'as well as standard drive letters';

procedure abort(s:string);
begin
  writeln(s);
  halt(1);
end;

const

  idealBufferSize = 1024*18; // single track of a 1.44 floppy

var
  inf,outf:string;
  I,O:THandle;
  buf:array[1..idealBufferSize] of byte;
  bufsize,readsize:integer;
  p,size:Int64;
  T:TOverlapped;
  f:Single;
  i1,i2,i3:Int64;
  sizeunit:string;

const
  noProgress:boolean=false;
  dontCheckSize:boolean=false;
  promptErrors:boolean=false;
  allowWrite:boolean=false;
  ignoreErrors:boolean=false;
  noOverlapped:boolean=false;

  procedure parseParams;
  var
    n:integer;
    s:string;
  begin
    inf := '';
    for n:=1 to ParamCount do begin
      s := ParamStr(n);
      if s[1] in ['-','/'] then begin
        if length(s) > 1 then begin
          case s[2] of
            'w' : allowWrite := true;
            'n' : noProgress := true;
            'd' : dontCheckSize := true;
            'p' : promptErrors := true;
            'i' : begin
              ignoreErrors := true;
              promptErrors := false;
            end;
            'o' : noOverlapped := true;
            'h','?' : abort(usage);
          else
            abort('unrecognized option: '+s);
          end; {case}
        end else abort('invalid option specified');
      end else begin
        if n = ParamCount then
          outf := s
        else
          inf := s;
      end;
    end;
    if outf = '' then abort(usage);
    if inf = '' then inf := 'A:';
  end;

  procedure checkSize;
  begin
    if not dontCheckSize then begin
      if not GetDiskFreeSpaceEx(PChar(inf),i1,i2,@i3) then abort('failed (no disk?)');
      size := i2+i3;
      f := size/(1024*1024);
      if size >= 1024*1024*1024 then begin
        f := f/1024;
        sizeunit := 'G';
      end else sizeunit := 'M';
      write(f-0.01:0:2,sizeunit+'...');
    end else size := 0;
  end;

  procedure openin;
  begin
    I := CreateFile(PChar('\\.\'+inf),GENERIC_READ,FILE_SHARE_READ or (byte(allowWrite)*(FILE_SHARE_WRITE or FILE_SHARE_DELETE)),NIL,
      OPEN_EXISTING,0,0);

    if I = INVALID_HANDLE_VALUE then abort('couldn''t open device');
  end;

  procedure openout;
  begin
    if noOverlapped then
      O := CreateFile(PChar(outf),GENERIC_WRITE,FILE_SHARE_READ,NIL,CREATE_ALWAYS,0,0)
    else
      O := CreateFile(PChar(outf),GENERIC_WRITE,FILE_SHARE_READ,NIL,CREATE_ALWAYS,FILE_FLAG_OVERLAPPED,0);

    if O = INVALID_HANDLE_VALUE then abort('couldn''t create "'+outf+'"');
  end;

begin
  writeln(title);
  parseParams;

  write('reading...');

  if not promptErrors then SetErrorMode(SEM_FAILCRITICALERRORS)
                      else SetErrorMode(0);

  checkSize;
  openin;
  openout;

  p := 0;
  FillChar(T,SizeOf(T),0);
  repeat
    if not ReadFile(I,buf,idealBufferSize,Cardinal(readsize),NIL) then begin
      if not ignoreErrors then
        abort('read error')
      else
        if size > 0 then begin
          readsize := size-p;
          if readsize > idealBufferSize then readsize := idealBufferSize;
          SetFilePointer(I,readsize,NIL,FILE_CURRENT);
        end;
    end;
    T.Offset := p;
    T.OffsetHigh := (p shr 32);
    inc(p,readsize);
    WriteFile(O,buf,readsize,Cardinal(bufsize),@T);

    if (size > 0) and (not noProgress) then begin
      Str((p*100) div size,inf);
      write(inf+'%'+StringOfChar(#8,length(inf)+1));
    end;
  until readsize < idealBufferSize;

  CloseHandle(I);
  CloseHandle(O);

  writeln('done');
end.
