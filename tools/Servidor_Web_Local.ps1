$ErrorActionPreference = 'Stop'

# Servidor HTTP local simples para testar a exportacao Web do Godot.
# Escuta somente em 127.0.0.1: o jogo nao fica exposto na rede local.
$projectRoot = Split-Path -Parent $PSScriptRoot
$webRoot = Join-Path $projectRoot 'build\web'
$indexPath = Join-Path $webRoot 'index.html'

if (-not (Test-Path -LiteralPath $indexPath -PathType Leaf)) {
    Write-Host ''
    Write-Host 'ERRO: nao encontrei build\web\index.html.' -ForegroundColor Red
    Write-Host 'Primeiro execute EXPORTAR_WEB.bat e aguarde a exportacao terminar.' -ForegroundColor Yellow
    exit 1
}

$webRootFull = [System.IO.Path]::GetFullPath($webRoot)
$rootPrefix = $webRootFull.TrimEnd([System.IO.Path]::DirectorySeparatorChar) + [System.IO.Path]::DirectorySeparatorChar
$listener = $null
$selectedPort = 0

foreach ($candidatePort in @(8000, 8001, 8080, 8888, 9000)) {
    try {
        $candidate = [System.Net.Sockets.TcpListener]::new([System.Net.IPAddress]::Loopback, [int]$candidatePort)
        $candidate.Start()
        $listener = $candidate
        $selectedPort = [int]$candidatePort
        break
    }
    catch {
        if ($candidate) {
            try { $candidate.Stop() } catch {}
        }
        $candidate = $null
    }
}

if ($null -eq $listener) {
    Write-Host 'ERRO: nao consegui abrir uma porta local (8000, 8001, 8080, 8888 ou 9000).' -ForegroundColor Red
    Write-Host 'Feche outros servidores locais e tente novamente.' -ForegroundColor Yellow
    exit 1
}

$url = "http://127.0.0.1:$selectedPort/"
Write-Host ''
Write-Host 'FORTALEZA DOS SELOS - TESTE WEB LOCAL' -ForegroundColor Cyan
Write-Host "Pasta servida: $webRootFull"
Write-Host "Endereco:      $url" -ForegroundColor Green
Write-Host 'Deixe esta janela aberta enquanto joga.' -ForegroundColor Yellow
Write-Host 'Para encerrar o servidor, pressione Ctrl+C nesta janela.'
Write-Host ''

try {
    Start-Process $url
    while ($listener) {
        $client = $null
        $reader = $null
        try {
            $client = $listener.AcceptTcpClient()
            $stream = $client.GetStream()
            $reader = [System.IO.StreamReader]::new($stream, [System.Text.Encoding]::ASCII, $false, 4096, $true)
            $requestLine = $reader.ReadLine()

            if ([string]::IsNullOrWhiteSpace($requestLine)) {
                continue
            }

            $parts = $requestLine.Split(' ')
            if ($parts.Length -lt 2) {
                continue
            }
            $method = $parts[0].ToUpperInvariant()
            $target = $parts[1]

            # Consome os cabecalhos HTTP antes de responder.
            while ($true) {
                $headerLine = $reader.ReadLine()
                if ($null -eq $headerLine -or $headerLine.Length -eq 0) { break }
            }

            if ($method -ne 'GET' -and $method -ne 'HEAD') {
                $body = [System.Text.Encoding]::UTF8.GetBytes('Metodo nao suportado.')
                $status = '405 Method Not Allowed'
                $mime = 'text/plain; charset=utf-8'
            }
            else {
                try {
                    $requestUri = [System.Uri]::new("http://127.0.0.1:$selectedPort$target")
                    $relative = [System.Uri]::UnescapeDataString($requestUri.AbsolutePath.TrimStart('/'))
                    if ([string]::IsNullOrWhiteSpace($relative)) { $relative = 'index.html' }
                    $relative = $relative.Replace('/', [System.IO.Path]::DirectorySeparatorChar)
                    $filePath = [System.IO.Path]::GetFullPath((Join-Path $webRootFull $relative))

                    if (-not $filePath.StartsWith($rootPrefix, [System.StringComparison]::OrdinalIgnoreCase) -and $filePath -ne $indexPath) {
                        throw 'Caminho fora da pasta publicada.'
                    }
                    if (Test-Path -LiteralPath $filePath -PathType Container) {
                        $filePath = Join-Path $filePath 'index.html'
                    }
                    if (-not (Test-Path -LiteralPath $filePath -PathType Leaf)) {
                        $body = [System.Text.Encoding]::UTF8.GetBytes('Arquivo nao encontrado: ' + $requestUri.AbsolutePath)
                        $status = '404 Not Found'
                        $mime = 'text/plain; charset=utf-8'
                    }
                    else {
                        $body = [System.IO.File]::ReadAllBytes($filePath)
                        $status = '200 OK'
                        $extension = [System.IO.Path]::GetExtension($filePath).ToLowerInvariant()
                        switch ($extension) {
                            '.html' { $mime = 'text/html; charset=utf-8' }
                            '.js'   { $mime = 'application/javascript; charset=utf-8' }
                            '.mjs'  { $mime = 'application/javascript; charset=utf-8' }
                            '.wasm' { $mime = 'application/wasm' }
                            '.pck'  { $mime = 'application/octet-stream' }
                            '.json' { $mime = 'application/json; charset=utf-8' }
                            '.css'  { $mime = 'text/css; charset=utf-8' }
                            '.svg'  { $mime = 'image/svg+xml' }
                            '.png'  { $mime = 'image/png' }
                            '.jpg'  { $mime = 'image/jpeg' }
                            '.jpeg' { $mime = 'image/jpeg' }
                            '.webp' { $mime = 'image/webp' }
                            '.ogg'  { $mime = 'audio/ogg' }
                            '.mp3'  { $mime = 'audio/mpeg' }
                            '.wav'  { $mime = 'audio/wav' }
                            '.ico'  { $mime = 'image/x-icon' }
                            '.woff' { $mime = 'font/woff' }
                            '.woff2'{ $mime = 'font/woff2' }
                            default { $mime = 'application/octet-stream' }
                        }
                    }
                }
                catch {
                    $body = [System.Text.Encoding]::UTF8.GetBytes('Requisicao invalida ou bloqueada.')
                    $status = '403 Forbidden'
                    $mime = 'text/plain; charset=utf-8'
                }
            }

            $headers = "HTTP/1.1 $status`r`nContent-Type: $mime`r`nContent-Length: $($body.Length)`r`nConnection: close`r`nCache-Control: no-cache`r`nX-Content-Type-Options: nosniff`r`n`r`n"
            $headerBytes = [System.Text.Encoding]::ASCII.GetBytes($headers)
            $stream.Write($headerBytes, 0, $headerBytes.Length)
            if ($method -ne 'HEAD' -and $body.Length -gt 0) {
                $stream.Write($body, 0, $body.Length)
            }
            $stream.Flush()
            if ($status -like '200*') {
                Write-Host ("200 {0}" -f $target)
            }
            else {
                Write-Host ("{0} {1}" -f $status, $target) -ForegroundColor Yellow
            }
        }
        catch {
            # Fecha a conexao que o navegador interrompeu; mantem o servidor ativo.
        }
        finally {
            if ($reader) { $reader.Dispose() }
            if ($client) { $client.Close() }
        }
    }
}
finally {
    if ($listener) { $listener.Stop() }
    Write-Host 'Servidor local encerrado.'
}
