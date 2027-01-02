import os

import httpx


def send_email(to: str, subject: str, html: str):
    api_key = os.getenv("BREVO_API_KEY")
    if not api_key: 
        print(f"Email to {to}: {subject}\n{html}", flush=True)
        return

    res = httpx.post(
        "https://api.brevo.com/v3/smtp/email",
        headers={"api-key": api_key},
        json={
            "sender": {"name": "Job Tracker", "email": os.getenv("BREVO_SENDER")},
            "to": [{"email": to}],
            "subject": subject,
            "htmlContent": html,
        },
        timeout=20,
    )
    print("Brevo:", res.status_code, flush=True)
    res.raise_for_status()