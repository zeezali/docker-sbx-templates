
# Node Postgres Mixin

Docker Sandboxes (`sbx`) mixin kit that sets up:

- **fnm**: node version manager
- **Node.js**: active LTS set as fnm's default
- **pnpm**: installed globally
- **PostgreSQL**: from the agent image's own apt packages, running as the
  `agent` user with an `agent` superuser and database. `psql` connects with no
  arguments, and Postgres starts on every sandbox boot.


## Usage

Assumes this repo is cloned somewhere on your machine; replace
`<path-to-repo>` with that location.

```bash
# Example if using Claude Code
cd <path-to-project>
sbx run claude --name <choose_name> --kit <path-to-repo>/kits/node-postgres .
```

Any agent should work, e.g. `sbx run codex --kit <path-to-repo>/kits/node-postgres .`.

To check the kit without creating a sandbox:

```bash
sbx kit validate <path-to-repo>/kits/node-postgres
```


## Notes

- Postgres data lives in the sandbox's filesystem (`/opt/pgdata`): it
  survives stops and restarts, and is deleted with `sbx rm`.
- The Node LTS version is fixed when the kit is built. Run `fnm install --lts`
  inside the sandbox for a newer one.

