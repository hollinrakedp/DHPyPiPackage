# Changelog

All notable changes to the DHPyPiPackage module will be documented in this file.

The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.0.0/),
and this project adheres to [Semantic Versioning](https://semver.org/spec/v2.0.0.html).

## [1.0.0] - 2025-08-27

### Added
- Initial release of DHPyPiPackage PowerShell module
- **Get-PyPiPackage**: pip-based package downloads with dependency resolution and platform targeting
  - Three parameter sets: Simple, Advanced, and Requirements
  - Platform-specific downloads (win_amd64, linux_x86_64, etc.)
  - Python version targeting with binary-only enforcement
  - Requirements file support with `-RequirementsFile` parameter
  - Dependency control with `-NoDeps` switch
  - Logging capabilities with `-Log` and `-LogPath` parameters
- **Get-WebPyPiPackage**: Direct PyPI web downloads with interactive file selection
  - Interactive grid view selection using Out-ConsoleGridView (PowerShell 7.x) or Out-GridView (PowerShell 5.1)
  - Enhanced package information columns (FileName, PackageName, Version, FileType, PythonVersion, Platform, ABI)
  - Advanced filtering by file type (wheel, source), platform, and Python version
  - Latest version filtering with `-LatestOnly` parameter
  - Non-interactive automation mode with `-NoInteractive` parameter
  - Force overwrite capabilities with `-Force` parameter
  - Works without requiring Python installation
- **Invoke-SortPyPiPackage**: Package organization and name normalization utilities
  - Python package name normalization based on PEP standards
  - Copy or move operations with `-Move` switch
  - Force overwrite capabilities
  - Proper directory structure creation
- Comprehensive comment-based help documentation for all functions
- Support for both PowerShell 5.1 and PowerShell 7.x
- Hybrid build system supporting both development (separate files) and distribution (combined PSM1) workflows
- Development tools including `Dev.ps1` for common development tasks
- Professional module structure with proper manifest (DHPyPiPackage.psd1)

### Technical Details
- Compatible with PowerShell Desktop and Core editions
- Requires PowerShell 5.1 or higher
- Out-ConsoleGridView integration for enhanced PowerShell 7.x experience
- Proper version comparison for LatestOnly filtering using System.Version
- Clean object creation for Out-GridView compatibility
- Comprehensive error handling and progress reporting

### Dependencies
- **Get-PyPiPackage**: Requires Python and pip to be installed and accessible in PATH
- **Get-WebPyPiPackage**: No dependencies (works without Python)
- **Invoke-SortPyPiPackage**: No dependencies
- **Optional**: Microsoft.PowerShell.ConsoleGuiTools module for use with PowerShell 7.5+

### Known Issues
- Out-GridView filtering may cause issues in PowerShell 7.5+. Workaround: Install Microsoft.PowerShell.ConsoleGuiTools module for Out-ConsoleGridView support

[1.0.0]: https://github.com/hollinrakedp/SMART/releases/tag/v1.0.0
