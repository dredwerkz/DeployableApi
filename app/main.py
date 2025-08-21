from fastapi import FastAPI
from pydantic import BaseModel

app = FastAPI(title="Deployable API", version = "0.0.1")

class Message(BaseModel):
    message: str

@app.get("/healthz")
def healthz():
    return {"status": "ok"}

@app.get("/")
def root():
    return {"hello":"world", "service":"deployableapi"}

@app.post("/echo")
def echo(msg: Message):
    return {"msg_received":msg.message}