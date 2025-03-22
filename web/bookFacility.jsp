<%-- 
    Document   : bookFacility
    Created on : 16 Mar 2025, 12:51:00 am
    Author     : vedik
--%>

<%@page contentType="text/html" pageEncoding="UTF-8"%>
<%@ page import="java.sql.*, utilities.DatabaseConnection" %>
<%
    int facilityId = Integer.parseInt(request.getParameter("facilityId"));
    String facilityName = "";
    String description = "";
    int maxDuration = 0;
    String openingTime = "";
    String closingTime = "";

    Connection conn = null;
    PreparedStatement pstmt = null;
    ResultSet rs = null;
    try {
        conn = DatabaseConnection.getConnection();
        String query = "SELECT * FROM facilities WHERE id = ?";
        pstmt = conn.prepareStatement(query);
        pstmt.setInt(1, facilityId);
        rs = pstmt.executeQuery();
        if (rs.next()) {
            facilityName = rs.getString("name");
            description = rs.getString("description");
            maxDuration = rs.getInt("maxDuration");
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
        <title>Book Facility - Facility Management App</title>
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
            .form-group select,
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
                <h2>Book Facility - <%= facilityName%></h2>
            </div>
            <p><strong>Description:</strong> <%= description%></p>
            <p><strong>Max Duration:</strong> <%= maxDuration%> minutes</p>
            <p><strong>Opening Time:</strong> <%= openingTime%></p>
            <p><strong>Closing Time:</strong> <%= closingTime%></p>
            <c:if test="${not empty error}">
                <div class="error">${error}</div>
            </c:if>
            <form action="ResidentServlet" method="POST">
                <input type="hidden" name="action" value="bookFacility">
                <input type="hidden" name="facilityId" value="<%= facilityId%>">
                <div class="form-group">
                    <label for="slotDate">Date:</label>
                    <input type="date" id="slotDate" name="slotDate" required>
                </div>
                <div class="form-group">
                    <label for="slotStartTime">Start Time:</label>
                    <input type="time" id="slotStartTime" name="slotStartTime" required>
                </div>
                <div class="form-group">
                    <label for="slotEndTime">End Time:</label>
                    <input type="time" id="slotEndTime" name="slotEndTime" required>
                </div>
                <div class="form-group">
                    <label for="inviteUsername">Invite Resident:</label>
                    <input type="text" id="inviteUsername" name="inviteUsername">
                    <small>Enter the username of the resident you want to invite.</small>
                </div>
                <div class="form-group">
                    <label for="inviteMessage">Invite Message:</label>
                    <textarea id="inviteMessage" name="inviteMessage"></textarea>
                </div>
                <div class="form-group">
                    <button type="submit">Book Slot</button>
                </div>
            </form>
            <a href="ResidentDashboard.jsp" class="btn">Back to Dashboard</a>
        </div>
        <script>
            document.addEventListener('DOMContentLoaded', function () {
                var today = new Date().toISOString().split('T')[0];
                document.getElementById('slotDate').setAttribute('min', today);
            });

            document.getElementById('slotEndTime').addEventListener('change', function () {
                var startTime = document.getElementById('slotStartTime').value;
                var endTime = this.value;
                if (startTime && endTime) {
                    var start = new Date('1970-01-01T' + startTime + 'Z');
                    var end = new Date('1970-01-01T' + endTime + 'Z');
                    var maxDuration = <%= maxDuration%> * 60 * 1000; // convert minutes to milliseconds

                    if (end - start > maxDuration) {
                        alert('The booking duration cannot be longer than the maximum allowed duration.');
                        this.value = '';
                    }
                }
            });

            document.getElementById('slotStartTime').addEventListener('change', function () {
                var startTime = this.value;
                var openingTime = '<%= openingTime%>';
                if (startTime < openingTime) {
                    alert('The start time cannot be before the opening time.');
                    this.value = '';
                }
            });

            document.getElementById('slotEndTime').addEventListener('change', function () {
                var endTime = this.value;
                var closingTime = '<%= closingTime%>';
                if (endTime > closingTime) {
                    alert('The end time cannot be after the closing time.');
                    this.value = '';
                }
            });
        </script>
    </body>
</html>