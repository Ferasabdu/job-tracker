import os
from datetime import datetime, timedelta, timezone
import jwt
from fastapi import HTTPException, Depends, APIRouter, BackgroundTasks
from fastapi.security import OAuth2PasswordBearer, OAuth2PasswordRequestForm
from pwdlib import PasswordHash
from sqlmodel import SQLModel, Session, select, Field
from database import get_session
from pydantic import EmailStr
import httpx
from fastapi.responses import HTMLResponse

SECRET_KEY = os.getenv("SECRET_KEY", "dev_only_key_change_this_before_deploy")
password_hash=PasswordHash.recommended()

oauth2_scheme = OAuth2PasswordBearer(tokenUrl="login")
router = APIRouter()

class User(SQLModel, table=True):
    id: int | None = Field(default=None, primary_key=True)
    email: str = Field(index=True, unique=True)
    hashed_password: str
    first_name: str 
    last_name: str
    is_verified: bool = Field(default=False)


class UserCreate(SQLModel):
    email: EmailStr
    password: str = Field(min_length=8)
    first_name: str
    last_name: str

def send_verification(email: str, user_id: int):
    expire = datetime.now(timezone.utc) + timedelta(hours=24)
    token = jwt.encode({"sub": str(user_id), "exp": expire}, SECRET_KEY + "-verify", algorithm="HS256")
    base = os.getenv("BACKEND_URL", "http://127.0.0.1:8000")
    link = f"{base}/verify?token={token}"

    api_key = os.getenv("BREVO_API_KEY")
    if not api_key:
        print("Verification link:", link, flush=True)
        return

    res = httpx.post(
        "https://api.brevo.com/v3/smtp/email",
        headers={"api-key": api_key},
        json={
            "sender": {"name": "Job Tracker", "email": os.getenv("BREVO_SENDER")},
            "to": [{"email": email}],
            "subject": "Confirm your email",
            "htmlContent": f'<p>Welcome to Job Tracker!</p><p><a href="{link}">Confirm my email</a></p>',
        },
    )
    print("Brevo:", res.status_code, res.text, flush=True)

@router.get("/verify", response_class=HTMLResponse)
def verify(token: str, session: Session = Depends(get_session)):
    try:
        payload = jwt.decode(token, SECRET_KEY + "-verify", algorithms=["HS256"])
    except jwt.InvalidTokenError:
        return HTMLResponse("<h2>Invalid or expired link</h2>", status_code=400)
    user = session.get(User, int(payload["sub"]))
    if not user:
        return HTMLResponse("<h2>User not found</h2>", status_code=404)
    user.is_verified = True
    session.add(user)
    session.commit()
    return "<h2>Email confirmed. You can log in now.</h2>"

@router.post("/register",status_code=201)
def register(data: UserCreate, background_tasks: BackgroundTasks, session: Session = Depends(get_session)):
    if session.exec(select(User).where(User.email == data.email)).first():
        raise HTTPException(status_code=400, detail="Email already registered")
    user = User(email=data.email, hashed_password=password_hash.hash(data.password), first_name=data.first_name, last_name=data.last_name)
    session.add(user)
    session.commit()
    background_tasks.add_task(send_verification, user.email, user.id)
    return {"message": "Created"}

@router.post("/login")
def login(form_data: OAuth2PasswordRequestForm = Depends(), session: Session = Depends(get_session)):
    user = session.exec(select(User).where(User.email == form_data.username)).first()
    if not user or not password_hash.verify(form_data.password,user.hashed_password):
        raise HTTPException(status_code=400, detail="Invalid credentials")
    if not user.is_verified:
        send_verification(user.email, user.id)
        raise HTTPException(status_code=403, detail="Email not verified")
    expire = datetime.now(timezone.utc) + timedelta(hours=1)
    token = jwt.encode({"sub": str(user.id), "exp": expire}, SECRET_KEY, algorithm="HS256")
    return {"access_token": token, "token_type": "bearer"}

def get_current_user(token: str = Depends(oauth2_scheme), session: Session = Depends(get_session)):
    try:
        payload = jwt.decode(token, SECRET_KEY, algorithms=["HS256"])
        user= session.get(User,int(payload["sub"]))                
    except jwt.InvalidTokenError:
        user =None
    if not user:
        raise HTTPException(status_code=401, detail="Invalid authentication credentials")
    return user

@router.get("/me")
def me(user: User = Depends(get_current_user)):
    return {"id": user.id, "email": user.email}



