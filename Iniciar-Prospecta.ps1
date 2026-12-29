$ErrorActionPreference = 'Stop'
$node = Get-Command node -ErrorAction SilentlyContinue
if (-not $node) {
    Write-Host 'Instale Node.js 18 ou superior e rode este arquivo de novo.' -ForegroundColor Yellow
    Read-Host 'Pressione Enter para fechar'
    exit 1
}
Set-Location -LiteralPath $PSScriptRoot
Write-Host 'Prospecta vai abrir em http://localhost:3000' -ForegroundColor Green
Write-Host 'Mantenha esta janela aberta enquanto usar o aplicativo.'
node .\server.js
