
$ScriptRoot = Split-Path -Parent $PSScriptRoot

Push-Location $ScriptRoot

try {
  & sops -e --output "settings.enc.env" "settings.env"
}
finally {
  Pop-Location
}