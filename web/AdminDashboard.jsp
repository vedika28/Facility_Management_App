<%-- 
    Document   : AdminDashboard
    Created on : 14 Mar 2025, 8:15:18 pm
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
        String query = "SELECT * FROM facilities WHERE clubId = ?";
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
        <title>Admin Dashboard - Facility Management App</title>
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
            .facility, .notice {
                border: 1px solid #ddd;
                padding: 10px;
                border-radius: 5px;
                margin-bottom: 10px;
                background-color: #fff;
            }
            .facility h3, .notice h3 {
                margin: 0;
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
            .btn-danger {
                background-color: #dc3545;
            }
            .btn-danger:hover {
                background-color: #c82333;
            }
            .logout-form {
                display: inline;
            }
        </style>
    </head>
    <body>
        <div class="container">
            <div class="header">
                <h1>Admin Dashboard</h1>
                <p>Welcome!</p>
                <button class="btn" onclick="window.location.href = 'addFacility.jsp'">Add Facility</button>
                <button class="btn" onclick="window.location.href = 'addNotice.jsp'">Add Notice</button>
                <button class="btn" onclick="window.location.href = 'facilityUsageTrends.jsp'">View Facility Usage Trends</button>
                <button class="btn" onclick="window.location.href = 'adminProfile.jsp'">Profile</button>
                <form action="AdminServlet" method="POST" class="logout-form">
                    <input type="hidden" name="action" value="logout">
                    <button type="submit" class="btn btn-danger">Logout</button>
                </form>
            </div>
            <div class="section">
                <h2>Facilities</h2>
                <%
                    try {
                        while (rs != null && rs.next()) {
                %>
                <div class="facility">
                    <h3><%= rs.getString("name")%></h3>
                    <p>Description: <%= rs.getString("description")%></p>
                    <p>Max Duration: <%= rs.getInt("maxDuration")%> minutes</p>
                    <p>Age Restriction: <%= rs.getInt("ageRestriction")%> years</p>
                    <p>Opening Time: <%= rs.getString("openingTime")%></p>
                    <p>Closing Time: <%= rs.getString("closingTime")%></p>
                    <button class="btn" onclick="window.location.href = 'editFacility.jsp?id=<%= rs.getInt("id")%>'">Edit</button>
                    <button class="btn btn-danger" onclick="window.location.href = 'removeFacility.jsp?id=<%= rs.getInt("id")%>'">Remove</button>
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
            <div class="section">
                <h2>Notices</h2>
                <%
                    try {
                        conn = DatabaseConnection.getConnection();
                        String query = "SELECT * FROM notices WHERE clubId = ?";
                        pstmt = conn.prepareStatement(query);
                        pstmt.setString(1, clubId);
                        rs = pstmt.executeQuery();
                        while (rs != null && rs.next()) {
                %>
                <div class="notice">
                    <h3><%= rs.getString("heading")%></h3>
                    <p>Message: <%= rs.getString("message")%></p>
                    <p>Date: <%= rs.getTimestamp("created_at")%></p>
                    <button class="btn" onclick="window.location.href = 'editNotice.jsp?id=<%= rs.getInt("id")%>'">Edit</button>
                    <button class="btn btn-danger" onclick="window.location.href = 'removeNotice.jsp?id=<%= rs.getInt("id")%>'">Remove</button>
                </div>
                <%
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
            </div>
            <div class="section">
                <h2>Download Logs</h2>
                <form action="DownloadLogsServlet" method="GET">
                    <label for="format">Select Format:</label>
                    <select name="format" id="format">
                        <option value="csv">CSV</option>
                        <option value="xls">Excel</option>
                    </select>
                    <button type="submit" class="btn">Download</button>
                </form>
            </div>
        </div>
    </body>
</html>