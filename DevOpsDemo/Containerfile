FROM docker.io/library/python:3.14.5-slim

WORKDIR /app

copy requirements.txt .
copy . .

RUN pip install -r requirements.txt

EXPOSE 8000

CMD ["uvicorn", "main:app", "--host", "0.0.0.0", "--port", "8000"]