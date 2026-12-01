import json


class Recipe:
    name = ""
    category = ""
    diet = ()
    ingredients = []
    instructions = ""

    def __init__(self, name, category, diet, ingredients, instructions):
        self.name = name
        self.category = category
        self.diet = diet
        self.ingredients = ingredients
        self.instructions = instructions


test_recipe = Recipe("testRecipe", "testCategory", ["Diet1", "Diet2"], [{"name": "Ingredient1", "amount": "2", "unit": "g"}, {"name": "Ingredient2", "amount": "4", "unit": "g"}], "These are instructions")


def get_recipe_dict(recipe):

    recipe_dict = {
        "name": recipe.name,
        "category": recipe.category,
        "diet": recipe.diet,
        "ingredients": recipe.ingredients,
        "instructions": recipe.instructions
    }

    return recipe_dict




