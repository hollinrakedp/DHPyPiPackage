# DHPyPiPackage PowerShell Module

A PowerShell module for downloading and managing Python packages from PyPI. This module provides both pip-based and direct web-based download capabilities with interactive file selection and advanced filtering options.

## Features

- **Multiple download methods**: pip-based downloads with dependency resolution and direct web downloads without dependencies
- **Interactive file selection**: Enhanced grid view with detailed package information (version, file type, Python version, platform, ABI)
- **Advanced filtering**: Filter by file type, platform, Python version, and latest versions only
- **Cross-platform compatibility**: Works on Windows, Linux, and macOS
- **PowerShell version support**: Compatible with both PowerShell 5.1 and 7.x
- **Package organization**: Utilities for organizing downloaded packages with normalized names

## Installation

### From Source
1. Clone or download this repository
2. Import the module:
   ```powershell
   Import-Module .\DHPyPiPackage\DHPyPiPackage.psd1
   ```

### Prerequisites
For the best experience with PowerShell 7.5+, install the ConsoleGuiTools module:
```powershell
Install-Module Microsoft.PowerShell.ConsoleGuiTools
```

## Functions

### Get-PyPiPackage
Downloads Python packages from PyPI using pip with dependency resolution and platform targeting.

**Requirements**: Python and pip must be installed and accessible in PATH.

**Key Features**:
- Three parameter sets: Simple, Advanced, and Requirements
- Platform-specific downloads
- Python version targeting
- Requirements file support
- Dependency control
- Logging capabilities

**Examples**:
```powershell
# Simple download
Get-PyPiPackage -Name "requests" -Destination "C:\temp\pypi\"

# Advanced version targeting
Get-PyPiPackage -Name "numpy" -Destination "C:\temp\pypi\" -Version "1.21.0" -Operator ">="

# Platform-specific download
Get-PyPiPackage -Name "scipy" -Destination "C:\temp\pypi\" -PythonVersion "39" -Platform "linux_x86_64"

# Requirements file
Get-PyPiPackage -RequirementsFile ".\requirements.txt" -Destination "C:\temp\pypi\" -NoDeps
```

### Get-WebPyPiPackage
Downloads Python packages directly from PyPI's web interface with interactive file selection.

**Requirements**: None (works without Python installed).

**Key Features**:
- Interactive grid view selection (Out-ConsoleGridView/Out-GridView)
- Detailed package information columns
- Advanced filtering by file type, platform, Python version
- Latest version filtering
- Non-interactive automation mode
- Force overwrite capabilities

**Examples**:
```powershell
# Interactive selection with enhanced grid view
Get-WebPyPiPackage -Name "requests" -Destination "C:\temp\pypi\"

# Filter for source packages only
Get-WebPyPiPackage -Name "numpy" -Destination "C:\temp\pypi\" -FileType source

# Automated download of latest wheels for specific platform
Get-WebPyPiPackage -Name "scipy" -Destination "C:\temp\pypi\" -FileType wheel -PlatformFilter "win_amd64" -LatestOnly -NoInteractive

# Python version specific wheels
Get-WebPyPiPackage -Name "numpy" -Destination "C:\temp\pypi\" -FileType wheel -PythonVersionFilter "cp39" -PlatformFilter "win"
```

### Invoke-SortPyPiPackage
Organizes Python packages by normalizing their names and organizing them into directories.

**Key Features**:
- Python package name normalization
- Copy or move operations
- Force overwrite capabilities
- Proper directory structure creation

**Examples**:
```powershell
# Copy packages to organized structure
Invoke-SortPyPiPackage -Path "C:\Packages" -Destination "D:\SortedPackages"

# Move packages with force overwrite
Invoke-SortPyPiPackage -Path "C:\Packages" -Destination "D:\SortedPackages" -Move -Force
```

## Interactive Grid View Features

The `Get-WebPyPiPackage` function provides an enhanced interactive experience with the following columns:

- **FileName**: Complete filename of the package file
- **PackageName**: Normalized package name
- **Version**: Package version number
- **FileType**: Type of package (Wheel, Source)
- **PythonVersion**: Target Python version (for wheels)
- **Platform**: Target platform (for wheels)
- **ABI**: Application Binary Interface (for wheels)

You can sort and filter by any column to quickly find the packages you need.

## PowerShell Compatibility

- **PowerShell 5.1**: Uses Out-GridView for interactive selection
- **PowerShell 7.5+**: Automatically uses Out-ConsoleGridView if available, falls back to Out-GridView

## Common Workflows

### 1. Download Source Packages for Offline Installation
```powershell
Get-WebPyPiPackage -Name "requests", "urllib3", "certifi" -Destination "C:\offline-packages\" -FileType source -LatestOnly -NoInteractive
```

### 2. Download Platform-Specific Wheels
```powershell
Get-PyPiPackage -Name "numpy" -Destination "C:\wheels\" -Platform "win_amd64" -PythonVersion "39"
```

### 3. Interactive Package Selection
```powershell
Get-WebPyPiPackage -Name "django" -Destination "C:\temp\pypi\"
# Opens grid view for manual selection
```

### 4. Organize Downloaded Packages
```powershell
Invoke-SortPyPiPackage -Path "C:\temp\pypi\" -Destination "C:\organized-packages\" -Move
```

## Troubleshooting

### Out-GridView Issues in PowerShell 7.5+
If you experience issues with Out-GridView in PowerShell 7.+, install the ConsoleGuiTools module:
```powershell
Install-Module Microsoft.PowerShell.ConsoleGuiTools
```

### Python Not Found
For `Get-PyPiPackage`, ensure Python is installed and in your PATH:
```powershell
python --version
pip --version
```

## Version History

See [CHANGELOG.md](../CHANGELOG.md) for detailed version history and release notes.
