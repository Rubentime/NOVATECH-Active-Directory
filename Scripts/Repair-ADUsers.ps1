Import-Module ActiveDirectory

$base = "OU=NOVATECH,DC=novatech,DC=local"

$users = Get-ADUser -Filter 'Enabled -eq $false' -SearchBase $base

$password = Read-Host "Nouveau mot de passe temporaire" -AsSecureString

$report = foreach ($user in $users) {

    try {

        Set-ADAccountPassword `
            -Identity $user `
            -Reset `
            -NewPassword $password `
            -ErrorAction Stop

        Set-ADUser `
            -Identity $user `
            -ChangePasswordAtLogon $true `
            -ErrorAction Stop

        Enable-ADAccount `
            -Identity $user `
            -ErrorAction Stop

        $status = "Repaired"

    }
    catch {
        $status = "Error: $($_.Exception.Message)"
    }

    [PSCustomObject]@{
        Username = $user.SamAccountName
        Status = $status
    }
}

$report | Export-Csv `
    -Path "C:\NOVATECH\Reports\users-repair.csv" `
    -NoTypeInformation `
    -Encoding UTF8

$report | Group-Object Status |
Select-Object Name, Count |
Format-Table -AutoSize