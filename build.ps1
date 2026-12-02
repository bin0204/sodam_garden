# Builds index.html (a page a browser can open directly, used by GitHub Pages) from src/sodam-garden.html.
# The source is the body used for the claude.ai artifact: it starts with <title>, <meta>, <link>, <style>
# and has no <html>/<head>/<body>. Everything up to the first </style> goes into <head>.
# test.html is the same page, kept for local testing (tools/serve.ps1 serves it at /).
$d = Split-Path -Parent $MyInvocation.MyCommand.Path
$utf8 = New-Object Text.UTF8Encoding $false
$src = [IO.File]::ReadAllText("$d\src\sodam-garden.html", $utf8)
$i = $src.IndexOf('</style>')
if ($i -lt 0) { throw 'src/sodam-garden.html has no </style>' }
$i += 8
$head = @'
<!doctype html>
<html lang="ko">
<head>
<meta charset="utf-8">
<meta name="viewport" content="width=device-width,initial-scale=1,maximum-scale=1,user-scalable=no,viewport-fit=cover">
<meta name="theme-color" content="#c3ddd1">
<meta name="mobile-web-app-capable" content="yes">
<meta name="apple-mobile-web-app-capable" content="yes">
<link rel="manifest" href="manifest.webmanifest">
<link rel="icon" href="icon.svg" type="image/svg+xml">
<style>:root{color-scheme:light}html{padding:env(safe-area-inset-top,0px) 0 env(safe-area-inset-bottom,0px)}body{margin:0;font:14px system-ui}[hidden]{display:none!important}img{max-width:100%}</style>
'@
$out = $head + "`n" + $src.Substring(0, $i) + "`n</head>`n<body>" + $src.Substring($i).TrimEnd() + "`n</body>`n</html>`n"
[IO.File]::WriteAllText("$d\index.html", $out, $utf8)
[IO.File]::WriteAllText("$d\test.html", $out, $utf8)
# version.txt = number of the newest NEWS entry. A page left open compares it with its own to offer a reload.
$m = [regex]::Match($src, 'const NEWS=\[\s*\{n:(\d+)')
if (-not $m.Success) { throw 'src/sodam-garden.html has no NEWS entry' }
[IO.File]::WriteAllText("$d\version.txt", $m.Groups[1].Value, $utf8)
"index.html: $([Math]::Round($out.Length/1024)) KB"
