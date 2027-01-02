from datetime import date
from enum import Enum

from pydantic import NaiveDatetime
from sqlmodel import Field, SQLModel


class Status(str, Enum):
    applied = "applied"
    interview = "interview"
    offered = "offered"
    rejected = "rejected"


class ApplicationBase(SQLModel):
    company: str
    position: str
    url: str | None = None
    applied_on: date = Field(default_factory=date.today)
    status: Status = Status.applied
    notes: str | None = None
    interview_at: NaiveDatetime | None = None


class Application(ApplicationBase, table=True):
    id: int | None = Field(default=None, primary_key=True)
    user_id: int = Field(foreign_key="user.id", index=True)
    interview_reminded_for: NaiveDatetime | None = None
    follow_up_sent_on: date | None = None