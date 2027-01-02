import os
import secrets
from datetime import datetime, time, timedelta
from html import escape
from zoneinfo import ZoneInfo

from fastapi import APIRouter, Depends, Header, HTTPException
from sqlmodel import Session, select

from auth import User
from database import get_session
from email_service import send_email
from models import Application, Status

FOLLOW_UP_DAYS = 14
TIMEZONE = ZoneInfo("Europe/Berlin")

router = APIRouter()



def check_key(x_task_key: str = Header(default="")):
    key = os.getenv("TASK_KEY", "")
    if not key or not secrets.compare_digest(x_task_key.encode(), key.encode()):
        raise HTTPException(status_code=401, detail="Wrong task key")



def build_email(user, interviews, follow_ups) -> str:
    html = f"<p>Hi {escape(user.first_name)},</p>"
    if interviews:
        html += "<h3>Upcoming interviews</h3><ul>"
        for a in interviews:
            html += f"<li>{a.interview_at:%d.%m.%Y, %H:%M}: {escape(a.company)} ({escape(a.position)})</li>"
        html += "</ul>"
    if follow_ups:
        html += f"<h3>No answer for {FOLLOW_UP_DAYS} days or more</h3><ul>"
        for a in follow_ups:
            html += f"<li>{escape(a.company)} ({escape(a.position)}), applied on {a.applied_on:%d.%m.%Y}</li>"
        html += "</ul><p>A short, friendly follow-up message can help.</p>"
    return html + "<p><small>You can turn off these emails with the bell icon in Job Tracker.</small></p>"



def send_reminders(session: Session, now: datetime) -> dict:
    today = now.date()
    end_of_tomorrow = datetime.combine(today + timedelta(days=2), time.min)
    sent = failed = 0

    users = session.exec(select(User).where(User.is_verified, User.notifications_enabled)).all()
    for user in users:
        mine = session.exec(select(Application).where(Application.user_id == user.id)).all()
        interviews = [
            a for a in mine
            if a.status == Status.interview
            and a.interview_at
            and now < a.interview_at < end_of_tomorrow
            and a.interview_reminded_for != a.interview_at
        ]
        follow_ups = [
            a for a in mine
            if a.status == Status.applied
            and a.applied_on <= today - timedelta(days=FOLLOW_UP_DAYS)
            and a.follow_up_sent_on is None
        ]
        if not interviews and not follow_ups:
            continue

        subject = "Your interview is coming up" if interviews else "Time to follow up?"
        try:
            send_email(user.email, subject, build_email(user, interviews, follow_ups))
        except Exception as error:
            print("Reminder failed for user", user.id, type(error).__name__, flush=True)
            failed += 1
            continue

       
        for a in interviews:
            a.interview_reminded_for = a.interview_at
        for a in follow_ups:
            a.follow_up_sent_on = today
        session.add_all(interviews + follow_ups)
        session.commit()
        sent += 1

    return {"sent": sent, "failed": failed}



@router.post("/tasks/reminders", dependencies=[Depends(check_key)])
def run_reminders(session: Session = Depends(get_session)):
    return send_reminders(session, datetime.now(TIMEZONE).replace(tzinfo=None))