from contextlib import asynccontextmanager

from fastapi import FastAPI
from tools import database, recipe
from fastapi.middleware.cors import CORSMiddleware




# def main():
#     # database.setup_env()
#     #
#     # database.get_recipe_from_db(1)


@asynccontextmanager
async def lifespan(app: FastAPI):
    database.setup_env()
    database.connect_db()

    try:
        yield
    finally:
        database.disconnect_db()

app = FastAPI(lifespan=lifespan)

app.add_middleware(
    CORSMiddleware,
    allow_origins=["*"],
    allow_methods=["*"],
    allow_headers=["*"],
)

@app.get("/")
async def root():
    return {"message": "This is a test"}

@app.get("/recipes/{recipe_id}")
async def root(recipe_id: int):
    return recipe.get_recipe_dict(database.get_recipe_from_db(recipe_id))

@app.get("/tests")
async def root():
    return {"test1": "This is test1",
            "test2": "This is test2"}



# main()