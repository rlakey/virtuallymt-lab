# Author: Ryan Lakey
# Description: Automating NSX setup post-deployment

# vCenter
$VCENTER_FQDN="vc01.vcf.lab"
$VCENTER_USERNAME="administrator@vsphere.local"
$VCENTER_PASSWORD='change-it'

# NSX
$NSX_FQDN="nsx.vcf.lab"
$NSX_USERNAME="admin"
$NSX_PASSWORD='change-it'

# Actions to perform
$activateNsxOnDvpgs = $true

#### DO NOT EDIT BEYOND HERE ####

Function My-Logger {
    param(
    [Parameter(Mandatory=$true)][String]$message,
    [Parameter(Mandatory=$false)][String]$color="green"
    )

    $timeStamp = Get-Date -Format "MM-dd-yyyy_hh:mm:ss"

    Write-Host -NoNewline -ForegroundColor White "[$timestamp]"
    Write-Host -ForegroundColor $color " $message"
    $logMessage = "[$timeStamp] $message"
}

$pair = "${NSX_USERNAME}:${NSX_PASSWORD}"
$bytes = [System.Text.Encoding]::ASCII.GetBytes($pair)
$encoded = [Convert]::ToBase64String($bytes)

$headers = @{
    Authorization = "Basic $encoded"
    "Content-Type" = "application/json"
}

if($activateNsxOnDvpgs) {
    My-Logger "Fetching Transport Node Collections to activate NSX on DVPGs..."
    
    $baseUrl = "https://${NSX_FQDN}/policy/api/v1/infra/sites/default/enforcement-points/default/transport-node-collections"
    $requests = Invoke-WebRequest -Uri $baseUrl -Method GET -Headers $headers -SkipCertificateCheck
    
    if($requests.StatusCode -eq 200) {
        $spec = $requests.Content | ConvertFrom-Json
        
        # Check if the API returned any results
        if ($null -ne $spec.results -and $spec.results.Count -gt 0) {
            # Iterate through ALL discovered clusters (Transport Node Collections)
            foreach ($tnc in $spec.results) {
                $clusterDisplayName = $tnc.display_name
                
                # Idempotency check: Take no action if already activated
                if ($tnc.enable_nsx_on_dvpg -eq $true) {
                    My-Logger "Cluster: $clusterDisplayName already has NSX activated on DVPGs. Skipping..." "cyan"
                } else {
                    My-Logger "Found Cluster: $clusterDisplayName. Activating NSX on DVPGs..."
                    
                    # Update the flag
                    $tnc.enable_nsx_on_dvpg = $true
                    
                    # Convert back to JSON and PUT the payload back
                    $body = $tnc | ConvertTo-Json -Depth 10
                    $updateUrl = "$baseUrl/$($tnc.id)"
                    
                    $updateRequest = Invoke-WebRequest -Uri $updateUrl -Method PUT -Headers $headers -Body $body -SkipCertificateCheck
                    
                    if($updateRequest.StatusCode -eq 200) {
                        My-Logger "Successfully activated NSX on DVPGs for $clusterDisplayName."
                    } else {
                        My-Logger "Failed to update cluster $clusterDisplayName. Status Code: $($updateRequest.StatusCode)" "red"
                    }
                }
            }
        } else {
            My-Logger "No clusters (Transport Node Collections) were found." "yellow"
        }
    } else {
        My-Logger "Failed to fetch Host Transport Node Collections. Status Code: $($requests.StatusCode)" "red"
    }
}