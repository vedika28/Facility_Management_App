<%-- 
    Document   : MyBookings
    Created on : 14 Mar 2025, 9:27:26 pm
    Author     : vedik
--%>

<%@page contentType="text/html" pageEncoding="UTF-8"%>
<!DOCTYPE html>
<html>
    <head>
        <title>My Bookings - Facility Management App</title>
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
            h1 {
                margin: 0;
            }
            table {
                width: 100%;
                border-collapse: collapse;
                margin-bottom: 20px;
            }
            table, th, td {
                border: 1px solid #ddd;
            }
            th, td {
                padding: 10px;
                text-align: left;
            }
            th {
                background-color: #28a745;
                color: white;
            }
            .btn {
                padding: 10px 15px;
                background-color: #28a745;
                color: white;
                border: none;
                border-radius: 5px;
                cursor: pointer;
                text-decoration: none;
            }
            .btn:hover {
                background-color: #218838;
            }
        </style>
    </head>
    <body>
        <div class="container">
            <div class="header">
                <h1>My Bookings</h1>
            </div>
            <table>
                <tr>
                    <th>Facility</th>
                    <th>Date</th>
                    <th>Time</th>
                </tr>
                <c:forEach var="booking" items="${bookings}">
                    <tr>
                        <td>${booking.facilityId}</td>
                        <td>${booking.date}</td>
                        <td>${booking.time}</td>
                    </tr>
                </c:forEach>
            </table>
            <a href="ResidentDashboard.jsp" class="btn">Back to Dashboard</a>
        </div>
    </body>
</html>