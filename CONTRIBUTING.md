# 🤝 Contributing to Capacitor Build Manager

Thank you for your interest in contributing to Capacitor Build Manager! This document provides guidelines and instructions for contributing to the project.

## 📋 Table of Contents

- [Code of Conduct](#code-of-conduct)
- [Getting Started](#getting-started)
- [Development Workflow](#development-workflow)
- [Coding Standards](#coding-standards)
- [Testing](#testing)
- [Documentation](#documentation)
- [Submitting Changes](#submitting-changes)
- [Reporting Issues](#reporting-issues)

---

## 📜 Code of Conduct

### Our Pledge

We are committed to providing a welcoming and inclusive environment for all contributors. Please:

- Be respectful and considerate
- Use welcoming and inclusive language
- Be respectful of differing viewpoints and experiences
- Gracefully accept constructive criticism
- Focus on what is best for the community

### Our Standards

Examples of behavior that contributes to a positive environment:

- Using welcoming and inclusive language
- Being respectful of differing viewpoints and experiences
- Gracefully accepting constructive criticism
- Focusing on what is best for the community
- Showing empathy towards other community members

Examples of unacceptable behavior:

- The use of sexualized language or imagery
- Trolling, insulting/derogatory comments, or personal attacks
- Public or private harassment
- Publishing others' private information without permission
- Other unethical or unprofessional conduct

---

## 🚀 Getting Started

### Prerequisites

Before contributing, ensure you have:

- **Node.js** 18 or higher
- **npm** or **yarn** or **pnpm**
- **Git** for version control
- **jq** for JSON parsing (for bash scripts)
- **VS Code** (recommended) with suggested extensions

### Setting Up Development Environment

1. **Fork the repository**

   ```bash
   # Click "Fork" on GitHub, then clone your fork
   git clone https://github.com/YOUR_USERNAME/capacitor-build-manager.git
   cd capacitor-build-manager
   ```

2. **Install dependencies**

   ```bash
   npm install
   ```

3. **Set up the project**

   ```bash
   make setup
   ```

4. **Run in development mode**

   ```bash
   npm run dev
   # or
   make dev
   ```

5. **Verify setup**
   ```bash
   make check
   ```

---

## 🔄 Development Workflow

### Branch Strategy

We use a simplified Git workflow:

- **`main`** - Stable production code
- **`develop`** - Integration branch for features
- **`feature/*`** - Feature branches
- **`bugfix/*`** - Bug fix branches
- **`hotfix/*`** - Urgent production fixes

### Creating a Feature Branch

```bash
# Ensure you're on the latest main branch
git checkout main
git pull origin main

# Create a new feature branch
git checkout -b feature/your-feature-name

# Or for bug fixes
git checkout -b bugfix/your-bug-fix
```

### Making Changes

1. **Write code** following our [coding standards](#coding-standards)
2. **Test your changes** thoroughly
3. **Update documentation** if needed
4. **Commit your changes** with clear messages

### Commit Message Format

We follow conventional commits:

```
<type>(<scope>): <subject>

<body>

<footer>
```

**Types:**

- `feat`: New feature
- `fix`: Bug fix
- `docs`: Documentation changes
- `style`: Code style changes (formatting, etc.)
- `refactor`: Code refactoring
- `perf`: Performance improvements
- `test`: Adding or updating tests
- `chore`: Maintenance tasks
- `ci`: CI/CD changes

**Examples:**

```
feat(gui): add dark mode toggle

Add a toggle button in the settings panel to switch between
light and dark themes. The preference is saved to localStorage.

Closes #123
```

```
fix(cli): resolve platform detection issue

Fixed an issue where the script would fail to detect existing
platforms on Windows systems. Added proper path handling.

Fixes #456
```

### Pushing Changes

```bash
# Push your branch to your fork
git push origin feature/your-feature-name
```

---

## 📝 Coding Standards

### Shell Scripts (Bash)

- Use **4 spaces** for indentation (no tabs)
- Follow [ShellCheck](https://www.shellcheck.net/) recommendations
- Use meaningful variable names in UPPER_CASE
- Add comments for complex logic
- Use functions for reusable code
- Always quote variables: `"$VAR"` not `$VAR`

**Example:**

```bash
#!/bin/bash

# Function to check if a command exists
command_exists() {
    command -v "$1" >/dev/null 2>&1
}

# Main function
main() {
    if ! command_exists "node"; then
        echo "Error: Node.js is required"
        exit 1
    fi

    echo "✓ Node.js found"
}

main "$@"
```

### JavaScript/Node.js

- Use **2 spaces** for indentation
- Use `const` and `let`, never `var`
- Use arrow functions for callbacks
- Add JSDoc comments for functions
- Handle errors properly
- Use async/await for asynchronous code

**Example:**

```javascript
/**
 * Execute a build command
 * @param {string[]} platforms - Array of platforms to build
 * @param {string} buildCommand - The build command to execute
 * @returns {Promise<Object>} Build result
 */
async function executeBuild(platforms, buildCommand) {
  try {
    const result = await spawn(buildCommand, platforms);
    return { success: true, output: result };
  } catch (error) {
    console.error('Build failed:', error);
    return { success: false, error: error.message };
  }
}
```

### HTML/CSS

- Use **2 spaces** for indentation
- Use semantic HTML5 elements
- Follow BEM naming convention for CSS classes
- Use CSS variables for theming
- Ensure responsive design

**Example:**

```html
<div class="build-manager__container">
  <header class="build-manager__header">
    <h1 class="build-manager__title">Capacitor Build Manager</h1>
  </header>
  <main class="build-manager__content">
    <!-- Content here -->
  </main>
</div>
```

### JSON/YAML

- Use **2 spaces** for indentation
- Sort keys alphabetically when appropriate
- Add trailing commas in JSON (for easier editing)
- Use double quotes for strings

---

## 🧪 Testing

### Running Tests

```bash
# Run all tests
npm test

# Run tests with coverage
npm run test:coverage

# Run specific test file
npm test -- path/to/test.spec.js
```

### Writing Tests

- Write tests for new features
- Ensure tests cover edge cases
- Use descriptive test names
- Keep tests independent and fast

**Example:**

```javascript
describe('Build Manager', () => {
  describe('executeBuild', () => {
    it('should successfully build iOS platform', async () => {
      const result = await executeBuild(['ios'], 'npm run build');
      expect(result.success).toBe(true);
    });

    it('should handle build failures gracefully', async () => {
      const result = await executeBuild(['ios'], 'invalid-command');
      expect(result.success).toBe(false);
      expect(result.error).toBeDefined();
    });
  });
});
```

---

## 📚 Documentation

### Updating Documentation

- Keep documentation in sync with code changes
- Use clear, concise language
- Include code examples
- Update the CHANGELOG for user-facing changes

### Documentation Files

- **`PROJECT_OVERVIEW.md`** - Main project overview
- **`README.md`** - Quick start guide
- **`COMPLETE_GUIDE.md`** - Comprehensive guide
- **`QUICK_REFERENCE.md`** - Cheat sheet
- **`CONTRIBUTING.md`** - This file

### Adding New Features

When adding a new feature:

1. Update the relevant documentation
2. Add usage examples
3. Update the CHANGELOG
4. Consider adding a blog post or tutorial

---

## 📤 Submitting Changes

### Pull Request Process

1. **Update your branch**

   ```bash
   git checkout main
   git pull origin main
   git checkout feature/your-feature-name
   git rebase main
   ```

2. **Run tests**

   ```bash
   npm test
   make lint
   ```

3. **Create a Pull Request**
   - Go to your fork on GitHub
   - Click "New Pull Request"
   - Fill in the PR template
   - Link related issues

### Pull Request Template

```markdown
## Description

Brief description of changes

## Type of Change

- [ ] Bug fix
- [ ] New feature
- [ ] Breaking change
- [ ] Documentation update

## Testing

Describe how you tested your changes

## Checklist

- [ ] Code follows project style guidelines
- [ ] Tests pass locally
- [ ] Documentation updated
- [ ] CHANGELOG updated (if applicable)
```

### Review Process

1. **Automated checks** - CI/CD will run tests
2. **Code review** - Maintainers will review your code
3. **Feedback** - Address any review comments
4. **Approval** - Once approved, your PR will be merged

---

## 🐛 Reporting Issues

### Before Reporting

1. **Search existing issues** - Check if the issue already exists
2. **Check documentation** - Ensure it's not covered in docs
3. **Reproduce the issue** - Verify it's a consistent problem

### Issue Template

```markdown
## Description

Clear description of the issue

## Steps to Reproduce

1. Step one
2. Step two
3. Step three

## Expected Behavior

What should happen

## Actual Behavior

What actually happens

## Environment

- OS: [e.g., macOS 14.0]
- Node.js version: [e.g., 20.0.0]
- Capacitor version: [e.g., 5.0.0]
- Tool version: [e.g., 2.0.0]

## Screenshots

If applicable, add screenshots

## Additional Context

Any other relevant information
```

### Bug Reports vs. Feature Requests

- **Bug Report**: Something that's broken or not working as expected
- **Feature Request**: A new feature or enhancement
- **Question**: Use GitHub Discussions for questions

---

## 🎯 Areas Where We Need Help

### High Priority

- [ ] Add comprehensive test coverage
- [ ] Improve error handling and messages
- [ ] Add build history and analytics
- [ ] Implement configuration profiles

### Medium Priority

- [ ] Add more platform support (Windows, Electron)
- [ ] Improve documentation with more examples
- [ ] Add internationalization (i18n)
- [ ] Create video tutorials

### Low Priority

- [ ] Add theme customization
- [ ] Create plugin system
- [ ] Add mobile companion app
- [ ] Implement AI-powered build optimization

---

## 💡 Tips for Good Contributions

1. **Start small** - Fix a bug or improve documentation first
2. **Communicate** - Discuss major changes before implementing
3. **Be patient** - Reviews may take time
4. **Learn** - Read existing code to understand patterns
5. **Ask questions** - Use GitHub Discussions for help

---

## 📧 Getting Help

- **GitHub Issues** - For bugs and feature requests
- **GitHub Discussions** - For questions and ideas
- **Email** - your@email.com

---

## 📜 License

By contributing, you agree that your contributions will be licensed under the MIT License.

---

## 🙏 Thank You!

We appreciate every contribution, no matter how small. Together, we can make Capacitor Build Manager better for everyone!

**Happy contributing!** 🚀
