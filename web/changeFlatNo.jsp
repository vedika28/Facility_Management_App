<%-- 
    Document   : changeFlatNo
    Created on : 17 Mar 2025, 12:42:06 am
    Author     : vedik
--%>

<%@page contentType="text/html" pageEncoding="UTF-8"%>
<!DOCTYPE html>
<html>
    <head>
        <title>Change Flat No. - Facility Management App</title>
        <style>
            body {
                font-family: Arial, sans-serif;
                padding: 20px;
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
                font-weight: bold;
            }
            .form-group input {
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
        </style>
    </head>
    <body>
        <div class="container">
            <h2>Change Flat No.</h2>
            <form action="ResidentServlet" method="POST">
                <input type="hidden" name="action" value="changeFlatNo">
                <div class="form-group">
                    <label for="newFlatNo">New Flat No.</label>
                    <input type="text" name="newFlatNo" id="newFlatNo" required>
                </div>
                <div class="form-group">
                    <button type="submit">Change Flat No.</button>
                </div>
            </form>
            <a href="profile.jsp">Back to Profile</a>
        </div>
    </body>
</html>