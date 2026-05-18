# 🍳 My Recipe Book App

A dynamic and beautifully designed Flutter application developed as a final project (Year 2). The app fetches and displays real-time recipe data from the official `TheMealDB` API.

---

## 🚀 About the Project
This application allows users to search for recipes based on a meal type or keyword (e.g., `chicken`, `meat`, `cake`). The system makes asynchronous requests to a remote server, decodes the response, and provides a seamless user experience, including navigation to a comprehensive details screen for each chosen recipe.

### 📋 Selected API
In accordance with the project requirements, the following API was integrated:
* **API Endpoint:** `https://www.themealdb.com/api/json/v1/1/search.php?s=`

---

## ✨ Key Features

* **Dynamic Search:** A `TextField` input allowing users to enter a food category and query the server with a button click.
* **Loading Indicators:** A visual `CircularProgressIndicator` to enhance user experience while waiting for data from the network.
* **List View Display:** Dynamic construction of custom cards (`Card` and `ListTile`) featuring the meal's title, category, and an image thumbnail fetched directly from the internet.
* **Navigation & Detail Screens:** Clicking on any recipe smoothly routes the user to a dedicated `RecipeDetailPage` showing:
  * A full-width high-quality image of the dish.
  * Category and geographical origin (Area) of the meal.
  * **Advanced Data Processing:** Iterating through and combining multiple dynamic JSON keys (`strIngredientX` and `strMeasureX`) into a clean, unified ingredients list.
  * Complete step-by-step preparation instructions.

---

## 🛠️ Technologies & Packages Used

* **Flutter SDK & Dart Language** - Core framework.
* **http (v^1.3.0):** Package used for handling HTTP GET network requests.
* **dart:convert:** Built-in library used for decoding raw JSON response strings into usable Dart objects and lists.

---

## 📂 Code Structure Overview

The source code is organized within `lib/main.dart` and structured using a clean architecture:

1. **`main()` & `RecipeApp`:** The main entry point of the application which configures the overall theme and design settings (`ThemeData`).
2. **`RecipeHomePage` (StatefulWidget):** Manages the application state (loading states, dynamic list population, and connection errors) and hosts the asynchronous `fetchRecipes(String mealType)` function.
3. **`RecipeDetailPage` (StatelessWidget):** Receives the selected recipe data payload, extracts ingredients, and builds the layout for instructions.

---

## 💻 How to Run the App

1. Ensure the Flutter SDK is correctly installed and added to your environment paths (`flutter doctor`).
2. Open your terminal in the project root directory and run the following command to download dependencies:
   ```bash
   flutter pub get