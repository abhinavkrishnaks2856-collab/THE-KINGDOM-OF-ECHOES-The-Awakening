$ErrorActionPreference = 'Stop'
$root = (Get-Location).Path
$listener = New-Object System.Net.HttpListener
$listener.Prefixes.Add('http://localhost:8000/')
try {
  $listener.Start()
  Write-Host 'Serving THE KINGDOM OF ECHOES at http://localhost:8000/' -ForegroundColor Green
  Write-Host 'Keep this window open. Press Ctrl+C to stop.'
  while ($listener.IsListening) {
    $context = $listener.GetContext()
    try {
      $relative = [Uri]::UnescapeDataString($context.Request.Url.AbsolutePath.TrimStart('/'))
      if ([string]::IsNullOrWhiteSpace($relative)) { $relative = 'index.html' }
      $full = [IO.Path]::GetFullPath((Join-Path $root $relative))
      if (-not $full.StartsWith($root, [StringComparison]::OrdinalIgnoreCase) -or -not (Test-Path -LiteralPath $full -PathType Leaf)) {
        $context.Response.StatusCode = 404
        $bytes = [Text.Encoding]::UTF8.GetBytes('404 - File not found')
      } else {
        $ext = [IO.Path]::GetExtension($full).ToLowerInvariant()
        $types = @{'.html'='text/html; charset=utf-8';'.js'='text/javascript; charset=utf-8';'.mjs'='text/javascript; charset=utf-8';'.css'='text/css; charset=utf-8';'.json'='application/json';'.png'='image/png';'.jpg'='image/jpeg';'.jpeg'='image/jpeg';'.webp'='image/webp';'.svg'='image/svg+xml';'.ico'='image/x-icon';'.glb'='model/gltf-binary';'.gltf'='model/gltf+json';'.mp3'='audio/mpeg';'.wav'='audio/wav';'.ogg'='audio/ogg'}
        if ($types.ContainsKey($ext)) { $context.Response.ContentType = $types[$ext] } else { $context.Response.ContentType = 'application/octet-stream' }
        $bytes = [IO.File]::ReadAllBytes($full)
        $context.Response.StatusCode = 200
      }
      $context.Response.ContentLength64 = $bytes.Length
      $context.Response.OutputStream.Write($bytes, 0, $bytes.Length)
    } catch {
      $context.Response.StatusCode = 500
    } finally {
      $context.Response.OutputStream.Close()
    }
  }
} finally {
  if ($listener.IsListening) { $listener.Stop() }
  $listener.Close()
}
