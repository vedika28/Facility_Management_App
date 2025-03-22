<%-- 
    Document   : removeNotice
    Created on : 16 Mar 2025, 11:01:22 pm
    Author     : vedik
--%>

<%@page contentType="text/html" pageEncoding="UTF-8"%>
<%@ page import="java.sql.*, utilities.DatabaseConnection" %>
<%
    int id = Integer.parseInt(request.getParameter("id"));
    String heading = "";
    String message = "";
    String clubId = (String) session.getAttribute("clubId");

    Connection conn = null;
    PreparedStatement pstmt = null;
    ResultSet rs = null;
    try {
        conn = DatabaseConnection.getConnection();
        String query = "SELECT * FROM notices WHERE id = ? AND clubId = ?";
        pstmt = conn.prepareStatement(query);
        pstmt.setInt(1, id);
        pstmt.setString(2, clubId);
        rs = pstmt.executeQuery();
        if (rs.next()) {
            heading = rs.getString("heading");
            message = rs.getString("message");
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
        <title>Remove Notice - Facility Management App</title>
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
            .notice-details {
                margin-bottom: 20px;
            }
            .form-group {
                margin-bottom: 15px;
            }
            .form-group button {
                padding: 10px 20px;
                background-color: #dc3545;
                color: white;
                border: none;
                border-radius: 5px;
                cursor: pointer;
            }
            .form-group button:hover {
                background-color: #c82333;
            }
        </style>
    </head>
    <body>
        <div class="container">
            <h2>Remove Notice</h2>
            <div class="notice-details">
                <h3>Notice Heading: <%= heading%></h3>
                <p>Notice Message: <%= message%></p>
            </div>
            <form action="AdminServlet" method="POST">
                <input type="hidden" name="action" value="removeNotice">
                <input type="hidden" name="id" value="<%= id%>">
                <div class="form-group">
                    <button type="submit">Confirm Remove Notice</button>
                </div>
            </form>
            <a href="AdminDashboard.jsp">Back to Dashboard</a>

        </div>
    </body>
</html>