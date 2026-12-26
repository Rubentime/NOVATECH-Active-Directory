$root = "C:\Shares"

$services = @(
    "Direction",
    "Informatique",
    "RH",
    "Finance",
    "Commercial",
    "Production"
)

foreach ($service in $services) {

    $path = "$root\$service"

    icacls $path /inheritance:r

    icacls $path /grant:r "*S-1-5-18:(OI)(CI)F"

    icacls $path /grant:r "*S-1-5-32-544:(OI)(CI)F"

    icacls $path /grant:r "NOVATECH\DL_${service}_RW:(OI)(CI)M"

    icacls $path /grant:r "NOVATECH\DL_${service}_RO:(OI)(CI)RX"
}

$common = "$root\Commun"

icacls $common /inheritance:r

icacls $common /grant:r "*S-1-5-18:(OI)(CI)F"

icacls $common /grant:r "*S-1-5-32-544:(OI)(CI)F"

icacls $common /grant:r "NOVATECH\DL_Commun_RW:(OI)(CI)M"