# Renders one .blend with several Blender processes. Stop it at any time and run the same line again: finished frames are kept.
#   .\render.ps1 -Blend scene.blend -Out frames -Start 1 -End 250 [-Workers 3] [-Scale 100] [-Samples 32] [-Mp4 video.mp4]
param([Parameter(Mandatory)][string]$Blend, [Parameter(Mandatory)][string]$Out, [int]$Start = 1, [Parameter(Mandatory)][int]$End,
  [int]$Workers = 3, [int]$Scale = 100, [int]$Samples = 0, [int]$Fps = 30, [string]$Mp4 = '', [string]$Blender = '')
$ErrorActionPreference = 'Stop'
if (-not $Blender) { $Blender = (Get-Item "$env:ProgramFiles\Blender Foundation\Blender *\blender.exe" -ErrorAction SilentlyContinue | Select-Object -Last 1).FullName }
if (-not $Blender) { throw 'Blender not found, give its path with -Blender' }
$Blend = (Resolve-Path $Blend).Path; $Out = (New-Item -ItemType Directory -Force $Out).FullName; $sw = [Diagnostics.Stopwatch]::StartNew(); $logs = (New-Item -ItemType Directory -Force "$Out\logs").FullName
function Get-Missing { @($Start..$End | Where-Object { -not (Test-Path ('{0}\{1:D4}.png' -f $Out, $_)) }).Count }
for ($try = 1; $try -le 3 -and (Get-Missing); $try++) {
  $p = 0..($Workers - 1) | ForEach-Object { $q = Start-Process $Blender -ArgumentList "-b `"$Blend`" --python-exit-code 1 -P `"$PSScriptRoot\worker.py`" -- `"$Out`" $($Start + $_) $End $Workers $Scale $Samples" -PassThru -WindowStyle Hidden -RedirectStandardOutput "$logs\$_.txt" -RedirectStandardError "$logs\e$_.txt"; $null = $q.Handle; $q }
  while ($p | Where-Object { -not $_.HasExited }) { Start-Sleep -Milliseconds 700; $left = Get-Missing; $all = $End - $Start + 1; Write-Progress -Activity 'Rendering' -Status "$($all - $left) of $all" -PercentComplete (100 * ($all - $left) / $all) }
}
if (Get-Missing) { throw "$(Get-Missing) frames missing, see $logs" }
"OK $($End - $Start + 1) frames in $([int]$sw.Elapsed.TotalSeconds) s"
if ($Mp4) { & ffmpeg -v error -y -framerate $Fps -start_number $Start -i "$Out\%04d.png" -vf 'pad=ceil(iw/2)*2:ceil(ih/2)*2,format=yuv420p' -c:v libx264 -crf 17 -movflags +faststart $Mp4; if ($LASTEXITCODE) { throw 'ffmpeg failed' }; "OK $Mp4" }