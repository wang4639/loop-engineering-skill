# Evidence: EV-001

- Acceptance ID: AC-1, AC-2
- Generated at: 2026-07-14T01:38:11.0521404+08:00
- Relevant artifact: `交付版/DELIVERABLE.md`
- SHA-256: `C1BD8B3CC3CD77943D94291A8F2AABE6460DB8DEC1A63F207E4A3481C0E5A41A`
- Method: PowerShell file-type check plus case-sensitive exact-line matching for three required headings in the clean delivery directory.
- Expected: file exists; all three heading checks return `True`.
- Observed: `FILE_EXISTS=True`; all heading rows `True`; `ALL_HEADINGS_PRESENT=True`.
- Result: PASS
- Limitations: This evidence verifies the example contract only; it does not claim correctness for unrelated project types.

## Raw output

```text
FILE_EXISTS=True
# Cold Start Demo Deliverable  True
## Outcome                     True
## Verification                True
ALL_HEADINGS_PRESENT=True
```
