$ErrorActionPreference = 'Stop'
$projectRoot = Split-Path -Parent $PSScriptRoot
$sdkLine = Get-Content -LiteralPath (Join-Path $projectRoot 'android/local.properties') |
  Where-Object { $_.StartsWith('flutter.sdk=') } | Select-Object -First 1
if (-not $sdkLine) { throw 'Set flutter.sdk in android/local.properties first.' }
$sdkRoot = $sdkLine.Substring('flutter.sdk='.Length).Replace('\\', '\').Replace('\:', ':')
$flutterCommand = Join-Path $sdkRoot 'bin/flutter.bat'
if (-not (Test-Path -LiteralPath $flutterCommand)) { throw "Flutter was not found at $flutterCommand" }
$priorWindowsFlag = $env:FLUTTER_WINDOWS
$priorLinuxFlag = $env:FLUTTER_LINUX
Push-Location $projectRoot
try {
  $env:FLUTTER_WINDOWS = 'false'
  $env:FLUTTER_LINUX = 'false'
  & $flutterCommand pub get
  if ($LASTEXITCODE -ne 0) { throw "Flutter dependency setup failed with exit code $LASTEXITCODE" }
}
finally {
  $env:FLUTTER_WINDOWS = $priorWindowsFlag
  $env:FLUTTER_LINUX = $priorLinuxFlag
  Pop-Location
}
