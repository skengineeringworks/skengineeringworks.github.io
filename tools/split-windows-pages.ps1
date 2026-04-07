# Builds windows/page/1.html .. 9.html (12 designs per page). Run from repo after editing windows.html source.
$ErrorActionPreference = 'Stop'
$engRoot = (Resolve-Path (Join-Path $PSScriptRoot '..')).Path
$srcPath = Join-Path $engRoot 'tools\windows-catalog-source.html'
if (-not (Test-Path $srcPath)) { throw "Missing $srcPath (copy from windows.html if needed)" }

$outDir = Join-Path $engRoot 'windows\page'
New-Item -ItemType Directory -Force -Path $outDir | Out-Null

$raw = [IO.File]::ReadAllText($srcPath)
$raw = $raw -replace "`r`n", "`n"

$open = '<div class="products-grid" id="productsGrid">'
$close = "      </div>`n`n      <!-- Pagination -->"
$i0 = $raw.IndexOf($open)
if ($i0 -lt 0) { throw 'products-grid not found' }
$i1 = $i0 + $open.Length
$i2 = $raw.IndexOf($close)
if ($i2 -lt 0) { throw 'pagination marker not found' }
$gridInner = $raw.Substring($i1, $i2 - $i1)
$blocks = [regex]::Split($gridInner, "`n        <!-- Card \d+ -->`n")
if ($blocks.Length -ne 101) { throw "Expected 101 grid segments, got $($blocks.Length)" }
$cardBodies = $blocks[1..100]

$filterIx = $raw.IndexOf("      <!-- Filter Bar -->")
if ($filterIx -lt 0) { throw 'Filter Bar marker not found' }
$prefix = $raw.Substring(0, $filterIx)

$ctaIx = $raw.IndexOf("      <!-- CTA -->")
if ($ctaIx -lt 0) { throw 'CTA marker not found' }
$suffix = $raw.Substring($ctaIx)

$perPage = 12
$total = 100
$totalPages = [math]::Ceiling($total / $perPage)
$utf8 = New-Object System.Text.UTF8Encoding $false

for ($p = 1; $p -le $totalPages; $p++) {
  $startIdx = ($p - 1) * $perPage
  $endIdx = [math]::Min($startIdx + $perPage - 1, $total - 1)
  $designStart = $startIdx + 1
  $designEnd = $endIdx + 1

  $gridSb = New-Object System.Text.StringBuilder
  [void]$gridSb.AppendLine('')
  for ($g = $designStart; $g -le $designEnd; $g++) {
    [void]$gridSb.AppendLine("        <!-- Card $g -->")
    [void]$gridSb.Append($cardBodies[$g - 1])
    if (-not $cardBodies[$g - 1].EndsWith("`n")) { [void]$gridSb.AppendLine('') }
  }

  $pgSb = New-Object System.Text.StringBuilder
  [void]$pgSb.AppendLine('      <div class="pagination">')
  if ($p -le 1) {
    [void]$pgSb.AppendLine('        <span class="pg-btn" style="opacity:0.35;cursor:not-allowed;pointer-events:none;" aria-disabled="true">')
  } else {
    [void]$pgSb.AppendLine(('        <a class="pg-btn" href="{0}.html">' -f ($p - 1)))
  }
  [void]$pgSb.AppendLine('          <svg width="16" height="16" fill="none" stroke="currentColor" stroke-width="2.5" stroke-linecap="round" viewBox="0 0 24 24"><path d="M15 18l-6-6 6-6"/></svg>')
  [void]$pgSb.AppendLine('          Prev')
  if ($p -le 1) {
    [void]$pgSb.AppendLine('        </span>')
  } else {
    [void]$pgSb.AppendLine('        </a>')
  }
  [void]$pgSb.AppendLine('        <div class="pg-numbers">')
  for ($n = 1; $n -le $totalPages; $n++) {
    if ($n -eq $p) {
      [void]$pgSb.AppendLine(('          <span class="pg-num active" aria-current="page">{0}</span>' -f $n))
    } else {
      [void]$pgSb.AppendLine(('          <a class="pg-num" href="{0}.html">{0}</a>' -f $n))
    }
  }
  [void]$pgSb.AppendLine('        </div>')
  if ($p -ge $totalPages) {
    [void]$pgSb.AppendLine('        <span class="pg-btn" style="opacity:0.35;cursor:not-allowed;pointer-events:none;" aria-disabled="true">')
  } else {
    [void]$pgSb.AppendLine(('        <a class="pg-btn" href="{0}.html">' -f ($p + 1)))
  }
  [void]$pgSb.AppendLine('          Next')
  [void]$pgSb.AppendLine('          <svg width="16" height="16" fill="none" stroke="currentColor" stroke-width="2.5" stroke-linecap="round" viewBox="0 0 24 24"><path d="M9 18l6-6-6-6"/></svg>')
  if ($p -ge $totalPages) {
    [void]$pgSb.AppendLine('        </span>')
  } else {
    [void]$pgSb.AppendLine('        </a>')
  }
  [void]$pgSb.AppendLine('      </div>')
  $pgBlock = $pgSb.ToString()

  $mid = @"
      <p class="results-info">Showing <strong>$designStart&#8211;$designEnd</strong> of <strong>100</strong> designs (page $p of $totalPages)</p>

      <div class="products-grid" id="productsGrid">
"@ + $gridSb.ToString() + @"
      </div>

      <!-- Pagination -->
"@ + "`n" + $pgBlock + "`n`n"

  $page = $prefix + $mid + $suffix

  $page = $page -replace '<title>Window Grills . S K Engineering Works</title>', "<title>Window Grills - Page $p of $totalPages - S K Engineering Works</title>"

  $scriptRepl = @"
  <script>window.WINDOWS_DESIGN_START = $designStart;</script>
  <script src="../../js/main.js"></script>
  <script src="../../js/windows-catalog.js"></script>
"@
  $page = [regex]::Replace($page, '(?s)  <script src="js/main\.js"></script>\s+<script>.*?</script>', $scriptRepl.TrimEnd())

  $page = $page -replace 'href="css/', 'href="../../css/'
  $page = $page -replace 'href="index.html', 'href="../../index.html'
  $page = $page -replace 'href="gates.html"', 'href="../../gates.html"'
  $page = $page -replace 'href="steel-items.html"', 'href="../../steel-items.html"'
  $page = $page -replace 'href="other.html"', 'href="../../other.html"'
  $page = $page -replace 'href="gates/page/1.html"', 'href="../../gates/page/1.html"'
  $page = $page -replace 'href="gates.html"', 'href="../../gates/page/1.html"'
  $page = $page -replace 'href="windows.html"', 'href="1.html"'
  $page = $page -replace 'src="js/', 'src="../../js/'
  $page = $page -replace 'src="SK\.png"', 'src="../../SK.png"'

  $page = $page.Replace(
    '<span style="color:rgba(255,255,255,0.8);">Windows</span>',
    "<a href=`"1.html`" style=`"color:rgba(255,255,255,0.95);text-decoration:none;`">Windows</a>`n          <span>&#8250;</span>`n          <span style=`"color:rgba(255,255,255,0.8);`">Page $p</span>"
  )

  $outPath = Join-Path $outDir ("{0}.html" -f $p)
  [IO.File]::WriteAllText($outPath, $page, $utf8)
  Write-Host "Wrote $outPath"
}

Write-Host "Done ($totalPages pages)."
