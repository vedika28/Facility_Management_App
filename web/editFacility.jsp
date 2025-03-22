<%-- 
    Document   : EditFacility
    Created on : 14 Mar 2025, 9:24:20 pm
    Author     : vedik
--%>
<%@page contentType="text/html" pageEncoding="UTF-8"%>
<%@ page import="java.sql.*, utilities.DatabaseConnection" %>
<%
    int id = Integer.parseInt(request.getParameter("id"));
    String name = "";
    String description = "";
    int maxDuration = 0;
    int ageRestriction = 0;
    String openingTime = "";
    String closingTime = "";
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
            maxDuration = rs.getInt("maxDuration");
            ageRestriction = rs.getInt("ageRestriction");
            openingTime = rs.getString("openingTime");
            closingTime = rs.getString("closingTime");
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
        <title>Edit Facility - Facility Management App</title>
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
            .form-group input,
            .form-group textarea {
                width: calc(100% - 22px);
                padding: 10px;
                border: 1px solid #ddd;
                border-radius: 5px;
                margin-top: 5px;
            }
            .form-group textarea {
                resize: vertical;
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
            .error {
                color: red;
                margin-bottom: 15px;
            }
        </style>
    </head>
    <body>
        <div class="container">
            <div class="header">
                <h2>Edit Facility</h2>
            </div>
            <c:if test="${not empty error}">
                <div class="error">${error}</div>
            </c:if>
            <form action="AdminServlet" method="POST">
                <input type="hidden" name="action" value="editFacility">
                <input type="hidden" name="id" value="<%= id%>">
                <div class="form-group">
                    <label for="name">Facility Name:</label>
                    <input type="text" id="name" name="name" value="<%= name%>" required>
                </div>
                <div class="form-group">
                    <label for="description">Description:</label>
                    <textarea id="description" name="description" required><%= description%></textarea>
                </div>
                <div class="form-group">
                    <label for="maxDuration">Max Duration (minutes):</label>
                    <input type="number" id="maxDuration" name="maxDuration" value="<%= maxDuration%>" required>
                </div>
                <div class="form-group">
                    <label for="ageRestriction">Age Restriction:</label>
                    <input type="number" id="ageRestriction" name="ageRestriction" value="<%= ageRestriction%>" required>
                </div>
                <div class="form-group">
                    <label for="openingTime">Opening Time:</label>
                    <input type="time" id="openingTime" name="openingTime" value="<%= openingTime%>" required>
                </div>
                <div class="form-group">
                    <label for="closingTime">Closing Time:</label>
                    <input type="time" id="closingTime" name="closingTime" value="<%= closingTime%>" required>
                </div>
                <div class="form-group">
                    <button type="submit">Update Facility</button>
                </div>
            </form>
            <a href="AdminDashboard.jsp" class="btn">Back to Dashboard</a>
        </div>
    </body>
</html>