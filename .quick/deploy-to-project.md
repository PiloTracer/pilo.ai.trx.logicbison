# Deploy Payment Systems OS to a Target Project

### Thin-client (recommended — tracks live source, zero vendored clutter)

```bash
# First-time non-destructive deploy (creates .work.trx/ + appends TRX_DESIGN_OS block to existing .cursorrules)
bash /abs/path/to/pilo.ai.trx.logicbison/scripts/trx-deploy-basic.sh /abs/path/to/target-app

# Refresh managed block and repair pointer/paths
bash /abs/path/to/pilo.ai.trx.logicbison/scripts/trx-deploy-basic.sh /abs/path/to/target-app update

# Read-only health check
bash /abs/path/to/pilo.ai.trx.logicbison/scripts/trx-deploy-basic.sh status /abs/path/to/target-app
```

### Fat-client (vendored `.ai.trx/` copy inside target repo)

```bash
bash /abs/path/to/pilo.ai.trx.logicbison/scripts/trx-deploy-files.sh /abs/path/to/target-app
```

Both modes are **no-overwrite by default**, never touch application code, and never clobber another framework's `.cursorrules` rules (see `COHABITATION.md`).
