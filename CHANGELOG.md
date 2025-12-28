# Changelog

All notable changes to Capacitor Build Manager will be documented in this file.

The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.0.0/),
and this project adheres to [Semantic Versioning](https://semver.org/spec/v2.0.0.html).

## [Unreleased]

### Added

- Docker support with Dockerfile and docker-compose.yml
- Makefile for convenient command execution
- VS Code workspace settings and extensions recommendations
- Comprehensive CONTRIBUTING.md guide
- PROJECT_OVERVIEW.md with complete project documentation
- Enhanced project structure and organization

### Changed

- Improved documentation structure
- Better developer experience with VS Code integration

### Fixed

- Various documentation inconsistencies

## [2.0.0] - 2025-12-25

### Added

- Electron desktop application with native UI
- Web-based GUI with modern dark theme
- Advanced CLI script with CI/CD support
- Server-Sent Events for real-time build output
- REST API for programmatic access
- Pre/post build hooks support
- Configuration profiles capability
- Docker containerization support
- Multi-platform build support (macOS, Windows, Linux)
- Auto-update functionality for Electron app

### Changed

- Complete rewrite of build system
- Improved error handling and reporting
- Enhanced configuration management
- Better platform detection logic

### Fixed

- Platform detection issues on Windows
- Build command parsing errors
- Configuration file corruption handling

### Removed

- Legacy build script (replaced by advanced version)

## [1.0.0] - 2025-12-20

### Added

- Initial release of Capacitor Build Manager
- Basic CLI script with interactive prompts
- Platform selection (iOS, Android, Web)
- Automatic build command detection
- Configuration persistence
- Auto-open IDEs option
- Color-coded terminal output
- Smart platform detection (add vs update)
- npm scripts integration
- Complete documentation

---

## Versioning

This project follows [Semantic Versioning](https://semver.org/spec/v2.0.0.html):

- **MAJOR**: Incompatible API changes
- **MINOR**: Backwards-compatible functionality additions
- **PATCH**: Backwards-compatible bug fixes

---

## Types of Changes

- `Added` for new features
- `Changed` for changes in existing functionality
- `Deprecated` for soon-to-be removed features
- `Removed` for now removed features
- `Fixed` for any bug fixes
- `Security` in case of vulnerabilities

---

## How to Update This Changelog

When making changes to the project:

1. Add an entry under the `[Unreleased]` section
2. Use the appropriate category (Added, Changed, Fixed, etc.)
3. Describe the change clearly and concisely
4. Reference related issues with `#123` format
5. When releasing, move entries to a new version section

Example:

```markdown
## [Unreleased]

### Added

- New feature description (#123)

### Fixed

- Bug fix description (#456)
```
