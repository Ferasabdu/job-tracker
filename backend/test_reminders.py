from datetime import date, datetime

import pytest
from fastapi.testclient import TestClient
from sqlmodel import Session, SQLModel, create_engine
from sqlmodel.pool import StaticPool

import reminders
from auth import User
from database import get_session
from main import app
from models import Application

NOW = datetime(2027, 1, 20, 7, 0)


@pytest.fixture
def session():
    engine = create_engine("sqlite://", connect_args={"check_same_thread": False}, poolclass=StaticPool)
    SQLModel.metadata.create_all(engine)
    with Session(engine) as session:
        session.add(User(id=1, email="a@example.com", hashed_password="x", first_name="A", last_name="B", is_verified=True))
        session.commit()
        yield session


@pytest.fixture
def outbox(monkeypatch):
    emails = []
    monkeypatch.setattr(reminders, "send_email", lambda to, subject, html: emails.append(html))
    return emails


def add(session, **values):
    item = Application(**{"user_id": 1, "company": "X", "position": "Dev", "applied_on": date(2027, 1, 19), **values})
    session.add(item)
    session.commit()
    return item


def test_interview_reminder_is_sent_once_and_again_after_moving(session, outbox):
    item = add(session, status="interview", interview_at=datetime(2027, 1, 21, 10, 0))
    reminders.send_reminders(session, NOW)
    reminders.send_reminders(session, NOW)
    assert len(outbox) == 1

    item.interview_at = datetime(2027, 1, 21, 15, 0)
    session.add(item)
    session.commit()
    reminders.send_reminders(session, NOW)
    assert len(outbox) == 2


def test_follow_up_after_14_days(session, outbox):
    add(session, company="Old", applied_on=date(2027, 1, 6))
    add(session, company="New", applied_on=date(2027, 1, 7))
    reminders.send_reminders(session, NOW)
    reminders.send_reminders(session, NOW)
    assert len(outbox) == 1
    assert "Old" in outbox[0] and "New" not in outbox[0]


def test_no_email_when_turned_off(session, outbox):
    user = session.get(User, 1)
    user.notifications_enabled = False
    session.add(user)
    add(session, applied_on=date(2026, 12, 1))
    reminders.send_reminders(session, NOW)
    assert outbox == []


def test_endpoint_needs_the_key(session, outbox, monkeypatch):
    monkeypatch.setitem(app.dependency_overrides, get_session, lambda: session)
    client = TestClient(app)
    monkeypatch.setenv("TASK_KEY", "secret")
    assert client.post("/tasks/reminders", headers={"X-Task-Key": "wrong"}).status_code == 401
    assert client.post("/tasks/reminders", headers={"X-Task-Key": "secret"}).status_code == 200