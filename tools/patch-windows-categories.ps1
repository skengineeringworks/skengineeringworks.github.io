$ErrorActionPreference = 'Stop'
$p = Join-Path $PSScriptRoot 'windows-catalog-source.html'
$c = [IO.File]::ReadAllText($p)

$titles = @(
  'Georgian Multi-Pane Window Grill',
  'French-Style Divided Light Grill',
  'Picture-Frame Border Window Grill',
  'Stacked Twin Sash Window Grill',
  'Step-Cut Geometric Window Grill',
  'Geometric Diamond Window Grill',
  'Modern Minimal Window Grill',
  'Heritage Arch Window Grill',
  'Classic Colonial Window Grill',
  'Woven Grid Window Grill'
)

foreach ($t in $titles) {
  $c = $c.Replace("data-category=`"decorative`" data-title=`"$t`"", "data-category=`"plain`" data-title=`"$t`"")
  $c = [regex]::Replace($c, "(data-title=`"" + [regex]::Escape($t) + "`"[^>]+data-tag=`")Decorative(`")", '${1}Plain Style${2}')
  $c = [regex]::Replace($c, "(data-title=`"" + [regex]::Escape($t) + "`"[\s\S]*?<span class=`"product-tag`">)Decorative(</span>)", '${1}Plain Style${2}')
}

$c = $c.Replace('data-category="specialty"', 'data-category="plain"')
$c = $c.Replace('data-tag="Specialty"', 'data-tag="Plain Style"')
$c = $c.Replace('<span class="product-tag">Specialty</span>', '<span class="product-tag">Plain Style</span>')

$oldBar = @"
          <button class="filter-btn active" data-filter="all">All <span class="f-count">100</span></button>
          <button class="filter-btn" data-filter="plain">Plain Style <span class="f-count">28</span></button>
          <button class="filter-btn" data-filter="decorative">Decorative <span class="f-count">52</span></button>
          <button class="filter-btn" data-filter="specialty">Specialty <span class="f-count">20</span></button>
"@
$newBar = @"
          <button class="filter-btn active" data-filter="all">All <span class="f-count">100</span></button>
          <button class="filter-btn" data-filter="plain">Plain Style <span class="f-count">63</span></button>
          <button class="filter-btn" data-filter="decorative">Decorative <span class="f-count">37</span></button>
"@
if (-not $c.Contains($oldBar.Trim())) { throw 'Filter bar not found' }
$c = $c.Replace($oldBar.Trim(), $newBar.Trim())

$c = $c.Replace(
  'Browse 100 MS and GI window grill designs — plain, decorative, specialty and custom patterns',
  'Browse 100 MS and GI window grill designs — plain and decorative patterns'
)

$utf8 = New-Object System.Text.UTF8Encoding $false
[IO.File]::WriteAllText($p, $c, $utf8)

$plain = ([regex]::Matches($c, 'data-category="plain"')).Count
$dec = ([regex]::Matches($c, 'data-category="decorative"')).Count
$spec = ([regex]::Matches($c, 'data-category="specialty"')).Count
Write-Host "plain=$plain decorative=$dec specialty=$spec total=$($plain+$dec+$spec)"
