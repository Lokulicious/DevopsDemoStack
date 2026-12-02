async function getRecipeById(recipeId) {
    const response = await fetch(
        `http://localhost:8000/recipes/${recipeId}`
    );

    if (!response.ok) {
        throw new Error(`HTTP error: ${response.status}`);
    }

    return await response.json();
}


async function displayRecipe(recipeId) {
    try {
        const recipe = await getRecipeById(recipeId);

        document.getElementById("recipeTitle").textContent = recipe.name;
        document.getElementById("recipeCategory").textContent = recipe.category;
        document.getElementById("recipeInstructions").textContent = recipe.instructions;

        const ingredientList = document.getElementById("recipeIngredients");

        ingredientList.replaceChildren();

        for (const ingredient of recipe.ingredients) {
            const ingredientItem = document.createElement("li");
            ingredientItem.textContent = `${ingredient.name} ${ingredient.quantity} ${ingredient.unit}`;
            ingredientList.appendChild(ingredientItem);
        }

        const dietList = document.getElementById("recipeDietList");

        dietList.replaceChildren();

        for (const diet of recipe.diet) {
            const dietItem = document.createElement("li");
            dietItem.textContent = `${diet}`;
            dietList.appendChild(dietItem);
        }
    } catch (error) {
        console.error(error.message);
        document.getElementById("recipeTitle").textContent = "Could not find recipe.";
    }




}

function addListener() {
    const button = document.getElementById("searchButton");
    button.addEventListener("click", function () {
        const recipeId = Number(document.getElementById("recipe-id").value);
        displayRecipe(recipeId);
    })
}

addListener();

