<#
.SYNOPSIS
    Bulk-create Active Directory users from a CSV file.

.DESCRIPTION
    Reads a CSV file with columns: Username,FullName,Department,OU
    Creates each user in AD with a random temporary password and
    forces a password change at first logon.

.PARAMETER CsvPath
    Path to the CSV file containing user data.

.PARAMETER Domain
    Active Directory domain used for the user principal name.

.EXAMPLE
    .\Bulk-CreateADUsers.ps1 -CsvPath ".\users.csv" -Domain "yourdomain.local"

.NOTES
    Requires the ActiveDirectory PowerShell module (RSAT) and
    must be run with appropriate AD permissions.
#>

param(
    [Parameter(Mandatory = $true)]
    [string]$CsvPath,

    [Parameter(Mandatory = $false)]
    [string]$Domain = "yourdomain.local"
)

Import-Module ActiveDirectory -ErrorAction Stop
Add-Type -AssemblyName System.Web

$LogFile = "user_creation_log_$(Get-Date -Format 'yyyy-MM-dd_HHmmss').csv"
$Results = @()

if (-not (Test-Path $CsvPath)) {
    Write-Error "CSV file not found: $CsvPath"
    exit 1
}

$Users = Import-Csv -Path $CsvPath

foreach ($User in $Users) {
    $Username   = $User.Username.Trim()
    $FullName   = $User.FullName.Trim()
    $Department = $User.Department.Trim()
    $OU         = $User.OU.Trim()

    if ([string]::IsNullOrWhiteSpace($Username)) { continue }

    if (Get-ADUser -Filter "SamAccountName -eq '$Username'" -ErrorAction SilentlyContinue) {
        Write-Host "SKIPPED: $Username already exists." -ForegroundColor Yellow
        $Results += [PSCustomObject]@{
            Username = $Username; Status = "Skipped (already exists)"; TempPassword = ""
        }
        continue
    }

    # Generate a random temporary password
    $TempPassword = [System.Web.Security.Membership]::GeneratePassword(12, 3)
    $SecurePassword = ConvertTo-SecureString $TempPassword -AsPlainText -Force

    $NameParts = $FullName -split ' '
    $GivenName = $NameParts[0]
    $Surname   = if ($NameParts.Count -gt 1) { $NameParts[-1] } else { "" }

    try {
        New-ADUser `
            -Name $FullName `
            -SamAccountName $Username `
            -UserPrincipalName "$Username@$Domain" `
            -GivenName $GivenName `
            -Surname $Surname `
            -Department $Department `
            -Path $OU `
            -AccountPassword $SecurePassword `
            -ChangePasswordAtLogon $true `
            -Enabled $true

        Write-Host "CREATED: $Username ($FullName)" -ForegroundColor Green
        $Results += [PSCustomObject]@{
            Username = $Username; Status = "Created"; TempPassword = $TempPassword
        }
    }
    catch {
        Write-Host "ERROR creating $Username : $_" -ForegroundColor Red
        $Results += [PSCustomObject]@{
            Username = $Username; Status = "Error: $_"; TempPassword = ""
        }
    }
}

$Results | Export-Csv -Path $LogFile -NoTypeInformation
Write-Host "`nDone. Results saved to $LogFile" -ForegroundColor Cyan
Write-Host "IMPORTANT: This file contains plaintext temporary passwords. Secure or delete it after distributing credentials." -ForegroundColor Yellow
