@echo off
setlocal
pushd "%~dp0" || exit /b 1
powershell.exe -NoProfile -Command "$ErrorActionPreference='Stop'; $iso='Nitin-OS.iso'; $rows=Get-Content SHA256SUMS-ISO; if ($rows[0] -notmatch '^([a-f0-9]{64})  Nitin-OS\.iso$'){throw 'Invalid manifest'}; $expected=$Matches[1]; $tmp=[IO.Path]::GetRandomFileName(); $out=[IO.File]::OpenWrite($tmp); try {try {for ($i=1; $i -lt $rows.Count; $i++){ $part=$iso+('.part{0:D3}' -f ($i-1)); if ($rows[$i] -ne ((Get-FileHash $part -Algorithm SHA256).Hash+'  '+$part)){throw ('Bad part '+$part)}; $infile=[IO.File]::OpenRead($part); try {$infile.CopyTo($out)} finally {$infile.Dispose()} }} finally {$out.Dispose()}; if ((Get-FileHash $tmp -Algorithm SHA256).Hash -ne $expected){throw 'ISO verification failed'}; [IO.File]::Move($tmp,$iso); echo 'Nitin OS verified successfully'} finally {if(Test-Path $tmp){Remove-Item $tmp}}"
set result=%errorlevel%
popd
if not defined CI pause
exit /b %result%
