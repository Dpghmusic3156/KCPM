<#
.SYNOPSIS
  Automated Smoke Test for TEST-9 (Module 1: Auth, RBAC & Admin).
  Verifies Docker/Backend/Frontend availability, login for 4 demo accounts + SYSTEM_ADMIN,
  and baseline RBAC isolation (401/403). Writes actual results to smoke-checklist.md.
#>
param(
    [string]$WebUrl = "http://localhost:3000",
    [string]$BackendUrl = "http://localhost:8080",
    [string]$DemoPassword = "Demo@2026",
    [string]$AdminEmail = "admin@demo.familyconnect.vn",
    [string]$AdminPassword = "Admin@2026",
    [string]$ReportPath = (Join-Path $PSScriptRoot "smoke-checklist.md")
)

$ErrorActionPreference = "Continue"
$ApiUrl = "$BackendUrl/api/v1"
$results = @()

function Invoke-ApiRaw {
    param(
        [string]$Method,
        [string]$Url,
        $Body = $null,
        [string]$Token = $null
    )
    $headers = @{}
    if ($Token) { $headers["Authorization"] = "Bearer $Token" }
    $params = @{ Method = $Method; Uri = $Url; Headers = $headers; UseBasicParsing = $true; TimeoutSec = 15 }
    if ($null -ne $Body) {
        $params["ContentType"] = "application/json; charset=utf-8"
        $params["Body"] = [Text.Encoding]::UTF8.GetBytes(($Body | ConvertTo-Json -Depth 6 -Compress))
    }
    try {
        $resp = Invoke-WebRequest @params
        $rawText = if ($resp.RawContentStream) { [Text.Encoding]::UTF8.GetString($resp.RawContentStream.ToArray()) } else { $resp.Content }
        $json = $null
        try { $json = $rawText | ConvertFrom-Json } catch {}
        return [PSCustomObject]@{ Status = [int]$resp.StatusCode; Json = $json; Raw = $rawText; Error = $null }
    } catch {
        $status = 0
        $rawText = ""
        if ($_.Exception.Response) {
            try { $status = [int]$_.Exception.Response.StatusCode } catch {}
            try {
                $sr = New-Object System.IO.StreamReader($_.Exception.Response.GetResponseStream(), [Text.Encoding]::UTF8)
                $rawText = $sr.ReadToEnd()
                $sr.Close()
            } catch {}
        }
        $json = $null
        try { if ($rawText) { $json = $rawText | ConvertFrom-Json } } catch {}
        return [PSCustomObject]@{ Status = $status; Json = $json; Raw = $rawText; Error = $_.Exception.Message }
    }
}

function Add-Result {
    param([string]$Id, [string]$Case, [string]$Expected, [string]$Actual, [bool]$Passed)
    $statusText = if ($Passed) { "PASS" } else { "FAIL" }
    $script:results += [PSCustomObject]@{ Id=$Id; Case=$Case; Expected=$Expected; Actual=$Actual; Status=$statusText }
    $color = if ($Passed) { "Green" } else { "Red" }
    Write-Host "[$statusText] $Id - $Case | Actual: $Actual" -ForegroundColor $color
}

Write-Host "=== FamilyConnect TEST-9 Smoke Test ($ApiUrl | $WebUrl) ===" -ForegroundColor Cyan

# 1. Infrastructure health
$h = Invoke-ApiRaw -Method GET -Url "$BackendUrl/actuator/health"
$hOk = ($h.Status -eq 200) -and ($h.Json.status -eq "UP")
Add-Result "SMK-01" "Backend Actuator Health (/actuator/health)" "HTTP 200 & status=UP" "HTTP $($h.Status), status=$($h.Json.status)" $hOk

$sw = Invoke-ApiRaw -Method GET -Url "$BackendUrl/swagger-ui/index.html"
Add-Result "SMK-02" "Swagger UI (/swagger-ui/index.html)" "HTTP 200" "HTTP $($sw.Status)" ($sw.Status -eq 200)

$fe = Invoke-ApiRaw -Method GET -Url "$WebUrl/login"
Add-Result "SMK-03" "Web Frontend trang /login" "HTTP 200" "HTTP $($fe.Status)" ($fe.Status -eq 200)

# 2. Login 4 demo accounts + SYSTEM_ADMIN
$tokens = @{}
$accounts = @(
    @{ Id="SMK-04"; Key="phuc"; Email="phuc@demo.familyconnect.vn"; Pass=$DemoPassword; Label="Trưởng họ (BRANCH_ADMIN)"; ExpectStatus="APPROVED"; ExpectRole="BRANCH_ADMIN" },
    @{ Id="SMK-05"; Key="hung"; Email="hung@demo.familyconnect.vn"; Pass=$DemoPassword; Label="Trưởng chi 3 (BRANCH_ADMIN)"; ExpectStatus="APPROVED"; ExpectRole="BRANCH_ADMIN" },
    @{ Id="SMK-06"; Key="ha"; Email="ha@demo.familyconnect.vn"; Pass=$DemoPassword; Label="Thành viên đã xác minh (MEMBER)"; ExpectStatus="APPROVED"; ExpectRole="MEMBER" },
    @{ Id="SMK-07"; Key="tu"; Email="tu@demo.familyconnect.vn"; Pass=$DemoPassword; Label="Thành viên chờ duyệt (PENDING)"; ExpectStatus="PENDING"; ExpectRole="MEMBER" },
    @{ Id="SMK-08"; Key="admin"; Email=$AdminEmail; Pass=$AdminPassword; Label="Quản trị hệ thống (SYSTEM_ADMIN)"; ExpectStatus="ADMIN"; ExpectRole="SYSTEM_ADMIN" }
)

foreach ($a in $accounts) {
    $r = Invoke-ApiRaw -Method POST -Url "$ApiUrl/auth/login" -Body @{ email = $a.Email; password = $a.Pass }
    if ($r.Status -eq 200 -and $r.Json.success -eq $true -and $r.Json.data.accessToken) {
        $tokens[$a.Key] = $r.Json.data.accessToken
        $roles = ($r.Json.data.user.roles -join ",")
        $mStatus = $r.Json.data.membership.status
        $mRole = $r.Json.data.membership.role
        if ($a.ExpectStatus -eq "ADMIN") {
            $ok = $r.Json.data.user.roles -contains "SYSTEM_ADMIN"
            Add-Result $a.Id "Login $($a.Label) ($($a.Email))" "HTTP 200, roles contains SYSTEM_ADMIN" "HTTP 200, roles=[$roles]" $ok
        } else {
            $ok = ($mStatus -eq $a.ExpectStatus) -and ($mRole -eq $a.ExpectRole)
            Add-Result $a.Id "Login $($a.Label) ($($a.Email))" "HTTP 200, membership=$($a.ExpectStatus)/$($a.ExpectRole)" "HTTP 200, membership=$mStatus/$mRole, roles=[$roles]" $ok
        }
    } else {
        $code = if ($r.Json.error.code) { $r.Json.error.code } else { $r.Error }
        Add-Result $a.Id "Login $($a.Label) ($($a.Email))" "HTTP 200 + JWT token" "HTTP $($r.Status), error=$code" $false
    }
}

# 3. Negative Auth & RBAC checks
$badLogin = Invoke-ApiRaw -Method POST -Url "$ApiUrl/auth/login" -Body @{ email = "ha@demo.familyconnect.vn"; password = "WrongPassword@999" }
$badOk = ($badLogin.Status -eq 401) -and ($badLogin.Json.error.code -eq "AUTH_001")
Add-Result "SMK-09" "Đăng nhập sai mật khẩu (Negative)" "HTTP 401 & code=AUTH_001" "HTTP $($badLogin.Status), code=$($badLogin.Json.error.code)" $badOk

$noAuth = Invoke-ApiRaw -Method GET -Url "$ApiUrl/users/me"
Add-Result "SMK-10" "Gọi GET /users/me không kèm token" "HTTP 401" "HTTP $($noAuth.Status), code=$($noAuth.Json.error.code)" ($noAuth.Status -eq 401)

if ($tokens["admin"]) {
    $adm = Invoke-ApiRaw -Method GET -Url "$ApiUrl/admin/users?page=0&size=5" -Token $tokens["admin"]
    $admOk = ($adm.Status -eq 200) -and ($adm.Json.success -eq $true)
    Add-Result "SMK-11" "RBAC: SYSTEM_ADMIN gọi GET /admin/users" "HTTP 200 & success=true" "HTTP $($adm.Status), success=$($adm.Json.success)" $admOk
} else {
    Add-Result "SMK-11" "RBAC: SYSTEM_ADMIN gọi GET /admin/users" "HTTP 200" "Skipped (admin login failed)" $false
}

if ($tokens["ha"]) {
    $memAdm = Invoke-ApiRaw -Method GET -Url "$ApiUrl/admin/users" -Token $tokens["ha"]
    $memOk = ($memAdm.Status -eq 403) -and ($memAdm.Json.error.code -eq "PERM_001")
    Add-Result "SMK-12" "RBAC: MEMBER (ha) gọi GET /admin/users" "HTTP 403 & code=PERM_001" "HTTP $($memAdm.Status), code=$($memAdm.Json.error.code)" $memOk
} else {
    Add-Result "SMK-12" "RBAC: MEMBER (ha) gọi GET /admin/users" "HTTP 403" "Skipped (ha login failed)" $false
}

if ($tokens["phuc"]) {
    $brAdm = Invoke-ApiRaw -Method GET -Url "$ApiUrl/admin/users" -Token $tokens["phuc"]
    $brOk = ($brAdm.Status -eq 403) -and ($brAdm.Json.error.code -eq "PERM_001")
    Add-Result "SMK-13" "RBAC: BRANCH_ADMIN (phuc) gọi GET /admin/users" "HTTP 403 & code=PERM_001" "HTTP $($brAdm.Status), code=$($brAdm.Json.error.code)" $brOk
} else {
    Add-Result "SMK-13" "RBAC: BRANCH_ADMIN (phuc) gọi GET /admin/users" "HTTP 403" "Skipped (phuc login failed)" $false
}

if ($tokens["tu"]) {
    $pendPosts = Invoke-ApiRaw -Method GET -Url "$ApiUrl/posts" -Token $tokens["tu"]
    $pendPostsOk = ($pendPosts.Status -eq 403) -and ($pendPosts.Json.error.code -eq "PERM_002")
    Add-Result "SMK-14" "RBAC: Pending user (tu) gọi GET /posts" "HTTP 403 & code=PERM_002" "HTTP $($pendPosts.Status), code=$($pendPosts.Json.error.code)" $pendPostsOk

    $pendFam = Invoke-ApiRaw -Method GET -Url "$ApiUrl/families" -Token $tokens["tu"]
    $famCount = if ($pendFam.Json -and $null -ne $pendFam.Json.data) { @($pendFam.Json.data).Count } else { -1 }
    $pendFamOk = ($pendFam.Status -eq 200) -and ($famCount -eq 0)
    Add-Result "SMK-15" "RBAC: Pending user (tu) gọi GET /families (không lộ dữ liệu)" "HTTP 200 & data=[] (0 families)" "HTTP $($pendFam.Status), data.Count=$famCount" $pendFamOk
} else {
    Add-Result "SMK-14" "RBAC: Pending user (tu) gọi GET /posts" "HTTP 403 & code=PERM_002" "Skipped (tu login failed)" $false
    Add-Result "SMK-15" "RBAC: Pending user (tu) gọi GET /families (không lộ dữ liệu)" "HTTP 200 & data=[]" "Skipped (tu login failed)" $false
}

# Write Markdown report
$passCount = ($results | Where-Object { $_.Status -eq "PASS" }).Count
$failCount = ($results | Where-Object { $_.Status -eq "FAIL" }).Count
$now = Get-Date -Format "yyyy-MM-dd HH:mm:ss zzz"

$md = @()
$md += "# Smoke Test Report — Module 1: Auth, RBAC & Admin (TEST-9)"
$md += ""
$md += "- **Ticket Jira:** [TEST-9](https://giahuy552345.atlassian.net/browse/TEST-9)"
$md += "- **Người thực hiện:** TV1 — Gia Huy 1"
$md += "- **Thời gian chạy:** $now"
$md += "- **Môi trường:** Web ``$WebUrl`` | API ``$ApiUrl``"
$md += "- **Tổng kết:** **$passCount/$($results.Count) PASS** ($failCount FAIL)"
$md += ""
$md += "## Kết quả chi tiết"
$md += ""
$md += "| ID | Hạng mục kiểm tra | Kết quả mong đợi | Kết quả thực tế | Trạng thái |"
$md += "| :--- | :--- | :--- | :--- | :---: |"
foreach ($r in $results) {
    $md += "| $($r.Id) | $($r.Case) | $($r.Expected) | $($r.Actual) | **$($r.Status)** |"
}

[System.IO.File]::WriteAllText($ReportPath, ($md -join "`n") + "`n", (New-Object System.Text.UTF8Encoding($false)))
Write-Host "`nReport written to: $ReportPath ($passCount/$($results.Count) PASS)" -ForegroundColor Cyan
