from fastapi.testclient import TestClient
from sqlmodel import Session, SQLModel, create_engine, select
from sqlmodel.pool import StaticPool
from auth import User
from database import get_session
from main import app


engine = create_engine("sqlite://", connect_args={"check_same_thread": False}, poolclass=StaticPool)
SQLModel.metadata.create_all(engine)

def override_session():
    with Session(engine) as session:
        yield session

app.dependency_overrides[get_session] = override_session
client = TestClient(app)

def login(email):
    client.post("/register", json={"first_name": "A", "last_name": "B", "email": email, "password": "test12345"})
    with Session(engine) as session:
        user = session.exec(select(User).where(User.email == email)).one()
        user.is_verified = True
        session.add(user)
        session.commit()
    res = client.post("/login", data={"username": email, "password": "test12345"})
    return {"Authorization": f"Bearer {res.json()['access_token']}"}

def test_requires_login():
    assert client.get("/applications").status_code == 401

def test_users_see_only_their_applications():
    first = login("first@example.com")
    second = login("second@example.com")

    res = client.post("/applications", json={"company": "X", "position": "Dev"}, headers=first)
    assert res.status_code == 201
    app_id = res.json()["id"]

    assert client.get("/applications", headers=second).json() == []
    assert client.delete(f"/applications/{app_id}", headers=second).status_code == 404
    assert client.delete(f"/applications/{app_id}", headers=first).status_code == 204



def test_turn_notifications_off():
    headers = login("bell@example.com")
    assert client.get("/me", headers=headers).json()["notifications_enabled"] is True
    client.patch("/me", json={"notifications_enabled": False}, headers=headers)
    assert client.get("/me", headers=headers).json()["notifications_enabled"] is False    