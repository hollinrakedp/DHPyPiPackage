function Get-PyPiPackage {
    <#
    .SYNOPSIS
    Downloads Python packages from PyPI using pip.

    .DESCRIPTION
    Get-PyPiPackage is a PowerShell wrapper around pip's download functionality that provides a convenient interface
    for downloading Python packages with various configuration options. The function supports downloading individual
    packages, packages with specific versions, or packages from requirements files. It also supports platform-specific
    downloads and Python version targeting.

    This function requires Python to be installed and accessible in the system PATH. It uses pip's download command internally, so all pip download behaviors apply.

    .NOTES
    Name       : Get-PyPiPackage
    Author     : Darren Hollinrake
    Version    : 1.2
    DateCreated: 2023-07-17
    DateUpdated: 2025-08-27

    .PARAMETER Name
    Specifies the name of the Python package to download. This parameter is mandatory for Simple and Advanced parameter sets.

    .PARAMETER RequirementsFile
    Specifies the path to a requirements.txt file containing package specifications. This parameter is used with the Requirements parameter set.

    .PARAMETER Destination
    Specifies the destination directory where the downloaded packages will be stored. This parameter is mandatory for all parameter sets.
    The path will be automatically quoted and trailing backslashes will be removed.

    .PARAMETER Version
    Specifies the version of the package to download. Used only with the Advanced parameter set in combination with the Operator parameter.

    .PARAMETER Operator
    Specifies the version comparison operator to use with the Version parameter. Valid values are ==, >=, <=, >, <, !=, and ~=.
    The default value is '=='. This parameter is only used with the Advanced parameter set.

    .PARAMETER PythonVersion
    Specifies the Python version(s) to target for package compatibility. When specified, forces binary-only downloads.
    Can be used with Advanced and Requirements parameter sets.

    .PARAMETER Platform
    Specifies the target platform(s) for package downloads. When specified, forces binary-only downloads.
    Examples include 'win_amd64', 'linux_x86_64', 'manylinux1_x86_64', etc.
    Can be used with Advanced and Requirements parameter sets.

    .PARAMETER NoDeps
    When specified, prevents downloading of package dependencies. Only the specified package(s) will be downloaded.

    .PARAMETER Log
    Enables logging of the pip download process to a log file.

    .PARAMETER LogPath
    Specifies the path for the log file when logging is enabled. The default path is "$env:TEMP\Get-PyPiPackage_$(Get-Date -f yyyyMMdd).log".

    .EXAMPLE
    Get-PyPiPackage -Name "requests" -Destination "C:\temp\pypi\"

    Downloads the latest version of the requests package compatible with the current platform and Python version.

    .EXAMPLE
    Get-PyPiPackage -Name "numpy" -Destination "C:\temp\pypi\" -Version "1.21.0" -Operator ">="

    Downloads numpy version 1.21.0 or higher that's compatible with the current platform and Python version.

    .EXAMPLE
    Get-PyPiPackage -Name "scipy" -Destination "C:\temp\pypi\" -PythonVersion "39" -Platform "linux_x86_64"

    Downloads scipy for Python 3.9 and Linux x86_64 platform, forcing binary-only downloads.

    .EXAMPLE
    Get-PyPiPackage -RequirementsFile ".\requirements.txt" -Destination "C:\temp\pypi\" -NoDeps

    Downloads all packages listed in requirements.txt without their dependencies.

    .EXAMPLE
    Get-PyPiPackage -Name "django" -Destination "C:\temp\pypi\" -Log -LogPath "C:\logs\pip-download.log"

    Downloads django with logging enabled, saving the log to the specified path.

    .LINK
    https://pip.pypa.io/en/stable/cli/pip_download/

    .LINK
    https://pypi.org/

    #>
    [CmdletBinding(DefaultParameterSetName = 'Simple')]
    param (
        [Parameter(Mandatory, ParameterSetName = 'Simple')]
        [Parameter(Mandatory, ParameterSetName = 'Advanced')]
        [string]$Name,
        [Parameter(ParameterSetName = 'Requirements')]
        [string]$RequirementsFile,
        [Parameter(Mandatory)]
        [string]$Destination,
        [Parameter(ParameterSetName = 'Advanced')]
        [string]$Version,
        [Parameter(ParameterSetName = 'Advanced')]
        [ValidateSet('==', '>=', '<=', '>', '<', '!=', '~=')]
        [string]$Operator = '==',
        [Parameter(ParameterSetName = 'Advanced')]
        [Parameter(ParameterSetName = 'Requirements')]
        [ValidatePattern('^\d+$')]
        [string[]]$PythonVersion,
        [Parameter(ParameterSetName = 'Advanced')]
        [Parameter(ParameterSetName = 'Requirements')]
        [string[]]$Platform,
        [Parameter()]
        [switch]$NoDeps,
        [Parameter()]
        [switch]$Log,
        [Parameter()]
        [string]$LogPath = "$env:TEMP\Get-PyPiPackage_$(Get-Date -f yyyyMMdd).log"
    )

    begin {
        if (-not (Get-Command python -ErrorAction SilentlyContinue)) {
            throw "Python is not installed or not in PATH"
        }
    }

    process {
        $PkgArgs = "-m pip download --dest `"$($Destination.TrimEnd("\"))`" "

        if ($NoDeps) {
            $PkgArgs += '--no-deps '
        }

        switch ($PSCmdlet.ParameterSetName) {
            Simple { $PkgArgs += "$Name " }
            Advanced { $PkgArgs += "$Name$Operator$Version " }
            Requirements { $PkgArgs += "-r $RequirementsFile " }
        }

        switch ($PSBoundParameters.Keys) {
            Platform {
                [bool]$BinaryOnly = $true
                foreach ($PlatType in $Platform) {
                    $PkgArgs += "--platform $PlatType "
                }
            }
            PythonVersion {
                [bool]$BinaryOnly = $true
                foreach ($PyVer in $PythonVersion) {
                    $PkgArgs += "--python-version $PyVer "
                }
            }
        }

        if ($BinaryOnly) {
            $PkgArgs += "--only-binary=:all: "
        }

        if ($Log) {
            Write-Verbose "Log File: $LogPath"
            $PkgArgs += "--log `"$LogPath`" "
        }
        Write-Verbose "Package Arguments: $PkgArgs"
        Write-Verbose "Starting download process..."

        try {
            Start-Process -FilePath python -ArgumentList $PkgArgs -Wait -NoNewWindow
            Write-Verbose "Download completed successfully"
        }
        catch {
            Write-Error "Failed to download package: $_"
        }
    }

    end {
        Write-Output "Package download operation completed"
    }
}
