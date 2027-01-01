# Job Tracker

A full-stack app to keep track of job applications.

**[Live demo](https://ferasabdu.github.io/job-tracker/)** · **[API docs](https://job-tracker-dxrc.onrender.com/docs)**

> The server runs on a free plan, so the first request can take about a minute.

![Login](docs/login.png)
![Applications](docs/Applications.png)
![Details](docs/edit-delete.png)
![New application](docs/add_application.png)

## Features

- Registration with email verification, login with JWT
- Add, edit, delete, search and filter applications
- Every user can only access their own data
- Responsive design for desktop and mobile

## Tech stack

| Part | Technology |
|---|---|
| Frontend | Flutter, BLoC |
| Backend | Python, FastAPI, SQLModel |
| Database | PostgreSQL, Alembic |
| Tests | pytest |
| Deployment | Docker, Render, GitHub Actions, GitHub Pages |

## Run locally

Backend:

```bash
cd backend
docker compose up --build
```

Frontend (set `apiUrl` in `app/lib/config.dart` to `http://127.0.0.1:8000`):

```bash
cd app
flutter pub get
flutter run -d chrome
```

Without a Brevo API key, the verification link is printed in the backend logs.

## Tests

```bash
cd backend
pytest
```