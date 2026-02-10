# Contributing to yFiles Claude Plugin

Thank you for considering contributing to the yFiles for HTML Claude Plugin! This document provides guidelines and instructions for contributing.

## How to Contribute

### Reporting Issues

If you find a bug or have a suggestion:

1. Check if the issue already exists in [GitHub Issues](https://github.com/yworks/yfiles-for-html-claude-plugin/issues)
2. If not, create a new issue with:
   - Clear title and description
   - Steps to reproduce (for bugs)
   - Expected vs actual behavior
   - yFiles version and Claude Code version
   - Example code if applicable

### Suggesting New Skills

We welcome suggestions for new skills! When proposing:

1. Describe the yFiles feature or workflow
2. Explain use cases and benefits
3. Reference yFiles documentation
4. Provide example code if possible

### Submitting Changes

1. **Fork the repository**
   ```bash
   git clone https://github.com/yworks/yfiles-for-html-claude-plugin.git
   cd yfiles-for-html-claude-plugin
   ```

2. **Create a feature branch**
   ```bash
   git checkout -b feature/my-new-skill
   ```

3. **Make your changes**
   - Follow the [skill structure guidelines](#skill-structure)
   - Add examples and documentation
   - Test with real yFiles projects

4. **Commit your changes**
   ```bash
   git add .
   git commit -m "Add skill for [feature name]"
   ```

5. **Push to your fork**
   ```bash
   git push origin feature/my-new-skill
   ```

6. **Create a Pull Request**
   - Describe your changes clearly
   - Reference related issues
   - Include testing notes

## Skill Structure Guidelines

### File Organization

Each skill should follow this structure:

```
skills/
└── skill-name/
    ├── SKILL.md           # Main skill file (required)
    ├── examples.md        # Code examples (required)
    ├── reference.md       # API reference (required)
    ├── patterns.md        # Common patterns (optional)
    └── advanced.md        # Advanced topics (optional)
```

### SKILL.md Format

```markdown
---
name: skill-name
description: Brief description with trigger keywords
---

# Skill Title

One-sentence overview.

## Quick Start

[Minimal example code]

## Before Implementing

**Always query yFiles MCP for current API:**

```
[MCP tool examples]
```

## Core Concepts

- Bullet list of key concepts

## When to Implement

- When to use this skill

## Code Examples

See [examples.md](examples.md)

## Reference

See [reference.md](reference.md)

## Related Skills

- Cross-references to related skills

## MCP Tools

- Relevant MCP tool calls
```

### Skill Best Practices

1. **Keep SKILL.md concise** (under 100 lines)
2. **Use progressive disclosure** - details go in reference.md
3. **Include complete examples** - from official yFiles demos when possible
4. **Add rich trigger keywords** in the description
5. **Cross-reference related skills**
6. **Use fully qualified MCP names** (yfiles:tool_name)
7. **Test with actual yFiles code**
8. **Follow yFiles naming conventions**

### Examples Guidelines

- Provide 7-15 complete, runnable examples
- Start with simple cases, progress to complex
- Include comments explaining key concepts
- Extract from official yFiles demos when possible
- Show common patterns at the end

### Reference Guidelines

- Complete API documentation
- Method signatures with parameters
- Return types and values
- Common configuration options
- Best practices section
- Performance tips

## Code Style

### TypeScript/JavaScript

- Follow yFiles coding conventions
- Use ES6+ features
- Include type annotations
- Add JSDoc comments for complex logic

### Markdown

- Use ATX-style headers (`#`)
- Code blocks with language identifiers
- Consistent formatting
- Clear section structure

## Testing

Before submitting:

1. **Test skill invocation**
   ```bash
   claude --plugin-dir ./yfiles-for-html-claude-plugin
   /yfiles:skill-name
   ```

2. **Verify with real code**
   - Use in actual yFiles project
   - Test auto-activation
   - Check MCP tool integration

3. **Validate documentation**
   - Verify all links work
   - Check code examples compile
   - Ensure examples are complete

## Documentation Updates

When adding or modifying skills:

1. Update README.md with skill description
2. Add entry to CHANGELOG.md
3. Update plugin.json if needed
4. Cross-reference from related skills

## Versioning

We follow [Semantic Versioning](https://semver.org/):

- **MAJOR** (x.0.0) - Breaking changes (removed skills, incompatible changes)
- **MINOR** (0.x.0) - New skills or features (backward-compatible)
- **PATCH** (0.0.x) - Bug fixes and documentation updates

## Commit Messages

Use clear, descriptive commit messages:

```
Add skill for edge style customization

- Implement createVisual for custom edge rendering
- Add 8 examples covering common patterns
- Include API reference for EdgeStyleBase
```

Format:
- First line: Brief summary (50 chars or less)
- Blank line
- Detailed description (wrapped at 72 chars)

## Code of Conduct

- Be respectful and inclusive
- Provide constructive feedback
- Focus on the code, not the person
- Help others learn

## Questions?

- Open a [GitHub Discussion](https://github.com/yworks/yfiles-for-html-claude-plugin/discussions)
- Check existing issues and PRs
- Reference yFiles documentation

## License

By contributing, you agree that your contributions will be licensed under the MIT License.
