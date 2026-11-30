# ------------------------------------------------------------------[ MODULE.S ]
$ServerManagementModule = `
	Join-Path `
		-Path $PSScriptRoot `
		-ChildPath "Server-Management\Server-Management.psm1"
Import-Module $ServerManagementModule

# ----------------------------------------------------------------------[ MAIN ]

function main{
	$student1 = Get-NewStudent -last_name 'Paquet' -first_name 'pierre' -program 'Gestion' -code 'PAQP2604' -Verbose
	$student1.CreateADUser( $true )
	$student1.AddADGroups()
	$student1.CreateDir()

	$employee1 = Get-NewEmployee -last_name 'Paquet' -first_name 'pierre' -program 'Telecommunication' -type 'Personnel' -Verbose
	$employee1.CreateADUser( $true )
	$employee1.AddADGroups()
	$employee1.CreateDir()
	
	exit( 0 )
}

main
