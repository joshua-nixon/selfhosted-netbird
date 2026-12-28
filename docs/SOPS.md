
# Create Age Key

```
New-Item -ItemType Directory -Force -Path "$env:APPDATA\sops\age"
age-keygen -o "$env:APPDATA\sops\age\keys.txt"
```

# Encrypt or decrypt settings

From the repository root, run `.\tools\encrypt.ps1` or `.\tools\decrypt.ps1`.
Both scripts use the repository's settings files and SOPS configuration.