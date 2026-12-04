# Video studio health check (Windows). Run any time:
#   powershell -ExecutionPolicy Bypass -File tools\check-studio.ps1
$T=if($env:VIDEO_STUDIO_TOOLS){$env:VIDEO_STUDIO_TOOLS}else{'D:\video-studio-tools'}; $U=$env:USERPROFILE; $L=$env:LOCALAPPDATA
$script:fail=@()
function Check($ok,$m){ if($ok){Write-Host "OK    $m" -ForegroundColor Green}else{Write-Host "FAIL  $m" -ForegroundColor Red; $script:fail+=$m} }
function Sz($p){ if(-not (Test-Path $p)){return -1}; $s=(Get-ChildItem $p -Recurse -Force -File -Attributes !ReparsePoint -EA 0 | Measure-Object Length -Sum).Sum; [math]::Round($s/1MB,1) }

Write-Host "`n== 1. Does the studio work?" -ForegroundColor Cyan
Check (Test-Path "$U\video-studio\install.sh") "Repo is installed"
$n=(Get-ChildItem "$U\.claude\skills" -Directory -EA 0).Count
Check ($n -ge 40) "Skills installed ($n)"
Check (Test-Path "$T\cache\Leonxlnx_earshot") "Tool files are in $T"
$old=Get-Item "$U\.cache\video-studio" -EA 0
Check ((-not $old) -or $old.LinkType -eq 'Junction') "No tool cache left on C"
$cmd=(Get-Command earshot -EA 0).Source
Check ($cmd -like "$T*") "earshot runs from $T"
Check ("$(& "$T\envs\audio\Scripts\earshot.exe" --version 2>$null)" -match 'earshot') "earshot works"
Check ($env:VIDEO_STUDIO_CACHE -like "$T*") "New downloads go to $T"

Write-Host "`n== 2. Anything heavy left on C?" -ForegroundColor Cyan
Check (-not (python -m pip show torch 2>$null)) "torch is not on C"
Check (-not (python -m pip show earshot 2>$null)) "earshot is not duplicated on C"
$items=[ordered]@{
 "Repo (code only)"=@("$U\video-studio",300)
 "Skills"=@("$U\.claude\skills",300)
 "Old Moodreel copy"=@("$U\moodreel",1)
 "Hugging Face models"=@("$U\.cache\huggingface",1)
 "pip cache"=@("$L\pip\cache",200)
 "npm cache"=@("$L\npm-cache",300)
 "uv cache"=@("$L\uv\cache",200) }
foreach($k in $items.Keys){ $p,$max=$items[$k]; $mb=Sz $p
 if($mb -lt 0){ Check $true "$k : not on C" }
 else{ Check ($mb -le $max) "$k : $mb MB  ($p)" } }

Write-Host ("`nC: free {0:N1} GB   |   D: free {1:N1} GB   |   studio on D: {2:N1} GB" -f ((Get-PSDrive C).Free/1GB),((Get-PSDrive D).Free/1GB),((Sz $T)/1024))

if($script:fail.Count -eq 0){
 Write-Host "`n>>> ALL GOOD: the studio works, and everything heavy is on D." -ForegroundColor Black -BackgroundColor Green
 Write-Host "    (Only the small code and skills stay on C by design.)" -ForegroundColor Green
} else {
 Write-Host "`n>>> NOT DONE: $($script:fail.Count) item(s) need fixing:" -ForegroundColor White -BackgroundColor Red
 $script:fail | ForEach-Object { Write-Host "    - $_" -ForegroundColor Red }
}
