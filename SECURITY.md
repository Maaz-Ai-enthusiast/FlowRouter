# Security Policy

## Reporting a Vulnerability

**Please do not open public issues for security vulnerabilities.**

If you discover a security vulnerability in FlowRouter, please email maaz.ai.enthusiast@gmail.com with:

- Description of the vulnerability
- Steps to reproduce
- Potential impact
- Suggested fix (if any)

We will acknowledge your report within 48 hours and provide updates every 7 days until a fix is released.

## Security Updates

We prioritize security updates and will release them as soon as possible. All security updates will be documented in release notes.

## Supported Versions

| Version | Supported          |
| ------- | ------------------ |
| 0.1.x   | :white_check_mark: |

## Security Best Practices

When using FlowRouter:

- Keep your iOS deployment target at 16 or later
- Update to the latest version regularly
- Don't pass sensitive data in route parameters (use secure storage instead)
- Validate URLs from untrusted sources before parsing as deep links
