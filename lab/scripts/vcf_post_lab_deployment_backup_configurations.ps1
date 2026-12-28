# Author: Ryan Lakey
# Description: Automating SDDC Manager Backup Configuration post-deployment

# SDDC Manager
$SDDC_FQDN="sddcmgr.vcf.lab"
$SDDC_USERNAME="administrator@vsphere.local"
$SDDC_PASSWORD='change-it'

# Backup Target Details
$BACKUP_SERVER = "vis.vcf.lab"
$BACKUP_PORT = 22
$BACKUP_PROTOCOL = "SFTP"
$BACKUP_USERNAME = "backup"
$BACKUP_PASSWORD = 'change-it'
$BACKUP_DIRECTORY = "/backup"
$BACKUP_PASSPHRASE = 'change-it'

# Define the fingerprint here to bypass Windows ssh-keyscan KEX errors.
# Example: "SHA256:eYnfje7FsXKTvZLklv61O6WbzyQbALKJk1eps6E"
# Get from backup server by running "ssh-keygen -lf /etc/ssh/ssh_host_rsa_key.pub"
$BACKUP_FINGERPRINT = "" 

# Actions to perform
$updateBackupConfig = $true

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

Function Get-SshFingerprint {
    param(
        [Parameter(Mandatory=$true)][String]$Server,
        [Parameter(Mandatory=$false)][Int]$Port = 22
    )
    
    # Check if fingerprint was manually provided in variables
    if (-not [string]::IsNullOrWhiteSpace($script:BACKUP_FINGERPRINT)) {
        My-Logger "Using statically provided SSH Fingerprint from variables..." "cyan"
        return $script:BACKUP_FINGERPRINT
    }
    
    My-Logger "Attempting to retrieve SSH fingerprint dynamically from ${Server}:${Port}..." "yellow"
    
    try {
        $keys = ssh-keyscan.exe -p $Port $Server 2>$null
        
        if (-not $keys) { 
            throw "ssh-keyscan failed to fetch keys (likely an unsupported KEX method). Please populate `$BACKUP_FINGERPRINT manually." 
        }
        
        $fingerprints = $keys | ssh-keygen.exe -lf -
        
        foreach ($line in $fingerprints) {
            if ($line -match "(SHA256:[A-Za-z0-9\+\/=]+)") {
                $fingerprint = $matches[1]
                My-Logger "Successfully retrieved fingerprint: $fingerprint"
                return $fingerprint
            }
        }
        throw "Could not parse a SHA256 fingerprint from the server response."
    } catch {
        My-Logger "Error fetching SSH fingerprint: $_" "red"
        return $null
    }
}

if($updateBackupConfig) {
    My-Logger "Authenticating to SDDC Manager API to obtain Bearer token..."
    $authUrl = "https://${SDDC_FQDN}/v1/tokens"
    
    $authBody = @{
        username = $SDDC_USERNAME
        password = $SDDC_PASSWORD
    } | ConvertTo-Json
    
    try {
        $authRequest = Invoke-WebRequest -Uri $authUrl -Method POST -Body $authBody -ContentType "application/json" -SkipCertificateCheck
        $token = ($authRequest.Content | ConvertFrom-Json).accessToken
    } catch {
        My-Logger "Failed to authenticate to SDDC Manager. Check credentials." "red"
        Exit
    }

    $headers = @{
        Authorization = "Bearer $token"
        "Content-Type" = "application/json"
    }

    My-Logger "Fetching current SDDC Manager backup configuration..."
    $baseUrl = "https://${SDDC_FQDN}/v1/system/backup-configuration"
    
    try {
        $getConfigRequest = Invoke-WebRequest -Uri $baseUrl -Method GET -Headers $headers -SkipCertificateCheck
        $currentConfig = $getConfigRequest.Content | ConvertFrom-Json -Depth 10
        
        # Idempotency Check
        $isConfigured = $false
        
        if ($null -ne $currentConfig.backupLocations -and $currentConfig.backupLocations.Count -gt 0) {
            $currentLocation = $currentConfig.backupLocations | Where-Object { $_.protocol -eq $BACKUP_PROTOCOL }
            
            if ($currentLocation.server -eq $BACKUP_SERVER -and $currentLocation.directoryPath -eq $BACKUP_DIRECTORY) {
                $isConfigured = $true
            }
        }

        if ($isConfigured) {
            My-Logger "SDDC Manager backup configuration is already pointed to $BACKUP_SERVER. Skipping..." "cyan"
        } else {
            My-Logger "Target configuration does not match. Updating SDDC Manager Backup Configuration..."
            
            $dynamicFingerprint = Get-SshFingerprint -Server $BACKUP_SERVER -Port $BACKUP_PORT
            
            if ($null -eq $dynamicFingerprint) {
                My-Logger "Aborting configuration update due to missing SSH fingerprint. Please manually fetch it from your backup server and set it in the script." "red"
                Exit
            }

            $backupSpec = @{
                backupLocations = @(
                    @{
                        server = $BACKUP_SERVER
                        port = $BACKUP_PORT
                        protocol = $BACKUP_PROTOCOL
                        username = $BACKUP_USERNAME
                        password = $BACKUP_PASSWORD 
                        directoryPath = $BACKUP_DIRECTORY
                        sshFingerprint = $dynamicFingerprint
                    }
                )
                backupSchedules = @(
                    @{
                        resourceType = "SDDC_MANAGER"
                        takeScheduledBackups = $true
                        frequency = "WEEKLY"
                        daysOfWeek = @("MONDAY", "WEDNESDAY", "SATURDAY")
                        hourOfDay = 6
                        minuteOfHour = 0
                        takeBackupOnStateChange = $false
                        retentionPolicy = @{
                            numberOfMostRecentBackups = 7
                            numberOfDaysOfHourlyBackups = 7
                            numberOfDaysOfDailyBackups = 30
                        }
                    }
                )
                encryption = @{
                    passphrase = $BACKUP_PASSPHRASE
                }
            }

            $body = $backupSpec | ConvertTo-Json -Depth 10
            
            $updateRequest = Invoke-WebRequest -Uri $baseUrl -Method PUT -Headers $headers -Body $body -SkipCertificateCheck
            
            if($updateRequest.StatusCode -in @(200, 202, 204)) {
                My-Logger "Successfully updated SDDC Manager Backup Configuration."
            } else {
                My-Logger "Failed to update backup configuration. Status Code: $($updateRequest.StatusCode)" "red"
            }
        }
    } catch {
        My-Logger "API request failed. Error: $_" "red"
    }
}