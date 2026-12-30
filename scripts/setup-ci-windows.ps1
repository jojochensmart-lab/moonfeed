# Official pinned archives; native Expand-Archive avoids a missing runner unzip.
$ErrorActionPreference='Stop'
if (!$env:GITHUB_ACTIONS -or !$env:RUNNER_TEMP) { throw 'This installer is restricted to an ephemeral GitHub Actions runner' }
$version='1.0.0-rc3%2B59b6157b9'
$root=Join-Path $env:RUNNER_TEMP 'moonfeed-rc3'
if (Test-Path -LiteralPath $root) { throw 'Refusing to overwrite an existing toolchain' }
$binary=Join-Path $env:RUNNER_TEMP 'moonfeed-rc3-compiler.zip'
$core=Join-Path $env:RUNNER_TEMP 'moonfeed-rc3-core.zip'
Invoke-WebRequest "https://cli.moonbitlang.com/binaries/$version/moonbit-windows-x86_64.zip" -OutFile $binary
Invoke-WebRequest "https://cli.moonbitlang.com/cores/core-$version.zip" -OutFile $core
if ((Get-FileHash $binary).Hash -ne '185E2D51D0E8F64FBD08B78927F5F3EF10C88B7207ADCB3771ECD3222EDAE1B2') { throw 'Compiler archive checksum mismatch' }
if ((Get-FileHash $core).Hash -ne 'C296C4CC51AD9F683C655687C7675AF5AEE628D781F499FE08B64330D9DC01FF') { throw 'Core archive checksum mismatch' }
Expand-Archive -LiteralPath $binary -DestinationPath $root
Expand-Archive -LiteralPath $core -DestinationPath (Join-Path $root 'lib')
$env:MOON_HOME=$root
$env:MOON_TOOLCHAIN_ROOT=$root
& (Join-Path $root 'bin/moonc.exe') -v
if ($LASTEXITCODE -ne 0) { exit $LASTEXITCODE }
& (Join-Path $root 'bin/moon.exe') -C (Join-Path $root 'lib/core') bundle --all --deny-warn
if ($LASTEXITCODE -ne 0) { exit $LASTEXITCODE }
"MOON_HOME=$root" | Out-File $env:GITHUB_ENV -Encoding utf8 -Append
"MOON_TOOLCHAIN_ROOT=$root" | Out-File $env:GITHUB_ENV -Encoding utf8 -Append
(Join-Path $root 'bin') | Out-File $env:GITHUB_PATH -Encoding utf8 -Append
