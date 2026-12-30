from sqlmodel import create_engine,Session
import os



url = os.getenv('DATABASE_URL', 'sqlite:///jobs.db')
url = url.replace('postgresql://', 'postgresql+psycopg://', 1)
engine = create_engine(url)
def get_session():
    with Session(engine) as session:
        yield session