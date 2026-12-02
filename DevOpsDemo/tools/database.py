import os
from dotenv import load_dotenv
from pathlib import Path
import psycopg
from tools.recipe import Recipe

connection: psycopg.Connection | None = None

def setup_env():
    env_path = Path(__file__).resolve().parent.parent / ".env"
    if env_path.is_file():
        load_dotenv(dotenv_path=env_path, override=False)
    print(".env exists: ", env_path.exists())



def connect_db():
    global connection

    connection = psycopg.connect(
            host=os.environ["DB_HOST"],
            port=int(os.environ["DB_PORT"]),
            dbname=os.environ["DB_NAME"],
            user=os.environ["DB_USER"],
            password=os.environ["DB_PASSWORD"],
            connect_timeout=10,
    )

def disconnect_db():
    global connection

    if connection is not None:
        connection.close()
        connection = None



def get_records_from_db(query):
    with connection.cursor() as cur:

        cur.execute(query)
        return cur.fetchall()



def print_output(records):
    for record in records:
        print(record)



def test_database():
    query = """
            SELECT
                version(),
                current_database(),
                current_user,
                NOW();
    """

    print_output(get_records_from_db(query))

def get_recipe_from_db(recipe_id):
    recipe_query = f"""
        SELECT
            r.name,
            c.name AS category,
            r.instructions
        FROM recipe r
        JOIN category c ON r.category_id = c.id
        WHERE r.id = '{recipe_id}';
    """
    diet_query = f"""
        SELECT
            d.name
        FROM recipe_diet rd
        JOIN diet d ON rd.diet_id = d.id
        WHERE rd.recipe_id = {recipe_id};
    """

    ingredient_query = f"""
        SELECT
            i.name as ingredient_name,
            ri.quantity,
            ri.unit
        FROM recipe_ingredients ri
        JOIN ingredient i ON ri.ingredient_id = i.id
        WHERE ri.recipe_id = {recipe_id};
    """


    recipe_records = get_records_from_db(recipe_query)
    diet_records = get_records_from_db(diet_query)
    ingredient_records = get_records_from_db(ingredient_query)


    diet = [row[0] for row in diet_records]
    ingredients = [
        {
            "name": name,
            "quantity": quantity,
            "unit": unit
        }
        for name, quantity, unit in ingredient_records
    ]


    return Recipe(recipe_records[0][0],
                  recipe_records[0][1],
                  diet,
                  ingredients,
                  recipe_records[0][2])







