# Empaqueta la versión de Windows recién compilada en
# %USERPROFILE%\.caserito-libre\versiones\<versión>\windows\:
#   - Caserito-Windows-<versión>.zip : la carpeta del programa + LEEME.txt
#   - simbolos\                       : para leer los errores (va ofuscado)
#   - SHA256.txt                      : huella del .zip para comprobar copias
# No sobrescribe: si ya existe, sube la versión en pubspec.yaml.
# Uso (después de: flutter build windows --release --obfuscate
#      --split-debug-info=simbolos/windows):
#   powershell -ExecutionPolicy Bypass -File tool\guardar_windows.ps1

$ErrorActionPreference = 'Stop'
$proyecto = Split-Path $PSScriptRoot -Parent

$linea = Select-String -Path (Join-Path $proyecto 'pubspec.yaml') -Pattern '^version:\s*(\S+)' | Select-Object -First 1
if (-not $linea) { throw 'No encontré la línea "version:" en pubspec.yaml.' }
$version = $linea.Matches[0].Groups[1].Value
$corta = $version.Split('+')[0]

$release = Join-Path $proyecto 'build\windows\x64\runner\Release'
$simbolos = Join-Path $proyecto 'simbolos\windows'
if (-not (Test-Path (Join-Path $release 'caserito.exe'))) { throw 'Falta caserito.exe. Compila primero la versión de Windows.' }
if (-not (Test-Path $simbolos)) { throw 'Falta simbolos\windows. Compila con --split-debug-info=simbolos/windows.' }

$destino = Join-Path $env:USERPROFILE ".caserito-libre\versiones\$version\windows"
if (Test-Path $destino) { throw "La versión de Windows $version ya está guardada en $destino." }
New-Item -ItemType Directory -Path $destino | Out-Null

# Carpeta temporal con el programa y las instrucciones.
$tmp = Join-Path $env:TEMP "caserito-windows-$corta"
if (Test-Path $tmp) { Remove-Item -Recurse -Force $tmp }
$carpeta = Join-Path $tmp "Caserito"
Copy-Item $release $carpeta -Recurse

$leeme = @"
CASERITO $corta para Windows (10 u 11)
=====================================

Cómo instalarlo
1. Descomprime este .zip en una carpeta, por ejemplo en Documentos.
2. Entra a la carpeta Caserito y abre caserito.exe.
3. Si Windows muestra "Windows protegió tu PC", toca
   "Más información" y luego "Ejecutar de todas formas".
   Aparece porque la app no tiene una firma digital de Windows.
4. Para tenerlo a mano: clic derecho en caserito.exe,
   "Mostrar más opciones", "Enviar a", "Escritorio (crear acceso directo)".

Tus datos
- Se guardan solo en esta computadora, en
  %APPDATA%\pe.caserito.libre\Caserito
- Haz respaldos desde Más, en Respaldos, y guárdalos fuera de la laptop.

Descarga oficial
https://github.com/LuisSiguasTrillo584/Caserito-Libre/releases
Descárgalo solo de ahí y comprueba su huella SHA-256.

(c) 2026 Luis Enrique Siguas Trillo. Todos los derechos reservados.
"@
# Con BOM para que el Bloc de notas muestre bien las tildes.
[System.IO.File]::WriteAllText((Join-Path $carpeta 'LEEME.txt'), $leeme, (New-Object System.Text.UTF8Encoding $true))

$zip = Join-Path $destino "Caserito-Windows-$corta.zip"
Compress-Archive -Path $carpeta -DestinationPath $zip
Copy-Item $simbolos (Join-Path $destino 'simbolos') -Recurse
Remove-Item -Recurse -Force $tmp

$hash = (Get-FileHash $zip -Algorithm SHA256).Hash.ToLower()
"$hash  Caserito-Windows-$corta.zip (Caserito $version)" | Set-Content (Join-Path $destino 'SHA256.txt') -Encoding utf8

Write-Host "Windows $version guardada en $destino"
Write-Host "SHA-256 del zip: $hash"
