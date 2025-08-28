function Get-WebPyPiPackage {
    <#
    .SYNOPSIS
    Downloads Python packages directly from PyPI's web interface with interactive file selection.

    .DESCRIPTION
    Get-WebPyPiPackage provides a direct method for downloading Python package files from PyPI's simple repository interface (https://pypi.org/simple). Unlike pip-based downloads, this function offers interactive file selection through Out-ConsoleGridView (PowerShell 7.x) or Out-GridView (Windows PowerShell 5.1) with detailed columns for package information (version, file type, Python version, platform, ABI), allowing you to choose specific package versions and file types (wheels, source distributions, etc.) without any build system processing.

    This function is ideal for downloading source distributions (.tar.gz files) or specific wheel files without triggering pip's dependency resolution or build processes.

    This works without requiring Python being installed on the system.

    This function does NOT download package dependencies automatically

    .PARAMETER Name
    Specifies one or more Python package names to download. The function will query PyPI's simple
    interface for each package and present available files for selection.

    .PARAMETER Destination
    Specifies the destination directory where the selected package files will be downloaded.
    The directory will be created if it doesn't exist.

    .PARAMETER FileType
    Filters files by type. Valid values are 'wheel', 'source', or 'all'.
    - 'wheel': Only .whl files (binary distributions)
    - 'source': Only .tar.gz files (source distributions)
    - 'all': All file types (default)

    .PARAMETER PlatformFilter
    Filters wheel files by platform (e.g., 'win_amd64', 'linux_x86_64', 'macosx_10_9_x86_64').
    Only applies when FileType is 'wheel' or 'all'. Supports partial matching.

    .PARAMETER PythonVersionFilter
    Filters wheel files by Python version (e.g., 'cp39', 'cp310', 'py3').
    Only applies when FileType is 'wheel' or 'all'. Supports partial matching.

    .PARAMETER LatestOnly
    When specified, only shows files from the latest version of each package.
    Useful for reducing the number of options when you only want the newest release.

    .PARAMETER NoInteractive
    When specified, automatically downloads all files matching the filter criteria without
    showing the interactive grid view selection. Useful for automation scenarios.

    .PARAMETER Force
    When specified, overwrites existing files in the destination directory.
    By default, existing files are skipped.

    .EXAMPLE
    Get-WebPyPiPackage -Name "requests" -Destination "C:\temp\pypi\"

    Opens an enhanced grid view showing all available files for the requests package with columns for
    FileName, PackageName, Version, FileType, PythonVersion, Platform, and ABI. You can sort and filter
    by any column to find specific versions or platforms.

    .EXAMPLE
    Get-WebPyPiPackage -Name "numpy" -Destination "C:\temp\pypi\" -FileType source

    Shows only source distribution files (.tar.gz) for numpy in the interactive grid view with
    detailed package information columns.

    .EXAMPLE
    Get-WebPyPiPackage -Name "scipy" -Destination "C:\temp\pypi\" -FileType wheel -PlatformFilter "win_amd64"

    Shows only Windows 64-bit wheel files for scipy in the interactive selection.

    .EXAMPLE
    Get-WebPyPiPackage -Name "django" -Destination "C:\temp\pypi\" -LatestOnly -NoInteractive

    Automatically downloads all files from the latest version of django without interactive selection.

    .EXAMPLE
    Get-WebPyPiPackage -Name "requests" -Destination "C:\temp\pypi\" -FileType source -NoInteractive -Force

    Automatically downloads all source files for requests, overwriting any existing files.

    .EXAMPLE
    Get-WebPyPiPackage -Name "numpy" -Destination "C:\temp\pypi\" -FileType wheel -PythonVersionFilter "cp39" -PlatformFilter "win"

    Shows only Python 3.9 compatible wheels for Windows platforms in the interactive selection.

    .NOTES
    Name         - Get-WebPyPiPackage
    Version      - 2.0
    Author       - Darren Hollinrake
    Date Created - 2024-03-05
    Date Updated - 2025-08-27

    PowerShell 7.5+ has an issue with Out-GridView, install the Microsoft.PowerShell.ConsoleGuiTools module:
        Install-Module Microsoft.PowerShell.ConsoleGuiTools

    This provides Out-ConsoleGridView which works better than Out-GridView in PowerShell 7.x environments.

    .LINK
    https://pypi.org/simple

    .LINK
    https://peps.python.org/pep-0503/

    #>
    [CmdletBinding()]
    param (
        [Parameter(Mandatory, ValueFromPipelineByPropertyName)]
        [string[]]$Name,
        [Parameter(Mandatory, ValueFromPipelineByPropertyName)]
        [string]$Destination,
        [Parameter()]
        [ValidateSet('wheel', 'source', 'all')]
        [string]$FileType = 'all',
        [Parameter()]
        [string]$PlatformFilter,
        [Parameter()]
        [string]$PythonVersionFilter,
        [Parameter()]
        [switch]$LatestOnly,
        [Parameter()]
        [switch]$NoInteractive,
        [Parameter()]
        [switch]$Force
    )

    begin {
        $PyPiUri = "https://pypi.org/simple"
    }

    process {
        if (! (Test-Path -Path $Destination)) {
            New-Item -Path $Destination -ItemType Directory -Force | Out-Null
        }
        $PackageDownloads = @()
        Write-Progress -Id 0 -Activity "Package File Selection" -Status "Step 1 of 2"
        $iName = 0
        $NameCnt = $Name.Count
        foreach ($Package in $Name) {
            $iName++
            $PackageUri = "$PyPiUri/$Package"
            Write-Progress -Id 1 -ParentId 0 -Activity "Processing package $iName of $NameCnt" -Status "Package: $Package"

            try {
                $PackageLinks = (Invoke-WebRequest -Uri $PackageUri).Links

                $FilteredLinks = $PackageLinks | Where-Object {
                    # Extract filename from href URL
                    $fileName = [System.IO.Path]::GetFileName(($_.href -split '#')[0])
                    $include = $true

                    if ($FileType -ne 'all') {
                        switch ($FileType) {
                            'wheel' { $include = $fileName -like '*.whl' }
                            'source' { $include = $fileName -like '*.tar.gz' }
                        }
                    }

                    if ($include -and $PlatformFilter -and $fileName -like '*.whl') {
                        $include = $fileName -like "*$PlatformFilter*"
                    }

                    if ($include -and $PythonVersionFilter -and $fileName -like '*.whl') {
                        $include = $fileName -like "*$PythonVersionFilter*"
                    }

                    return $include
                }

                if ($LatestOnly -and $FilteredLinks.Count -gt 0) {
                    # Extract version information and find the latest
                    $VersionedFiles = $FilteredLinks | ForEach-Object {
                        $fileName = [System.IO.Path]::GetFileName(($_.href -split '#')[0])
                        if ($fileName -match '^([^-]+)-(.+?)\.(tar\.gz|whl)$') {
                            $versionString = $matches[2]
                            # Try to convert to System.Version for proper comparison, fall back to string comparison
                            $version = $null
                            try {
                                # Handle common version formats like 2.32.3, 1.0.0, etc.
                                if ($versionString -match '^\d+(\.\d+)*') {
                                    $version = [System.Version]$matches[0]
                                }
                            }
                            catch {
                                # Fall back to string comparison for complex versions
                                $version = $versionString
                            }

                            [PSCustomObject]@{
                                Link          = $_
                                FileName      = $fileName
                                Package       = $matches[1]
                                VersionString = $versionString
                                Version       = $version
                                Extension     = $matches[3]
                            }
                        }
                    } | Where-Object { $_ -ne $null }

                    if ($VersionedFiles.Count -gt 0) {
                        $SortedFiles = $VersionedFiles | Sort-Object {
                            if ($_.Version -is [System.Version]) {
                                $_.Version
                            }
                            else {
                                $_.VersionString
                            }
                        } -Descending

                        $LatestVersionString = $SortedFiles[0].VersionString
                        $FilteredLinks = ($VersionedFiles | Where-Object { $_.VersionString -eq $LatestVersionString }).Link
                    }
                }

                if ($FilteredLinks.Count -eq 0) {
                    Write-Warning "No files found for package '$Package' matching the specified filters."
                    continue
                }

                # Interactive or automatic selection
                if ($NoInteractive) {
                    Write-Verbose "Auto-selecting $($FilteredLinks.Count) files for package '$Package'"
                    $PackageDownloads += $FilteredLinks
                }
                else {
                    $DisplayLinks = @()

                    foreach ($Link in $FilteredLinks) {
                        $FileName = [System.IO.Path]::GetFileName(($Link.href -split '#')[0])

                        # Initialize default values
                        $PackageName = $Package
                        $Version = "Unknown"
                        $DisplayFileType = "Unknown"
                        $PythonVersion = "N/A"
                        $Platform = "N/A"
                        $ABI = "N/A"

                        # Parse wheel files for detailed information
                        if ($FileName -like "*.whl") {
                            $DisplayFileType = "Wheel"
                            # Wheel filename format: {package}-{version}(-{build tag})?-{python tag}-{abi tag}-{platform tag}.whl
                            if ($FileName -match '^([^-]+)-([^-]+)-([^-]+)-([^-]+)-([^-]+)\.whl$') {
                                $PackageName = $matches[1]
                                $Version = $matches[2]
                                $PythonVersion = $matches[3]
                                $ABI = $matches[4]
                                $Platform = $matches[5]
                            }
                            # Handle wheel with build tag: {package}-{version}-{build tag}-{python tag}-{abi tag}-{platform tag}.whl
                            elseif ($FileName -match '^([^-]+)-([^-]+)-([^-]+)-([^-]+)-([^-]+)-([^-]+)\.whl$') {
                                $PackageName = $matches[1]
                                $Version = $matches[2]
                                # build tag $matches[3] (Skip)
                                $PythonVersion = $matches[4]
                                $ABI = $matches[5]
                                $Platform = $matches[6]
                            }
                        }
                        # Parse source files
                        elseif ($FileName -like "*.tar.gz") {
                            $DisplayFileType = "Source"
                            if ($FileName -match '^([^-]+)-(.+?)\.tar\.gz$') {
                                $PackageName = $matches[1]
                                $Version = $matches[2]
                                $Platform = "Any"
                                $PythonVersion = "Any"
                                $ABI = "Any"
                            }
                        }

                        $DisplayObject = [PSCustomObject]@{
                            FileName      = $FileName
                            PackageName   = $PackageName
                            Version       = $Version
                            FileType      = $DisplayFileType
                            PythonVersion = $PythonVersion
                            Platform      = $Platform
                            ABI           = $ABI
                            OriginalLink  = $Link
                        }

                        $DisplayLinks += $DisplayObject
                    }

                    $GridViewData = $DisplayLinks | Select-Object FileName, PackageName, Version, FileType, PythonVersion, Platform, ABI

                    # Use Out-ConsoleGridView if available, fallback to Out-GridView
                    $Selected = $null
                    if (Get-Command Out-ConsoleGridView -ErrorAction SilentlyContinue) {
                        $Selected = $GridViewData | Out-ConsoleGridView -Title "Package: $Package ($($FilteredLinks.Count) files available) - Select files to download"
                    }
                    else {
                        $Selected = $GridViewData | Out-GridView -PassThru -Title "Package: $Package ($($FilteredLinks.Count) files available) - Select files to download"
                    }

                    if ($Selected) {
                        $SelectedFileNames = $Selected.FileName
                        $PackageDownloads += $DisplayLinks | Where-Object { $_.FileName -in $SelectedFileNames } | ForEach-Object { $_.OriginalLink }
                    }
                }
            }
            catch {
                Write-Error "Failed to retrieve package information for '$Package': $($_.Exception.Message)"
            }
        }
        Write-Progress -Id 1 -ParentId 0 -Activity "Package File Selection Complete" -Completed

        if ($PackageDownloads.Count -eq 0) {
            Write-Warning "No files selected for download."
            return
        }

        Write-Progress -Id 0 -Activity "Package File Download" -Status "Step 2 of 2"
        $i = 0
        $PkgDLCnt = $PackageDownloads.Count
        $DownloadedFiles = @()

        foreach ($PackageDownload in $PackageDownloads) {
            $i++
            # Extract filename from href URL
            $FileName = [System.IO.Path]::GetFileName(($PackageDownload.href -split '#')[0])
            Write-Progress -Id 2 -ParentId 0 -Activity "Downloading $i of $PkgDLCnt" -Status "File: $FileName" -PercentComplete (($i / $PkgDLCnt) * 100)
            $OutFile = Join-Path -Path $Destination -ChildPath $FileName

            $ShouldDownload = $Force -or (-not (Test-Path $OutFile))

            if ($ShouldDownload) {
                try {
                    Invoke-WebRequest -Uri $PackageDownload.href -OutFile $OutFile
                    Write-Verbose "Downloaded: $FileName"
                    $DownloadedFiles += $OutFile
                }
                catch {
                    Write-Error "Failed to download '$FileName': $($_.Exception.Message)"
                }
            }
            else {
                Write-Verbose "File already exists (use -Force to overwrite): $FileName"
            }
        }

        Write-Progress -Id 2 -ParentId 0 -Activity "Download Complete" -Completed
        Write-Progress -Id 0 -Activity "Complete" -Completed

        if ($DownloadedFiles.Count -gt 0) {
            Write-Host "Successfully downloaded $($DownloadedFiles.Count) file(s) to: $Destination" -ForegroundColor Green
        }
    }

    end {}
}
