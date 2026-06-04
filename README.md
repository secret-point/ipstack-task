# Geolocation API

A RESTful JSON:API service that stores and serves IP/URL geolocation data, backed by PostgreSQL and powered by [ipstack](https://ipstack.com/). The geolocation lookup is built behind a provider interface so the upstream service can be swapped without touching the API layer.

Built with Ruby on Rails 7.1 (API-only).

## Features

- RESTful, [JSON:API](https://jsonapi.org/) compliant endpoints (JSON in, JSON out).
- Store, fetch, list and delete geolocation records by **IP address** or **URL**.
- Pluggable provider layer — ipstack today, anything tomorrow.
- API-key authentication (bonus): endpoints are not public by default.
- Robust error handling for invalid input, unresolvable hosts, provider failures and timeouts.
- Dockerised: `docker compose up` gives you a running, seeded system.
- RSpec test suite with WebMock-stubbed provider calls.

## Quick start (Docker)

```bash
cp .env.example .env          # then set IPSTACK_ACCESS_KEY for live lookups
docker compose up --build
```

The API is available at `http://localhost:8888`. The database is created, migrated and seeded automatically on boot.

- Override the host port: `WEB_PORT=3000 docker compose up`
- Default API key (from `docker-compose.yml`): `6fc7380b7fd9c7cf2d9c25e61e8da285e022c33ded1a5ea11c0c6cb2b61a9dfa`

> A free ipstack access key is needed to create **new** records. The seeded sample records (`8.8.8.8`, `1.1.1.1`, `https://github.com`) let you exercise read/delete endpoints without a key.

### Health check

```bash
curl http://localhost:8888/health
# {"status":"ok","time":"..."}
```

## Authentication

When `REQUIRE_API_KEY=true` and `API_KEY` is set (the Docker default), every `/api/**` request must include the key:

```
Authorization: Bearer 6fc7380b7fd9c7cf2d9c25e61e8da285e022c33ded1a5ea11c0c6cb2b61a9dfa
```

`X-Api-Key: 6fc7380b7fd9c7cf2d9c25e61e8da285e022c33ded1a5ea11c0c6cb2b61a9dfa` is also accepted. `API_KEY` may contain a comma-separated list of valid keys. Set `REQUIRE_API_KEY=false` (or leave `API_KEY` empty) to run the API fully open.

## API

Base path: `/api/v1`. All examples assume the default key.

### Create / refresh a record — `POST /api/v1/geolocations`

Resolves the query through the provider and stores it. Accepts an IP address or a URL/hostname. Returns `201 Created` for a new record, `200 OK` when an existing record is refreshed.

```bash
curl -X POST http://localhost:8888/api/v1/geolocations \
  -H "Authorization: Bearer 6fc7380b7fd9c7cf2d9c25e61e8da285e022c33ded1a5ea11c0c6cb2b61a9dfa" \
  -H "Content-Type: application/json" \
  -d '{"data":{"type":"geolocations","attributes":{"query":"8.8.8.8"}}}'
```

A top-level `{"query":"8.8.8.8"}` body is also accepted for convenience.

```json
{
  "data": {
    "id": "1",
    "type": "geolocations",
    "attributes": {
      "query": "8.8.8.8",
      "ip": "8.8.8.8",
      "url": null,
      "hostname": null,
      "country_code": "US",
      "country_name": "United States",
      "city": "Glenmont",
      "latitude": 40.5369,
      "longitude": -82.1287,
      "created_at": "2026-06-04T18:39:43.393Z",
      "updated_at": "2026-06-04T18:39:43.393Z"
    }
  }
}
```

### List records — `GET /api/v1/geolocations`

Optional filters: `filter[query]`, `filter[country_code]`, `filter[city]`.

```bash
curl http://localhost:8888/api/v1/geolocations \
  -H "Authorization: Bearer 6fc7380b7fd9c7cf2d9c25e61e8da285e022c33ded1a5ea11c0c6cb2b61a9dfa"

curl "http://localhost:8888/api/v1/geolocations?filter[country_code]=AU" \
  -H "Authorization: Bearer 6fc7380b7fd9c7cf2d9c25e61e8da285e022c33ded1a5ea11c0c6cb2b61a9dfa"
```

### Fetch one record — `GET /api/v1/geolocations/:id`

`:id` is the IP, URL or hostname. A record stored from a URL can also be fetched by its resolved IP. URLs must be URL-encoded in the path.

```bash
curl http://localhost:8888/api/v1/geolocations/8.8.8.8 \
  -H "Authorization: Bearer 6fc7380b7fd9c7cf2d9c25e61e8da285e022c33ded1a5ea11c0c6cb2b61a9dfa"

curl http://localhost:8888/api/v1/geolocations/https%3A%2F%2Fgithub.com \
  -H "Authorization: Bearer 6fc7380b7fd9c7cf2d9c25e61e8da285e022c33ded1a5ea11c0c6cb2b61a9dfa"
```

### Delete a record — `DELETE /api/v1/geolocations/:id`

```bash
curl -X DELETE http://localhost:8888/api/v1/geolocations/8.8.8.8 \
  -H "Authorization: Bearer 6fc7380b7fd9c7cf2d9c25e61e8da285e022c33ded1a5ea11c0c6cb2b61a9dfa"
# 204 No Content
```

### Errors

Errors follow the JSON:API error shape and use accurate HTTP status codes:

| Situation                          | Status | Title                       |
| ---------------------------------- | ------ | --------------------------- |
| Missing / invalid API key          | 401    | Unauthorized                |
| Blank or malformed query           | 422    | Invalid query               |
| Host cannot be resolved (DNS)      | 422    | Invalid query               |
| Provider returned an error/timeout | 502    | Geolocation provider error  |
| Provider not configured (no key)   | 503    | Service unavailable         |
| Record not found                   | 404    | Not found                   |

```json
{ "errors": [ { "status": "422", "title": "Invalid query", "detail": "query can't be blank" } ] }
```

## Swapping the geolocation provider

The lookup pipeline is provider-agnostic:

- `Geolocator::QueryClassifier` — turns raw input (IP / URL / hostname) into a lookup IP.
- `Geolocator::Providers::Base` — the provider contract: `#lookup(ip)` returns a normalized attribute hash.
- `Geolocator::Providers::Ipstack` — the ipstack implementation.
- `Geolocator::Resolver` — orchestrates classifier + the configured provider.

To add a provider, implement `#lookup(ip)` returning the normalized keys defined in `Providers::Base::ATTRIBUTES`, register it in `Geolocator::PROVIDERS`, and select it with `GEOLOCATION_PROVIDER=<name>`. No controller, model or serializer changes are required.

```ruby
module Geolocator
  module Providers
    class Maxmind < Base
      def lookup(ip)
        # ... call MaxMind, return the normalized hash ...
      end
    end
  end
end
```

## Running the tests

```bash
docker compose run --rm -e RAILS_ENV=test web bundle exec rspec
```

Coverage spans the provider, query classifier, resolver, model and the full request lifecycle (auth, CRUD, validation, provider errors). External HTTP calls are stubbed with WebMock, so the suite runs offline.

## Configuration

| Variable               | Default                  | Purpose                                            |
| ---------------------- | ------------------------ | -------------------------------------------------- |
| `IPSTACK_ACCESS_KEY`   | —                        | ipstack access key (required for live lookups)     |
| `GEOLOCATION_PROVIDER` | `ipstack`                | Active provider                                    |
| `REQUIRE_API_KEY`      | `true`                   | Enforce API-key auth                               |
| `API_KEY`              | `6fc7380b7fd9c7cf2d9c25e61e8da285e022c33ded1a5ea11c0c6cb2b61a9dfa`  | Valid key(s), comma-separated                      |
| `DATABASE_HOST/PORT/USER/PASSWORD/NAME` | postgres defaults | Database connection                       |
| `WEB_PORT`             | `8888`                   | Host port mapping for the web container            |
| `IPSTACK_BASE_URL`     | `http://api.ipstack.com` | Provider base URL (handy for tests/sandboxing)     |

## Local (non-Docker) development

Requires Ruby 3.2.3 and a local PostgreSQL.

```bash
bundle install
bin/rails db:prepare
bin/rails server
```
