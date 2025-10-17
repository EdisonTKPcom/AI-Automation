# Contributing to AI Automation Platform

Thank you for your interest in contributing! This document provides guidelines and instructions for contributing to the project.

## Table of Contents

- [Code of Conduct](#code-of-conduct)
- [Getting Started](#getting-started)
- [How to Contribute](#how-to-contribute)
- [Development Setup](#development-setup)
- [Workflow Development](#workflow-development)
- [Documentation](#documentation)
- [Pull Request Process](#pull-request-process)
- [Style Guidelines](#style-guidelines)

## Code of Conduct

### Our Standards

- Be respectful and inclusive
- Welcome newcomers
- Accept constructive criticism gracefully
- Focus on what's best for the community
- Show empathy towards others

### Unacceptable Behavior

- Harassment or discriminatory language
- Trolling or insulting comments
- Publishing others' private information
- Other conduct that could be considered inappropriate

## Getting Started

### Ways to Contribute

1. **Report Bugs**: Found a bug? Open an issue
2. **Suggest Features**: Have an idea? Create a feature request
3. **Improve Documentation**: Fix typos, clarify instructions
4. **Create Workflows**: Build new automation workflows
5. **Code Contributions**: Fix bugs or implement features

### Before You Start

1. Check existing issues and PRs to avoid duplication
2. For major changes, open an issue first to discuss
3. Make sure you can run the project locally
4. Read the documentation to understand the architecture

## How to Contribute

### Reporting Bugs

When reporting bugs, include:

- **Clear title**: Briefly describe the issue
- **Description**: What happened vs. what you expected
- **Steps to reproduce**: Detailed steps to recreate the bug
- **Environment**: OS, Docker version, browser
- **Screenshots**: If applicable
- **Logs**: Relevant error messages or logs

**Bug Report Template:**

```markdown
## Bug Description
A clear description of what the bug is.

## Steps to Reproduce
1. Go to '...'
2. Click on '...'
3. See error

## Expected Behavior
What you expected to happen.

## Actual Behavior
What actually happened.

## Environment
- OS: [e.g., Ubuntu 22.04]
- Docker: [e.g., 20.10.21]
- Browser: [e.g., Chrome 120]

## Screenshots
If applicable, add screenshots.

## Additional Context
Any other context about the problem.
```

### Suggesting Features

Feature requests should include:

- **Use case**: Why is this feature needed?
- **Proposed solution**: How should it work?
- **Alternatives**: What alternatives have you considered?
- **Impact**: Who benefits from this feature?

## Development Setup

### Prerequisites

- Docker 20.10+
- Docker Compose 2.0+
- Git
- Text editor (VS Code recommended)

### Setup Steps

1. **Fork the repository**
   ```bash
   # Click "Fork" on GitHub
   # Then clone your fork
   git clone https://github.com/YOUR_USERNAME/AI-Automation.git
   cd AI-Automation
   ```

2. **Add upstream remote**
   ```bash
   git remote add upstream https://github.com/EdisonTKPcom/AI-Automation.git
   ```

3. **Create environment**
   ```bash
   cp .env.example .env
   # Edit .env with your credentials
   ```

4. **Start development environment**
   ```bash
   docker-compose up -d
   ```

5. **Verify setup**
   ```bash
   ./scripts/verify-setup.sh
   ```

### Keeping Your Fork Updated

```bash
# Fetch upstream changes
git fetch upstream

# Merge into your main branch
git checkout main
git merge upstream/main

# Push to your fork
git push origin main
```

## Workflow Development

### Creating New Workflows

1. **Design the workflow**
   - Identify the use case
   - Map out the steps
   - List required integrations

2. **Build in n8n**
   - Create workflow in n8n UI
   - Test thoroughly
   - Add error handling

3. **Export workflow**
   ```bash
   ./scripts/export-workflows.sh ./flows/examples/
   ```

4. **Add documentation**
   - Create workflow guide in `/docs/workflows/`
   - Include setup instructions
   - Provide usage examples

5. **Test workflow import**
   ```bash
   ./scripts/import-workflows.sh ./flows/examples/
   ```

### Workflow Best Practices

- **Modularity**: Break complex workflows into smaller pieces
- **Error Handling**: Handle failures gracefully
- **Documentation**: Comment complex logic
- **Testing**: Test with various inputs
- **Performance**: Optimize for efficiency
- **Security**: Never hardcode credentials

### Workflow Naming Convention

```
workflow-name-description.json
```

Examples:
- `lead-generation.json`
- `customer-onboarding.json`
- `data-sync-crm-to-analytics.json`

## Documentation

### Writing Documentation

Good documentation should be:
- **Clear**: Easy to understand
- **Concise**: No unnecessary words
- **Complete**: Cover all aspects
- **Accurate**: Up-to-date and correct
- **Helpful**: Solve user problems

### Documentation Structure

```markdown
# Title

## Overview
Brief description of what this is about.

## Prerequisites
What's needed before starting.

## Step-by-Step Instructions
1. First step
2. Second step
3. Third step

## Examples
Practical examples of usage.

## Troubleshooting
Common issues and solutions.

## Additional Resources
Links to related documentation.
```

### Adding Screenshots

1. Take clear screenshots
2. Annotate if needed
3. Save in `/docs/images/`
4. Reference in markdown: `![Description](../images/screenshot.png)`

## Pull Request Process

### Before Submitting

1. **Test your changes**
   - Run verification script: `./scripts/verify-setup.sh`
   - Test workflows work as expected
   - Check documentation renders correctly

2. **Follow style guidelines**
   - Code follows project conventions
   - Documentation is well-formatted
   - Commit messages are clear

3. **Update documentation**
   - Update relevant docs
   - Add comments if needed
   - Update README if necessary

### Submitting a PR

1. **Create a feature branch**
   ```bash
   git checkout -b feature/your-feature-name
   ```

2. **Make your changes**
   ```bash
   # Edit files
   git add .
   git commit -m "Add: Brief description of changes"
   ```

3. **Push to your fork**
   ```bash
   git push origin feature/your-feature-name
   ```

4. **Open a Pull Request**
   - Go to the original repository
   - Click "New Pull Request"
   - Select your branch
   - Fill out the PR template

### PR Template

```markdown
## Description
Brief description of what this PR does.

## Type of Change
- [ ] Bug fix
- [ ] New feature
- [ ] Breaking change
- [ ] Documentation update

## How to Test
Steps to test the changes:
1. Step one
2. Step two

## Checklist
- [ ] Code follows style guidelines
- [ ] Documentation updated
- [ ] Tests pass
- [ ] Workflows validated
- [ ] No breaking changes (or documented)

## Screenshots
If applicable, add screenshots.
```

### Review Process

1. Maintainers will review your PR
2. Address any feedback or requested changes
3. Once approved, your PR will be merged
4. Your contribution will be recognized!

## Style Guidelines

### Code Style

**Shell Scripts:**
```bash
#!/bin/bash

# Use meaningful variable names
MAX_RETRIES=3

# Add comments for complex logic
# This function validates the input
validate_input() {
    # Implementation
}

# Use proper error handling
set -e
```

**JSON (Workflows):**
```json
{
  "name": "Workflow Name",
  "nodes": [
    {
      "parameters": {},
      "name": "Descriptive Node Name",
      "type": "n8n-nodes-base.nodetype"
    }
  ]
}
```

### Documentation Style

**Markdown:**
- Use headers hierarchically (H1 → H2 → H3)
- Include code blocks with language tags
- Use bullet points for lists
- Add blank lines between sections
- Keep line length reasonable (~80-100 chars)

**Code Examples:**
- Include full, working examples
- Add comments to explain complex parts
- Show both input and output
- Provide context

### Commit Messages

Format:
```
Type: Brief description (50 chars or less)

More detailed explanation if needed. Wrap at 72 characters.
Explain what and why, not how.

- Bullet points are okay
- Use present tense: "Add feature" not "Added feature"
- Reference issues: "Fixes #123"
```

Types:
- `Add:` New feature or workflow
- `Fix:` Bug fix
- `Update:` Update existing feature
- `Docs:` Documentation changes
- `Refactor:` Code restructuring
- `Test:` Adding tests
- `Chore:` Maintenance tasks

Examples:
```
Add: Lead enrichment workflow with AI scoring

Docs: Update deployment guide for DigitalOcean

Fix: Webhook authentication failing for some requests

Update: Improve OpenAI error handling with retries
```

## Getting Help

### Resources

- **Documentation**: Check `/docs` directory first
- **Issues**: Search existing issues
- **Discussions**: Use GitHub Discussions for questions
- **n8n Community**: https://community.n8n.io/

### Asking Questions

When asking for help:
1. Search for existing answers first
2. Provide context and details
3. Include error messages and logs
4. Mention what you've already tried
5. Be respectful and patient

## Recognition

Contributors will be:
- Listed in release notes
- Acknowledged in the repository
- Given credit in relevant documentation

Thank you for contributing to the AI Automation Platform! 🎉

---

Questions? Open an issue or discussion on GitHub.
