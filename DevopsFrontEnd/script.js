async function getRecipeById(recipeId) {
    const response = await fetch(
        'http://localhost:8000/recipes/${recipeId}'
    );

    const data = await response.json();
    return data;
}