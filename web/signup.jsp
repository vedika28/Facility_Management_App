<%-- 
    Document   : signup
    Created on : 11 Mar 2025, 6:30:53 pm
    Author     : vedik
--%>


<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<!DOCTYPE html>
<html>
    <head>
        <title>Signup - Facility Management App</title>
        <style>
            body {
                font-family: Arial, sans-serif;
            }
            .container {
                width: 50%;
                margin: 0 auto;
                padding: 20px;
                border: 1px solid #ccc;
                border-radius: 10px;
                box-shadow: 0 0 10px rgba(0, 0, 0, 0.1);
            }
            .form-group {
                margin-bottom: 15px;
            }
            .form-group label {
                display: block;
                margin-bottom: 5px;
            }
            .form-group input, .form-group select {
                width: 100%;
                padding: 10px;
                border: 1px solid #ccc;
                border-radius: 5px;
            }
            .form-group button {
                padding: 10px 20px;
                background-color: #28a745;
                color: white;
                border: none;
                border-radius: 5px;
                cursor: pointer;
            }
            .form-group button:hover {
                background-color: #218838;
            }
            .error {
                color: red;
                margin-bottom: 15px;
            }
        </style>
    </head>
    <body>
        <div class="container">
            <h2>Signup</h2>
            <c:if test="${not empty error}">
                <div class="error">${error}</div>
            </c:if>
            <form action="UserServlet" method="POST">
                <input type="hidden" name="action" value="signup">
                <div class="form-group">
                    <label for="username">Username:</label>
                    <input type="text" id="username" name="username" required>
                </div>
                <div class="form-group">
                    <label for="password">Password:</label>
                    <input type="password" id="password" name="password" required>
                </div>
                <div class="form-group">
                    <label for="confirmPassword">Confirm Password:</label>
                    <input type="password" id="confirmPassword" name="confirmPassword" required>
                </div>
                <div class="form-group">
                    <label for="role">Role:</label>
                    <select id="role" name="role" required>
                        <option value="admin">Admin</option>
                        <option value="resident">Resident</option>
                    </select>
                </div>
                <div class="form-group">
                    <label for="clubId">Club ID:</label>
                    <input type="text" id="clubId" name="clubId" required>
                </div>
                <div id="adminFields" style="display: none;">
                    <div class="form-group">
                        <label for="adminId">Admin ID:</label>
                        <input type="text" id="adminId" name="adminId">
                    </div>
                    <div class="form-group">
                        <label for="clubName">Club Name:</label>
                        <input type="text" id="clubName" name="clubName">
                    </div>
                </div>
                <div id="residentFields" style="display: none;">
                    <div class="form-group">
                        <label for="flatNo">Flat No.:</label>
                        <input type="text" id="flatNo" name="flatNo">
                    </div>
                    <div class="form-group">
                        <label for="age">Age:</label>
                        <input type="number" id="age" name="age">
                    </div>
                </div>
                <div class="form-group">
                    <button type="submit">Submit</button>
                </div>
            </form>
            <a href="index.html">Back to Home</a>

        </div>
        <script>
            document.getElementById('role').addEventListener('change', function () {
                var adminFields = document.getElementById('adminFields');
                var residentFields = document.getElementById('residentFields');
                if (this.value === 'admin') {
                    adminFields.style.display = 'block';
                    residentFields.style.display = 'none';
                } else {
                    adminFields.style.display = 'none';
                    residentFields.style.display = 'block';
                }
            });
        </script>
    </body>
</html>