<%-- 
    Document   : facilityUsageTrends
    Created on : 16 Mar 2025, 5:11:58 am
    Author     : vedik
--%>

<%@page contentType="text/html" pageEncoding="UTF-8"%>
<%@ page import="java.sql.*, java.util.*, java.util.stream.*, java.util.function.*, java.util.stream.Collectors, utilities.DatabaseConnection" %>
<%@ page import="java.time.LocalTime, java.time.Duration" %>
<%
    String clubId = (String) session.getAttribute("clubId");

    Connection conn = null;
    PreparedStatement pstmt = null;
    ResultSet rs = null;
    Map<String, Integer> facilityUsage = new LinkedHashMap<>();
    Map<String, List<String>> peakStartTimes = new LinkedHashMap<>();
    Map<String, List<String>> peakEndTimes = new LinkedHashMap<>();
    Map<String, List<Integer>> slotDurations = new LinkedHashMap<>();
    try {
        conn = DatabaseConnection.getConnection();
        String usageQuery = "SELECT f.name, COUNT(b.id) AS usageCount "
                + "FROM facilities f LEFT JOIN bookings b ON f.id = b.facilityId "
                + "WHERE f.clubId = ? "
                + "GROUP BY f.name";
        pstmt = conn.prepareStatement(usageQuery);
        pstmt.setString(1, clubId);
        rs = pstmt.executeQuery();
        while (rs != null && rs.next()) {
            facilityUsage.put(rs.getString("name"), rs.getInt("usageCount"));
        }

        String peakQuery = "SELECT f.name, b.slotStartTime, b.slotEndTime "
                + "FROM facilities f LEFT JOIN bookings b ON f.id = b.facilityId "
                + "WHERE f.clubId = ? "
                + "ORDER BY b.slotStartTime ASC";
        pstmt = conn.prepareStatement(peakQuery);
        pstmt.setString(1, clubId);
        rs = pstmt.executeQuery();
        while (rs != null && rs.next()) {
            String facilityName = rs.getString("name");
            String slotStartTime = rs.getString("slotStartTime");
            String slotEndTime = rs.getString("slotEndTime");

            // Calculate slot duration in minutes
            LocalTime startTime = LocalTime.parse(slotStartTime);
            LocalTime endTime = LocalTime.parse(slotEndTime);
            if (endTime.isBefore(startTime)) {
                endTime = endTime.plusHours(24); // Handle crossing midnight
            }
            int durationMinutes = (int) Duration.between(startTime, endTime).toMinutes();

            if (!peakStartTimes.containsKey(facilityName)) {
                peakStartTimes.put(facilityName, new ArrayList<String>());
            }
            peakStartTimes.get(facilityName).add(slotStartTime);

            if (!peakEndTimes.containsKey(facilityName)) {
                peakEndTimes.put(facilityName, new ArrayList<String>());
            }
            peakEndTimes.get(facilityName).add(slotEndTime);

            if (!slotDurations.containsKey(facilityName)) {
                slotDurations.put(facilityName, new ArrayList<Integer>());
            }
            slotDurations.get(facilityName).add(durationMinutes);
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

    // Calculate mode (most common value) for each facility
    StringBuilder labelsJson = new StringBuilder("[");
    StringBuilder usageDataJson = new StringBuilder("[");
    StringBuilder slotDurationModeJson = new StringBuilder("[");
    List<Map<String, String>> peakTimingsTable = new ArrayList<>();
    for (String facility : facilityUsage.keySet()) {
        labelsJson.append("\"").append(facility).append("\",");

        // Usage data
        usageDataJson.append(facilityUsage.get(facility)).append(",");

        // Peak start timings mode calculation
        Map<String, Integer> peakStartCountMap = new HashMap<>();
        for (String time : peakStartTimes.get(facility)) {
            if (!peakStartCountMap.containsKey(time)) {
                peakStartCountMap.put(time, 0);
            }
            peakStartCountMap.put(time, peakStartCountMap.get(time) + 1);
        }
        String peakStartMode = "";
        int maxPeakStartCount = 0;
        for (Map.Entry<String, Integer> entry : peakStartCountMap.entrySet()) {
            if (entry.getValue() > maxPeakStartCount) {
                maxPeakStartCount = entry.getValue();
                peakStartMode = entry.getKey();
            }
        }

        // Peak end timings mode calculation
        Map<String, Integer> peakEndCountMap = new HashMap<>();
        for (String time : peakEndTimes.get(facility)) {
            if (!peakEndCountMap.containsKey(time)) {
                peakEndCountMap.put(time, 0);
            }
            peakEndCountMap.put(time, peakEndCountMap.get(time) + 1);
        }
        String peakEndMode = "";
        int maxPeakEndCount = 0;
        for (Map.Entry<String, Integer> entry : peakEndCountMap.entrySet()) {
            if (entry.getValue() > maxPeakEndCount) {
                maxPeakEndCount = entry.getValue();
                peakEndMode = entry.getKey();
            }
        }

        // Slot durations mode calculation
        Map<Integer, Integer> durationCountMap = new HashMap<>();
        for (int duration : slotDurations.get(facility)) {
            if (!durationCountMap.containsKey(duration)) {
                durationCountMap.put(duration, 0);
            }
            durationCountMap.put(duration, durationCountMap.get(duration) + 1);
        }
        int slotDurationMode = 0;
        int maxDurationCount = 0;
        for (Map.Entry<Integer, Integer> entry : durationCountMap.entrySet()) {
            if (entry.getValue() > maxDurationCount) {
                maxDurationCount = entry.getValue();
                slotDurationMode = entry.getKey();
            }
        }

        slotDurationModeJson.append(slotDurationMode).append(",");

        // Add to peak timings table
        Map<String, String> peakTimingRow = new HashMap<>();
        peakTimingRow.put("facility", facility);
        peakTimingRow.put("peakStartMode", peakStartMode);
        peakTimingRow.put("peakEndMode", peakEndMode);
        peakTimingsTable.add(peakTimingRow);
    }
    if (!facilityUsage.isEmpty()) {
        labelsJson.setLength(labelsJson.length() - 1); // Remove trailing comma
        usageDataJson.setLength(usageDataJson.length() - 1); // Remove trailing comma
        slotDurationModeJson.setLength(slotDurationModeJson.length() - 1); // Remove trailing comma
    }
    labelsJson.append("]");
    usageDataJson.append("]");
    slotDurationModeJson.append("]");
%>
<!DOCTYPE html>
<html>
    <head>
        <title>Facility Usage Trends - Facility Management App</title>
        <script src="https://cdn.jsdelivr.net/npm/chart.js"></script>
        <style>
            body {
                font-family: Arial, sans-serif;
                padding: 20px;
            }
            .container {
                width: 80%;
                margin: 0 auto;
                text-align: center;
            }
            .header {
                padding: 20px;
            }
            .charts {
                display: flex;
                justify-content: space-around;
                flex-wrap: wrap;
                margin-top: 30px;
            }
            .chart-container {
                width: 45%;
                margin-bottom: 30px;
            }
            .table-container {
                width: 80%;
                margin-top: 30px;
                margin: 0 auto;
                border-collapse: collapse;
                text-align: center; /* Ensures the content inside the table is centered */
            }
            .table-container th, .table-container td {
                border: 1px solid #ccc;
                padding: 10px;
                text-align: center;
            }
            .table-container th {
                background-color: rgba(0, 255, 0, 0.4); /* Green */
                color: black;
            }
            .table-container td {
                background-color: white;
            }
            .table-container table {
                margin-left: 250px; /* Ensures the table is centered */
            }
        </style>
    </head>
    <body>
        <div class="container">
            <div class="header">
                <h1>Facility Usage Trends</h1>
            </div>
            <div class="charts">
                <div class="chart-container">
                    <h2>Usage Count</h2>
                    <canvas id="usageChart"></canvas>
                </div>
                <div class="chart-container">
                    <h2>Slot Duration Mode (in minutes)</h2>
                    <canvas id="slotDurationChart"></canvas>
                </div>
            </div>
            <div class="table-container">
                <h2>Peak Timings</h2>
                <table>
                    <tr>
                        <th>Facility</th>
                        <th>Peak Start Time</th>
                        <th>Peak End Time</th>
                    </tr>
                    <%
                        for (Map<String, String> row : peakTimingsTable) {
                    %>
                    <tr>
                        <td><%= row.get("facility")%></td>
                        <td><%= row.get("peakStartMode")%></td>
                        <td><%= row.get("peakEndMode")%></td>
                    </tr>
                    <%
                        }
                    %>
                </table>
            </div>
            <a href="AdminDashboard.jsp">Back to Dashboard</a>

        </div>
        <script>
            const facilityLabels = <%= labelsJson.toString()%>;
            const usageData = <%= usageDataJson.toString()%>;
            const slotDurationData = <%= slotDurationModeJson.toString()%>;

            const ctxUsage = document.getElementById('usageChart').getContext('2d');
            const usageChart = new Chart(ctxUsage, {
                type: 'bar',
                data: {
                    labels: facilityLabels,
                    datasets: [{
                            label: 'Usage Count',
                            data: usageData,
                            backgroundColor: 'rgba(54, 162, 235, 0.2)',
                            borderColor: 'rgba(54, 162, 235, 1)',
                            borderWidth: 1
                        }]
                },
                options: {
                    scales: {
                        y: {
                            beginAtZero: true
                        }
                    }
                }
            });

            const ctxSlotDuration = document.getElementById('slotDurationChart').getContext('2d');
            const slotDurationChart = new Chart(ctxSlotDuration, {
                type: 'bar',
                data: {
                    labels: facilityLabels,
                    datasets: [{
                            label: 'Slot Duration Mode (minutes)',
                            data: slotDurationData,
                            backgroundColor: 'rgba(255, 99, 132, 0.2)',
                            borderColor: 'rgba(255, 99, 132, 1)',
                            borderWidth: 1
                        }]
                },
                options: {
                    scales: {
                        y: {
                            beginAtZero: true
                        }
                    }
                }
            });
        </script>
    </body>
</html>