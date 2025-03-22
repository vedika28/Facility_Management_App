<%-- 
    Document   : residentInvites
    Created on : 16 Mar 2025, 12:52:17 am
    Author     : vedik
--%>

<%@page contentType="text/html" pageEncoding="UTF-8"%>
<%@ page import="java.sql.*, utilities.DatabaseConnection" %>
<%
    String username = (String) session.getAttribute("username");
    String clubId = (String) session.getAttribute("clubId");

    Connection conn = null;
    PreparedStatement pstmt = null;
    ResultSet rs = null;
    try {
        conn = DatabaseConnection.getConnection();
        String query = "SELECT i.*, f.name AS facilityName, b.slotStartTime, b.slotEndTime, b.slotDate, u.username AS senderUsername FROM invites i JOIN bookings b ON i.bookingId = b.id JOIN facilities f ON b.facilityId = f.id JOIN users u ON i.senderUsername = u.username WHERE i.receiverUsername = ? AND u.clubId = ?";
        pstmt = conn.prepareStatement(query);
        pstmt.setString(1, username);
        pstmt.setString(2, clubId);
        rs = pstmt.executeQuery();
    } catch (SQLException | ClassNotFoundException e) {
        e.printStackTrace();
    }
%>
<!DOCTYPE html>
<html>
    <head>
        <title>Resident Invites - Facility Management App</title>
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
            .invite {
                border: 1px solid #ddd;
                padding: 10px;
                border-radius: 5px;
                margin-bottom: 10px;
                background-color: #fff;
            }
            .invite h3 {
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
        </style>
    </head>
    <body>
        <div class="container">
            <div class="header">
                <h1>Resident Invites</h1>
                <p>Welcome, <c:out value="${sessionScope.username}"/>!</p>
            </div>
            <div class="section">
                <h2>Invites</h2>
                <%
                    try {
                        while (rs != null && rs.next()) {
                %>
                <div class="invite">
                    <h3>Invite from: <%= rs.getString("senderUsername")%></h3>
                    <p>Facility: <%= rs.getString("facilityName")%></p>
                    <p>Slot Start Time: <%= rs.getString("slotStartTime")%></p>
                    <p>Slot End Time: <%= rs.getString("slotEndTime")%></p>
                    <p>Date: <%= rs.getString("slotDate")%></p>
                    <p>Message: <%= rs.getString("message")%></p>
                    <p>Status: <%= rs.getString("status")%></p>
                    <form action="ResidentServlet" method="POST" style="display:inline;">
                        <input type="hidden" name="action" value="acceptInvite">
                        <input type="hidden" name="inviteId" value="<%= rs.getInt("id")%>">
                        <button type="submit" class="btn">Accept</button>
                    </form>
                    <form action="ResidentServlet" method="POST" style="display:inline;">
                        <input type="hidden" name="action" value="denyInvite">
                        <input type="hidden" name="inviteId" value="<%= rs.getInt("id")%>">
                        <button type="submit" class="btn btn-danger">Deny</button>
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
            <a href="ResidentDashboard.jsp">Back to Dashboard</a>

        </div>
    </body>
</html>