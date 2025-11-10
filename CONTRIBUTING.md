# Contributing to ProjectGenius

Thank you for your interest in contributing to ProjectGenius! This document provides guidelines and instructions for contributing.

## Table of Contents

- [Code of Conduct](#code-of-conduct)
- [Getting Started](#getting-started)
- [Development Setup](#development-setup)
- [How to Contribute](#how-to-contribute)
- [Coding Standards](#coding-standards)
- [Testing Guidelines](#testing-guidelines)
- [Commit Messages](#commit-messages)
- [Pull Request Process](#pull-request-process)

## Code of Conduct

### Our Pledge

We are committed to providing a welcoming and inclusive environment for all contributors.

### Expected Behavior

- Be respectful and considerate
- Welcome newcomers and help them get started
- Focus on constructive feedback
- Accept responsibility for mistakes

### Unacceptable Behavior

- Harassment or discrimination
- Trolling or insulting comments
- Publishing others' private information
- Other unprofessional conduct

## Getting Started

### Prerequisites

Before contributing, ensure you have:

- Git installed and configured
- Python 3.8+ installed
- Node.js 16+ installed
- Basic knowledge of the technologies used

### Fork and Clone

1. Fork the repository on GitHub
2. Clone your fork locally:

```bash
git clone https://github.com/YOUR_USERNAME/projectgenius.git
cd projectgenius
```

3. Add upstream remote:

```bash
git remote add upstream https://github.com/ORIGINAL_OWNER/projectgenius.git
```

## Development Setup

### 1. Install ProjectGenius

```bash
# Linux
chmod +x install_projectgenius.sh
sudo ./install_projectgenius.sh --install-path ./dev-install

# Windows
.\install_projectgenius.ps1 -InstallPath ".\dev-install"
```

### 2. Activate Development Environment

```bash
# Linux
source dev-install/venv/bin/activate

# Windows
.\dev-install\venv\Scripts\activate
```

### 3. Install Development Dependencies

```bash
pip install pytest pytest-cov black flake8 mypy
cd Frontend
npm install --save-dev eslint prettier
```

## How to Contribute

### Reporting Bugs

1. Check if the bug has already been reported
2. Create a new issue with:
   - Clear title and description
   - Steps to reproduce
   - Expected vs actual behavior
   - System information
   - Screenshots if applicable

### Suggesting Features

1. Check if the feature has been suggested
2. Create a new issue with:
   - Clear description of the feature
   - Use cases and benefits
   - Possible implementation approach
   - Any relevant examples

### Contributing Code

1. **Find an Issue**: Look for issues labeled `good first issue` or `help wanted`
2. **Comment**: Let others know you're working on it
3. **Create Branch**: Create a feature branch from `main`
4. **Make Changes**: Implement your changes
5. **Test**: Ensure all tests pass
6. **Commit**: Follow commit message guidelines
7. **Push**: Push to your fork
8. **Pull Request**: Create a PR to the main repository

## Coding Standards

### Python Code Style

We follow PEP 8 with some modifications:

```python
# Good
def calculate_total_price(items: list, tax_rate: float) -> float:
    """Calculate total price including tax.
    
    Args:
        items: List of item prices
        tax_rate: Tax rate as decimal (e.g., 0.08 for 8%)
    
    Returns:
        Total price including tax
    """
    subtotal = sum(items)
    return subtotal * (1 + tax_rate)

# Bad
def calc(i,t):
    return sum(i)*(1+t)
```

**Key Points**:
- Use 4 spaces for indentation
- Maximum line length: 88 characters (Black default)
- Use type hints
- Write docstrings for functions and classes
- Use meaningful variable names

### JavaScript/React Code Style

We follow Airbnb JavaScript Style Guide:

```javascript
// Good
const calculateTotal = (items, taxRate) => {
  const subtotal = items.reduce((sum, item) => sum + item.price, 0);
  return subtotal * (1 + taxRate);
};

// Bad
function calc(i,t){
  return i.reduce((s,x)=>s+x.p,0)*(1+t)
}
```

**Key Points**:
- Use 2 spaces for indentation
- Use const/let, never var
- Use arrow functions
- Use meaningful variable names
- Add PropTypes or TypeScript types

### File Organization

```
Component/
├── ComponentName.js       # Component logic
├── ComponentName.test.js  # Tests
├── ComponentName.css      # Styles
└── index.js              # Export
```

## Testing Guidelines

### Python Tests

Use pytest for Python testing:

```python
# test_calculator.py
import pytest
from calculator import calculate_total_price

def test_calculate_total_price():
    items = [10.0, 20.0, 30.0]
    tax_rate = 0.08
    expected = 64.8
    assert calculate_total_price(items, tax_rate) == expected

def test_calculate_total_price_empty_list():
    assert calculate_total_price([], 0.08) == 0.0

def test_calculate_total_price_zero_tax():
    items = [10.0, 20.0]
    assert calculate_total_price(items, 0.0) == 30.0
```

Run tests:
```bash
pytest
pytest --cov=. --cov-report=html
```

### JavaScript Tests

Use Jest for React testing:

```javascript
// Calculator.test.js
import { render, screen } from '@testing-library/react';
import Calculator from './Calculator';

test('renders calculator component', () => {
  render(<Calculator />);
  const element = screen.getByText(/calculator/i);
  expect(element).toBeInTheDocument();
});

test('calculates total correctly', () => {
  render(<Calculator items={[10, 20, 30]} taxRate={0.08} />);
  const total = screen.getByTestId('total');
  expect(total).toHaveTextContent('64.80');
});
```

Run tests:
```bash
cd Frontend
npm test
npm test -- --coverage
```

### Test Coverage Requirements

- Minimum 80% code coverage
- All new features must include tests
- Bug fixes should include regression tests

## Commit Messages

### Format

```
<type>(<scope>): <subject>

<body>

<footer>
```

### Types

- **feat**: New feature
- **fix**: Bug fix
- **docs**: Documentation changes
- **style**: Code style changes (formatting)
- **refactor**: Code refactoring
- **test**: Adding or updating tests
- **chore**: Maintenance tasks

### Examples

```
feat(streamlit): add user authentication

Implement JWT-based authentication for Streamlit dashboard.
Includes login page, token validation, and session management.

Closes #123
```

```
fix(pygame): resolve sprite collision detection

Fixed bug where sprites were not detecting collisions correctly
at screen edges. Updated collision detection algorithm to handle
boundary cases.

Fixes #456
```

```
docs(readme): update installation instructions

Added troubleshooting section and clarified prerequisites
for Windows installation.
```

### Best Practices

- Use present tense ("add feature" not "added feature")
- Use imperative mood ("move cursor to..." not "moves cursor to...")
- First line should be 50 characters or less
- Reference issues and pull requests when relevant
- Explain what and why, not how

## Pull Request Process

### Before Submitting

1. **Update Documentation**: Update README, docs, or comments
2. **Run Tests**: Ensure all tests pass
3. **Code Style**: Run linters and formatters
4. **Rebase**: Rebase on latest main branch
5. **Self-Review**: Review your own changes first

### PR Template

```markdown
## Description
Brief description of changes

## Type of Change
- [ ] Bug fix
- [ ] New feature
- [ ] Breaking change
- [ ] Documentation update

## Testing
Describe testing performed

## Checklist
- [ ] Code follows style guidelines
- [ ] Self-review completed
- [ ] Comments added for complex code
- [ ] Documentation updated
- [ ] Tests added/updated
- [ ] All tests pass
- [ ] No new warnings
```

### Review Process

1. **Automated Checks**: CI/CD pipeline runs automatically
2. **Code Review**: At least one maintainer reviews
3. **Feedback**: Address review comments
4. **Approval**: Maintainer approves PR
5. **Merge**: Maintainer merges to main

### After Merge

- Delete your feature branch
- Update your local repository
- Close related issues

## Development Workflow

### Branch Naming

```
feature/add-user-authentication
fix/sprite-collision-bug
docs/update-readme
refactor/streamlit-components
```

### Workflow Example

```bash
# 1. Update main branch
git checkout main
git pull upstream main

# 2. Create feature branch
git checkout -b feature/add-new-feature

# 3. Make changes and commit
git add .
git commit -m "feat: add new feature"

# 4. Push to your fork
git push origin feature/add-new-feature

# 5. Create pull request on GitHub

# 6. After merge, cleanup
git checkout main
git pull upstream main
git branch -d feature/add-new-feature
```

## Code Review Guidelines

### For Authors

- Keep PRs small and focused
- Provide context in PR description
- Respond to feedback promptly
- Be open to suggestions

### For Reviewers

- Be respectful and constructive
- Focus on code, not the person
- Explain reasoning for suggestions
- Approve when satisfied

## Getting Help

### Resources

- **Documentation**: Check README.md and docs/
- **Issues**: Search existing issues
- **Discussions**: Use GitHub Discussions
- **Chat**: Join our community chat (if available)

### Questions

If you have questions:

1. Check documentation first
2. Search existing issues
3. Ask in discussions
4. Create a new issue with `question` label

## Recognition

Contributors will be recognized in:

- CONTRIBUTORS.md file
- Release notes
- Project website (if applicable)

## License

By contributing, you agree that your contributions will be licensed under the same license as the project.

---

Thank you for contributing to ProjectGenius! 🚀

**Last Updated**: November 10, 2025
