param([Parameter(Mandatory=$true)][string]$PackagePath,[string]$SourceRoot='.')
$ErrorActionPreference='Stop'
Add-Type -AssemblyName System.IO.Compression.FileSystem
$package=[IO.Compression.ZipFile]::OpenRead((Resolve-Path -LiteralPath $PackagePath))
$names=@();$failures=@()
try {
  foreach($entry in $package.Entries){
    if(!$entry.Name){continue}
    $name=$entry.FullName.Replace('\','/');$names+=$name
    if($name -match '申报|HACKATHON_RESUBMISSION|(^|/)(\.git|\.mooncakes|_build|target)(/|$)|credentials|(^/|(^|/)\.\.(/|$))'){$failures+=($name+': forbidden entry')}
    $reader=[IO.StreamReader]::new($entry.Open())
    try{$content=$reader.ReadToEnd()}finally{$reader.Dispose()}
    $machinePattern='(?i)(?<![A-Za-z0-9])(?:[A-Z]:[\\/]|/'+'Users/|/'+'home/[A-Za-z0-9_-]+/)'
    if($content -match $machinePattern){$failures+=($name+': machine absolute path')}
    if($content -match 'gh[pousr]_[A-Za-z0-9]{20,}|github_pat_[A-Za-z0-9_]{25,}|-----BEGIN (RSA |EC |OPENSSH )?PRIVATE KEY-----'){$failures+=($name+': credential signature')}
    $source=Join-Path $SourceRoot $name
    if(!(Test-Path -LiteralPath $source)){$failures+=($name+': missing source')}
    else{
      $stream=$entry.Open()
      try{$hash=(Get-FileHash -InputStream $stream -Algorithm SHA256).Hash}finally{$stream.Dispose()}
      if($hash -ne (Get-FileHash -LiteralPath $source -Algorithm SHA256).Hash){$failures+=($name+': source mismatch')}
    }
  }
}finally{$package.Dispose()}
$required=@('moon.mod','README.md','LICENSE','src/atom/document.mbt','src/xmlmini/reader.mbt','src/xmlmini/budget.mbt')
$required+=@('src/rss/parser.mbt','src/rss/podcast.mbt','src/jsonfeed/parse.mbt','src/xmlmini/diagnostic.mbt','src/output/json.mbt','playground/bridge/main.mbt','playground/bridge/moon.pkg','playground/web/index.html','playground/web/app.js','scripts/build-playground.mjs','scripts/verify-playground.mjs','december_namespace_test.mbt','december_jsonfeed_test.mbt','december_atom_test.mbt')
foreach($example in @('basic','jsonfeed','rss','atom_feed','atom','errors')){$required+=('examples/'+$example+'/main.mbt')}
foreach($name in $required){if($name -notin $names){$failures+=($name+': required file absent')}}
[pscustomobject]@{Files=$names.Count;SHA256=(Get-FileHash -LiteralPath $PackagePath -Algorithm SHA256).Hash;Failures=$failures}|ConvertTo-Json -Depth 3
if($failures.Count -gt 0){throw 'Release package audit failed'}
