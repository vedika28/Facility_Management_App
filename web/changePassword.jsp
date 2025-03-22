<%-- 
    Document   : changePassword
    Created on : 17 Mar 2025, 12:00:08 am
    Author     : vedik
--%>

<%@page contentType="text/html" pageEncoding="UTF-8"%>
<!DOCTYPE html>
<html>
    <head>
        <title>Change Password - Facility Management App</title>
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
            <h2>Change Password</h2>
            <%
                String error = request.getParameter("error");
                String success = request.getParameter("success");
                if (error != null) {
                    if ("passwordMismatch".equals(error)) {
                        out.println("<div class='error'>New password and confirm password do not match.</div>");
                    } else if ("invalidCurrentPassword".equals(error)) {
                        out.println("<div class='error'>Current password is incorrect.</div>");
                    } else if ("userNotFound".equals(error)) {
                        out.println("<div class='error'>User not found.</div>");
                    } else if ("databaseError".equals(error)) {
                        out.println("<div class='error'>An error occurred while changing the password.</div>");
                    }
                } else if (success != null) {
                    if ("passwordChanged".equals(success)) {
                        out.println("<div class='success'>Password changed successfully.</div>");
                    }
                }
            %>
            <form action="AdminServlet" method="POST">
                <input type="hidden" name="action" value="changePassword">
                <div class="form-group">
                    <label for="currentPassword">Current Password</label>
                    <input type="password" name="currentPassword" id="currentPassword" required>
                </div>
                <div class="form-group">
                    <label for="newPassword">New Password</label>
                    <input type="password" name="newPassword" id="newPassword" required>
                </div>
                <div class="form-group">
                    <label for="confirmPassword">Confirm New Password</label>
                    <input type="password" name="confirmPassword" id="confirmPassword" required>
                </div>
                <div class="form-group">
                    <button type="submit">Change Password</button>
                </div>
            </form>
            <a href="adminProfile.jsp">Back to profile</a>
        </div>
    </body>
</html>