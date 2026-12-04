$ErrorActionPreference = 'Stop'

$rootDir = [System.IO.Path]::GetFullPath([System.IO.Path]::Combine($PSScriptRoot, '..'))
$imagesDir = [System.IO.Path]::Combine($rootDir, 'images')
$utf8NoBom = [System.Text.UTF8Encoding]::new($false)

$files = Get-ChildItem -Path $imagesDir -File -Recurse |
  Where-Object { $_.Name -match '\.encrypted\.ya?ml$' } |
  Sort-Object FullName
if (-not $files) {
  throw "No *.encrypted.yml / *.encrypted.yaml files found in $imagesDir"
}

Push-Location $rootDir
try {
  foreach ($file in $files) {
    $encryptedPath = $file.FullName
    $decryptedPath = $encryptedPath -replace '\.encrypted\.(ya?ml)$', '.decrypted.$1'
    $content = (& sops -d --indent 2 $encryptedPath | Out-String) -replace "`r`n", "`n"
    if ($LASTEXITCODE -ne 0) {
      throw "Failed to decrypt $($file.FullName)"
    }
    [System.IO.File]::WriteAllText($decryptedPath, $content, $utf8NoBom)
    $relativePath = [System.IO.Path]::GetRelativePath($rootDir, $decryptedPath)
    Write-Output "Decrypted: $relativePath"
  }
} finally {
  Pop-Location
}
