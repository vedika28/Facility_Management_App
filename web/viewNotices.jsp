<%-- 
    Document   : viewNotices
    Created on : 17 Mar 2025, 2:59:27 am
    Author     : vedik
--%>

<%@page contentType="text/html" pageEncoding="UTF-8"%>
<%@ page import="java.sql.*, utilities.DatabaseConnection" %>
<%
    String clubId = (String) session.getAttribute("clubId");

    Connection conn = null;
    PreparedStatement pstmt = null;
    ResultSet rs = null;
    try {
        conn = DatabaseConnection.getConnection();
        String query = "SELECT * FROM notices WHERE clubId = ?";
        pstmt = conn.prepareStatement(query);
        pstmt.setString(1, clubId);
        rs = pstmt.executeQuery();
    } catch (SQLException | ClassNotFoundException e) {
        e.printStackTrace();
    }
%>
<!DOCTYPE html>
<html>
    <head>
        <title>Notices - Facility Management App</title>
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
            .header h1 {
                margin: 0;
            }
            .section {
                margin-bottom: 20px;
            }
            .section h2 {
                border-bottom: 2px solid #28a745;
                padding-bottom: 10px;
                color: #28a745;
            }
            .notice {
                border: 1px solid #ddd;
                padding: 15px;
                border-radius: 5px;
                margin-bottom: 20px;
                background-color: #fff;
            }
            .notice h3 {
                margin: 0 0 10px 0;
                color: #28a745;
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
        </style>
    </head>
    <body>
        <div class="container">
            <div class="header">
                <h1>Notices</h1>
            </div>
            <div class="section">
                <h2>Notices</h2>
                <%
                    try {
                        while (rs != null && rs.next()) {
                %>
                <div class="notice">
                    <h3><%= rs.getString("heading")%></h3>
                    <p>Message: <%= rs.getString("message")%></p>
                    <p>Date: <%= rs.getTimestamp("created_at")%></p>
                </div>
                <%
                        }
                    } catch (SQLException e) {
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
            </div>
            <a href="ResidentDashboard.jsp" class="btn">Back to Dashboard</a>
        </div>
    </body>
</html>