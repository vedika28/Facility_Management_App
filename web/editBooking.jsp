<%-- 
    Document   : editBooking
    Created on : 16 Mar 2025, 12:51:30 am
    Author     : vedik
--%>

<%@page contentType="text/html" pageEncoding="UTF-8"%>
<%@ page import="java.sql.*, utilities.DatabaseConnection" %>
<%
    int bookingId = Integer.parseInt(request.getParameter("bookingId"));
    int facilityId = 0;
    String slotDate = "";
    String slotStartTime = "";
    String slotEndTime = "";

    Connection conn = null;
    PreparedStatement pstmt = null;
    ResultSet rs = null;
    try {
        conn = DatabaseConnection.getConnection();
        String query = "SELECT * FROM bookings WHERE id = ?";
        pstmt = conn.prepareStatement(query);
        pstmt.setInt(1, bookingId);
        rs = pstmt.executeQuery();
        if (rs.next()) {
            facilityId = rs.getInt("facilityId");
            slotDate = rs.getString("slotDate");
            slotStartTime = rs.getString("slotStartTime");
            slotEndTime = rs.getString("slotEndTime");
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
        <title>Edit Booking - Facility Management App</title>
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
            .form-group {
                margin-bottom: 15px;
            }
            .form-group label {
                display: block;
                margin-bottom: 5px;
            }
            .form-group input, .form-group select {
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
                margin-bottom: 15px;
            }
        </style>
    </head>
    <body>
        <div class="container">
            <h2>Edit Booking</h2>
            <c:if test="${not empty error}">
                <div class="error">${error}</div>
            </c:if>
            <form action="ResidentServlet" method="POST">
                <input type="hidden" name="action" value="editBooking">
                <input type="hidden" name="bookingId" value="<%= bookingId%>">
                <div class="form-group">
                    <label for="slotDate">Date:</label>
                    <input type="date" id="slotDate" name="slotDate" value="<%= slotDate%>" required>
                </div>
                <div class="form-group">
                    <label for="slotStartTime">Start Time:</label>
                    <input type="time" id="slotStartTime" name="slotStartTime" value="<%= slotStartTime%>" required>
                </div>
                <div class="form-group">
                    <label for="slotEndTime">End Time:</label>
                    <input type="time" id="slotEndTime" name="slotEndTime" value="<%= slotEndTime%>" required>
                </div>
                <div class="form-group">
                    <button type="submit">Update Booking</button>
                </div>
            </form>
            <a href="ResidentDashboard.jsp">Back to Dashboard</a>
        </div>
    </body>
</html>