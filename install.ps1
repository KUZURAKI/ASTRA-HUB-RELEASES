param(
  [string]$Modules = $env:ASTRA_MODULES,
  [string]$Source
)

$ErrorActionPreference = "Stop"
$ProgressPreference = "SilentlyContinue"
[Net.ServicePointManager]::SecurityProtocol = [Net.ServicePointManager]::SecurityProtocol -bor [Net.SecurityProtocolType]::Tls12

$Ids = @($Modules -split '[,+\s]+' | Where-Object { $_ } | ForEach-Object {
  if ($_ -ceq 'codex') { 'agent' } else { $_ }
} | Sort-Object -Unique -CaseSensitive)
if (@($Ids | Where-Object { $_ -cnotmatch '^[a-z][a-z0-9]*$' }).Count) {
  throw "Укажите идентификаторы модулей через запятую."
}
$Slug = if ($Ids -ccontains "full") { "full" } elseif ($Ids.Count) { $Ids -join "-" } else { "base" }
$Asset = "ASTRA-HUB-$Slug-windows-setup.exe"
$TemporaryDirectory = Join-Path $env:TEMP ("astra-install-" + [guid]::NewGuid().ToString("N"))
$Installer = Join-Path $TemporaryDirectory $Asset
$PreviousProduct = "CODIX HUB"
$PreviousExecutable = "codix-hub.exe"
$RegistryRoot = 'HKCU:\Software\Microsoft\Windows\CurrentVersion\Uninstall'
function Get-InstallDir {
  foreach ($Product in @("ASTRA HUB", $PreviousProduct)) {
    $Entry = Get-ItemProperty (Join-Path $RegistryRoot $Product) -ErrorAction SilentlyContinue
    if ($Entry.InstallLocation) {
      $Directory = $Entry.InstallLocation.Trim('"')
      if ((Test-Path -LiteralPath (Join-Path $Directory "ASTRA-HUB.exe")) -or
          (Test-Path -LiteralPath (Join-Path $Directory $PreviousExecutable))) {
        return $Directory
      }
    }
  }
  return (Join-Path $env:LOCALAPPDATA "ASTRA HUB")
}
$InstallDir = Get-InstallDir

New-Item -ItemType Directory -Path $TemporaryDirectory | Out-Null
try {
  if ($Source) {
    Push-Location (Join-Path $Source "client")
    try {
      if (!(Test-Path "node_modules/.bin/tauri.cmd")) {
        & npm.cmd ci
        if ($LASTEXITCODE -ne 0) { throw "npm ci завершился с кодом $LASTEXITCODE" }
      }
      & npm.cmd run installer -- "--modules=$Modules" "--output=$TemporaryDirectory"
      if ($LASTEXITCODE -ne 0) { throw "Сборка завершилась с кодом $LASTEXITCODE" }
    } finally {
      Pop-Location
    }
  } else {
    $BaseUrl = if ($env:ASTRA_RELEASE_DOWNLOAD_URL) { $env:ASTRA_RELEASE_DOWNLOAD_URL } else { "https://github.com/KUZURAKI/ASTRA-HUB-RELEASES/releases/latest/download" }
    if ($BaseUrl -notlike 'https://*') {
      $Config = Join-Path $PSScriptRoot '../client/.env'
      if (!(Test-Path -LiteralPath $Config)) { throw "Не задан ASTRA_RELEASE_DOWNLOAD_URL" }
      $BaseUrl = (Get-Content -LiteralPath $Config | Where-Object { $_ -like 'ASTRA_RELEASE_DOWNLOAD_URL=*' } | Select-Object -First 1) -replace '^ASTRA_RELEASE_DOWNLOAD_URL=', ''
    }
    $Url = "$($BaseUrl.TrimEnd('/'))/$Asset"
    Write-Host "Скачиваю $Asset..."
    try {
      Invoke-WebRequest -Uri $Url -OutFile $Installer -UseBasicParsing
    } catch {
      throw "Не удалось скачать $Asset. Доступные наборы перечислены в README релиза. Для своего набора укажите -Source ПУТЬ. $($_.Exception.Message)"
    }
  }

  Get-Process |
    Where-Object { $_.Path -and $_.Path.StartsWith("$InstallDir\", [StringComparison]::OrdinalIgnoreCase) } |
    Stop-Process -Force

  Write-Host "Устанавливаю..."
  $Result = Start-Process -FilePath $Installer -ArgumentList "/S" -Wait -PassThru
  if ($Result.ExitCode -ne 0) {
    throw "Установщик завершился с кодом $($Result.ExitCode)"
  }
} finally {
  Remove-Item -LiteralPath $TemporaryDirectory -Recurse -Force
}

$InstallDir = Get-InstallDir
$App = Join-Path $InstallDir "ASTRA-HUB.exe"

Write-Host "ASTRA HUB установлен"
if (Test-Path -LiteralPath $App) {
  Start-Process -FilePath $App
}
