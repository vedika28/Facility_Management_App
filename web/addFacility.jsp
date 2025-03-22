<%-- 
    Document   : AddFacility
    Created on : 14 Mar 2025, 9:23:42 pm
    Author     : vedik
--%>

<%@page contentType="text/html" pageEncoding="UTF-8"%>
<!DOCTYPE html>
<html>
    <head>
        <title>Add Facility - Facility Management App</title>
        <style>
            body {
                font-family: Arial, sans-serif;
                background-color: #f8f9fa;
                margin: 0;
                padding: 0;
            }
            .container {
                width: 80%;
                margin: 0 auto;
                padding: 20px;
            }
            .header {
                text-align: center;
                padding: 20px;
                background-color: #28a745;
                color: white;
                border-radius: 5px;
                margin-bottom: 20px;
            }
            h1 {
                margin: 0;
            }
            label {
                display: block;
                margin-top: 10px;
            }
            input[type="text"],
            input[type="number"],
            input[type="time"],
            textarea {
                width: calc(100% - 22px);
                padding: 10px;
                border: 1px solid #ddd;
                border-radius: 5px;
                margin-top: 5px;
            }
            textarea {
                resize: vertical;
            }
            button {
                padding: 10px 15px;
                background-color: #28a745;
                color: white;
                border: none;
                border-radius: 5px;
                cursor: pointer;
                margin-top: 15px;
            }
            button:hover {
                background-color: #218838;
            }
            a {
                display: inline-block;
                margin-top: 15px;
                color: #28a745;
                text-decoration: none;
            }
            a:hover {
                text-decoration: underline;
            }
        </style>
    </head>
    <body>
        <div class="container">
            <div class="header">
                <h1>Add Facility</h1>
            </div>
            <form action="AdminServlet" method="POST">
                <input type="hidden" name="action" value="addFacility">
                <input type="hidden" name="clubId" value="${clubId}">
                <label for="facilityName">Facility Name:</label>
                <input type="text" name="facilityName" required>
                <label for="description">Description:</label>
                <textarea name="description" required></textarea>
                <label for="maxDuration">Max Duration (minutes):</label>
                <input type="number" name="maxDuration" required>
                <label for="minAge">Age Restriction (min age):</label>
                <input type="number" name="minAge" required>
                <label for="openingTime">Opening Time:</label>
                <input type="time" name="openingTime" required>
                <label for="closingTime">Closing Time:</label>
                <input type="time" name="closingTime" required>
                <button type="submit">Add Facility</button>
            </form>
            <a href="AdminDashboard.jsp">Back to Dashboard</a>
        </div>
    </body>
</html>