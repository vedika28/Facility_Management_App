<%-- 
    Document   : adminProfile
    Created on : 16 Mar 2025, 5:12:14 pm
    Author     : vedik
--%>

<%@page contentType="text/html" pageEncoding="UTF-8"%>
<%@ page import="java.sql.*, utilities.DatabaseConnection" %>
<%
    String adminId = (String) session.getAttribute("adminId");
    String username = (String) session.getAttribute("username");
    String password = (String) session.getAttribute("password");
    String clubId = (String) session.getAttribute("clubId");
    String clubName = (String) session.getAttribute("clubname");

    Connection conn = null;
    PreparedStatement pstmt = null;
    ResultSet rs = null;
    try {
        conn = DatabaseConnection.getConnection();
        String query = "SELECT a.password, c.id AS clubId, c.name AS clubName FROM admins a JOIN clubs c ON a.clubId = c.id WHERE a.adminId = ?";
        pstmt = conn.prepareStatement(query);
        pstmt.setString(1, adminId);
        rs = pstmt.executeQuery();
        if (rs.next()) {
            password = rs.getString("password");
            clubId = rs.getString("clubId");
            clubName = rs.getString("clubName");
        }
    } catch (SQLException | ClassNotFoundException e) {
        e.printStackTrace();
    } finally {
        try {
            if (rs != null) {
                rs.close();
            }
            if (pstmt != null) {
                pstmt.close();
            }
            if (conn != null) {
                conn.close();
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
    }
%>
<!DOCTYPE html>
<html>
    <head>
        <title>Admin Profile - Facility Management App</title>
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
            .form-group {
                margin-bottom: 15px;
            }
            .form-group label {
                display: block;
                margin-bottom: 5px;
                font-weight: bold;
            }
            .form-group input {
                width: calc(100% - 22px);
                padding: 10px;
                border: 1px solid #ddd;
                border-radius: 5px;
                margin-top: 5px;
            }
            .form-group button {
                padding: 10px 15px;
                background-color: #28a745;
                color: white;
                border: none;
                border-radius: 5px;
                cursor: pointer;
                margin-top: 10px;
            }
            .form-group button:hover {
                background-color: #218838;
            }
            .form-group .btn-danger {
                background-color: #dc3545;
            }
            .form-group .btn-danger:hover {
                background-color: #c82333;
            }
        </style>
    </head>
    <body>
        <div class="container">
            <h2>Admin Profile</h2>
            <div class="form-group">
                <label>Username</label>
                <input type="text" value="<%= username%>" disabled>
            </div>
            <div class="form-group">
                <label>Password</label>
                <input type="password" value="<%= password%>" disabled>
                <button onclick="window.location.href = 'changePassword.jsp'">Change Password</button>
            </div>
            <div class="form-group">
                <label>Admin ID</label>
                <input type="text" value="<%= adminId%>" disabled>
                <button onclick="window.location.href = 'changeAdminId.jsp'">Change Admin ID</button>
            </div>
            <div class="form-group">
                <label>Club ID</label>
                <input type="text" value="<%= clubId%>" disabled>
            </div>
            <div class="form-group">
                <label>Club Name</label>
                <input type="text" value="<%= clubName%>" disabled>
            </div>
            <a href="AdminDashboard.jsp" class="btn">Back to Dashboard</a>
        </div>
    </body>
</html>