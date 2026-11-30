# ------------------------------------------------------------------[ CLASS.ES ]
# --------------------[ Account ]-----------------------------------------------
class Account {
	static [string]$server		= 'SV01-AD.paquet.lan'
	static [string]$parent_path	= 'C:\automatisation\'
	static [string[]]$programs	= @(
		'Telecommunication',
		'Gestion',
		'Informatique'
	)
	static [hashtable]$types	= @{
		'Etudiant'		= @( "Etudiants",	"All" )
		'Enseignant'	= @( "Enseignants",	"All" )
		'Personnel'		= @( "Personnel",	"All" )
	}
	static [int]$max_tries	= 15
	# Properties
	[string]$last_name
	[string]$first_name
	[string]$type
	[string]$program
	[string]$username
	[securestring]$password

	# Constructor
	Account(
		[string]$last_name,
		[string]$first_name,
		[string]$type,
		[string]$program
	){
		$this.last_name		= $this.SanitizeName( $last_name )
		$this.first_name	= $this.SanitizeName( $first_name )
		$this.SetType( $type )
		$this.SetProgram( $program )
		$this.SetUsername( $this.last_name, $this.first_name )
		$this.password		= $null
	}

	[void] SetUsername( [string]$last_name, [string]$first_name ){
		$this.username = ("${last_name}.${first_name}").ToLower()
	}

	[void] SetPassword( [string]$pw ) {
		Write-Verbose $pw
		$this.password = ConvertTo-SecureString -AsPlainText -Force $pw
	}

	[string] SanitizeName( [string]$name ) {
		return $name.trimStart().trimEnd().Replace(' ', '-')
	}

	[void] SetType ( [string]$type ) {
		<#
			.DESCRIPTION
				Validates that the provided user 'type' is contained within the
				'Account' class allowed types.
		#>
		if ( $type -notin [Account]::types.Keys ) {
			throw "error: ${type}: invalid account type."
		}
		$this.type = $type
	}

	[void] SetProgram( [string]$program ) {
		<#
			.DESCRIPTION
				Validates that the provided 'program' is either $null or empty,
				meaning that it's optionnal, OR else if it is contained within
				the 'Account' class allowed programs.
		#>
		if ( [string]::IsNullOrWhiteSpace( $program )) {
			$this.program = $program
			return
		} elseif ( $program -notin [Account]::programs ) {
			throw "error: ${program}: invalid program."
		}
		$this.program = $program
	}

	[void] CreateADUser( [bool]$enabled ) {
		$account_param = @{
			Name					= $this.username
			AccountPassword			= $this.password
			Enabled					= $enabled
			ChangePasswordAtLogon	= $enabled
			ErrorAction				= "Stop"
		}
		$try = 0
		while ( $try -lt ([Account]::max_tries) ) {
			try {
				New-ADUser @account_param
				$this.username = $account_param['Name']
				break
			} catch {
				Write-Host "error: $($account_param['Name']): may exists."
				$account_param['Name'] = $this.username + "$($try + 1)"
				Write-Host "warning: next try '$($account_param['Name'])'."
			}
			$try += 1
		}
	}

	[void] AddADGroups() {
		$user = `
			Get-ADUser `
				-Filter "SamAccountName -eq `"$($this.username)`"" `
				-Server ([Account]::server)
		if ( -not $user ) { return }
		foreach ( $group in [Account]::types[$this.type] ) {
			$tmp = `
				Get-ADGroup `
					-Filter "Name -eq `"${group}`"" `
					-Server ([Account]::server)
			if ( -not $tmp ) { continue }
			try {
				Add-ADGroupMember `
					-Identity $tmp `
					-Members $user `
					-Server ([Account]::server) `
					-ErrorAction Stop
			} catch {
				Write-Host `
					"error: cannot add '$($this.username)' to '${group}' group."
			}
		}
	}

	[void] CreateDir() {
		if ( (Test-Path -Path ([Account]::parent_path )) -eq $false ) {
			New-Item -Type Directory -Path ([Account]::parent_path) | Out-Null
		}
		$parent_dir = if ( $this.program ) { $this.program } else { "General" }
		$dir = Join-Path -Path ([Account]::parent_path) -ChildPath $parent_dir
		$dir = Join-Path -path $dir -ChildPath $this.username
		if ( (Test-Path -Path $dir) -eq $false ) {
			New-Item -Type Directory -Path $dir | Out-Null
		}
	}
}

# --------------------[ Student ]-----------------------------------------------

class Student : Account {
	static [string]$suffix	= '@Etud'
	[string]$code
	Student (
		[string]$last_name,
		[string]$first_name,
		[string]$program,
		[string]$code
	) : base(
		$last_name,
		$first_name,
		'Etudiant',
		$program
	){
		$this.SetCode( $code )
		$this.SetPassword( "$($this.code)$([Student]::suffix)" )
	}

	[void] SetCode ( [string]$code ){
		<#
			.DESCRIPTION
				Mandatory for any Student class instance.
		#>
		if ( $code -notmatch "^[A-Za-z]{4}[0-9]{4}$" ){
			throw "error: ${code} :invalid student code."
		}
		$this.code = $code.ToUpper()
	}
}

# --------------------[ Employee ]----------------------------------------------

class Employee : Account {
	static [string]$prefix	= 'Psl@'
	static [int]$min_pw_len	= 10000000
	static [int]$max_pw_len	= 99999999

	[int]$id
	Employee (
		[string]$last_name,
		[string]$first_name,
		[string]$program,
		[string]$type
	) : base(
		$last_name,
		$first_name,
		$type,
		$program
	){
		$this.id = Get-Random `
			-Minimum ([Employee]::min_pw_len) `
			-Maximum ([Employee]::max_pw_len)
		$this.SetPassword( "$([Employee]::prefix)$($this.id)" )
	}
}

# ----------------------------------------------------------------[ FUNCTION.S ]

function Get-NewStudent {
	[cmdletbinding()]
	param(
		[Parameter(Mandatory=$true)][ValidateLength(1,25)]
		[string]$last_name,
		[Parameter(Mandatory=$true)][ValidateLength(1,25)]
		[string]$first_name,
		[string]$program,
		[Parameter(Mandatory=$true)]
		[string]$code
	)
	$new = [Student]::new(
		$last_name,
		$first_name,
		$program,
		$code
	)
	return $new
}

function Get-NewEmployee {
	[cmdletbinding()]
	param(
		[Parameter(Mandatory=$true)][ValidateLength(1,25)]
		[string]$last_name,
		[Parameter(Mandatory=$true)][ValidateLength(1,25)]
		[string]$first_name,
		[string]$program,
		[Parameter(Mandatory=$true)]
		[string]$type
	)
	$new = [Employee]::new(
		$last_name,
		$first_name,
		$program,
		$type
	)
	return $new
}
