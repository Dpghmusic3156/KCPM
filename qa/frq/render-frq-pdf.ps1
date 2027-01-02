param(
    [Parameter(Mandatory = $true)]
    [string]$InputMd,

    [Parameter(Mandatory = $true)]
    [string]$OutputPdf
)

$ErrorActionPreference = "Stop"

$inPath = (Resolve-Path $InputMd).Path
$outPath = if ([System.IO.Path]::IsPathRooted($OutputPdf)) {
    $OutputPdf
} else {
    Join-Path (Get-Location).Path $OutputPdf
}
$outDir = Split-Path -Parent $outPath
if ($outDir -and -not (Test-Path $outDir)) {
    New-Item -ItemType Directory -Force -Path $outDir | Out-Null
}

function Escape-Html([string]$s) {
    return [System.Net.WebUtility]::HtmlEncode($s)
}

function Convert-Inline([string]$text) {
    # Preserve inline code spans first using placeholders
    $codeStore = [System.Collections.Generic.List[string]]::new()
    $work = [regex]::Replace($text, '`([^`]+)`', {
        param($m)
        $idx = $codeStore.Count
        $codeStore.Add("<code>" + (Escape-Html $m.Groups[1].Value) + "</code>")
        return "%%CODE_${idx}%%"
    })
    $work = Escape-Html $work
    # Markdown links [label](url)
    $work = [regex]::Replace($work, '\[([^\]]+)\]\((https?://[^\)]+)\)', '<a href="$2">$1</a>')
    # Bold + italic, bold, italic
    $work = [regex]::Replace($work, '\*\*\*([^\*]+)\*\*\*', '<strong><em>$1</em></strong>')
    $work = [regex]::Replace($work, '\*\*([^\*]+)\*\*', '<strong>$1</strong>')
    $work = [regex]::Replace($work, '(?<!\*)\*([^\*\n]+)\*(?!\*)', '<em>$1</em>')
    # Restore code spans
    for ($i = 0; $i -lt $codeStore.Count; $i++) {
        $work = $work.Replace("%%CODE_${i}%%", $codeStore[$i])
    }
    return $work
}

function Split-TableRow([string]$line) {
    $trimmed = $line.Trim()
    if ($trimmed.StartsWith("|")) { $trimmed = $trimmed.Substring(1) }
    if ($trimmed.EndsWith("|")) { $trimmed = $trimmed.Substring(0, $trimmed.Length - 1) }
    return @($trimmed -split '(?<!\\)\|' | ForEach-Object { $_.Trim().Replace('\|', '|') })
}

$lines = [System.IO.File]::ReadAllLines($inPath, [Text.Encoding]::UTF8)
$sb = New-Object System.Text.StringBuilder
$i = 0
$n = $lines.Length

while ($i -lt $n) {
    $line = $lines[$i]

    # Blank line
    if ($line.Trim() -eq "") {
        $i++
        continue
    }

    # Fenced code block
    if ($line -match '^```') {
        $i++
        $codeLines = [System.Collections.Generic.List[string]]::new()
        while ($i -lt $n -and -not ($lines[$i] -match '^```')) {
            $codeLines.Add((Escape-Html $lines[$i]))
            $i++
        }
        $i++
        [void]$sb.AppendLine("<pre><code>$($codeLines -join "`n")</code></pre>")
        continue
    }

    # Horizontal rule
    if ($line.Trim() -match '^---+$') {
        [void]$sb.AppendLine("<hr />")
        $i++
        continue
    }

    # Headings
    if ($line -match '^(#{1,4})\s+(.+)$') {
        $lvl = $Matches[1].Length
        $content = Convert-Inline $Matches[2].Trim()
        $cls = if ($lvl -eq 3 -and $Matches[2].Trim() -match '^FRQ\d+') { ' class="frq-heading"' } else { '' }
        [void]$sb.AppendLine("<h${lvl}${cls}>${content}</h${lvl}>")
        $i++
        continue
    }

    # Blockquote
    if ($line -match '^>\s?(.*)$') {
        $bq = [System.Collections.Generic.List[string]]::new()
        while ($i -lt $n -and $lines[$i] -match '^>\s?(.*)$') {
            $t = $Matches[1].Trim()
            if ($t -ne "") { $bq.Add((Convert-Inline $t)) }
            $i++
        }
        [void]$sb.AppendLine("<blockquote>$($bq -join '<br />')</blockquote>")
        continue
    }

    # Markdown Table
    if ($line.Trim().StartsWith("|") -and ($i + 1) -lt $n -and $lines[$i + 1].Trim() -match '^\|[\s:\-\|]+\|$') {
        $headers = Split-TableRow $line
        $alignRaw = Split-TableRow $lines[$i + 1]
        $aligns = @()
        foreach ($a in $alignRaw) {
            if ($a -match '^:-+:$') { $aligns += "center" }
            elseif ($a -match '^-+:$') { $aligns += "right" }
            else { $aligns += "left" }
        }
        $i += 2
        [void]$sb.AppendLine("<table><thead><tr>")
        for ($c = 0; $c -lt $headers.Length; $c++) {
            $al = if ($c -lt $aligns.Length) { $aligns[$c] } else { "left" }
            [void]$sb.Append("<th style=`"text-align:$al`">$(Convert-Inline $headers[$c])</th>")
        }
        [void]$sb.AppendLine("</tr></thead><tbody>")
        while ($i -lt $n -and $lines[$i].Trim().StartsWith("|")) {
            $cells = Split-TableRow $lines[$i]
            [void]$sb.Append("<tr>")
            for ($c = 0; $c -lt $headers.Length; $c++) {
                $al = if ($c -lt $aligns.Length) { $aligns[$c] } else { "left" }
                $val = if ($c -lt $cells.Length) { Convert-Inline $cells[$c] } else { "" }
                [void]$sb.Append("<td style=`"text-align:$al`">$val</td>")
            }
            [void]$sb.AppendLine("</tr>")
            $i++
        }
        [void]$sb.AppendLine("</tbody></table>")
        continue
    }

    # Unordered list (supports 1 level nested sub-bullets)
    if ($line -match '^(\s*)[-\*]\s+(.+)$') {
        [void]$sb.AppendLine("<ul>")
        $inSub = $false
        while ($i -lt $n -and $lines[$i] -match '^(\s*)[-\*]\s+(.+)$') {
            $indent = $Matches[1].Length
            $body = Convert-Inline $Matches[2].Trim()
            if ($indent -ge 2) {
                if (-not $inSub) {
                    [void]$sb.AppendLine("<ul>")
                    $inSub = $true
                }
                [void]$sb.AppendLine("<li>$body</li>")
            } else {
                if ($inSub) {
                    [void]$sb.AppendLine("</ul>")
                    $inSub = $false
                }
                [void]$sb.AppendLine("<li>$body</li>")
            }
            $i++
        }
        if ($inSub) { [void]$sb.AppendLine("</ul>") }
        [void]$sb.AppendLine("</ul>")
        continue
    }

    # Ordered list
    if ($line -match '^\s*\d+\.\s+(.+)$') {
        [void]$sb.AppendLine("<ol>")
        while ($i -lt $n -and $lines[$i] -match '^\s*\d+\.\s+(.+)$') {
            [void]$sb.AppendLine("<li>$(Convert-Inline $Matches[1].Trim())</li>")
            $i++
        }
        [void]$sb.AppendLine("</ol>")
        continue
    }

    # Paragraph
    $pLines = [System.Collections.Generic.List[string]]::new()
    while ($i -lt $n -and $lines[$i].Trim() -ne "" -and -not ($lines[$i] -match '^(#{1,4}\s|```|---+$|>\s?|\||(\s*[-\*]|\s*\d+\.)\s)')) {
        $pLines.Add((Convert-Inline $lines[$i].Trim()))
        $i++
    }
    [void]$sb.AppendLine("<p>$($pLines -join ' ')</p>")
}

$htmlBody = $sb.ToString()
$docTitle = [System.IO.Path]::GetFileNameWithoutExtension($outPath)

$fullHtml = @"
<!doctype html>
<html lang="vi">
<head>
<meta charset="utf-8" />
<title>$docTitle</title>
<style>
  @page {
    size: A4;
    margin: 15mm 13mm 16mm 13mm;
  }
  * { box-sizing: border-box; }
  body {
    font-family: "Segoe UI", Arial, "Helvetica Neue", sans-serif;
    font-size: 9.6pt;
    line-height: 1.48;
    color: #1f2937;
    margin: 0;
    padding: 0;
  }
  h1 {
    font-size: 16.5pt;
    color: #0f2942;
    border-bottom: 2.5px solid #1d4ed8;
    padding-bottom: 6px;
    margin: 0 0 12px 0;
    letter-spacing: 0.2px;
  }
  h2 {
    font-size: 12.5pt;
    color: #0f2942;
    border-bottom: 1.2px solid #cbd5e1;
    padding-bottom: 4px;
    margin: 18px 0 8px 0;
    page-break-after: avoid;
  }
  h3 {
    font-size: 10.8pt;
    color: #1e3a8a;
    margin: 14px 0 6px 0;
    page-break-after: avoid;
  }
  h3.frq-heading {
    background: #eff6ff;
    border-left: 4px solid #1d4ed8;
    padding: 5px 9px;
    border-radius: 0 4px 4px 0;
    margin-top: 16px;
  }
  h4 {
    font-size: 9.8pt;
    color: #334155;
    margin: 8px 0 4px 0;
    page-break-after: avoid;
  }
  p { margin: 4px 0 7px 0; }
  ul, ol { margin: 3px 0 7px 0; padding-left: 19px; }
  li { margin: 2px 0; }
  blockquote {
    margin: 6px 0 10px 0;
    padding: 7px 11px;
    background: #f8fafc;
    border-left: 3.5px solid #64748b;
    color: #334155;
    font-size: 9.2pt;
  }
  hr {
    border: 0;
    border-top: 1px solid #e2e8f0;
    margin: 12px 0;
  }
  code {
    font-family: Consolas, "Cascadia Code", monospace;
    font-size: 8.3pt;
    background: #f1f5f9;
    color: #0f172a;
    padding: 1px 3.5px;
    border-radius: 3px;
    word-break: normal;
    overflow-wrap: break-word;
  }
  th code {
    background: rgba(255, 255, 255, 0.18);
    color: #ffffff;
  }
  td:first-child code {
    white-space: nowrap;
  }
  pre {
    background: #f8fafc;
    border: 1px solid #cbd5e1;
    border-radius: 4px;
    padding: 8px 10px;
    overflow-x: auto;
    margin: 6px 0 10px 0;
    page-break-inside: avoid;
  }
  pre code {
    background: transparent;
    padding: 0;
    font-size: 8.3pt;
    white-space: pre-wrap;
  }
  table {
    width: 100%;
    border-collapse: collapse;
    margin: 5px 0 9px 0;
    font-size: 8.5pt;
    line-height: 1.38;
  }
  thead { display: table-header-group; }
  tr { page-break-inside: avoid; }
  th, td {
    border: 1px solid #cbd5e1;
    padding: 4.5px 6px;
    vertical-align: top;
    overflow-wrap: break-word;
  }
  th {
    background: #1e3a5f;
    color: #ffffff;
    font-weight: 600;
  }
  tbody tr:nth-child(even) {
    background: #f8fafc;
  }
  a {
    color: #1d4ed8;
    text-decoration: none;
  }
</style>
</head>
<body>
$htmlBody
</body>
</html>
"@

$tmpHtml = Join-Path ([System.IO.Path]::GetTempPath()) ("frq_" + [guid]::NewGuid().ToString("N") + ".html")
[System.IO.File]::WriteAllText($tmpHtml, $fullHtml, (New-Object System.Text.UTF8Encoding($false)))

$edgeCandidates = @(
    "C:\Program Files (x86)\Microsoft\Edge\Application\msedge.exe",
    "C:\Program Files\Microsoft\Edge\Application\msedge.exe",
    "C:\Program Files\Google\Chrome\Application\chrome.exe"
)
$browser = $edgeCandidates | Where-Object { Test-Path $_ } | Select-Object -First 1
if (-not $browser) {
    Remove-Item $tmpHtml -ErrorAction SilentlyContinue
    throw "Khong tim thay Microsoft Edge hoac Google Chrome de xuat PDF."
}

try {
    $uri = "file:///" + ($tmpHtml -replace '\\', '/')
    $argsList = @(
        "--headless=new",
        "--disable-gpu",
        "--no-pdf-header-footer",
        "--print-to-pdf=$outPath",
        $uri
    )
    $proc = Start-Process -FilePath $browser -ArgumentList $argsList -Wait -PassThru -WindowStyle Hidden
    if (-not (Test-Path $outPath) -or (Get-Item $outPath).Length -eq 0) {
        throw "Xuat PDF that bai (exit=$($proc.ExitCode)): $outPath"
    }
    Write-Output "PDF generated: $outPath ($((Get-Item $outPath).Length) bytes)"
} finally {
    Remove-Item $tmpHtml -ErrorAction SilentlyContinue
}
