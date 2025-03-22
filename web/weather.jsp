<%-- 
    Document   : weather
    Created on : 17 Mar 2025, 2:30:06 am
    Author     : vedik
--%>


<%@page contentType="text/html" pageEncoding="UTF-8"%>
<!DOCTYPE html>
<html>
    <head>
        <meta charset="UTF-8">
        <title>Weather Update</title>
        <style>
            body {
                font-family: Arial, sans-serif;
                background-color: #f8f9fa;
                margin: 0;
                padding: 0;
                display: flex;
                justify-content: center;
                align-items: center;
                height: 100vh;
            }
            .weather-container {
                background: #fff;
                border-radius: 8px;
                box-shadow: 0 0 10px rgba(0, 0, 0, 0.1);
                padding: 20px;
                max-width: 400px;
                width: 100%;
                text-align: center;
            }
            .weather-container h2 {
                margin: 0 0 10px;
                color: #28a745;
            }
            .weather-container p {
                margin: 10px 0;
            }
            .weather-container input[type="text"] {
                padding: 10px;
                width: calc(100% - 22px);
                margin-bottom: 10px;
                border: 1px solid #ddd;
                border-radius: 5px;
            }
            .weather-container button {
                padding: 10px 20px;
                background: #28a745;
                color: #fff;
                border: none;
                border-radius: 4px;
                cursor: pointer;
                transition: background 0.3s;
            }
            .weather-container button:hover {
                background: #218838;
            }
            .error-message {
                color: red;
                margin-top: 10px;
            }
            .btn {
                padding: 10px 15px;
                background-color: #28a745;
                color: white;
                border: none;
                border-radius: 5px;
                cursor: pointer;
                text-decoration: none;
                display: inline-block;
                margin-top: 10px;
            }
            .btn:hover {
                background-color: #218838;
            }
        </style>
    </head>
    <body>
        <div class="weather-container">
            <h2>Weather Update</h2>
            <form action="weather" method="get">
                <label for="location">Enter Location (City, Postal Code, or Coordinates):</label>
                <input type="text" id="location" name="location" required>
                <button type="submit">Get Weather</button>
            </form>

            <c:if test="${not empty errorMessage}">
                <p class="error-message">${errorMessage}</p>
            </c:if>

            <c:if test="${not empty weatherDescription}">
                <h3>Weather in ${city}</h3>
                <p><strong>Description:</strong> ${weatherDescription}</p>
                <p><strong>Temperature:</strong> ${temperature}°C</p>
                <p><strong>Feels Like:</strong> ${feelsLike}°C</p>
                <p><strong>Humidity:</strong> ${humidity}%</p>
                <p><strong>Wind Speed:</strong> ${windSpeed} m/s</p>
            </c:if>
            <a href="ResidentDashboard.jsp" class="btn">Back to Dashboard</a>
        </div>
    </body>
</html>