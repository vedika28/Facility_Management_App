<%-- 
    Document   : viewBookings
    Created on : 16 Mar 2025, 1:04:52 am
    Author     : vedik
--%>

<%@page contentType="text/html" pageEncoding="UTF-8"%>
<%@ page import="java.sql.*, utilities.DatabaseConnection" %>
<%
    String username = (String) session.getAttribute("username");
    String selectedDate = request.getParameter("selectedDate");

    Connection conn = null;
    PreparedStatement pstmt = null;
    ResultSet rs = null;
    try {
        conn = DatabaseConnection.getConnection();
        String query = "SELECT b.*, f.name AS facilityName, COALESCE(i.status, 'none') AS inviteStatus FROM bookings b JOIN facilities f ON b.facilityId = f.id LEFT JOIN invites i ON b.id = i.bookingId WHERE b.username = ? AND b.slotDate = ?";
        pstmt = conn.prepareStatement(query);
        pstmt.setString(1, username);
        pstmt.setString(2, selectedDate);
        rs = pstmt.executeQuery();
    } catch (SQLException | ClassNotFoundException e) {
        e.printStackTrace();
    }
%>
<!DOCTYPE html>
<html>
    <head>
        <title>View Bookings - Facility Management App</title>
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
            .form-group {
                margin-bottom: 15px;
            }
            .form-group label {
                display: block;
                margin-bottom: 5px;
                font-weight: bold;
            }
            .form-group input, .form-group select {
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
            .section {
                margin-bottom: 20px;
            }
            .section h2 {
                border-bottom: 2px solid #28a745;
                padding-bottom: 10px;
                color: #28a745;
            }
            .booking {
                border: 1px solid #ddd;
                padding: 10px;
                border-radius: 5px;
                margin-bottom: 10px;
                background-color: #fff;
            }
            .booking h3 {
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
            .back-btn {
                display: inline-block;
                margin-top: 20px;
                padding: 10px 15px;
                background-color: #28a745;
                color: white;
                text-decoration: none;
                border-radius: 5px;
                cursor: pointer;
            }
            .back-btn:hover {
                background-color: #218838;
            }
        </style>
    </head>
    <body>
        <div class="container">
            <div class="header">
                <h1>View Bookings</h1>
                <form method="GET" action="viewBookings.jsp">
                    <div class="form-group">
                        <label for="selectedDate">Select Date:</label>
                        <input type="date" id="selectedDate" name="selectedDate" required>
                    </div>
                    <div class="form-group">
                        <button type="submit">View Bookings</button>
                    </div>
                </form>
            </div>
            <div class="section">
                <h2>Bookings for <%= selectedDate%></h2>
                <%
                    try {
                        while (rs != null && rs.next()) {
                %>
                <div class="booking">
                    <h3><%= rs.getString("facilityName")%></h3>
                    <p>Slot Start Time: <%= rs.getString("slotStartTime")%></p>
                    <p>Slot End Time: <%= rs.getString("slotEndTime")%></p>
                    <p>Invite Status: <%= rs.getString("inviteStatus")%></p>
                    <form action="editBooking.jsp" method="GET" style="display:inline;">
                        <input type="hidden" name="bookingId" value="<%= rs.getInt("id")%>">
                        <button type="submit" class="btn">Edit</button>
                    </form>
                    <form action="ResidentServlet" method="POST" style="display:inline;">
                        <input type="hidden" name="action" value="cancelBooking">
                        <input type="hidden" name="bookingId" value="<%= rs.getInt("id")%>">
                        <button type="submit" class="btn btn-danger">Cancel</button>
                    </form>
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
            <a href="ResidentDashboard.jsp" class="back-btn">Back to Dashboard</a>
        </div>
    </body>
</html>