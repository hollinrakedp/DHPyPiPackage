function Invoke-SortPyPiPackage {
    <#
    .SYNOPSIS
    Organizes Python packages by normalizing their names and copying or moving them to a destination directory.

    .DESCRIPTION
    This function scans a specified directory for Python package files (.whl, .tar.gz, .zip), normalizes their names
    according to PEP 503 (Python Package Index simple repository API), and organizes them into subdirectories by
    package name.

    .NOTES
    Name         : Invoke-SortPyPiPackage
    Version      : 1.0.1
    Author       : Darren Hollinrake
    Date Created : 2024-03-05
    Date Updated : 2025-08-27

    .PARAMETER Path
    Specifies the directory where the Python package files are located. The default is 'C:\temp\pypi'.

    .PARAMETER Destination
    Specifies the destination directory where the normalized package files will be moved or copied. The default is 'C:\temp\pypi'.

    .PARAMETER Move
    A switch that, when used, moves the files to the destination directory instead of copying them.

    .PARAMETER Force
    A switch that forces the overwriting of existing files in the destination directory when moving or copying.

    .EXAMPLE
    Invoke-SortPyPiPackage -Path "C:\Packages" -Destination "D:\SortedPackages"

    Copies Python packages from the 'C:\Packages' directory to 'D:\SortedPackages', normalizing their names.

    .EXAMPLE
    Invoke-SortPyPiPackage -Path "C:\Packages" -Destination "D:\SortedPackages" -Move -Force

    Moves Python packages from the 'C:\Packages' directory to 'D:\SortedPackages', normalizing their names and forcing overwriting of existing files.

    .LINK
    https://packaging.python.org/en/latest/specifications/name-normalization/

    #>
    [CmdletBinding(SupportsShouldProcess)]
    param (
        [Parameter()]
        [string]$Path = "C:\temp\pypi",
        [Parameter()]
        [string]$Destination = "C:\temp\pypi",
        [Parameter()]
        [switch]$Move,
        [Parameter()]
        [switch]$Force
    )

    if (-not (Test-Path -Path $Path)) {
        throw "Source path '$Path' does not exist"
    }

    $PyPiPackages = Get-ChildItem -Path $Path -File

    $totalFiles = $PyPiPackages.Count
    $currentFile = 0
    $processedCount = 0
    $skippedCount = 0
    $errorCount = 0

    foreach ($Package in $PyPiPackages) {
        $currentFile++
        Write-Progress -Activity "Organizing Python Packages" -Status "Processing $($Package.Name)" -PercentComplete (($currentFile / $totalFiles) * 100)

        $NormalizedPackageName = (($Package.Name.ToLower()) -split '(?=-\d)')[0] -replace '\.+|_+', '-'
        $PackageDir = Join-Path -Path $Destination -ChildPath $NormalizedPackageName
        if (!(Test-Path -Path $PackageDir)) {
            Write-Verbose "Creating Directory: $PackageDir"
            New-Item -Path $PackageDir -ItemType Directory | Out-Null
        }
        if ($Move) {
            if ($PSCmdlet.ShouldProcess($Package.Name, "Move: Normalize to $NormalizedPackageName")) {
                Write-Output "Moving File: $($Package.Name)"
                try {
                    Move-Item -Path $Package.FullName -Destination $PackageDir -Force:$Force -ErrorAction Stop
                    $processedCount++
                }
                catch [System.IO.IOException] {
                    if ($_.Exception.Message -match "Cannot create a file when that file already exists.") {
                        Write-Warning "File already exists, use '-Force' to overwrite"
                        $skippedCount++
                    }
                    else {
                        $errorCount++
                        throw
                    }
                }
            }
        }
        else {
            if ($PSCmdlet.ShouldProcess($Package.Name, "Copy: Normalize to $NormalizedPackageName")) {
                $destinationFile = Join-Path -Path $PackageDir -ChildPath $Package.Name

                if ((Test-Path -Path $destinationFile) -and -not $Force) {
                    Write-Output "File already exists: $destinationFile"
                    $skippedCount++
                }
                else {
                    try {
                        Write-Output "Copying File: $($Package.Name)"
                        Copy-Item -Path $Package.FullName -Destination $PackageDir -Force:$Force -ErrorAction Stop
                        $processedCount++
                    }
                    catch {
                        Write-Warning "Failed to copy $($Package.Name): $($_.Exception.Message)"
                        $errorCount++
                    }
                }
            }
        }
    }
    Write-Progress -Activity "Organizing Python Packages" -Completed
    Write-Output "Operation completed: $processedCount processed, $skippedCount skipped, $errorCount errors"
    if ($skippedCount -gt 0) {
        Write-Warning "$skippedCount files were skipped. Use '-Force' to overwrite existing files."
    }
}
