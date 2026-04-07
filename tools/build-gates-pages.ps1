# Sheet: gates/page/1..4 (48 designs, SG101.jpg … SG4801.jpg). Other: gates/{boundary,garage,security,other}/page/1.html
$ErrorActionPreference = 'Stop'
$engRoot = (Resolve-Path (Join-Path $PSScriptRoot '..')).Path
$gatesPath = Join-Path $PSScriptRoot 'gates-build-source.html'
if (-not (Test-Path $gatesPath)) { throw "Missing $gatesPath" }

$cdn = 'https://pub-7ad60aac94a844e09f6429efdd7a9ba4.r2.dev/gates'
$utf8 = New-Object System.Text.UTF8Encoding $false

function Extract-CardBlocks([string]$gridText) {
  $lines = $gridText -split "`n", -1
  $cards = New-Object System.Collections.Generic.List[string]
  $i = 0
  while ($i -lt $lines.Count) {
    $line = $lines[$i]
    if ($line -match '^\s*<div class="product-card"') {
      $depth = 0
      $sb = New-Object System.Text.StringBuilder
      while ($i -lt $lines.Count) {
        $l = $lines[$i]
        $opens = ([regex]::Matches($l, '<div\b')).Count
        $closes = ([regex]::Matches($l, '</div>')).Count
        [void]$sb.AppendLine($l)
        $depth += $opens - $closes
        $i++
        if ($depth -le 0) { break }
      }
      $cards.Add($sb.ToString().TrimEnd())
      continue
    }
    $i++
  }
  return $cards
}

function New-SheetCardHtml([int]$designIndex) {
  $d = $designIndex
  $f1 = "SG${d}01"
  $f2 = "SG${d}02"
  $f3 = "SG${d}03"
  $label = $designIndex.ToString('00')
  $u1 = "$cdn/$f1.jpg"
  $u2 = "$cdn/$f2.jpg"
  $u3 = "$cdn/$f3.jpg"
  @"
        <!-- Sheet design $designIndex -->
        <div class="product-card" data-category="sheet" data-title="MS Sheet Gate Design #$label" data-desc="MS sheet gate catalogue design #$designIndex. Fully welded MS construction, powder coating in your choice of colour, custom sizes. S K Engineering Works, Katjuridanga, Bankura." data-tag="Sheet Gate" data-img2="$u2" data-img3="$u3">
          <div class="product-card-img lightbox-relative">
            <img src="$u1" alt="$f1" data-ph /><div class="img-placeholder"><svg fill="none" stroke="currentColor" stroke-width="1.5" viewBox="0 0 24 24"><rect x="2" y="2" width="8" height="20" rx="1"/><rect x="14" y="2" width="8" height="20" rx="1"/><path d="M2 8h8M14 8h8M2 14h8M14 14h8"/></svg><span>$f1.jpg</span></div>
            <div class="card-overlay"><button class="view-btn">View Details</button></div>
          </div>
          <div class="product-card-body"><p>Sheet gate design $designIndex - custom fabrication available.</p><span class="product-tag">Sheet Gate</span></div>
        </div>
"@
}

function TabNavHtml-SheetFolder([string]$active) {
  @"
      <div class="filter-sort-bar">
        <nav class="filter-tabs filter-tabs--gates" id="filterTabs" aria-label="Gate categories">
          <a href="1.html" class="filter-btn$(if ($active -eq 'sheet') { ' active' })">Sheet Gate <span class="f-count">48</span></a>
          <a href="../boundary/page/1.html" class="filter-btn$(if ($active -eq 'boundary') { ' active' })">Boundary Gate <span class="f-count">4</span></a>
          <a href="../garage/page/1.html" class="filter-btn$(if ($active -eq 'garage') { ' active' })">Garage Gate <span class="f-count">2</span></a>
          <a href="../security/page/1.html" class="filter-btn$(if ($active -eq 'security') { ' active' })">Security Gate <span class="f-count">10</span></a>
          <a href="../other/page/1.html" class="filter-btn$(if ($active -eq 'other') { ' active' })">Others <span class="f-count">8</span></a>
        </nav>
      </div>

"@
}

function TabNavHtml-CategoryFolder([string]$active) {
  $hSheet = '../../page/1.html'
  $hBoundary = if ($active -eq 'boundary') { '1.html' } else { '../../boundary/page/1.html' }
  $hGarage = if ($active -eq 'garage') { '1.html' } else { '../../garage/page/1.html' }
  $hSecurity = if ($active -eq 'security') { '1.html' } else { '../../security/page/1.html' }
  $hOther = if ($active -eq 'other') { '1.html' } else { '../../other/page/1.html' }
  @"
      <div class="filter-sort-bar">
        <nav class="filter-tabs filter-tabs--gates" id="filterTabs" aria-label="Gate categories">
          <a href="$hSheet" class="filter-btn$(if ($active -eq 'sheet') { ' active' })">Sheet Gate <span class="f-count">48</span></a>
          <a href="$hBoundary" class="filter-btn$(if ($active -eq 'boundary') { ' active' })">Boundary Gate <span class="f-count">4</span></a>
          <a href="$hGarage" class="filter-btn$(if ($active -eq 'garage') { ' active' })">Garage Gate <span class="f-count">2</span></a>
          <a href="$hSecurity" class="filter-btn$(if ($active -eq 'security') { ' active' })">Security Gate <span class="f-count">10</span></a>
          <a href="$hOther" class="filter-btn$(if ($active -eq 'other') { ' active' })">Others <span class="f-count">8</span></a>
        </nav>
      </div>

"@
}

function PaginationHtml([int]$p, [int]$totalPages) {
  $sb = New-Object System.Text.StringBuilder
  [void]$sb.AppendLine('      <div class="pagination">')
  if ($p -le 1) {
    [void]$sb.AppendLine('        <span class="pg-btn" style="opacity:0.35;cursor:not-allowed;pointer-events:none;" aria-disabled="true">')
    [void]$sb.AppendLine('          <svg width="16" height="16" fill="none" stroke="currentColor" stroke-width="2.5" stroke-linecap="round" viewBox="0 0 24 24"><path d="M15 18l-6-6 6-6"/></svg>')
    [void]$sb.AppendLine('          Prev')
    [void]$sb.AppendLine('        </span>')
  } else {
    [void]$sb.AppendLine("        <a class=`"pg-btn`" href=`"$($p-1).html`">")
    [void]$sb.AppendLine('          <svg width="16" height="16" fill="none" stroke="currentColor" stroke-width="2.5" stroke-linecap="round" viewBox="0 0 24 24"><path d="M15 18l-6-6 6-6"/></svg>')
    [void]$sb.AppendLine('          Prev')
    [void]$sb.AppendLine('        </a>')
  }
  [void]$sb.AppendLine('        <div class="pg-numbers">')
  for ($n = 1; $n -le $totalPages; $n++) {
    if ($n -eq $p) {
      [void]$sb.AppendLine("          <span class=`"pg-num active`" aria-current=`"page`">$n</span>")
    } else {
      [void]$sb.AppendLine("          <a class=`"pg-num`" href=`"$n.html`">$n</a>")
    }
  }
  [void]$sb.AppendLine('        </div>')
  if ($p -ge $totalPages) {
    [void]$sb.AppendLine('        <span class="pg-btn" style="opacity:0.35;cursor:not-allowed;pointer-events:none;" aria-disabled="true">')
    [void]$sb.AppendLine('          Next')
    [void]$sb.AppendLine('          <svg width="16" height="16" fill="none" stroke="currentColor" stroke-width="2.5" stroke-linecap="round" viewBox="0 0 24 24"><path d="M9 18l6-6-6-6"/></svg>')
    [void]$sb.AppendLine('        </span>')
  } else {
    [void]$sb.AppendLine("        <a class=`"pg-btn`" href=`"$($p+1).html`">")
    [void]$sb.AppendLine('          Next')
    [void]$sb.AppendLine('          <svg width="16" height="16" fill="none" stroke="currentColor" stroke-width="2.5" stroke-linecap="round" viewBox="0 0 24 24"><path d="M9 18l6-6-6-6"/></svg>')
    [void]$sb.AppendLine('        </a>')
  }
  [void]$sb.AppendLine('      </div>')
  return $sb.ToString()
}

function PaginationSinglePage {
  @'
      <div class="pagination">
        <span class="pg-btn" style="opacity:0.35;cursor:not-allowed;pointer-events:none;" aria-disabled="true">
          <svg width="16" height="16" fill="none" stroke="currentColor" stroke-width="2.5" stroke-linecap="round" viewBox="0 0 24 24"><path d="M15 18l-6-6 6-6"/></svg>
          Prev
        </span>
        <div class="pg-numbers">
          <span class="pg-num active" aria-current="page">1</span>
        </div>
        <span class="pg-btn" style="opacity:0.35;cursor:not-allowed;pointer-events:none;" aria-disabled="true">
          Next
          <svg width="16" height="16" fill="none" stroke="currentColor" stroke-width="2.5" stroke-linecap="round" viewBox="0 0 24 24"><path d="M9 18l6-6-6-6"/></svg>
        </span>
      </div>

'@
}

function Apply-Paths-SheetPage([string]$page) {
  $page = $page -replace 'href="css/', 'href="../../css/'
  $page = $page -replace 'href="index.html', 'href="../../index.html'
  $page = $page -replace 'href="gates.html"', 'href="1.html"'
  $page = $page -replace 'href="gates/page/1.html"', 'href="1.html"'
  $page = $page -replace 'href="windows/', 'href="../../windows/'
  $page = $page -replace 'href="steel-items.html"', 'href="../../steel-items.html"'
  $page = $page -replace 'href="other.html"', 'href="../../other.html"'
  $page = $page -replace 'src="js/', 'src="../../js/'
  $page = $page -replace 'src="SK.png"', 'src="../../SK.png"'
  $page
}

function Apply-Paths-CategoryPage([string]$page) {
  $page = $page -replace 'href="css/', 'href="../../../css/'
  $page = $page -replace 'href="index.html', 'href="../../../index.html'
  $page = $page -replace 'href="gates.html"', 'href="../../page/1.html"'
  $page = $page -replace 'href="gates/page/1.html"', 'href="../../page/1.html"'
  $page = $page -replace 'href="windows/', 'href="../../../windows/'
  $page = $page -replace 'href="steel-items.html"', 'href="../../../steel-items.html"'
  $page = $page -replace 'href="other.html"', 'href="../../../other.html"'
  $page = $page -replace 'src="js/', 'src="../../../js/'
  $page = $page -replace 'src="SK.png"', 'src="../../../SK.png"'
  $page
}

function Inject-GatesScripts-Sheet([string]$page, [int]$designStart) {
  $repl = @"
  <script>window.GATES_DESIGN_START = $designStart;</script>
  <script src="../../js/main.js"></script>
  <script src="../../js/gates-catalog.js"></script>
"@
  $mk = '  <script src="../../js/main.js"></script>'
  $si = $page.IndexOf($mk)
  if ($si -lt 0) { throw 'Sheet page: main.js marker not found' }
  $after = $page.Substring($si + $mk.Length)
  $endPat = "`n  </script>"
  $ci = $after.IndexOf($endPat)
  if ($ci -lt 0) { $endPat = "`r`n  </script>"; $ci = $after.IndexOf($endPat) }
  if ($ci -lt 0) { throw 'Sheet page: closing script not found' }
  $page.Substring(0, $si) + $repl.TrimEnd() + $after.Substring($ci + $endPat.Length)
}

function Inject-GatesScripts-Category([string]$page, [int]$designStart) {
  $repl = @"
  <script>window.GATES_DESIGN_START = $designStart;</script>
  <script src="../../../js/main.js"></script>
  <script src="../../../js/gates-catalog.js"></script>
"@
  $mk = '  <script src="../../../js/main.js"></script>'
  $si = $page.IndexOf($mk)
  if ($si -lt 0) { throw 'Category page: main.js marker not found' }
  $after = $page.Substring($si + $mk.Length)
  $endPat = "`n  </script>"
  $ci = $after.IndexOf($endPat)
  if ($ci -lt 0) { $endPat = "`r`n  </script>"; $ci = $after.IndexOf($endPat) }
  if ($ci -lt 0) { throw 'Category page: closing script not found' }
  $page.Substring(0, $si) + $repl.TrimEnd() + $after.Substring($ci + $endPat.Length)
}

# --- template ---
$raw = [IO.File]::ReadAllText($gatesPath) -replace "`r`n", "`n"
$open = '<div class="products-grid" id="productsGrid">'
$close = "      </div>`n`n      <!-- Pagination -->"
$gi = $raw.IndexOf($open) + $open.Length
$ge = $raw.IndexOf($close)
if ($ge -lt 0) { throw 'pagination marker not found' }
$gridInner = $raw.Substring($gi, $ge - $gi)

$filterIx = $raw.IndexOf("      <!-- Filter + Sort Bar -->")
if ($filterIx -lt 0) { $filterIx = $raw.IndexOf("      <!-- Filter Bar -->") }
$prefix = $raw.Substring(0, $filterIx)
$ctaIx = $raw.IndexOf("      <!-- CTA -->")
if ($ctaIx -lt 0) { throw 'CTA not found' }
$suffix = $raw.Substring($ctaIx)

$allCards = Extract-CardBlocks $gridInner
$boundaryCards = @($allCards | Where-Object { $_ -match 'data-category="boundary"' })
$garageCards = @($allCards | Where-Object { $_ -match 'data-category="garage"' })
$securityCards = @($allCards | Where-Object { $_ -match 'data-category="security"' })
$otherCards = @($allCards | Where-Object { $_ -match 'data-category="other"' })
if ($boundaryCards.Count -ne 4) { throw "Expected 4 boundary cards, got $($boundaryCards.Count)" }
if ($garageCards.Count -ne 2) { throw "Expected 2 garage cards" }
if ($securityCards.Count -ne 10) { throw "Expected 10 security cards" }
if ($otherCards.Count -ne 8) { throw "Expected 8 other cards" }

$sheetCards = for ($i = 1; $i -le 48; $i++) { New-SheetCardHtml $i }

# --- gates/page/1..4 ---
$sheetOut = Join-Path $engRoot 'gates\page'
New-Item -ItemType Directory -Force -Path $sheetOut | Out-Null
$perPage = 12
$sheetPages = 4

for ($p = 1; $p -le $sheetPages; $p++) {
  $startIdx = ($p - 1) * $perPage
  $slice = $sheetCards[$startIdx..($startIdx + $perPage - 1)]
  $designStart = $startIdx + 1
  $designEnd = $startIdx + $slice.Count

  $mid = (TabNavHtml-SheetFolder 'sheet') + @"
      <p class="results-info">Showing <strong>$designStart&#8211;$designEnd</strong> of <strong>48</strong> sheet designs (page $p of $sheetPages). Photos: SG101.jpg &ndash; SG4801.jpg.</p>

      <div class="products-grid" id="productsGrid">

"@ + ($slice -join "`n`n") + "`n`n      </div>`n`n      <!-- Pagination -->`n`n" + (PaginationHtml $p $sheetPages) + "`n`n"

  $page = $prefix + $mid + $suffix
  $page = [regex]::Replace($page, '<title>.*?</title>', "<title>Sheet Gates - Page $p of $sheetPages - S K Engineering Works</title>", 1)
  $page = $page -replace '<h1>Gates Collection</h1>', '<h1>Sheet Gate Collection</h1>'
  $page = [regex]::Replace($page, '<p>Boundary gates, sheet gates.*?</p>', '<p>Forty-eight MS sheet gate designs with catalogue photos <strong>SG101.jpg</strong> through <strong>SG4801.jpg</strong> (each design uses <code>SG<i>n</i>01</code> / <code>02</code> / <code>03</code>). Use the tabs for boundary, garage, security and other gates.</p>', 1)
  $page = Apply-Paths-SheetPage $page
  $page = $page.Replace(
    '<span style="color:rgba(255,255,255,0.8);">Gates</span>',
    "<a href=`"1.html`" style=`"color:rgba(255,255,255,0.95);text-decoration:none;`">Gates</a>`n          <span>&#8250;</span>`n          <span style=`"color:rgba(255,255,255,0.8);`">Sheet, page $p</span>"
  )
  $page = Inject-GatesScripts-Sheet $page $designStart
  [IO.File]::WriteAllText((Join-Path $sheetOut "$p.html"), $page, $utf8)
  Write-Host "Wrote gates/page/$p.html"
}

# --- Category folders ---
$catSpecs = @(
  @{ key = 'boundary'; active = 'boundary'; cards = $boundaryCards; designStart = 49; title = 'Boundary Gates'; h1 = 'Boundary Gate Collection'; sub = 'Decorative and practical boundary gates - MS &amp; GI, custom sizes.'; crumb = 'Boundary' }
  @{ key = 'garage'; active = 'garage'; cards = $garageCards; designStart = 53; title = 'Garage Gates'; h1 = 'Garage Gate Collection'; sub = 'Roller, swing and slide garage gates - motor-ready options.'; crumb = 'Garage' }
  @{ key = 'security'; active = 'security'; cards = $securityCards; designStart = 55; title = 'Security Gates'; h1 = 'Security Gate Collection'; sub = 'Heavy-duty security gates for homes, shops and institutions.'; crumb = 'Security' }
  @{ key = 'other'; active = 'other'; cards = $otherCards; designStart = 65; title = 'Other Gates'; h1 = 'Other Gate Designs'; sub = 'Garden, wicket, farm, pool and custom specialty gates.'; crumb = 'Others' }
)

foreach ($spec in $catSpecs) {
  $dir = Join-Path $engRoot ("gates\{0}\page" -f $spec.key)
  New-Item -ItemType Directory -Force -Path $dir | Out-Null
  $n = $spec.cards.Count
  $mid = (TabNavHtml-CategoryFolder $spec.active) + @"
      <p class="results-info">Showing <strong>1&#8211;$n</strong> of <strong>$n</strong> designs (catalogue continues after sheet gates #01&ndash;#48).</p>

      <div class="products-grid" id="productsGrid">

"@ + ($spec.cards -join "`n`n") + "`n`n      </div>`n`n      <!-- Pagination -->`n`n" + (PaginationSinglePage)

  $page = $prefix + $mid + $suffix
  $page = [regex]::Replace($page, '<title>.*?</title>', "<title>$($spec.title) - S K Engineering Works</title>", 1)
  $page = $page -replace '<h1>Gates Collection</h1>', "<h1>$($spec.h1)</h1>"
  $page = [regex]::Replace($page, '<p>Boundary gates, sheet gates.*?</p>', "<p>$($spec.sub)</p>", 1)
  $page = Apply-Paths-CategoryPage $page
  $page = $page.Replace(
    '<span style="color:rgba(255,255,255,0.8);">Gates</span>',
    "<a href=`"../../page/1.html`" style=`"color:rgba(255,255,255,0.95);text-decoration:none;`">Gates</a>`n          <span>&#8250;</span>`n          <span style=`"color:rgba(255,255,255,0.8);`">$($spec.crumb)</span>"
  )
  $page = Inject-GatesScripts-Category $page $spec.designStart
  if ($spec.key -in @('boundary', 'garage')) {
    $page = $page -replace '<body class="page-gates">', '<body class="page-gates page-gates-thumb-169">'
  }
  [IO.File]::WriteAllText((Join-Path $dir '1.html'), $page, $utf8)
  Write-Host "Wrote gates/$($spec.key)/page/1.html"
}

Write-Host 'Done.'
