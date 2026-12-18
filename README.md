# Docker Sandbox Templates

Personal collection of kits for [Docker Sandboxes](https://www.docker.com/products/docker-sandboxes/) (`sbx`), for spinning up dev environments for projects.

## Getting started

Clone the repo somewhere on your machine.

Pick a coding agent, and then pass a kit's folder to `sbx run` from your project directory:

```bash
cd <path-to-project>
sbx run claude --name <choose_name> --kit <path-to-repo>/docker-sbx-templates/kits/<kit-name> .
```

Each kit's README has its own usage notes.

## Kits

| Kit | Type | Summary |
| --- | --- | --- |
| [node-postgres](kits/node-postgres/) | mixin | Node.js LTS (via fnm), pnpm and a local PostgreSQL that starts with the sandbox. |
