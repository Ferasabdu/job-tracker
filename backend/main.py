from contextlib import asynccontextmanager
from datetime import date
from enum import Enum
from fastapi import Depends, FastAPI
from sqlmodel import Field,Session, SQLModel, create_engine,select


engine = create_engine("sqlite:///jobs.db")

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

@asynccontextmanager
async def lifespan(app: FastAPI):
    SQLModel.metadata.create_all(engine)
    yield

app = FastAPI(title="Job Application Tracker", lifespan=lifespan)  

def get_session():
    with Session(engine) as session:
        yield session

@app.post("/applications/", response_model=Application, status_code=201)
def create_application(data: ApplicationBase, session: Session = Depends(get_session)): 
    item = Application.model_validate(data)
    session.add(item)
    session.commit()
    session.refresh(item)
    return item

@app.get("/applications/", response_model=list[Application])
def list_applications(status: Status | None = None, session: Session = Depends(get_session)):
    query = select(Application)
    if status:
        query = query.where(Application.status == status)
    return session.exec(query).all()
     
