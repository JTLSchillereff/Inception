# Learning and troubleshooting notes

Use this file for findings worth keeping. Record confirmed observations separately from hypotheses. Never paste credentials or unredacted environment/configuration dumps.

## Concepts to practice

- Image vs container vs VM; host kernel vs guest kernel.
- Dockerfile build context, image layers, and runtime configuration.
- PID 1, foreground processes, signals, and `exec`.
- DNS/service names, internal service ports, and published host ports.
- HTTP, HTTPS, certificates, TLS versions, and FastCGI.
- Database initialization, application database accounts, and WordPress users.
- Named volumes, backing storage, permissions, and container recreation.
- Configuration variables vs secrets; startup order vs readiness.

## Session entry template

```text
Date:
Goal:
What I changed or tested:
What I can now explain:
Evidence or relevant file:
Open question / next step:
```

## Troubleshooting entry template

```text
Symptom:
Environment/version:
Reproduction:
Hypothesis:
Diagnostic command and redacted result:
Confirmed cause:
Fix and verification:
Reference:
```
