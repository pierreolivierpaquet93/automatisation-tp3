# ------------------------------------------------------------------[ CLASS.ES ]
# --------------------[ Account ]-----------------------------------------------
class Account {
	static [string[]]$programs = @(
		'Telecommunication',
		'Gestion',
		'Informatique'
	)
	static [string[]]$types = @(
		'Etudiant',
		'Enseignant',
		'Personnel'
	)
	# Properties
	[string]$last_name
	[string]$first_name
	[string]$type
	[string]$program
	[string]$username
	[string]$password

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
		$this.password = $pw
	}

	[string] SanitizeName( [string]$name ) {
		return $name.trimStart().trimEnd().Replace(' ', '-')
	}

	[void] SetType ( [string]$type ) {
		if ( $type -notin [Account]::types ) {
			throw "error: ${type}: invalid account type."
		}
		$this.type = $type
	}

	[void] SetProgram( [string]$program ) {
		# Optionnal program option.
		if ( [string]::IsNullOrWhiteSpace( $program )) {
			$this.program = $program
			return
		} elseif ( $program -notin [Account]::programs ) {
			throw "error: ${program}: invalid program."
		}
		$this.program = $program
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
