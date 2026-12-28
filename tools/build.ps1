
$ErrorActionPreference = "Stop"
$ScriptRoot = Split-Path -Parent $PSScriptRoot

function Get-EnvFile {
  param (
    [string]$FilePath
  )

  $envVars = @{}

  Get-Content $FilePath | ForEach-Object {
    if ($_ -match '^\s*([^#][^=]+?)\s*=\s*(.*)\s*$') {
      $envVars[$matches[1]] = $matches[2].Trim('"', "'")
    }
  }

  return $envVars
}

function Write-TemplateValues {
  param (
    [string]$TemplateContent,
    [hashtable]$EnvValues
  )

  foreach ($Key in $EnvValues.Keys) {
    $Placeholder = "__${Key}__"
    if ($TemplateContent.Contains($Placeholder) -and
      [string]::IsNullOrWhiteSpace([string]$EnvValues[$Key])) {
      throw "Missing or empty .env value for template placeholder: $Key"
    }

    $TemplateContent = $TemplateContent.Replace($Placeholder, [string]$EnvValues[$Key])
  }

  $UnresolvedPlaceholder = [regex]::Match($TemplateContent, "__([A-Za-z_][A-Za-z0-9_]*)__")

  if ($UnresolvedPlaceholder.Success) {
    throw "Missing .env value for template placeholder: $($UnresolvedPlaceholder.Groups[1].Value)"
  }

  return $TemplateContent
}

function BuildFile {
  param (
    [string]$SourceFile,
    [string]$DestinationFile
  )

  $SourcePath = Join-Path $ScriptRoot $SourceFile

  if (-not (Test-Path -LiteralPath $SourcePath -PathType Leaf)) {
    throw "Build input not found: $SourcePath"
  }

  $Content = Get-Content -LiteralPath $SourcePath -Raw

  if ($SourceFile.Contains(".template")) {
    $Content = Write-TemplateValues `
      -TemplateContent $Content `
      -EnvValues $EnvValues
  }

  $OutputPath = Join-Path $OutputDir $DestinationFile
  $OutputParent = Split-Path -Parent $OutputPath

  New-Item -ItemType Directory -Path $OutputParent -Force | Out-Null

  [System.IO.File]::WriteAllText(
    $OutputPath,
    $Content,
    [System.Text.UTF8Encoding]::new($false)
  )
  
  Write-Output "Generated $OutputPath"
}

$EnvFile = Join-Path $ScriptRoot "settings.env"
$OutputDir = Join-Path $ScriptRoot "dist"
$EnvValues = Get-EnvFile -FilePath $EnvFile

$Files = @(
  @{ Source = "docker-compose.template.yaml"; Destination = "docker-compose.yaml" }
  @{ Source = "config.template.yaml"; Destination = "config.yaml" }
  @{ Source = "dashboard.template.env"; Destination = "dashboard.env" }
  @{ Source = "proxy.template.env"; Destination = "proxy.env" }
  @{ Source = "crowdsec.template.env"; Destination = "crowdsec.env" }
  @{ Source = "traefik-dynamic.yaml"; Destination = "traefik-dynamic.yaml" }
  @{ Source = "appsec.yaml"; Destination = "appsec.yaml" }
)

foreach ($File in $Files) {
  BuildFile -SourceFile $File.Source -DestinationFile $File.Destination
}