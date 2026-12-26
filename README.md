# Vapor on Railway

A Swift 6.4.4 Todo API built with Vapor 4.122.4, Fluent and PostgreSQL. Leaf renders the home page. The sample routes are public. Add authentication before storing private data.

[![Deploy on Railway](https://railway.com/button.svg)](https://railway.com/deploy/vapor-1?referralCode=mT7-6r)

## Run locally

Install Docker with Compose and Swift 6.4.4, then run

```sh
git clone https://github.com/dangdennis/railway-vapor.git
cd railway-vapor
docker compose up -d --wait db
swift run App
```

To run both services in Docker, use `docker compose up --build app` instead of the last two commands. Stop the services with `docker compose --profile "*" down`.

**Upgrading from PostgreSQL 16** — Compose starts PostgreSQL 18 with a fresh `db_data_18` volume. The old `db_data` volume stays separate. To keep existing records, use `pg_dump` on the old database before switching and restore into the new database before starting the app.

## Try the API

```sh
curl -X POST http://localhost:8080/todos \
  -H 'Content-Type: application/json' \
  -d '{"title":"Learn Vapor"}'
curl http://localhost:8080/todos
```

| Method | Path | Action |
| --- | --- | --- |
| GET | `/todos` | List todos |
| POST | `/todos` | Create a todo with a string `title` |
| DELETE | `/todos/:id` | Delete a todo by UUID |
| GET | `/` | Render the Leaf home page |
| GET | `/hello` | Return a plain-text greeting |

## Configuration

The app runs migrations at startup. The Docker image listens on all interfaces using `PORT` (default `8080`). When deploying manually, map the Railway PostgreSQL service variables to the app as follows. The database connection uses a private network without TLS.

| App variable | Local default | Railway PostgreSQL variable |
| --- | --- | --- |
| `DATABASE_HOST` | `localhost` | `PGHOST` |
| `DATABASE_PORT` | `5432` | `PGPORT` |
| `DATABASE_USERNAME` | `vapor_username` | `PGUSER` |
| `DATABASE_PASSWORD` | `vapor_password` | `PGPASSWORD` |
| `DATABASE_NAME` | `vapor_database` | `PGDATABASE` |

## Test

```sh
docker compose up -d --wait test-db
swift test --only-use-versions-from-resolved-file
docker compose stop test-db
```

Tests use a dedicated `vapor_test` database at `127.0.0.1:5433` with username and password `tester`. Only point `TEST_DATABASE_HOST` and `TEST_DATABASE_PORT` at a disposable test instance. The suite reverts migrations after each test.
