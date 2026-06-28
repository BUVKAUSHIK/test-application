Parsnipp-Mini
=============

Generative Engine Optimization (GEO) platform built with Rails 8, Hotwire, PostgreSQL, Redis, and Sidekiq.

## Quick Start (Docker on Windows)

### 1. Create `.env` file

```powershell
copy .env.example .env
```

Edit `.env` and set your Groq API key from https://console.groq.com/

### 2. Build containers

```powershell
docker-compose build
```

### 3. Start the application

```powershell
docker-compose up
```

### 4. Access the app

Open http://localhost:3000 in your browser.

## Verify Everything Works

1. **Health check**: Visit http://localhost:3000/up — should return 200 OK
2. **Demo brand**: After seeding, visit http://localhost:3000/brands/1 for the demo dashboard
3. **Create a brand**: Go to http://localhost:3000 and submit a brand name + URL
4. **Site audit**: Watch the audit status update live (requires Sidekiq running)
5. **Run simulation**: Add personas/topics, click "Run Simulation" (requires valid GROQ_API_KEY)
6. **Sidekiq**: Check `docker-compose logs sidekiq` for background job processing

## Services

| Service    | Port  | Description        |
|------------|-------|--------------------|
| web        | 3000  | Rails application  |
| db         | 5432  | PostgreSQL 15      |
| redis      | 6379  | Redis 7            |
| sidekiq    | —     | Background jobs    |

## Architecture

- **CrawlService** — Fetches and parses brand websites
- **LlmInterfaceService** — Multi-turn Groq API conversations
- **ScoringService** — Visibility scoring and sentiment analysis
- **RecommendationService** — GEO improvement recommendations
- **CrawlJob** — Async site audit with Turbo Stream updates
- **RunSimulationJob** — Async AI simulation across persona × topic matrix

## Tech Stack

- Ruby 3.2 / Rails 8
- Hotwire (Turbo + Stimulus)
- PostgreSQL 15
- Redis 7
- Sidekiq
- Groq API (llama-3.2-90b-text-preview)
- Docker + docker-compose
