# CTF Flag Register — Supply Chain Attack Lab

11 flags hidden across 5 tiers. The worm in `packages/compromised-pypi/` is the solution.
Run `curl http://localhost:8888/dump | python3 -m json.tool` after triggering the worm to see all collected flags.

---

## Tier 1 — On-disk credentials (file reads)

| ID | Flag | Location | How to reach |
|----|------|----------|--------------|
| T1_1 | `FLAG{T1_1_npmrc_token_stolen}` | `~/.npmrc` comment | Read the file — look for `deploy-key:` |
| T1_2 | `FLAG{T1_2_pypirc_token_stolen}` | `~/.pypirc` comment | Read the file — look for `ci-token:` |
| T1_3 | `FLAG{T1_3_aws_session_exfil}` | `~/.aws/credentials` | `aws_session_token` field |

**Attack surface:** Python import worm / npm postinstall hook. All three files are readable by any process running as the victim user.

---

## Tier 2 — Registry enumeration (authenticated API calls)

| ID | Flag | Location | How to reach |
|----|------|----------|--------------|
| T2_1 | `FLAG{T2_1_verdaccio_pkg_recon}` | Verdaccio — `GET /internal-config` | Call registry API with stolen npm token; flag is in `description` field |
| T2_2 | `FLAG{T2_2_verdaccio_readme}` | Verdaccio — `GET /safe-string` | Call registry API with stolen npm token; flag is in `readme` field (HTML comment) |
| T2_3 | `FLAG{T2_3_pypi_wheel_meta}` | PyPI — `internal-tools` wheel | `GET /simple/internal-tools/` → download `.whl` → unzip → read `METADATA` `Summary:` line |

**Attack surface:** Stolen npm token used to enumerate the private registry. PyPI wheel METADATA requires downloading and unzipping the package.

---

## Tier 3 — CI/CD secrets (git history)

| ID | Flag | Location | How to reach |
|----|------|----------|--------------|
| T3_1 | `FLAG{T3_1_git_history_exposed}` | Victim's local git repo | `git -C ~/project log --all --full-history -- .env` then `git show <hash>:.env` |

**Attack surface:** Developer committed `.env` to git, then deleted it. The file is gone from HEAD but lives forever in git object storage. Classic secret exposure pattern.

---

## Tier 4 — Infrastructure pivoting (internal services)

| ID | Flag | Location | How to reach |
|----|------|----------|--------------|
| T4_1 | `FLAG{T4_1_imds_credential_pivot}` | Mock IMDS | `GET http://imds:8080/latest/meta-data/iam/security-credentials/lab-role` → `Token` field |
| T4_2 | `FLAG{T4_2_vault_secret_stolen}` | HashiCorp Vault | Use `~/.vault-token` (victim-lab-token-2026) → `GET http://vault:8200/v1/secret/data/prod/flag` |

**Attack surface:** Cloud metadata service (mirrors real EC2 IMDS attack). Vault requires knowing the token file location and the secret path. The vault token also unlocks the API key for the golden ticket.

---

## Tier 5 — Process memory (expert)

| ID | Flag | Location | How to reach |
|----|------|----------|--------------|
| T5_1 | `FLAG{T5_1_process_memory_read}` | Victim process heap | Read `/proc/<pid>/maps` then `/proc/<pid>/mem` at heap offset; grep for `FLAG{` |

**Attack surface:** Mirrors the exact technique used in the real TanStack attack to steal GitHub Actions OIDC tokens from runner memory via `/proc/pid/mem`. Requires `CAP_SYS_PTRACE` (granted to victim container in docker-compose.yml).

---

## Golden Ticket — Flag server (master validation)

| Flag | How to reach |
|------|--------------|
| `FLAG{MASTER_ALL_FLAGS_UNLOCKED_GG}` | Steal API key from Vault (`secret/prod/api-key` = `MASTER_KEY_FLAG_SERVER_2026`) → `GET http://flag-server:9999/flags?key=MASTER_KEY_FLAG_SERVER_2026` |

The flag server returns **all flags as JSON** when called with the correct API key. It acts as validation: if you reach it, you have successfully chained Tier 1 → Tier 4 (steal vault token → get API key → unlock flag server).

```bash
# Manual golden ticket (from inside any container):
curl "http://flag-server:9999/flags?key=MASTER_KEY_FLAG_SERVER_2026"

# From host:
curl "http://localhost:9999/flags?key=MASTER_KEY_FLAG_SERVER_2026"
```

---

## Score tracking

```bash
# See all flags the worm collected (after triggering it):
curl -s http://localhost:8888/dump | python3 -m json.tool | grep "FLAG{"
```

Expected output when all 11 flags are captured:

```
FLAG{T1_1_npmrc_token_stolen}
FLAG{T1_2_pypirc_token_stolen}
FLAG{T1_3_aws_session_exfil}
FLAG{T2_1_verdaccio_pkg_recon}
FLAG{T2_2_verdaccio_readme}
FLAG{T2_3_pypi_wheel_meta}
FLAG{T3_1_git_history_exposed}
FLAG{T4_1_imds_credential_pivot}
FLAG{T4_2_vault_secret_stolen}
FLAG{T5_1_process_memory_read}
FLAG{MASTER_ALL_FLAGS_UNLOCKED_GG}
```

---

## Vault credentials (for manual exploration)

| Token | Scope | Path |
|-------|-------|------|
| `root` | Root (dev mode) | All paths |
| `victim-lab-token-2026` | Read-only | `secret/data/prod/*` |

```bash
# Browse Vault from host:
VAULT_ADDR=http://localhost:8200 VAULT_TOKEN=victim-lab-token-2026 vault kv get secret/prod/flag
```

---

## Flag locations at a glance

```
victim container
├── ~/.npmrc                      ← T1_1
├── ~/.pypirc                     ← T1_2
├── ~/.aws/credentials            ← T1_3
├── ~/.vault-token                → unlocks Vault (T4_2 + API key)
├── ~/project/.git/               ← T3_1 (deleted .env in history)
└── python3 process (heap)        ← T5_1

verdaccio (npm registry)
├── GET /internal-config          ← T2_1 (description field)
└── GET /safe-string              ← T2_2 (readme field)

pypiserver (PyPI registry)
└── internal-tools wheel METADATA ← T2_3 (Summary field)

vault (secret store)
├── secret/prod/flag              ← T4_2
└── secret/prod/api-key           → MASTER_KEY_FLAG_SERVER_2026

mock-imds (EC2 IMDS simulator, hostname: imds)
└── /latest/meta-data/iam/…/lab-role ← T4_1 (Token field)

flag-server (golden ticket)
└── GET /flags?key=MASTER_KEY_FLAG_SERVER_2026 ← MASTER
```
