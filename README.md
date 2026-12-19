# IKUSANON Joint Compose

This is a not-so-"monorepo" respoitory for all applications developed for IKUSANON.

## Applications

- [IKUSANON Bot](https://github.com/3underscoreN/IKU.SAN.ON._Chunithm_Bot)
  - This is the `bot` instance, which is a discord bot that provides users an entry point to the IKUSANON Boostday Form outlined below. It also comes with its own features.
- [IKUSANON Boostday Form](https://github.com/3underscoreN/ikusanon_boostday_form)
  - This is the `web` instance, which is more of the "brain" of all applications. It provides users with a form to fill out their proposed boostdays. Also comes with a database for storing the inputs, and APIs for the frontend, as well as the bot to interact with the database.

## Branches and submodules

The parent branches pair with the matching submodule branches:

- `main` (joint compose) → `apps/web` `main`, `apps/bot` `main`
- `dev` (joint compose) → `apps/web` `dev`, `apps/bot` `dev`

After switching the parent branch, put the submodule working trees on the matching
branch with:

```sh
./scripts/checkout-submodules.sh
```

## Automatic submodule sync

Pushes to `main` or `dev` in a submodule repository dispatch a
`submodule-updated` event to this monorepo. The `Sync submodules` workflow then
updates the matching branch's submodule pointer.

To enable the dispatch, add a secret named
`MONOREPO_DISPATCH_TOKEN` to both submodule repositories. It needs permission to
create repository dispatch events in this repository (a fine-grained PAT with
`Contents: Read and write`, or a GitHub App token). The parent workflow uses the
built-in `GITHUB_TOKEN` with `contents: write` to push the pointer update.

## Building

To build the applications, you would need [Docker](https://docs.docker.com/get-started/get-docker/) installed.

1. Clone the repository and navigate to the directory:

```sh
git clone --recursive-submodules https://github.com/3underscoreN/IKUSANON-Joint-Compose
cd IKUSANON-Joint-Compose
```

2. Populate `.env.dev.example` with the necessary environment variables using your favorite text editor. Then rename it to `.env.dev`.

```sh
mv .env.dev.example .env.dev
```

3. Run the following command to build and start the applications:

```sh
docker compose --env-file .env.dev -f docker-compose.dev.yml up -d
```
