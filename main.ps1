# ------------------------------------------------------------------[ MODULE.S ]
$ServerManagementModule = `
	Join-Path `
		-Path $PSScriptRoot `
		-ChildPath "Server-Management\Server-Management.psm1"
Import-Module $ServerManagementModule

# ----------------------------------------------------------------------[ MAIN ]

function main{
	$student1 = Get-NewStudent -last_name 'Paquet' -first_name 'Pierre Olivier' -program 'Informatique' -code 'PAQP2604'
	Write-Host $student1.password

	$employee1 = Get-NewEmployee -last_name 'Paquet' -first_name 'Pierre Olivier' -program 'Informatique' -type 'Personnel'
	Write-Host $employee1.password $employee1.type $employee1.username
	exit( 0 )
}

main
