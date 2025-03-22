<%-- 
    Document   : changeAdminId
    Created on : 17 Mar 2025, 12:01:00 am
    Author     : vedik
--%>

<%@page contentType="text/html" pageEncoding="UTF-8"%>
<!DOCTYPE html>
<html>
    <head>
        <title>Change Admin ID - Facility Management App</title>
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
            .error {
                color: red;
                margin-bottom: 10px;
            }
            .success {
                color: green;
                margin-bottom: 10px;
            }
        </style>
    </head>
    <body>
        <div class="container">
            <h2>Change Admin ID</h2>
            <%
                String error = request.getParameter("error");
                String success = request.getParameter("success");
                if (error != null) {
                    if ("idsMismatch".equals(error)) {
                        out.println("<div class='error'>New Admin ID and confirm Admin ID do not match.</div>");
                    } else if ("invalidOldAdminId".equals(error)) {
                        out.println("<div class='error'>Old Admin ID is incorrect.</div>");
                    }
                } else if (success != null) {
                    out.println("<div class='success'>Admin ID changed successfully.</div>");
                }
            %>
            <form action="AdminServlet" method="POST">
                <input type="hidden" name="action" value="changeAdminId">
                <div class="form-group">
                    <label for="oldAdminId">Old Admin ID</label>
                    <input type="text" name="oldAdminId" id="oldAdminId" required>
                </div>
                <div class="form-group">
                    <label for="newAdminId">New Admin ID</label>
                    <input type="text" name="newAdminId" id="newAdminId" required>
                </div>
                <div class="form-group">
                    <label for="confirmAdminId">Confirm New Admin ID</label>
                    <input type="text" name="confirmAdminId" id="confirmAdminId" required>
                </div>
                <div class="form-group">
                    <button type="submit">Change Admin ID</button>
                </div>
            </form>
            <a href="adminProfile.jsp">Back to profile</a>
        </div>
    </body>
</html>