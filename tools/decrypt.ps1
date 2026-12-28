
$ScriptRoot = Split-Path -Parent $PSScriptRoot

Push-Location $ScriptRoot

try {
  & sops -d --output "settings.env" "settings.enc.env"
}
finally {
  Pop-Location
}