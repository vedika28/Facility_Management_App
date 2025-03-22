<%-- 
    Document   : profile
    Created on : 16 Mar 2025, 5:13:45 pm
    Author     : vedik
--%>

<%@page contentType="text/html" pageEncoding="UTF-8"%>
<%@ page import="java.sql.*, utilities.DatabaseConnection" %>
<%
    String username = (String) session.getAttribute("username");
    String age = "";
    String clubId = "";
    String flatNo = "";
    String password = "";

    Connection conn = null;
    PreparedStatement pstmt = null;
    ResultSet rs = null;
    try {
        conn = DatabaseConnection.getConnection();
        String query = "SELECT age, clubId, flatNo FROM residents WHERE username = ?";
        pstmt = conn.prepareStatement(query);
        pstmt.setString(1, username);
        rs = pstmt.executeQuery();
        if (rs.next()) {
            age = rs.getString("age");
            clubId = rs.getString("clubId");
            flatNo = rs.getString("flatNo");
        }

        query = "SELECT password FROM users WHERE username = ?";
        pstmt = conn.prepareStatement(query);
        pstmt.setString(1, username);
        rs = pstmt.executeQuery();
        if (rs.next()) {
            password = rs.getString("password");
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
        <title>Profile - Facility Management App</title>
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
            h2 {
                margin: 0;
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
            .btn-danger {
                background-color: #dc3545;
            }
            .btn-danger:hover {
                background-color: #c82333;
            }
        </style>
    </head>
    <body>
        <div class="container">
            <div class="header">
                <h2>Profile</h2>
            </div>
            <div class="form-group">
                <label>Username</label>
                <input type="text" value="<%= username%>" disabled>
            </div>
            <div class="form-group">
                <label>Age</label>
                <input type="text" value="<%= age%>" disabled>
                <button onclick="window.location.href = 'changeAge.jsp'">Change Age</button>
            </div>
            <div class="form-group">
                <label>Club ID</label>
                <input type="text" value="<%= clubId%>" disabled>
            </div>
            <div class="form-group">
                <label>Flat No.</label>
                <input type="text" value="<%= flatNo%>" disabled>
                <button onclick="window.location.href = 'changeFlatNo.jsp'">Change Flat No.</button>
            </div>
            <div class="form-group">
                <label>Password</label>
                <input type="text" value="<%= password%>" disabled>
                <button onclick="window.location.href = 'changeResidentPassword.jsp'">Change Password</button>
            </div>
            <a href="ResidentDashboard.jsp" class="btn">Back to Dashboard</a>
        </div>
    </body>
</html>