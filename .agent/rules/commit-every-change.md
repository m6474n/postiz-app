---
description: Enforce atomic git commit after every code or config change for easy tracking
globs: *
---

# Commit Every Minor Detail Changed

Whenever any modification (code edit, dependency update, configuration change, script addition, bug fix) is made:
1. Immediately stage affected files using git (avoiding build artifacts/caches).
2. Commit changes using Conventional Commits format (`feat:`, `fix:`, `chore:`, `docs:`, `refactor:`).
3. Ensure commit message captures exact technical details of what changed and reason.
4. Do not bundle unrelated changes together.
