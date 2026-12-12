# Guarda la versión final recién compilada en %USERPROFILE%\.caserito-libre\versiones\<versión>:
#   - app-release.apk : el archivo exacto que compartes
#   - simbolos\       : para leer los errores de esa versión (el código va ofuscado)
#   - SHA256.txt      : huella del APK, para comprobar que una copia no fue cambiada
# No sobrescribe una versión ya guardada: si cambias algo, sube la versión en pubspec.yaml.
# Uso (desde la carpeta del proyecto, después de compilar):
#   powershell -ExecutionPolicy Bypass -File tool\guardar_version.ps1

$ErrorActionPreference = 'Stop'
$proyecto = Split-Path $PSScriptRoot -Parent

$linea = Select-String -Path (Join-Path $proyecto 'pubspec.yaml') -Pattern '^version:\s*(\S+)' | Select-Object -First 1
if (-not $linea) { throw 'No encontré la línea "version:" en pubspec.yaml.' }
$version = $linea.Matches[0].Groups[1].Value

$apk = Join-Path $proyecto 'build\app\outputs\flutter-apk\app-release.apk'
$simbolos = Join-Path $proyecto 'simbolos\android'
if (-not (Test-Path $apk)) { throw 'Falta el APK. Compila primero la versión final.' }
if (-not (Test-Path $simbolos)) { throw 'Falta la carpeta simbolos\android. Compila con --split-debug-info=simbolos/android.' }

# El APK debe ser más nuevo que los símbolos de la misma compilación (no uno viejo).
$apkFecha = (Get-Item $apk).LastWriteTime
$simFecha = (Get-ChildItem $simbolos -File | Measure-Object LastWriteTime -Maximum).Maximum
if ([math]::Abs(($apkFecha - $simFecha).TotalMinutes) -gt 30) {
  throw 'El APK y los símbolos no parecen de la misma compilación. Vuelve a compilar.'
}

$destino = Join-Path $env:USERPROFILE ".caserito-libre\versiones\$version"
if (Test-Path $destino) { throw "La versión $version ya está guardada en $destino. Sube la versión en pubspec.yaml." }

New-Item -ItemType Directory -Path $destino | Out-Null
Copy-Item $apk (Join-Path $destino 'app-release.apk')
Copy-Item $simbolos (Join-Path $destino 'simbolos') -Recurse
$hash = (Get-FileHash $apk -Algorithm SHA256).Hash.ToLower()
"$hash  app-release.apk (Caserito $version)" | Set-Content (Join-Path $destino 'SHA256.txt') -Encoding utf8

Write-Host "Versión $version guardada en $destino"
Write-Host "SHA-256 del APK: $hash"
Write-Host "Respalda esta carpeta en tu Drive."
