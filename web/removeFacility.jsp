<%-- 
    Document   : removeFacility
    Created on : 16 Mar 2025, 11:13:15 pm
    Author     : vedik
--%>

<%@page contentType="text/html" pageEncoding="UTF-8"%>
<%@ page import="java.sql.*, utilities.DatabaseConnection" %>
<%
    int id = Integer.parseInt(request.getParameter("id"));
    String name = "";
    String description = "";
    String clubId = (String) session.getAttribute("clubId");

    Connection conn = null;
    PreparedStatement pstmt = null;
    ResultSet rs = null;
    try {
        conn = DatabaseConnection.getConnection();
        String query = "SELECT * FROM facilities WHERE id = ? AND clubId = ?";
        pstmt = conn.prepareStatement(query);
        pstmt.setInt(1, id);
        pstmt.setString(2, clubId);
        rs = pstmt.executeQuery();
        if (rs.next()) {
            name = rs.getString("name");
            description = rs.getString("description");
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
        <title>Remove Facility - Facility Management App</title>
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
            .facility-details {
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
            <h2>Remove Facility</h2>
            <div class="facility-details">
                <h3>Facility Name: <%= name%></h3>
                <p>Facility Description: <%= description%></p>
            </div>
            <form action="AdminServlet" method="POST">
                <input type="hidden" name="action" value="removeFacility">
                <input type="hidden" name="id" value="<%= id%>">
                <div class="form-group">
                    <button type="submit">Confirm Remove Facility</button>
                </div>
            </form>
            <a href="AdminDashboard.jsp">Back to Dashboard</a>

        </div>
    </body>
</html>