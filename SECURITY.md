# Security policy

This repository holds detection rules and lab scripts for a personal lab. It runs nothing in production.

## Reporting a problem

If you find a secret, a weakness in the deploy pipeline, or a rule that leaks data, email Karkiram3207@gmail.com instead of opening a public issue. I will reply within a week.

## How the repository protects itself

- No passwords, keys or tokens are stored in GitHub. The deploy workflow signs in to Azure with OpenID Connect, and Azure only trusts runs from `main` of this repository.
- The deploy identity holds one role, Microsoft Sentinel Contributor, on the lab resource group only.
- `main` only accepts pull requests whose checks pass: rule tests, Bicep build and a secrets scan of the full history.
- Every action is pinned to a commit SHA, and downloaded tools are checked against their SHA-256.
- Test attacks only run on machines and resources I own, inside `rg-sentinel-lab`.
