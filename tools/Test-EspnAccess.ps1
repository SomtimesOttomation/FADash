<#
.SYNOPSIS
    Checks every ESPN feed FADash uses on site.web.api.espn.com from this computer: 5 requests, one second apart.
    Windows PowerShell 5.1, ASCII only. Prints only status codes and sizes; saves nothing; never prints odds or account data.
#>
try { [Net.ServicePointManager]::SecurityProtocol = [Net.ServicePointManager]::SecurityProtocol -bor [Net.SecurityProtocolType]::Tls12 } catch { }
$b = 'https://site.web.api.espn.com'
function Ask([string]$Name, [string]$Url) {
    Start-Sleep -Seconds 1
    try {
        # PowerShell's own user-agent, exactly as the dash sends it
        $r = Invoke-WebRequest -Uri $Url -UseBasicParsing -TimeoutSec 20 -ErrorAction Stop
        Write-Host ('{0}: HTTP {1}, {2} bytes' -f $Name, [int]$r.StatusCode, $r.RawContentLength)
        return $r.Content
    } catch {
        $c = 0; try { $c = [int]$_.Exception.Response.StatusCode } catch { }
        Write-Host ('{0}: FAILED, HTTP {1} ({2})' -f $Name, $c, ([uri]$Url).AbsolutePath)
        return $null
    }
}
$teams = Ask 'teams     ' "$b/apis/site/v2/sports/soccer/eng.1/teams"
$sb = Ask 'scoreboard' "$b/apis/site/v2/sports/soccer/eng.1/scoreboard?dates=$((Get-Date).AddDays(-3).ToString('yyyyMMdd'))-$((Get-Date).AddDays(3).ToString('yyyyMMdd'))"
[void](Ask 'standings ' "$b/apis/v2/sports/soccer/eng.1/standings")
$tid = $null; if ($teams -match '"team":\{"id":"(\d+)"') { $tid = $Matches[1] }
if ($tid) { [void](Ask 'roster    ' "$b/apis/site/v2/sports/soccer/eng.1/teams/$tid/roster") } else { Write-Host 'roster    : skipped (no team id)' }
$eid = $null; if ($sb -match '"events":\[\{"id":"(\d+)"') { $eid = $Matches[1] }
if ($eid) { [void](Ask 'summary   ' "$b/apis/site/v2/sports/soccer/eng.1/summary?event=$eid") } else { Write-Host 'summary   : skipped (no match this week)' }
Write-Host 'Copy these five lines into the chat.'
