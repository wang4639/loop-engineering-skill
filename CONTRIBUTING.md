# Contributing

Thank you for helping improve Loop Engineering.

## Before opening a change

1. Open an issue describing the problem or proposed behavior.
2. Keep changes focused and preserve the separation between internal Loop control files and clean customer delivery packages.
3. Do not add real credentials, personal data, machine-specific paths, generated databases, logs or caches.
4. Preserve existing authorship, license and NOTICE information.

## Validation

Run from the repository root on Windows PowerShell 5.1 or PowerShell 7:

```powershell
& ".\assets\loop-template-package\tests\Test-DeliveryPackage.ps1"
```

Report the actual output in the pull request. A change is not complete if it lowers acceptance criteria merely to make a failing result pass.

## Contribution license

By submitting a contribution, you represent that you have the right to submit it and agree that it will be licensed under Apache License 2.0. Git history records the authorship of individual contributions; the original project attribution remains intact.
