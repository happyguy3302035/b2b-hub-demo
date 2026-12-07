param(
    [Parameter(Mandatory = $true)]
    [string]$Domain,              # 可以係 yourdomain.com，或者完整 https:// URL
    [int]$Requests = 2000,
    [int]$Concurrency = 50
)

# 自動抽取網域名（容許輸入完整 URL）
if ($Domain -match '://') { $Domain = ([uri]$Domain).Host }
$Domain = $Domain.Trim().TrimEnd('/')
$base = "https://$Domain"

Write-Host "`n=== 0. 目標 ===" -ForegroundColor Cyan
$base

Write-Host "`n=== 1. DNS ===" -ForegroundColor Cyan
Clear-DnsClientCache
Resolve-DnsName -Name $Domain -Type A -ErrorAction SilentlyContinue | Format-Table Name, IPAddress -AutoSize
Resolve-DnsName -Name "www.$Domain" -Type A -ErrorAction SilentlyContinue | Format-Table Name, IPAddress -AutoSize
Resolve-DnsName -Name $Domain -Type NS -ErrorAction SilentlyContinue | Format-Table Name, NameHost -AutoSize

Write-Host "`n=== 2. HTTPS 與 Redirect ===" -ForegroundColor Cyan
curl.exe -sI $base | Select-String -Pattern '^HTTP|^server:'
curl.exe -sI "http://$Domain" | Select-String -Pattern '^HTTP|^location:'

Write-Host "`n=== 3. SSL 證書 ===" -ForegroundColor Cyan
$tcp = [System.Net.Sockets.TcpClient]::new($Domain, 443)
try {
    # 唔加自訂 callback，讓系統正常驗證證書，有問題會直接拋錯
    $ssl = [System.Net.Security.SslStream]::new($tcp.GetStream(), $false)
    $ssl.AuthenticateAsClient($Domain)
    $cert = [System.Security.Cryptography.X509Certificates.X509Certificate2]::new($ssl.RemoteCertificate)
    "Issuer : $($cert.Issuer)"
    "Subject: $($cert.Subject)"
    "Expires: $($cert.NotAfter)"
    $ssl.Dispose()
} finally {
    $tcp.Dispose()
}

Write-Host "`n=== 4. SEO / OG（原始 HTML）===" -ForegroundColor Cyan
$html = (Invoke-WebRequest -Uri $base -UseBasicParsing).Content
$html -split "`n" | Select-String -Pattern '<title|name="description"|og:|twitter:|rel="icon"|rel="shortcut icon"'

Write-Host "`n=== 5. robots.txt / sitemap.xml ===" -ForegroundColor Cyan
foreach ($p in '/robots.txt', '/sitemap.xml') {
    try {
        $r = Invoke-WebRequest -Uri ($base + $p) -UseBasicParsing
        "$p -> $($r.StatusCode)"
    } catch {
        "$p -> 失敗: $($_.Exception.Message)"
    }
}

Write-Host "`n=== 6. 安全標頭 ===" -ForegroundColor Cyan
$h = (Invoke-WebRequest -Uri $base -UseBasicParsing).Headers
$wanted = 'strict-transport-security', 'x-content-type-options', 'x-frame-options', 'referrer-policy', 'content-security-policy'
foreach ($name in $wanted) {
    # Header 名稱大小寫不敏感
    $key = $h.Keys | Where-Object { $_ -ieq $name } | Select-Object -First 1
    $value = if ($key) { ($h[$key] -join ', ') } else { '(缺)' }
    '{0,-28} {1}' -f $name, $value
}

Write-Host "`n=== 7. 簡單壓力測試（需要 PowerShell 7）===" -ForegroundColor Cyan
if ($PSVersionTable.PSVersion.Major -lt 7) {
    Write-Host "略過：目前係 Windows PowerShell $($PSVersionTable.PSVersion)，請用 pwsh 執行。" -ForegroundColor Yellow
} else {
    $sw = [System.Diagnostics.Stopwatch]::StartNew()
    $results = 1..$Requests | ForEach-Object -Parallel {
        $t = [System.Diagnostics.Stopwatch]::StartNew()
        try {
            $code = [int](Invoke-WebRequest -Uri $using:base -UseBasicParsing -TimeoutSec 15).StatusCode
        } catch {
            $code = if ($_.Exception.Response) { [int]$_.Exception.Response.StatusCode } else { 0 }
        }
        [pscustomobject]@{ Code = $code; Ms = $t.Elapsed.TotalMilliseconds }
    } -ThrottleLimit $Concurrency

    $sorted = $results.Ms | Sort-Object
    $p95 = $sorted[[math]::Max(0, [math]::Floor($sorted.Count * 0.95) - 1)]

    $results | Group-Object Code | Select-Object @{n='狀態碼';e={$_.Name}}, Count | Format-Table -AutoSize
    "總耗時: $([math]::Round($sw.Elapsed.TotalSeconds, 1)) 秒"
    "p95 延遲: $([math]::Round($p95)) ms"
}