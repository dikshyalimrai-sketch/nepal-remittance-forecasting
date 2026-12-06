# AI-Based Nepal Remittance Forecasting System

Final year project (BSc Computing, London Metropolitan University). The system forecasts Nepal's monthly
remittance and tests whether external indicators (exchange rate, migrant workers, foreign exchange
reserves) improve forecast accuracy compared with models that use remittance alone.

## What runs

| Service | What it does | Address |
| --- | --- | --- |
| `db` | MySQL 8 database `remittance_db` | `localhost:3307` |
| `backend` | Python script that loads the cleaned monthly dataset into MySQL, then exits | none |
| `frontend` | Laravel dashboard (Blade, Tailwind, Chart.js) | http://localhost:8080 |
| `phpmyadmin` | Browse the database in a web page | http://localhost:8081 |

## Requirements

- Docker Desktop (or Docker Engine) with Docker Compose v2. Nothing else needs to be installed.
- Works on Windows, macOS and Linux.

## Quick start

```bash
git clone <this repository>
cd <repository folder>
cp .env.example .env        # on Windows PowerShell: copy .env.example .env
docker compose up --build
```

The first start takes a few minutes: Docker downloads the images and Composer creates the Laravel app.
Later starts take seconds. When the log shows Apache running, open http://localhost:8080.

Stop with `Ctrl+C`, or `docker compose down`. To delete the database as well and start fresh:
`docker compose down -v`.

## Environment variables

All settings are in `.env` (copy of `.env.example`). Change the passwords before sharing the project.

| Variable | Meaning | Default |
| --- | --- | --- |
| `DB_DATABASE`, `DB_USERNAME`, `DB_PASSWORD`, `DB_ROOT_PASSWORD` | MySQL database, user and passwords | see `.env.example` |
| `DB_PORT` | MySQL port on your computer | 3307 |
| `WEB_PORT` | Dashboard port | 8080 |
| `PMA_PORT` | phpMyAdmin port | 8081 |
| `APP_ENV`, `APP_DEBUG` | Laravel mode | local, true |

## Project structure

```
docker-compose.yml     one file that starts every service
.env.example           settings template (copy to .env)
README.md              these instructions
frontend/              Laravel dashboard (Blade, Tailwind, Chart.js) + its Dockerfile
backend/               Python data and forecasting code + its Dockerfile
database/init/         SQL that creates the tables on first start
data/                  cleaned monthly dataset (CSV)
```

One repository holds everything. New parts (forecasting models, API, notebooks) go inside these
folders and are added to the same `docker-compose.yml`.

## Data

`data/monthly_merged_v3.csv` has 120 months (August 2016 to July 2026) built from Nepal Rastra Bank (NRB)
"Current Macroeconomic and Financial Situation" tables:

| Column | Source |
| --- | --- |
| `remittance_npr_million` | Annex 12 (cumulative values converted to monthly) |
| `usd_npr_rate_nrb` | Table 39 (monthly average, buying rate) |
| `forex_reserves_usd_million` | Annex 14.1 (mid-month) |
| `new_workers`, `renew_workers` | Annex 15.1 (labour permits, Total column) |

Known issue: NRB's sheet repeats the migrant worker values for most of 2018/19. These months are
flagged as unreliable and should be cross-checked.

NRB offers no remittance API, so new months are added by hand: update the CSV in `data/`, then run
`docker compose run --rm backend`.

## Useful commands

```bash
docker compose up --build            # build and start everything
docker compose logs -f frontend           # follow the dashboard log
docker compose run --rm backend     # reload the dataset into MySQL
docker compose exec db mysql -u root -p remittance_db   # open a MySQL prompt
docker compose down -v               # stop and delete the database
```

## Troubleshooting

- **Port already in use** (for example 8080 or 3307): change `WEB_PORT`, `DB_PORT` or `PMA_PORT` in `.env`.
- **Web page not ready yet**: the first start needs time for Composer and migrations; watch `docker compose logs -f frontend`.
- **XAMPP running on the same machine**: stop XAMPP MySQL or keep `DB_PORT=3307` (it avoids the clash with port 3306).
- **Changed `.env` but nothing changed**: run `docker compose down -v` and start again.
