Import-Module ActiveDirectory

$employees = Import-Csv "C:\NOVATECH\Data\employees.csv"

$domainPath = "OU=NOVATECH,DC=novatech,DC=local"

$password = Read-Host "Mot de passe temporaire du laboratoire" -AsSecureString

$report = foreach ($employee in $employees) {

    $username = $employee.Username
    $ouPath = "OU=$($employee.OU),$domainPath"

    try {

        $existing = Get-ADUser -Filter "SamAccountName -eq '$username'"

        if ($existing) {
            $status = "Already exists"
        }
        else {

            New-ADUser `
                -Name "$($employee.FirstName) $($employee.LastName)" `
                -GivenName $employee.FirstName `
                -Surname $employee.LastName `
                -SamAccountName $username `
                -UserPrincipalName "$username@novatech.local" `
                -Department $employee.Department `
                -Path $ouPath `
                -AccountPassword $password `
                -Enabled $true `
                -ChangePasswordAtLogon $true `
                -ErrorAction Stop

            $status = "Created"
        }

        Add-ADGroupMember `
            -Identity $employee.Group `
            -Members $username `
            -ErrorAction Stop

    }
    catch {
        $status = "Error: $($_.Exception.Message)"
    }

    [PSCustomObject]@{
        Username = $username
        Department = $employee.Department
        Group = $employee.Group
        Status = $status
    }
}

$report | Export-Csv `
    -Path "C:\NOVATECH\Reports\users-import.csv" `
    -NoTypeInformation `
    -Encoding UTF8

$report | Group-Object Status |
Select-Object Name, Count |
Format-Table -AutoSize