from contextlib import asynccontextmanager
from datetime import date
from enum import Enum
from fastapi import Depends, FastAPI,HTTPException
from sqlmodel import Field,Session, SQLModel,select
from database import get_session, engine
from auth import router as auth_router
from auth import User, get_current_user
from fastapi.middleware.cors import CORSMiddleware
import os




class Status(str, Enum):
    applied = "applied"
    interview = "interview"
    offered = "offered"
    rejected = "rejected"

class ApplicationBase(SQLModel):
    company: str 
    position: str
    url: str  | None = None
    applied_on: date = Field(default_factory=date.today)    
    status: Status = Status.applied
    notes: str | None = None

class Application(ApplicationBase, table=True):
    id: int | None = Field(default=None, primary_key=True)
    user_id: int = Field(foreign_key="user.id", index=True)

@asynccontextmanager
async def lifespan(app: FastAPI):
    SQLModel.metadata.create_all(engine)
    yield

app = FastAPI(title="Job Application Tracker", lifespan=lifespan)  

app.add_middleware(
    CORSMiddleware,
    allow_origin_regex=r"http://(localhost|127\.0\.0\.1):\d+",
    allow_methods=["*"],
    allow_headers=["*"],
    allow_origins=[os.getenv("FRONTEND_URL", "")],
)
app.include_router(auth_router)

def get_own(app_id: int, user: User = Depends(get_current_user), session: Session = Depends(get_session)):
    item = session.get(Application, app_id)
    if not item or item.user_id != user.id:
        raise HTTPException(status_code=404, detail="Not found")
    return item

@app.post("/applications", response_model=Application, status_code=201)
def create_application(data: ApplicationBase, user: User = Depends(get_current_user), session: Session = Depends(get_session)): 
    item = Application.model_validate(data,update={"user_id": user.id})
    session.add(item)
    session.commit()
    session.refresh(item)
    return item

@app.get("/applications", response_model=list[Application])
def list_applications(status: Status | None = None, user: User = Depends(get_current_user), session: Session = Depends(get_session)):
    query = select(Application).where(Application.user_id == user.id)
    if status:
        query = query.where(Application.status == status)
    return session.exec(query).all()

@app.put("/applications/{app_id}", response_model=Application)
def update_application(data:ApplicationBase,item: Application = Depends(get_own),session:Session =Depends(get_session)):
    item.sqlmodel_update(data.model_dump(exclude_unset=True))
    session.add(item)
    session.commit()
    session.refresh(item)
    return item

@app.delete("/applications/{app_id}",status_code=204)
def delete_application(item: Application = Depends(get_own),session:Session=Depends(get_session)):
    session.delete(item)
    session.commit()

     
