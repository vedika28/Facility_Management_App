<%-- 
    Document   : ResidentDashboard
    Created on : 14 Mar 2025, 8:15:29 pm
    Author     : vedik
--%>

<!--
-->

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
        <title>Resident Dashboard - Facility Management App</title>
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
            .section {
                margin-bottom: 20px;
            }
            .section h2 {
                border-bottom: 2px solid #28a745;
                padding-bottom: 10px;
                margin-bottom: 20px;
            }
            .facility, .notice {
                border: 1px solid #ddd;
                padding: 15px;
                border-radius: 5px;
                margin-bottom: 20px;
                background-color: #fff;
            }
            .facility h3, .notice h3 {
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
            .btn-container {
                margin-top: 20px;
            }
        </style>
    </head>
    <body>
        <div class="container">
            <div class="header">
                <h1>Resident Dashboard</h1>
                <p>Welcome!</p>
                <button class="btn" onclick="window.location.href = 'viewBookings.jsp'">View My Bookings</button>
                <button class="btn" onclick="window.location.href = 'residentInvites.jsp'">View My Invites</button>
                <button class="btn" onclick="window.location.href = 'profile.jsp'">Profile</button>
                <button class="btn" onclick="window.location.href = 'weather.jsp'">Check Weather</button>
                <button class="btn" onclick="window.location.href = 'viewNotices.jsp'">View Notices</button>
                <button class="btn" onclick="window.location.href = 'index.html'">Logout</button>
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
                    <button class="btn" onclick="window.location.href = 'bookFacility.jsp?facilityId=<%= rs.getInt("id")%>'">Book Slot</button>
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
        </div>
    </body>
</html>