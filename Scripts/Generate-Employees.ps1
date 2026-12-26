$departments = @(
    @{Name="Direction"; Code="DIR"; OU="Direction"; Group="GG_Direction"; Count=5},
    @{Name="Informatique"; Code="IT"; OU="Informatique"; Group="GG_Informatique"; Count=15},
    @{Name="Ressources Humaines"; Code="RH"; OU="Ressources_Humaines"; Group="GG_RH"; Count=10},
    @{Name="Finance"; Code="FIN"; OU="Finance"; Group="GG_Finance"; Count=10},
    @{Name="Commercial"; Code="COM"; OU="Commercial"; Group="GG_Commercial"; Count=25},
    @{Name="Production"; Code="PROD"; OU="Production"; Group="GG_Production"; Count=35}
)

$employees = foreach ($department in $departments) {

    for ($i = 1; $i -le $department.Count; $i++) {

        $number = "{0:D3}" -f $i
        $username = "$($department.Code)$number".ToLower()

        [PSCustomObject]@{
            FirstName = "Employe"
            LastName = "$($department.Code)$number"
            Username = $username
            Department = $department.Name
            OU = $department.OU
            Group = $department.Group
        }
    }
}

$employees | Export-Csv `
    -Path "C:\NOVATECH\Data\employees.csv" `
    -NoTypeInformation `
    -Encoding UTF8

Write-Host "Employes generes : $($employees.Count)"