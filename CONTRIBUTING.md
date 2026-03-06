# Contributing to FocusNotch

## Commit Convention

This project uses [Conventional Commits](https://www.conventionalcommits.org/).

### Format

```
<type>(<scope>): <short description>

[optional body]

[optional footer]
```

### Types

| Type | When to use |
|------|-------------|
| `feat` | New feature |
| `fix` | Bug fix |
| `chore` | Build, deps, tooling |
| `docs` | Documentation only |
| `refactor` | Code change that is neither feat nor fix |
| `test` | Adding or updating tests |
| `style` | Formatting, whitespace (no logic change) |
| `perf` | Performance improvement |

### Examples

```
feat(notch): add bounce animation on expand
fix(window): prevent panel from stranding on secondary screen
chore: add SwiftLint configuration
test(store): add persistence tests for TaskStore
```

## Branch Strategy (GitHub Flow)

1. Create a branch from `main`: `git checkout -b feat/your-feature`
2. Make changes with conventional commits
3. Open a Pull Request to `main`
4. Merge after CI passes

## Code Style

- Run SwiftLint before opening a PR: `swiftlint lint`
- Keep functions focused and under 50 lines
- Add `// MARK: -` sections for logical grouping

## Running Tests

```bash
swift test
```
