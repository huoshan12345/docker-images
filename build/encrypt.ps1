$ErrorActionPreference = 'Stop'

$rootDir = [System.IO.Path]::GetFullPath([System.IO.Path]::Combine($PSScriptRoot, '..'))
$imagesDir = [System.IO.Path]::Combine($rootDir, 'images')
$sopsConfigPath = [System.IO.Path]::Combine($PSScriptRoot, '.sops.yaml')
$utf8NoBom = [System.Text.UTF8Encoding]::new($false)

$files = Get-ChildItem -Path $imagesDir -File -Recurse |
  Where-Object { $_.Name -match '\.decrypted\.ya?ml$' } |
  Sort-Object FullName
if (-not $files) {
  throw "No *.decrypted.yml / *.decrypted.yaml files found in $imagesDir"
}

Push-Location $rootDir
try {
  foreach ($file in $files) {
    $decryptedPath = $file.FullName
    $encryptedPath = $decryptedPath -replace '\.decrypted\.(ya?ml)$', '.encrypted.$1'
    $content = (& sops --config $sopsConfigPath -e --indent 2 --filename-override $encryptedPath $decryptedPath | Out-String) -replace "`r`n", "`n"
    if ($LASTEXITCODE -ne 0) {
      throw "Failed to encrypt $($file.FullName)"
    }
    [System.IO.File]::WriteAllText($encryptedPath, $content, $utf8NoBom)
    $relativePath = [System.IO.Path]::GetRelativePath($rootDir, $encryptedPath)
    Write-Output "Encrypted: $relativePath"
  }
} finally {
  Pop-Location
}
